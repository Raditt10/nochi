import QtQuick
import Quickshell
import Quickshell.Io

// The settings page: which AI Nochi thinks with, the API key for it, what it may do, and Nochi's voice and colour.
// A choice counts once it is saved, only the claps and the colour count at once. A key gets a file of its own that only the user can read, and is never shown again.
Item {
    id: root

    required property var colours
    required property string home

    // In use
    readonly property alias provider: saved.provider
    readonly property string model: saved.models[provider] ?? ""
    readonly property string mode: saved.modes[provider] ?? "auto"
    readonly property string label: nameOf(provider)
    readonly property string keyFile: usedKey.exists ? usedKey.path : ""
    readonly property alias voice: saved.voice // "" is silent
    readonly property alias clap: saved.clap // how loud the user's own claps are, 0 when two of them do not call Nochi
    readonly property var accent: accents.find(known => known.id === saved.accent) ?? accents[0]
    readonly property string projects: saved.projects.replace(/^~(?=\/|$)/, home) // only set in the file

    // Chosen on the page
    property string picked
    property var models: ({})
    property var modes: ({})
    property string speaker
    property alias key: keyInput.text
    property bool forget // the stored key
    property bool applied // something that counts at once was changed since the page opened
    property string note // what is still missing
    property string picking // the list that is open: service, model, mode or voice
    property string lesson // what to do to teach Nochi how loud a clap is here, the microphone listens for it

    property var lists: ({}) // the models of each service
    property var ready: [] // services with a key or a login
    property var services: [] // all others that only need a key
    property bool missing // opencode is not installed

    readonly property string folder: `${home}/.config/nochi`
    readonly property string title: ({ service: "Layanan AI", model: `Model ${nameOf(picked)}`, mode: `Izin ${nameOf(picked)}`, voice: "Suara Nochi" })[picking] ?? (note || "Pengaturan")
    readonly property var tiles: [
        { id: "claude", name: "Claude", keys: "https://platform.claude.com/settings/keys" },
        { id: "openai", name: "ChatGPT", keys: "https://platform.openai.com/api-keys" },
        { id: "google", name: "Gemini", keys: "https://aistudio.google.com/apikey" },
        { id: "openrouter", name: "OpenRouter", keys: "https://openrouter.ai/settings/keys" }
    ]
    readonly property var claudeModels: [
        { id: "", name: "Bawaan Claude Code", detail: "ikut /model" },
        { id: "fable", name: "Fable terbaru", detail: "paling mampu" },
        { id: "opus", name: "Opus terbaru", detail: "andal" },
        { id: "sonnet", name: "Sonnet terbaru", detail: "seimbang" },
        { id: "haiku", name: "Haiku terbaru", detail: "paling cepat dan hemat" }
    ]
    readonly property var permissions: [ // see Agent.qml. The list opens with the last one under the pointer, so a double click picks the safest.
        { id: "bypassPermissions", name: "Akses penuh", detail: "tanpa pemeriksaan, berisiko", icon: "gpp_maybe" },
        { id: "auto", name: "Otomatis", detail: picked === "claude" ? "menolak tindakan berisiko" : "menolak yang tidak bisa dibatalkan", icon: "verified_user" },
        { id: "acceptEdits", name: "Edit file", detail: "tanpa menjalankan perintah lain", icon: "edit_document" },
        { id: "plan", name: "Rencana saja", detail: "membaca dan menyarankan", icon: "visibility" }
    ]
    readonly property var permission: permissions.find(known => known.id === (modes[picked] ?? "auto")) ?? permissions[1]
    readonly property var voices: [ // files in tts/voice_styles
        { id: "", name: "Tanpa suara", detail: "jawaban hanya ditulis" },
        { id: "F1", name: "Perempuan, tenang", detail: "agak rendah" },
        { id: "F2", name: "Perempuan, ceria", detail: "lincah" },
        { id: "F3", name: "Perempuan, penyiar", detail: "jelas dan resmi" },
        { id: "F4", name: "Perempuan, tegas", detail: "percaya diri" },
        { id: "F5", name: "Perempuan, lembut", detail: "menenangkan" },
        { id: "M1", name: "Laki-laki, ceria", detail: "bersemangat" },
        { id: "M2", name: "Laki-laki, berat", detail: "dalam dan serius" },
        { id: "M3", name: "Laki-laki, berwibawa", detail: "meyakinkan" },
        { id: "M4", name: "Laki-laki, ramah", detail: "halus dan muda" },
        { id: "M5", name: "Laki-laki, hangat", detail: "lembut" }
    ]
    readonly property var accents: [ // pale to second is the light on its lip, deep goes with pale. All four are equally bright.
        { id: "purple", name: "Ungu", pale: "#bfc1ff", second: "#f4b2e2", deep: "#282b60" },
        { id: "blue", name: "Biru", pale: "#96c9ff", second: "#8ceaef", deep: "#122f5a" },
        { id: "pink", name: "Pink", pale: "#ff9cb7", second: "#fec7a2", deep: "#561329" },
        { id: "yellow", name: "Kuning", pale: "#fbd452", second: "#feb079", deep: "#433302" }
    ]
    readonly property string chosen: ({ model: models[picked] ?? "", mode: permission.id, voice: speaker })[picking] ?? picked
    readonly property var options: {
        if (picking === "voice")
            return voices;
        if (picking === "mode")
            return permissions;
        if (picking === "model")
            return picked === "claude" ? claudeModels : (lists[picked] ?? []).map(m => ({ id: m.id, name: m.name, detail: price(m) }));
        const rest = service => !tiles.some(tile => tile.id === service);
        return ready.filter(rest).map(id => ({ id: id, name: nameOf(id), detail: "siap dipakai" }))
            .concat(services.filter(service => rest(service.id) && !ready.includes(service.id)));
    }
    readonly property var found: {
        const words = search.text.toLowerCase().split(/\s+/);
        return options.filter(option => words.every(word => `${option.name} ${option.id}`.toLowerCase().includes(word)));
    }

    signal done(greet: bool)
    signal sampled(voice: string)

    function nameOf(service: string): string {
        return [...tiles, ...services].find(known => known.id === service)?.name ?? service;
    }

    function price(m: var): string { // opencode also says 0 when it does not know the price
        const dollars = amount => `$${amount.toFixed(3).replace(/0$/, "")}`;
        return m.input || m.output ? `${dollars(m.input)} / ${dollars(m.output)}` : /\bfree\b/i.test(`${m.id} ${m.name}`) ? "gratis" : "";
    }

    function open(): void {
        picked = saved.provider;
        models = Object.assign({}, saved.models);
        modes = Object.assign({}, saved.modes);
        speaker = saved.voice;
        forget = applied = false;
        draftKey.reload();
        keyInput.forceActiveFocus();
        if (!lister.running) {
            lister.service = "";
            lister.running = true;
        }
    }

    function close(): void {
        keyInput.clear();
        note = picking = lesson = "";
    }

    function back(): bool {
        const was = picking;
        picking = "";
        return was !== "";
    }

    function pick(service: string): void {
        if (service !== picked) { // a key must not end up with another service
            keyInput.clear();
            forget = false;
        }
        picked = service;
        note = "";
        load();
    }

    function load(): void {
        if (picked !== "claude" && !lists[picked] && !lister.running) {
            lister.service = picked;
            lister.running = true;
        }
    }

    function pickModel(): void {
        if (picked === "claude" || lists[picked]?.length) {
            picking = "model";
        } else {
            lists = Object.assign({}, lists, { [picked]: undefined });
            load();
        }
    }

    function choose(option: string): void {
        const what = picking;
        picking = note = "";
        if (what === "service") {
            pick(option);
        } else if (what === "model") {
            models = Object.assign({}, models, { [picked]: option });
        } else if (what === "mode") {
            modes = Object.assign({}, modes, { [picked]: option });
        } else {
            speaker = option;
            sampled(option);
        }
    }

    function apply(what: string, value: var): void { // counts at once
        saved[what] = value;
        store.writeAdapter();
        applied = true;
    }

    function learn(loudness: real, cutOff: bool): void {
        lesson = loudness ? "" : cutOff ? "Kecilkan mikrofon, tepuk lagi" : "Belum pas, tepuk lagi";
        if (loudness)
            apply("clap", loudness);
    }

    function save(): void {
        const usable = picked === "claude" || key.trim() || draftKey.exists || ready.includes(picked);
        note = !usable ? `Isi dulu API key ${nameOf(picked)}.` : picked !== "claude" && !models[picked] ? "Pilih dulu modelnya." : "";
        if (note && usable)
            pickModel();
        else if (note)
            keyInput.forceActiveFocus();
        else if (key.trim() || forget)
            keeper.running = true;
        else if (applied && JSON.stringify([picked, models, modes, speaker]) === JSON.stringify([saved.provider, saved.models, saved.modes, saved.voice]))
            done(false); // nothing else is new, that is no reason to call the AI
        else
            commit();
    }

    function commit(): void {
        saved.models = models;
        saved.modes = modes;
        saved.voice = speaker;
        saved.provider = picked;
        store.writeAdapter(); // once for all, because a finished write puts its own values back over newer ones
        usedKey.reload();
        usedKey.waitForJob(); // the next task starts right away
        done(true);
    }

    implicitHeight: picking ? list.y + list.height : page.height
    Component.onCompleted: store.waitForJob() // else it starts in purple for a moment
    onPickingChanged: {
        search.clear();
        list.currentIndex = Math.max(0, options.findIndex(option => option.id === chosen));
        list.positionViewAtIndex(list.currentIndex, ListView.Center);
        (picking ? search : keyInput).forceActiveFocus();
    }

    FileView {
        id: store

        path: `${root.folder}/settings.json`
        printErrors: false

        JsonAdapter {
            id: saved

            property string provider: "claude"
            property var models: ({})
            property var modes: ({}) // of each service, like the models
            property string voice: "F2"
            property real clap // off, because the microphone stays open for it
            property string accent: "purple"
            property string projects // the folder the user keeps them in
        }
    }

    KeyFile {
        id: usedKey

        service: root.provider
    }

    KeyFile {
        id: draftKey

        service: root.picked
    }

    Process {
        id: keeper

        command: ["sh", "-c", 'umask 077; mkdir -p "${1%/*}" && cat > "$1" && { [ -s "$1" ] || rm "$1"; }', "sh", draftKey.path]
        stdinEnabled: true
        onStarted: {
            write(root.forget ? "" : root.key.replace(/\s/g, ""));
            stdinEnabled = false;
        }
        onExited: code => {
            stdinEnabled = true;
            if (code)
                root.note = "API key-nya gagal disimpan.";
            else
                root.commit();
        }
    }

    // Asks opencode which services are ready, and for their models that can use tools, newest first. Version 1 prints them,
    // version 2 has them in its server, which ends with this script.
    // It is given a made-up key for a service without one, because it only lists what has a key. The real keys are not used for this.
    // The lists go through a file, because opencode exits before a pipe has taken all of it.
    Process {
        id: lister

        property string service // "" for all that are ready

        command: ["timeout", "60", "bash", "-c", `cd "$1"; PATH="$1/.local/bin:$1/.opencode/bin:$PATH"; command -v opencode > /dev/null || exit 127
            export OPENCODE_DISABLE_AUTOUPDATE=1 OPENCODE_CONFIG_CONTENT=$(
                { ls "$2"; echo "$3"; } 2>/dev/null | jq -Rnc '{provider: ([inputs | select(. != "" and . != "claude") | {(.): {options: {apiKey: "-"}}}] | add // {})}')
            list=$(mktemp -d); trap 'rm -r "$list"' EXIT
            if [[ $(opencode --version) == 1.* ]]; then
                services=.cache/opencode/models.json # only a new installation has to download it, and a download that is cut off blocks the next one
                if [ "$3" ] || [ -e $services ]; then export OPENCODE_DISABLE_MODELS_FETCH=1; else refresh=--refresh; fi
                opencode models $3 $refresh --pure --verbose > "$list/all"; grep '^[ {}]' "$list/all" > "$list/models"
            else
                export OPENCODE_PASSWORD=$(head -c 24 /dev/urandom | base64); coproc opencode serve --stdio --port 0
                read -r ready <&$COPROC; ask() { opencode --server "$(jq -r .url <<< "$ready")" "$@"; }
                ask models > /dev/null # waits until every service is loaded, the next two do not
                ask api model.list > "$list/models"; services=$list/services; ask api integration.list > $services
            fi
            jq -sc 'map(if has("data") then .data[] else . end) | group_by(.providerID) | map({(.[0].providerID):
                (map(select(.capabilities | .toolcall or .tools)) | sort_by(.release_date // .time.released) | reverse
                | map(([.cost] | flatten[0]) as $cost | {id, name, input: $cost.input, output: $cost.output}))}) | add // {}' "$list/models" || echo '{}'
            [ "$3" ] || jq -c '[(.data // .)[] | select(.id != "anthropic" and if .methods then any(.methods[]; .type == "key" and (.form | not)) else (.env | length) == 1 end)
                | {id, name, keys: .doc}] | sort_by(.name | ascii_downcase)' $services`,
            "bash", root.home, `${root.folder}/keys`, service]
        stdout: StdioCollector { id: listed }
        onExited: code => {
            root.missing = code === 127;
            const lines = listed.text.trim().split("\n");
            const found = JSON.parse(lines[0] || "{}");
            if (service) {
                root.lists = Object.assign({}, root.lists, { [service]: found[service] ?? [] });
            } else {
                root.services = JSON.parse(lines[1] || "[]");
                root.lists = Object.assign({}, root.lists, found);
                root.ready = Object.keys(found);
            }
            root.load();
        }
    }

    component KeyFile: FileView {
        required property string service
        property bool exists

        path: `${root.folder}/keys/${service}`
        printErrors: false
        onLoaded: exists = text().trim() !== ""
        onLoadFailed: exists = false
    }

    component Label: Text {
        height: 40
        color: root.colours.m3onSurface
        elide: Text.ElideRight
        textFormat: Text.PlainText
        verticalAlignment: Text.AlignVCenter
        font.family: "Rubik"
        font.pixelSize: 14
    }

    component Icon: Label {
        color: root.colours.m3onSurfaceVariant
        font.family: "Material Symbols Rounded"
        font.pixelSize: 20
    }

    component Field: Rectangle {
        property alias icon: glyph.text

        width: root.width
        height: 40
        radius: 12
        color: Qt.alpha(root.colours.m3onSurface, 0.06)

        Icon {
            id: glyph

            x: 12
        }
    }

    component Input: TextInput {
        property alias hint: hint.text

        x: 42
        height: 40
        clip: true
        color: root.colours.m3onSurface
        selectByMouse: true
        selectionColor: Qt.alpha(root.colours.m3primary, 0.4)
        verticalAlignment: TextInput.AlignVCenter
        font.family: "Rubik"
        font.pixelSize: 14

        Label {
            id: hint

            width: parent.width
            visible: !parent.text
            color: root.colours.m3outline
        }
    }

    component Choice: Field {
        id: choice

        required property string name
        required property string value
        property var on // for a switch: true or false
        signal clicked

        color: Qt.alpha(root.colours.m3onSurface, area.containsMouse ? 0.12 : 0.06)
        Accessible.role: on === undefined ? Accessible.Button : Accessible.CheckBox
        Accessible.name: `${name}: ${value}`
        Accessible.checked: on === true
        Accessible.onPressAction: clicked()

        Label {
            id: caption

            x: 42
            color: root.colours.m3onSurfaceVariant
            text: choice.name
        }

        Label {
            x: caption.x + caption.width + 14
            width: parent.width - x - (choice.on === undefined ? 36 : 64)
            horizontalAlignment: Text.AlignRight
            text: choice.value
        }

        Icon {
            x: parent.width - 30
            visible: choice.on === undefined
            text: "chevron_right"
        }

        Rectangle {
            x: parent.width - 54
            y: 8
            width: 44
            height: 24
            radius: 12
            visible: choice.on !== undefined
            color: choice.on ? root.colours.m3primary : Qt.alpha(root.colours.m3onSurface, 0.2)

            Behavior on color { ColorAnimation { duration: 160 } }

            Rectangle {
                x: choice.on ? 23 : 3
                y: 3
                width: 18
                height: 18
                radius: 9
                color: choice.on ? root.colours.m3onPrimary : root.colours.m3onSurfaceVariant

                Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            }
        }

        MouseArea {
            id: area

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: choice.clicked()
        }
    }

    Column {
        id: page

        spacing: 8
        visible: !root.picking

        Row {
            spacing: 8

            Repeater {
                model: [...root.tiles, { id: "", name: root.tiles.some(tile => tile.id === root.picked) ? "Lainnya" : root.nameOf(root.picked) }]

                Rectangle {
                    id: tile

                    required property var modelData
                    readonly property bool other: !modelData.id
                    readonly property bool current: other ? modelData.name !== "Lainnya" : modelData.id === root.picked
                    readonly property color ink: current ? root.colours.m3primary : root.colours.m3onSurfaceVariant

                    function press(): void {
                        if (other)
                            root.picking = "service";
                        else
                            root.pick(modelData.id);
                    }

                    width: (root.width - 32) / 5
                    height: 66
                    radius: 14
                    color: current ? Qt.alpha(root.colours.m3primary, 0.16) : Qt.alpha(root.colours.m3onSurface, over.containsMouse ? 0.12 : 0.06)
                    border.width: current ? 1.5 : 0
                    border.color: root.colours.m3primary
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.name
                    Accessible.checked: current
                    Accessible.onPressAction: press()

                    Logo {
                        x: (parent.width - width) / 2
                        y: 11
                        service: tile.modelData.id
                        color: tile.ink
                    }

                    Icon {
                        width: parent.width
                        height: 46
                        visible: tile.other
                        horizontalAlignment: Text.AlignHCenter
                        color: tile.ink
                        font.pixelSize: 26
                        text: "apps"
                    }

                    Label {
                        x: 4
                        y: 40
                        width: parent.width - 8
                        height: 18
                        horizontalAlignment: Text.AlignHCenter
                        color: tile.ink
                        font.pixelSize: 12
                        text: tile.modelData.name
                    }

                    MouseArea {
                        id: over

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: tile.press()
                    }
                }
            }
        }

        Field {
            icon: "key"

            Input {
                id: keyInput

                width: keyButtons.x - x - 8
                echoMode: peek.shown ? TextInput.Normal : TextInput.Password
                Accessible.name: `API key ${root.nameOf(root.picked)}`
                hint: root.forget ? "Dihapus saat disimpan" : draftKey.exists ? "Tersimpan. Tempel yang baru untuk mengganti"
                    : root.picked === "claude" ? "Memakai login Claude Code, atau tempel API key"
                    : root.ready.includes(root.picked) ? "Sudah siap lewat opencode, atau tempel API key" : "Tempel API key"
                onAccepted: root.save()
            }

            Row {
                id: keyButtons

                x: parent.width - width - 7
                y: 7
                spacing: 6

                IconButton {
                    id: peek

                    property bool shown

                    width: 26
                    visible: keyInput.text !== ""
                    onVisibleChanged: shown = false
                    colours: root.colours
                    icon: shown ? "visibility_off" : "visibility"
                    label: shown ? "Sembunyikan" : "Lihat"
                    onClicked: shown = !shown
                }
                IconButton {
                    width: 26
                    visible: draftKey.exists && !keyInput.text
                    colours: root.colours
                    icon: root.forget ? "undo" : "delete"
                    label: root.forget ? "Batal hapus" : "Hapus API key"
                    onClicked: root.forget = !root.forget
                }
                IconButton {
                    width: 26
                    colours: root.colours
                    icon: "open_in_new"
                    label: "Buat API key di situsnya"
                    onClicked: Qt.openUrlExternally([...root.tiles, ...root.services].find(known => known.id === root.picked)?.keys ?? "https://opencode.ai/docs/providers")
                }
            }
        }

        Choice {
            icon: "neurology"
            name: "Model"
            value: {
                const id = root.models[root.picked] ?? "";
                if (root.picked === "claude")
                    return root.claudeModels.find(known => known.id === id)?.name ?? id;
                const list = root.lists[root.picked];
                return list?.find(known => known.id === id)?.name ?? (id || (list?.length ? "Pilih model" : list ? root.missing ? "Butuh opencode, lihat README" : "Daftarnya gagal dimuat, klik untuk mengulang" : "Memuat daftar…"));
            }
            onClicked: root.pickModel()
        }

        Choice {
            icon: root.permission.icon
            name: "Izin"
            value: root.permission.name
            onClicked: root.picking = "mode"
        }

        Choice {
            icon: root.speaker ? "volume_up" : "volume_off"
            name: "Suara"
            value: root.voices.find(known => known.id === root.speaker)?.name ?? root.speaker
            onClicked: root.picking = "voice"
        }

        Choice {
            icon: "sign_language"
            name: "Tepuk dua kali"
            value: root.lesson || (root.clap ? "Nyala, mikrofon terbuka" : "Mati")
            on: root.lesson !== "" || root.clap > 0
            onClicked: {
                root.lesson = root.lesson || root.clap ? "" : "Tepuk sekarang";
                if (root.clap)
                    root.apply("clap", 0);
            }
        }

        Field {
            icon: "palette"

            Label {
                x: 42
                color: root.colours.m3onSurfaceVariant
                text: "Warna tema"
            }

            Label {
                x: swatches.x - width - 12
                text: root.accent.name
            }

            Row {
                id: swatches

                x: parent.width - width - 8
                y: 7
                spacing: 4

                Repeater {
                    model: root.accents

                    Rectangle {
                        id: swatch

                        required property var modelData
                        readonly property bool current: modelData.id === root.accent.id

                        width: 26
                        height: 26
                        radius: 13
                        color: "transparent"
                        border.width: current || touch.containsMouse ? 2 : 0
                        border.color: current ? root.colours.m3primary : Qt.alpha(root.colours.m3onSurface, 0.3)
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: `Warna ${modelData.name}`
                        Accessible.checked: current
                        Accessible.onPressAction: root.apply("accent", modelData.id)

                        Rectangle {
                            anchors.centerIn: parent
                            width: 18
                            height: 18
                            radius: 9
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: swatch.modelData.pale }
                                GradientStop { position: 1; color: swatch.modelData.second }
                            }
                        }

                        MouseArea {
                            id: touch

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.apply("accent", swatch.modelData.id)
                        }
                    }
                }
            }
        }
    }

    Field {
        id: searchField

        visible: root.picking !== ""
        icon: "search"

        Input {
            id: search

            width: parent.width - x - 12
            Accessible.name: "Cari"
            hint: root.picking === "model" && root.picked !== "claude" ? "Cari. Harga per 1 juta token masuk / keluar" : "Cari"
            onTextEdited: list.currentIndex = 0
            onAccepted: {
                if (list.count)
                    root.choose(root.found[list.currentIndex].id);
            }
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
        }
    }

    ListView {
        id: list

        y: 46
        width: root.width
        height: 252
        visible: root.picking !== ""
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0
        model: root.found

        delegate: Rectangle {
            id: option

            required property var modelData
            required property int index

            width: list.width - 10
            height: 36
            radius: 10
            color: Qt.alpha(root.colours.m3onSurface, ListView.isCurrentItem ? 0.1 : 0)
            Accessible.role: Accessible.ListItem
            Accessible.name: `${modelData.name} ${modelData.detail ?? ""}`
            Accessible.onPressAction: root.choose(modelData.id)

            Icon {
                x: 11
                height: 36
                visible: option.modelData.id === root.chosen
                color: root.colours.m3primary
                text: "check"
            }

            Label {
                x: 42
                width: detail.x - x - 10
                height: 36
                text: option.modelData.name
            }

            Label {
                id: detail

                x: parent.width - width - 12
                height: 36
                color: root.colours.m3onSurfaceVariant
                font.pixelSize: 12
                font.features: ({ tnum: 1 })
                text: option.modelData.detail ?? ""
            }

            MouseArea {
                id: hit

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: list.currentIndex = option.index
                onClicked: root.choose(option.modelData.id)
            }
        }

        Rectangle { // how far down the list is
            readonly property real rest: 1 - list.visibleArea.heightRatio

            x: list.width - 4
            y: list.visibleArea.yPosition / (rest || 1) * (list.height - height)
            width: 4
            height: Math.max(24, list.visibleArea.heightRatio * list.height)
            radius: 2
            visible: rest > 0
            color: Qt.alpha(root.colours.m3onSurface, 0.25)
        }

        Label {
            x: 42
            visible: !list.count
            color: root.colours.m3outline
            text: "Tidak ada yang cocok"
        }
    }
}
