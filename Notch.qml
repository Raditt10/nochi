import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Wayland

// Nochi: click the notch (or Super+A, or clap twice), talk, and an AI does the task (Agent.qml), the one chosen on the settings page (Settings.qml).
// idle -> listen (pw-record) -> transcribe (whisper) -> work -> done, which it says aloud (Voice.qml)
// Files dropped on it are eaten into five slots, and can be dragged out again.
// caelestia loads this file into its frame (modules/nochi/Wrapper.qml there) and draws the black shape behind it. Elsewhere shell.qml does.
Item {
    id: root

    required property var colours // caelestia's palette, or the one in shell.qml

    // Nochi's own colour is the user's choice (Settings.qml). The rest, like the black, stays the same as the frame around it.
    readonly property color surface: colours.m3surface
    readonly property var accent: {
        const { pale, second, deep } = settings.accent;
        const light = surface.hslLightness > 0.5; // caelestia's light mode, where only the deep one can be read
        return { m3primary: light ? deep : pale, m3onPrimary: light ? pale : deep, m3primaryFixedDim: pale, m3tertiaryFixedDim: second };
    }
    readonly property var tones: new Proxy({}, { get: (_, role) => accent[role] ?? colours[role] })

    readonly property string here: Qt.resolvedUrl(".").toString().replace("file://", "").replace(/\/?$/, "/") // without the last / when shell.qml loads this
    readonly property string home: Quickshell.env("HOME")
    readonly property string wav: `${Quickshell.env("XDG_RUNTIME_DIR")}/nochi.wav`

    property string phase: "idle" // idle, settings, listen, transcribe, work, done
    property string answer
    property bool failed
    property bool folded // the answer is put away, hover to see it again
    property bool drowsy
    property int seconds
    property bool byClap // that is how it was called

    property point dropped // where files were let go

    property var levels: Array(28).fill(0)
    property real noise
    property int voiced
    property int quiet
    readonly property var players: Mpris.players.values // bound here, because the list only loads once it is used
    property var paused: []
    readonly property bool attentive: settings.lesson !== "" || settings.clap > 0 && visible && ["idle", "done"].includes(phase) // waits for two claps
    property bool handsBusy // at the keyboard or mouse within the last second, and hands that type do not clap
    property var sounds: [] // how loud it was since when, for the last 2.5 s
    readonly property bool hushed: phase === "listen" || voice.speaking // music would end up in the transcript, or drown the answer

    // The microphone and a running task must not outlive the notch, there would be no button left to stop them.
    readonly property var dieWithNotch: ["setpriv", "--pdeathsig", "TERM"]

    readonly property bool busy: recorder.running || whisper.running || agent.running
        || shelf.giving // caelestia unloads a notch that is switched off, in the middle of a drag that crashes the shell
    readonly property bool feeding: dropArea.containsDrag
    readonly property bool resting: !feeding && !shelf.giving && !shelf.note && (phase === "idle" || phase === "done" && folded)
    readonly property bool compact: (resting || shelf.giving && !feeding) && !hover.hovered // makes way for a file that is carried off
    readonly property bool shelved: feeding || shelf.note !== "" || hover.hovered && shelf.files.some(Boolean) && ["idle", "work"].includes(phase)
    readonly property bool answered: phase === "done" && !compact && !shelved
    readonly property int keyboardFocus: phase === "listen" || phase === "settings" && hover.hovered ? WlrKeyboardFocus.Exclusive // an API key must not land in another window
        : phase === "settings" || phase === "done" && hover.hovered ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None // the bar is in this window too

    function talk(byClap: bool): void {
        if (phase === "listen") {
            recorder.signal(2);
        } else if (["idle", "done"].includes(phase) && !recorder.running) {
            levels = Array(28).fill(0);
            noise = 1;
            voiced = quiet = seconds = 0;
            root.byClap = byClap;
            phase = "listen";
            recorder.running = true;
        }
    }

    function hear(level: real, now: real): void {
        sounds.push({ level: level, at: now });
        while (sounds[0].at < now - 2500)
            sounds.shift();
        const loudest = Math.max(...sounds.map(sound => sound.level));
        if (loudest > settings.clap / 4 && level > loudest / 4)
            hush.restart();
    }

    // Two bangs that are over soon, a clap's pace apart, about as loud as each other and as the claps that were taught, with
    // nothing else beginning around them, not even quietly: a call that nobody made is worse than a clap that has to be repeated.
    // Tells how loud they were.
    function clapped(now: real): real {
        const loudest = Math.max(...sounds.map(sound => sound.level));
        const taught = settings.clap ? Math.min(settings.clap, mic.gain ** -3) : loudest; // nothing gets louder than the limit of the microphone
        const loud = sounds.filter(sound => sound.level > loudest / 12);
        const since = loud.reduce((since, { at }, i) => at - loud[i - 1]?.at > 700 ? loud[i - 1].at : since, 0); // what came before a pause was another try
        const burst = sounds.filter(sound => sound.at > since);
        const bangs = [];
        burst.forEach(({ level, at }, i) => {
            const before = Math.min(burst[i - 1]?.level, burst[i - 2]?.level);
            if (level > loudest / 12 && (!bangs.length || level > before * 2 && at - bangs[bangs.length - 1].start > 80))
                bangs.push({ start: at, level: 0 });
            const bang = bangs[bangs.length - 1];
            if (bang)
                bang.level = Math.max(bang.level, level);
            if (level > bang?.level / 2)
                bang.end = burst[i + 1]?.at ?? now;
        });
        const pace = bangs[1]?.start - bangs[0]?.start;
        return bangs.length === 2 && pace > 250 && pace < 600
            && bangs.every(({ start, end, level }) => end - start < 180 && level > Math.max(taught, loudest) / 2) ? loudest : 0;
    }

    function send(text: string): void {
        phase = "work"; // first, or the face shows a mood in between
        answer = "";
        failed = false;
        seconds = 0;
        agent.run(text);
    }

    function finish(text: string, isError: bool): void {
        answer = text;
        failed = isError;
        folded = false;
        phase = "done";
        if (!isError)
            voice.say(text, settings.voice);
    }

    function cancel(): void {
        const was = phase;
        if (was === "settings" && settings.back())
            return;
        phase = answer && was !== "done" ? "done" : "idle";
        if (was === "listen") {
            recorder.signal(2);
        } else if (was === "transcribe") {
            whisper.running = false;
        } else if (was === "work") {
            agent.stop();
            finish("Dihentikan. Bilang \"lanjutkan\" kalau mau diteruskan.", true);
        } else if (was === "done") {
            answer = agent.session = ""; // until then, the next command is a follow-up
        }
    }

    // How loud the user is: a tenth of the time it is louder than this. A bark or a cough is over sooner.
    function nearest(levels: var): real {
        return levels.slice().sort((a, b) => b - a)[Math.floor(levels.length / 10)];
    }

    // Whisper writes down everybody it hears. So what is far quieter than the user becomes silence, except 0.2 s around their words.
    function silenceOthers(): void {
        tape.path = wav;
        const recording = tape.data();
        tape.path = "";
        if (!recording.byteLength) // there is none
            return;
        const bytes = recording.slice(0); // a copy, or it sees no difference and saves nothing
        const view = new DataView(bytes);
        let start = 12;
        while (start + 8 < bytes.byteLength && view.getUint32(start) !== 0x64617461) // "data"
            start += 8 + view.getUint32(start + 4, true);
        start += 8;
        if (start >= bytes.byteLength)
            return;
        const samples = new Int16Array(bytes, start, (bytes.byteLength - start) >> 1);
        const size = 320; // 20 ms
        const levels = [];
        for (let i = 0; i + size <= samples.length; i += size) {
            let sum = 0;
            for (let j = i; j < i + size; j++)
                sum += samples[j] * samples[j];
            levels.push(Math.sqrt(sum / size));
        }
        const near = nearest(levels) * 0.4;
        levels.forEach((_, i) => {
            if (!levels.slice(Math.max(0, i - 10), i + 11).some(level => level > near))
                samples.fill(0, i * size, (i + 1) * size);
        });
        tape.path = wav;
        tape.setData(bytes);
        tape.path = "";
    }

    function deleteRecording(): void {
        Quickshell.execDetached(["rm", "-f", wav]);
    }

    onPhaseChanged: {
        drowsy = false;
        if (phase !== "settings")
            settings.close();
        if (phase !== "done")
            voice.stop();
        // Only when it needs the keyboard, because the launcher's search field is in this window too.
        if (phase === "settings")
            settings.open();
        else if (phase === "listen")
            forceActiveFocus();
    }

    onHushedChanged: {
        if (hushed) {
            paused = players.filter(p => p.isPlaying);
            paused.forEach(p => p.pause());
        } else {
            paused.forEach(p => p?.play());
            paused = [];
        }
    }

    onFeedingChanged: {
        if (!shelf.eating.length) {
            gape.to = feeding ? 1 : 0;
            gape.restart();
        }
    }

    implicitWidth: compact ? 118 : shelved ? 430 : phase === "settings" || answered ? 500 : phase === "work" ? 430 : phase === "listen" ? 338 : 290
    implicitHeight: compact ? 25 : shelved ? 142 : 46 + (phase === "settings" ? settings.implicitHeight + 16 : answered ? Math.min(330, reply.contentHeight) + 14 : 0)
    clip: true // the head slides out from behind the frame

    Behavior on implicitWidth { NumberAnimation { duration: 340; easing.type: Easing.OutBack; easing.overshoot: 0.9 } }
    Behavior on implicitHeight { NumberAnimation { duration: 340; easing.type: Easing.OutBack; easing.overshoot: 0.9 } }

    // Over a fullscreen window the notch has its own window, and a window that closes never says the pointer left
    Window.onWindowChanged: {
        hover.enabled = false;
        hover.enabled = true;
    }

    Keys.onEscapePressed: cancel()
    Keys.onReturnPressed: {
        if (phase === "listen")
            talk();
    }

    Accessible.role: Accessible.Button
    Accessible.name: "Nochi, klik lalu bicara"
    Accessible.onPressAction: talk()

    Process {
        id: recorder

        command: [...root.dieWithNotch, "pw-record", "--rate", "16000", "--channels", "1", "--format", "s16", root.wav]
        onExited: {
            if (root.phase === "listen") {
                root.phase = "transcribe";
                root.silenceOthers();
                whisper.running = true;
            } else {
                root.deleteRecording();
            }
        }
    }

    FileView {
        id: tape

        preload: false
        blockAllReads: true
        blockWrites: true
        printErrors: false
    }

    Process {
        id: whisper

        // Whisper listens to 30 s (1500 frames) even for a short clip. Fitting that to the recording halves the wait.
        readonly property int frames: Math.min(1500, Math.ceil(((root.seconds + 1) * 50 + 128) / 256) * 256)

        // One guess at a time (-bs 1) hears the same as five, faster and with less memory.
        // Names go in as a hint, so they are spelled right. Without --vad Whisper makes up a sentence for silence,
        // and what it hears goes straight to the AI.
        command: ["sh", "-c", `exec "$1"/whisper-cli -m "$1"/ggml-large-v3-turbo-q4_k.bin -l id -nt -np -t 8 -bs 1 -bo 1 -ac "$4" -f "$2" \
            --vad -vm "$1"/ggml-silero-v6.2.0.bin -vsd 1000 -vp 300 --prompt "Perintah untuk Nochi, asisten komputer. $([ "$3" ] && echo "Proyek: $(ls "$3" | tr '\\n' ' ')")"`,
            "sh", `${root.here}stt`, root.wav, settings.projects, frames]
        environment: ({ VK_LOADER_LAYERS_DISABLE: "~implicit~" }) // MangoHud crashes programs without a window
        stdout: StdioCollector { id: heard }
        onExited: code => {
            root.deleteRecording();
            if (root.phase !== "transcribe")
                return;
            const text = heard.text.replace(/[[(][^\])]*[\])]/g, "").replace(/\s+/g, " ").trim();
            if (code !== 0)
                root.finish(`Transkripsi gagal (kode ${code}).`, true);
            else if (!text)
                root.finish("Aku nggak menangkap kata-katanya. Coba lagi, ya.", true);
            else
                root.send(text);
        }
    }

    Agent {
        id: agent

        home: root.home
        projects: settings.projects
        instructions: `${root.here}prompt.md`
        provider: settings.provider
        model: settings.model
        mode: settings.mode
        label: settings.label
        keyFile: settings.keyFile
        onStatusChanged: face.nod() // a new step
        onFinished: (answer, isError) => root.finish(answer, isError)
    }

    Voice {
        id: voice

        engine: `${root.here}tts`
    }

    PwObjectTracker { objects: [Pipewire.defaultAudioSource] }

    PwNodePeakMonitor {
        id: mic

        // The volume of the microphone, which calls change on their own. Quickshell leaves it in the peaks of a sound card only.
        readonly property real gain: node?.properties["card.profile.device"] === undefined ? 1 : node.audio.volume

        node: Pipewire.defaultAudioSource
        enabled: root.phase === "listen" || root.attentive
        onPeakChanged: {
            if (root.attentive)
                root.hear((peak / gain) ** 3, Date.now()); // both are cube roots of the amplitude
        }
    }

    Timer {
        id: hush // after something loud

        interval: settings.lesson ? 900 : 600 // no complaint between two slow claps
        onTriggered: {
            if (root.handsBusy)
                return;
            const loudness = root.clapped(Date.now());
            const loudest = Math.max(...sounds.map(sound => sound.level));
            if (settings.lesson)
                settings.learn(loudness, sounds.filter(sound => sound.level > loudest * 0.999).length > 4); // the same peak again and again is the limit of the microphone
            else
                unlocked.running = root.attentive && loudness > 0;
        }
    }

    // Without support for it in the compositor this never changes, and only the sound decides.
    IdleMonitor {
        enabled: root.attentive
        timeout: 1
        respectInhibitors: false // a playing video is not a hand
        onIsIdleChanged: root.handsBusy = !isIdle
    }

    // Anybody can clap in front of a locked screen. Hyprland and logind (GNOME, KDE) tell, other lock programs are known by name.
    Process {
        id: unlocked

        command: ["sh", "-c", `[ "$(hyprctl locked 2> /dev/null)" != true ] && [ "$(loginctl show-session "\${XDG_SESSION_ID:-auto}" -p LockedHint --value 2> /dev/null)" != yes ] \
            && ! pgrep -x '(sway|hypr|gtk|way|i3|s)lock|xsecurelock' > /dev/null`]
        onExited: code => {
            if (!code && root.attentive)
                root.talk(true);
        }
    }

    // Wave bars, and stopping by itself once the user goes quiet
    Timer {
        property int ticks
        property var soFar

        interval: 60
        repeat: true
        running: root.phase === "listen"
        onRunningChanged: {
            ticks = 0;
            soFar = [];
        }
        onTriggered: {
            ticks++;
            const peak = Math.max(0, ...mic.peaks);
            const level = peak ** 3;
            root.noise = Math.min(level, root.noise * 1.02 + 0.0002);
            soFar.push(level);
            const voice = level > Math.max(0.01, root.noise * 3, root.nearest(soFar) * 0.4); // somebody further away does not keep it listening
            root.voiced += voice ? 1 : 0;
            root.quiet = voice ? 0 : root.quiet + 1;
            root.levels = root.levels.slice(1).concat(Math.max(0, Math.min(1, (peak - 0.25) * 1.7)));
            if (root.voiced <= 4 && ticks > 8000 / interval) {
                root.cancel();
                if (!root.byClap) // else the microphone is fine, and nobody meant Nochi
                    root.finish("Aku nggak dengar apa-apa. Cek mikrofonnya, lalu coba lagi.", true);
            } else if (root.voiced > 4 && root.quiet > 2000 / interval || ticks > 120000 / interval) {
                root.talk();
            }
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.phase === "listen" || root.phase === "work"
        onTriggered: root.seconds++
    }

    Timer {
        interval: 15000
        running: root.phase === "done" && !root.folded && !hover.hovered && !voice.speaking
        onTriggered: root.folded = true
    }

    Timer {
        interval: 300000
        running: root.phase === "idle" && !hover.hovered && !moved.running
        onTriggered: root.drowsy = true
    }

    // At rest it watches the pointer, wherever that is. Wayland only shows it to the window below, so Hyprland is asked.
    // shortcut: on other desktops the eyes just glance around, until one of them can be asked too
    Socket {
        id: pointer

        property string place

        path: Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") ? `${Quickshell.env("XDG_RUNTIME_DIR")}/hypr/${Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")}/.socket.sock` : ""
        onConnectionStateChanged: {
            if (connected) {
                write("cursorpos");
                flush();
            }
        }
        onError: {
            if (!place)
                path = ""; // nobody there
        }
        parser: SplitParser {
            splitMarker: ""
            onRead: answer => {
                pointer.connected = false; // before Hyprland does it, which Quickshell would write in its log every time
                const [x, y] = answer.split(",").map(Number);
                if (answer === pointer.place || isNaN(x + y))
                    return;
                pointer.place = answer;
                const away = (place, length) => (place - length / 2) / Math.hypot(place - length / 2, length / 4);
                face.glance = Qt.point(away(x - root.Screen.virtualX, root.Screen.width), away(y - root.Screen.virtualY, root.Screen.height)); // straight ahead is the middle of the screen
                root.drowsy = false;
                moved.restart();
            }
        }
    }

    Timer {
        interval: moved.running ? 40 : 150
        repeat: true
        running: root.compact && root.visible && pointer.path !== ""
        onTriggered: pointer.connected = true
    }

    Timer {
        id: moved // the pointer, a moment ago

        interval: 2000
    }

    NumberAnimation {
        id: gape

        target: face
        property: "mouth"
        duration: 220
        easing.type: Easing.OutBack
    }

    // What was dropped flies into the mouth, one after the other, and turns up in its slot
    SequentialAnimation {
        id: eat

        onStopped: shelf.eating.length ? start() : chew.start()

        ParallelAnimation {
            NumberAnimation { target: face; property: "mouth"; to: 1; duration: 120 }
            NumberAnimation { target: morsel; property: "x"; from: root.dropped.x - face.x - 37; to: -13; duration: 280; easing.type: Easing.InOutQuad }
            NumberAnimation { target: morsel; property: "y"; from: root.dropped.y - face.y - 28; to: 14; duration: 280; easing.type: Easing.InOutQuad }
            NumberAnimation { target: morsel; property: "scale"; from: 0.8; to: 0.36; duration: 280; easing.type: Easing.InQuad }
        }
        ParallelAnimation {
            NumberAnimation { target: morsel; property: "y"; to: -8; duration: 120 }
            NumberAnimation { target: face; property: "mouth"; to: 0; duration: 140; easing.type: Easing.InQuad }
        }
        ScriptAction { script: shelf.eating = shelf.eating.slice(1) }
    }

    SequentialAnimation {
        id: chew

        loops: 2

        NumberAnimation { target: face; property: "mouth"; to: 0.4; duration: 90; easing.type: Easing.OutQuad }
        NumberAnimation { target: face; property: "mouth"; to: 0; duration: 100; easing.type: Easing.InQuad }
    }

    // Small signs of life: blink, glance around, or read along while working
    Timer {
        interval: 3000
        repeat: true
        running: !root.drowsy
        onTriggered: {
            const working = root.phase === "work";
            interval = working ? 650 : 1800 + Math.random() * 3500;
            if (Math.random() < (working ? 0.15 : 0.65))
                face.blink();
            else if (working)
                face.glance = Qt.point(face.glance.x > 0 ? -0.8 : 0.8, 0.7);
            else if (!moved.running)
                face.glance = face.glance.x ? Qt.point(0, 0) : Qt.point(Math.random() * 2 - 1, Math.random() - 0.5);
        }
    }

    GlobalShortcut {
        appid: "caelestia"
        name: "nochi"
        description: "Bicara ke Nochi"
        onPressed: root.talk()
    }

    IpcHandler {
        target: "nochi"

        function talk(): void { root.talk(); }
        function ask(text: string): void { if (root.phase !== "work") root.send(text); }
        function state(): string { return JSON.stringify({ phase: root.phase, status: agent.status, answer: root.answer, failed: root.failed, session: agent.session, provider: settings.provider, model: settings.model, mode: settings.mode, files: shelf.files }); }
    }

    component Label: Text {
        color: root.tones.m3onSurface
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
        font.family: "Rubik"
        font.pixelSize: 14
    }

    HoverHandler {
        id: hover

        onHoveredChanged: {
            root.drowsy = root.folded = false;
            if (hovered && root.phase !== "settings" && !root.Window.activeFocusItem) // for Esc, but never while the user types in the launcher
                root.forceActiveFocus();
        }
    }

    DropArea {
        id: dropArea

        anchors.fill: parent
        onEntered: drag => drag.accepted = shelf.giving || shelf.wants(drag)
        onDropped: drop => {
            drop.accept(Qt.CopyAction);
            if (!shelf.giving) {
                root.dropped = Qt.point(drop.x, drop.y);
                shelf.eat(drop);
            }
        }
    }

    MouseArea {
        width: parent.width
        height: 46
        enabled: root.phase === "idle" || root.phase === "listen"
        cursorShape: Qt.PointingHandCursor
        onClicked: root.talk()
    }

    Face {
        id: face

        property point glance

        x: root.compact ? (root.width - width) / 2 : 10
        y: root.compact ? -10.5 : 3
        accent: root.tones.m3primaryFixedDim
        accent2: root.tones.m3tertiaryFixedDim
        eyes: root.compact ? root.tones.m3primary : "white"
        peeking: root.compact
        attentive: hover.hovered
        level: root.phase === "listen" ? root.levels[27] : 0
        loudness: voice.level
        mood: root.feeding || shelf.eating.length ? "listen" : shelf.note ? (shelf.upset ? "sad" : "happy") : root.drowsy ? "sleep" : ({
            listen: "listen",
            transcribe: "think",
            work: "work",
            done: root.failed ? "sad" : "happy"
        })[root.phase] ?? "idle"
        look: {
            if (!root.feeding && root.phase === "transcribe")
                return Qt.point(0.4, -1);
            if (!root.feeding && (!hover.hovered || root.phase === "work"))
                return root.compact && dots.count ? Qt.point(glance.x, (glance.y - 1) / 2) : glance; // not down into the dots
            const p = root.feeding ? dropArea.drag : hover.point.position;
            const clamp = v => Math.max(-1, Math.min(1, v));
            return Qt.point(clamp((p.x - x - 24) / 90), clamp((p.y - y - 23) / 30));
        }

        Behavior on x { NumberAnimation { duration: 340; easing.type: Easing.OutBack; easing.overshoot: 0.9 } }
        Behavior on y { NumberAnimation { duration: 340; easing.type: Easing.OutBack; easing.overshoot: 1.6 } }
    }

    // Closed, its mouth is one dot per file
    Repeater {
        id: dots

        model: shelf.files.filter(Boolean).length

        Rectangle {
            required property int index
            readonly property real side: index - (dots.count - 1) / 2

            x: face.x + 22.5 + face.turn + side * 5
            y: face.y + 30.5 - side * side * 0.5
            width: 3
            height: 3
            radius: 1.5
            color: root.tones.m3primary
            opacity: root.compact ? 1 : 0

            Behavior on opacity { NumberAnimation { duration: 180 } }
        }
    }

    Shelf.Card {
        id: morsel

        parent: face.throat
        visible: eat.running
        colours: root.tones
        path: shelf.next?.path ?? ""
        image: shelf.next?.image ?? ""
    }

    Shelf {
        id: shelf

        x: 14
        y: 56
        visible: opacity > 0
        opacity: root.shelved ? 1 : 0
        colours: root.tones
        folder: `${root.home}/.local/share/nochi`
        onEatingChanged: {
            if (eating.length)
                eat.start();
        }

        Behavior on opacity { NumberAnimation { duration: 180 } }
    }

    Settings {
        id: settings

        x: 18
        y: 46
        width: 464
        visible: root.phase === "settings" && !root.shelved
        colours: root.tones
        home: root.home
        onDone: greet => { // a greeting shows whether the key, the model and the voice work, in the way every task uses them
            if (!greet)
                return root.cancel();
            agent.session = ""; // a conversation belongs to the service that started it
            root.send("Kamu baru saja disambungkan sebagai otak Nochi. Sapa aku dengan satu kalimat pendek, tanpa memakai alat apa pun.");
            agent.status = `Menyapa ${settings.label}…`;
        }
        onSampled: name => voice.say("Halo, aku Nochi! Begini suaraku.", name)
    }

    Item {
        id: content

        x: 66
        width: root.width - x - 10
        height: root.height
        clip: true
        visible: opacity > 0
        opacity: root.compact ? 0 : 1

        Behavior on opacity { NumberAnimation { duration: 180 } }

        Label {
            width: buttons.x - 10 - (time.visible ? time.width + 10 : 0)
            height: 46
            color: root.phase === "settings" && settings.title === settings.note ? root.tones.m3error : root.tones.m3onSurface
            text: root.feeding ? (shelf.giving ? "Tarik ke tujuannya" : "Aaa… lepas di sini") : shelf.note || shelf.pointed?.label || (({
                idle: "Klik, lalu bicara",
                settings: settings.title,
                transcribe: "Menyalin ucapanmu…",
                work: agent.status,
                done: root.failed ? "Waduh" : "Beres"
            })[root.phase] ?? "")
            textFormat: Text.PlainText
        }

        Row {
            height: 46
            spacing: 3
            visible: root.phase === "listen" && !root.shelved

            Repeater {
                model: root.levels.length

                Rectangle {
                    required property int index

                    anchors.verticalCenter: parent.verticalCenter
                    width: 3
                    height: 3 + 27 * root.levels[index]
                    radius: 1.5
                    color: root.tones.m3primary
                    opacity: 0.35 + 0.65 * index / 27
                }
            }
        }

        Label {
            id: time

            x: buttons.x - width - 10
            height: 46
            visible: ["listen", "work", "done"].includes(root.phase) && root.seconds > 0
            color: root.tones.m3onSurfaceVariant
            font.pixelSize: 12
            font.features: ({ tnum: 1 })
            text: `${Math.floor(root.seconds / 60)}:${String(root.seconds % 60).padStart(2, "0")}`
                + (agent.cost ? ` · $${agent.cost.toFixed(2)}` : "")
        }

        Row {
            id: buttons

            x: content.width - width
            y: 8
            spacing: 6

            IconButton {
                colours: root.tones
                visible: ["idle", "done"].includes(root.phase)
                icon: "settings"
                label: "Pengaturan"
                onClicked: root.phase = "settings"
            }
            IconButton {
                colours: root.tones
                visible: root.phase !== "idle"
                icon: root.phase === "work" ? "stop" : settings.picking ? "arrow_back" : "close"
                label: root.phase === "work" ? "Hentikan" : settings.picking ? "Kembali" : "Tutup"
                onClicked: root.cancel()
            }
            IconButton {
                colours: root.tones
                visible: ["idle", "done"].includes(root.phase) || root.phase === "settings" && !settings.picking
                filled: true
                icon: root.phase === "settings" ? "check" : "mic"
                label: root.phase === "settings" ? "Simpan" : "Bicara"
                onClicked: root.phase === "settings" ? settings.save() : root.talk()
            }
        }

        Flickable {
            id: reply

            y: 44
            width: 500 - content.x - 26
            height: parent.height - y - 14
            contentHeight: replyText.implicitHeight
            visible: root.phase === "done" && !root.shelved
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            TextEdit {
                id: replyText

                width: parent.width
                text: root.answer
                readOnly: true
                selectByMouse: true
                selectionColor: Qt.alpha(root.tones.m3primary, 0.4)
                color: root.tones.m3onSurface
                wrapMode: TextEdit.Wrap
                textFormat: TextEdit.MarkdownText
                font.family: "Rubik"
                font.pixelSize: 14
                onLinkActivated: link => Qt.openUrlExternally(link)
            }
        }
    }
}
