#!/bin/bash
# shellcheck disable=SC2015,SC2016 # fail ends the script, and echo never fails
# Runs a copy of the notch without a window, with a fake Claude and microphone: an answer, a follow-up sent at once,
# a rejected login, silence (must not reach Claude), and a task whose command must stop when the shell restarts or crashes.
# An answer is read aloud by a fake voice, numbers in words, and an error is not.
# A voice far quieter than the nearest one is cut out of the recording.
# At rest the eyes follow the pointer, which a fake Hyprland knows. Two claps start listening, but not in front of a locked screen,
# and recorded typing, clicks, knocks and talk do not.
# Then feeds the shelf: five slots, only files and pictures, and the user's own files stay as they are.
# At last it saves a Gemini key on the settings page and does the same with a fake opencode of both versions, which never stops by itself.
# In between it changes its colour, which has to last and must not call the AI. The website is only looked through.
here=$(dirname "$(realpath "$0")"); T=$(mktemp -d); QS=$(command -v qs || command -v quickshell)
trap 'kill $pid 2>/dev/null; rm -rf "$T"' EXIT
mkdir -p "$T/.local/bin"; cp "$here"/*.qml "$here/prompt.md" "$T"; mkdir "$T/tts"
[ -x "$here/stt/whisper-cli" ] && ln -s "$here/stt" "$T" || { mkdir "$T/stt"; ln -s /bin/true "$T/stt/whisper-cli"; } # hears nothing either, for a copy without the models
sed -i "s#Quickshell.env(\"HOME\")#\"$T\"#; s#string wav: .*#string wav: \"$T/nochi.wav\"#; s/name: \"nochi\"/name: \"nochi-check\"/
    s/Mpris.players.values/[]/; s/> 8000/> 1500/; s/^        enabled: root.attentive$/        enabled: false/; s#path: Quickshell.env(\"HYPRLAND.*#path: \"$T/pointer\"#" "$T/Notch.qml"
sed -i "s/interval: 60000/interval: 500/" "$T/Agent.qml"
cat > "$T/shell.qml" <<E2 # loads it the way caelestia does, plus a shelf and a settings page to use without a mouse
import QtQuick
import Quickshell
import Quickshell.Io
ShellRoot {
    id: root
    readonly property var colours: new Proxy({}, { get: () => "white" })
    Loader { id: notch; Component.onCompleted: setSource("file://$T/Notch.qml", { colours: root.colours }) }
    IpcHandler {
        target: "notch"
        function colour(): string { return notch.item.tones.m3primaryFixedDim; }
        function apply(what: string, value: string): void {
            const page = Array.from(notch.item.children).find(child => child.apply);
            notch.item.phase = "settings";
            page.apply(what, JSON.parse(value));
            page.save();
        }
        function clap(): void { // clicks that line of the settings
            const page = Array.from(notch.item.children).find(child => child.apply);
            notch.item.phase = "settings";
            Array.from(page.children[0].children).find(line => line.name === "Tepuk dua kali").clicked();
        }
        function lesson(): string { return Array.from(notch.item.children).find(child => child.apply).lesson + ", microphone " + (notch.item.attentive ? "open" : "closed"); }
        function hear(sounds: string): bool { // each one as ms:percent, for how long and how loud. The last one ends now
            const steps = sounds.split(" ").map(sound => sound.split(":").map(Number));
            let now = Date.now() - steps.reduce((sum, [time]) => sum + time, 0);
            notch.item.sounds = [];
            steps.forEach(([time, level]) => {
                notch.item.hear(level / 100, now);
                now += time;
            });
            return notch.item.clapped(now) > 0;
        }
        function touch(busy: bool): void { notch.item.handsBusy = busy; } // the real keyboard and mouse are left out, somebody may be using them
        function silenceOthers(): void { notch.item.silenceOthers(); }
        function look(pointer: string): string {
            root.pointer = pointer;
            const { look } = Array.from(notch.item.children).find(child => child.look);
            return [look.x.toFixed(1), look.y.toFixed(1)].join(" ");
        }
    }
    property string pointer: "0, 0"
    SocketServer {
        active: true
        path: "$T/pointer"
        handler: Socket {
            id: hyprland
            parser: SplitParser {
                splitMarker: ""
                onRead: question => {
                    hyprland.write(question === "cursorpos" ? root.pointer : "unknown request");
                    hyprland.flush();
                    hyprland.connected = false;
                }
            }
        }
    }
    Shelf { id: shelf; colours: root.colours; folder: "$T/belly" }
    IpcHandler {
        target: "shelf"
        function feed(urls: string, format: string): void {
            const drag = { supportedActions: Qt.CopyAction, urls: urls.split(" "), formats: [format], getDataAsArrayBuffer: () => new ArrayBuffer(1) };
            if (shelf.wants(drag))
                shelf.eat(drag);
        }
        function discard(slot: int): void { shelf.discard(slot); }
        function files(): string { return shelf.files.map(path => path.split("/").pop()).join("|"); }
    }
    Agent { id: agent; home: "$T"; projects: ""; instructions: ""; provider: "google"; model: ""; mode: ""; label: ""; keyFile: "" }
    IpcHandler {
        target: "agent"
        function may(mode: string): string { // what opencode may do: edit, any command, one that cannot be undone, ask, start sub-agents
            agent.mode = mode;
            const rules = agent.allowed;
            const bash = rules.bash ?? { "*": rules["*"] };
            return [rules.edit ?? rules["*"], bash["*"], bash["rm *"] ?? bash["*"], rules.question ?? rules["*"], rules.task ?? rules["*"]].join(" ");
        }
    }
    Settings { id: settings; colours: root.colours; home: "$T" }
    IpcHandler {
        target: "settings"
        function open(): void { settings.open(); }
        function pick(service: string): void { settings.pick(service); }
        function choose(list: string, option: string): void { settings.picking = list; settings.choose(option); }
        function paint(accent: string): void { settings.apply("accent", accent); }
        function forget(): void { settings.forget = true; }
        function price(id: string, dollars: real): string { return settings.price({ id: id, name: "", input: dollars, output: dollars * 5 }); }
        function save(key: string): string { settings.key = key; settings.save(); return settings.note + settings.picking; }
        function others(): string { return settings.services.map(service => service.name).join(" "); }
        function state(): string { return [settings.provider, settings.model, settings.mode, settings.voice, settings.keyFile.split("/").pop(), settings.ready, (settings.lists[settings.picked] ?? []).map(m => m.id)].join("|"); }
    }
}
E2
cat > "$T/.local/bin/claude" <<'E2'
#!/bin/bash
p=$(cat); echo "$*" > "$0.args"
case $p in
reject) echo '{"type":"system","subtype":"api_retry","error_status":401}'; exec sleep 60 ;;
long) trap 'kill $!; exit' TERM; sleep 60 & echo $! > "$0.pid"; wait ;;
*) echo "{\"type\":\"result\",\"session_id\":\"s1\",\"result\":\"$p ${*: -2}\"}"; sleep 1 ;; # the real one lingers too
esac
E2
cat > "$T/.local/bin/opencode" <<'E2'
#!/bin/bash
say() { echo "{\"type\":\"$1\",\"sessionID\":\"s2\",\"${3:-part}\":$2}"; }
[[ $v || ! -e $0.2 ]] && v=1 || v=2
case "$v $*" in
*--version) (( v == 1 )) && echo 1.19.3 || echo opencode v2.6.7; exit ;;
"2 serve --stdio --port 0") rm -f "$0.loaded"; echo '{"url":"http://x"}'; exec cat ;; # ends when nobody listens any more
"2 --server http://x models") sleep .3; touch "$0.loaded"; exit ;; # the lists stay empty until then
"2 --server http://x api integration.list") [[ -e $0.loaded ]] && echo '{"data":[{"id":"mistral","name":"Mistral","methods":[{"type":"key"}]},{"id":"azure","name":"Azure","methods":[{"type":"key","form":[{}]}]}]}'; exit ;;
"2 --server http://x api model.list") [[ -e $0.loaded && $OPENCODE_PASSWORD ]] || exit
    v=1 OPENCODE_DISABLE_MODELS_FETCH=1 "$0" models --pure --verbose > "$0.list"
    grep '^[ {}]' "$0.list" | jq -sc '{data: map({id, providerID, name, time: {released: .release_date[:4] | tonumber}, capabilities: {tools: .capabilities.toolcall}, cost: [.cost]})}'; exit ;;
"1 models --refresh --pure --verbose") echo '{"x":{"id":"mistral","name":"Mistral","env":["KEY"]},"y":{"id":"azure","name":"Azure","env":["NAME","KEY"]}}' > .cache/opencode/models.json ;;
"1 models "*--refresh*) exit 1 ;; # a service that somebody waits for
"1 models "*"--pure --verbose") [[ $OPENCODE_DISABLE_MODELS_FETCH ]] || exit 1 ;; # or it blocks the next download
"1 run --pure "*" --dir $PWD "* | "2 run --standalone --format"*) ;;
*) echo "Unrecognized flag: $*" >&2; exit 1 ;;
esac
if [[ $1 == models ]]; then
    [[ -p /dev/stdout ]] && exit # the real one loses most of a long list in a pipe
    [[ -e $0.slow ]] && sleep 1
    for service in $({ echo google; jq -r '.provider | keys[]' <<< "$OPENCODE_CONFIG_CONTENT"; } | sort -u); do
        [[ $2 == "$service" || $2 == --* ]] || continue
        for model in 'old 2025-01-01 true' 'new 2026-01-01 true' 'draws 2026-02-01 false'; do
            read -r id date tools <<< "$model"
            echo "$service/$id"
            echo "{\"id\":\"$id\",\"providerID\":\"$service\",\"name\":\"$id\",\"release_date\":\"$date\",\"capabilities\":{\"toolcall\":$tools},\"cost\":{\"input\":1,\"output\":2}}" | jq .
        done
    done
    exit
fi
p=$(cat)
case $v$p in
2reject) say error '{"type":"provider.auth","message":"API key not valid.","status":400}' error; exit 1 ;;
2gone) say error '{"type":"provider.no-route","message":"Model unavailable: google/old"}' error; exit 1 ;;
2offline) say retry '{"type":"provider.transport","message":"Unable to connect. Is the computer able to access the url?"}' error; exec sleep 60 ;;
esac
case $p in
reject) echo '{"type":"error","sessionID":"s2","error":{"name":"APIError","data":{"message":"API key not valid.","statusCode":400}}}'; exit 1 ;;
gone) echo 'timestamp=1 level=ERROR message=failed error="ProviderModelNotFoundError: Model not found: google/old."' >&2; sleep .1
    echo '{"type":"error","sessionID":"s2","error":{"name":"UnknownError","data":{"message":"Check server logs"}}}'; exit 1 ;;
lost) echo 'Error: Session not found' >&2; exit 1 ;;
offline) echo 'timestamp=1 level=ERROR message="stream error" modelID=new error.error="AI_APICallError: Cannot connect to API"' >&2; exec sleep 60 ;;
loop) while sleep .005; do say step_start '{}'; done ;;
long) setsid sleep 60 & echo $! > "${0%/*}/claude.pid"; wait ;;
*) say step_start '{}'; say text '{"text":"Sebentar"}'; say tool_use '{"tool":"bash","state":{"input":{"command":"true"}}}'; say step_start '{}'
    say text "{\"text\":\"$p ${*: -4} $(jq -r '.provider.google.options.apiKey, .permission.edit, .agent.nochi.permission.edit, .websearch.provider' <<< "$OPENCODE_CONFIG_CONTENT" | tr '\n' ' ')\"}" ;;
esac
E2
mkdir -p "$T/.cache/opencode"
ffmpeg -v error -f lavfi -i anullsrc=r=16000:cl=mono -t 3 "$T/silence.wav"
cat > "$T/.local/bin/pw-record" <<E2
#!/bin/bash
cp "$T/silence.wav" "\${@: -1}"; exec sleep 60
E2
tee "$T/.local/bin/hyprctl" "$T/.local/bin/loginctl" > /dev/null <<E2
#!/bin/bash
cat "$T/locked" 2>/dev/null
E2
printf '#!/bin/bash\nsleep 9' > "$T/.local/bin/swaylock"
cat > "$T/tts/suara" <<E2
#!/bin/bash
echo \$\$ > "$T/voice.pid"; cat > "$T/said"; exec sleep 60
E2
chmod +x "$T/.local/bin"/* "$T/tts/suara"
# Without PipeWire it cannot open the real microphone. A background job ignores the signal that ends a recording, unless told not to.
# The real Claude and opencode are left out of the PATH, a check must never cost anything. Nor may it fill ~/.cache.
start() { rm -f "$T/pointer"; PATH="$T/.local/bin:/usr/local/bin:/usr/bin:/bin" PIPEWIRE_REMOTE=none QML_DISABLE_DISK_CACHE=1 env --default-signal=INT "$QS" -p "$T" -n >>"$T/log" 2>&1 & pid=$!; }
# Two only come up without a screen, and one when Arch has a newer Qt than the one its Quickshell was built with.
quiet() { ! grep -E 'WARN|ERROR' "$T/log" | grep -vE 'pipewire|wl_display|[Gg]lobal_?[Ss]hortcut|built against Qt' || fail "warnings"; }

call() { "$QS" -p "$T" ipc call nochi "$@" 2>/dev/null; }
fail() { echo "FAILED: $1"; call state; cat "$T/log"; exit 1; }
expect() {
    for _ in {1..60}; do
        [[ $(call state) == *"$2"* ]] && echo "ok: $1" && return
        sleep .1
    done
    fail "$1"
}
stops() {
    call ask long; sleep .5
    task=$(cat "$T/.local/bin/claude.pid") && kill -0 "$task" || fail "long task did not start"
    "${@:2}" >/dev/null
    for _ in {1..30}; do # a zombie has stopped too, in a container nothing clears it away
        [[ $(ps -o stat= -p "$task") == [!Z]* ]] || { echo "ok: task and its command stop when the shell $1"; return; }
        sleep .1
    done
    fail "the task's command outlived a shell that $1"
}
says() {
    for _ in {1..30}; do
        [[ $(cat "$T/said" 2>/dev/null) == "$2"* ]] && echo "ok: $1" && return
        sleep .1
    done
    cat "$T/said"; fail "$1"
}
belly() { "$QS" -p "$T" ipc call shelf "$@" 2>/dev/null; }
holds() {
    for _ in {1..30}; do
        [[ $(belly files) == "$2" ]] && echo "ok: $1" && return
        sleep .1
    done
    belly files; fail "$1"
}
notch() { "$QS" -p "$T" ipc call notch "$@" 2>/dev/null; }
wears() { [[ $(notch colour) == "$2" ]] && echo "ok: $1" || { notch colour; fail "$1"; }; }
looks() {
    for _ in {1..30}; do
        [[ $(notch look "$2") == "$3" ]] && echo "ok: $1" && return
        sleep .1
    done
    notch look "$2"; fail "$1"
}
hears() { for sounds in "${@:3}"; do [[ $(notch hear "$sounds") == "$2" ]] || fail "$1: $sounds"; done; echo "ok: $1"; }
ignores() { notch hear "$claps" > /dev/null; sleep 1; [[ $(call state) == *'"phase":"idle"'* ]] && echo "ok: claps do nothing $1" || fail "claps $1"; }
start; expect "loads" '"phase":"idle"'; wears "purple is the default" "#bfc1ff"
looks "at rest it looks at the pointer" "-9999, 9999" "-1.0 1.0"; looks "wherever that goes" "9999, -9999" "1.0 -1.0" # far away, for a screen of any size
claps="20:80 300:1 20:60 9:1"
hears "two claps, also with an echo, over some noise, in a quiet microphone, or after a try that failed" true "$claps" "20:99 20:55 60:45 60:35 60:28 90:12 20:80 40:41 60:30 9:20" "20:80 100:5 100:4 100:5 20:80 9:5" "172:80 200:1 172:60 9:1" "20:.08 300:.001 20:.06 9:.001" "20:80 1000:1 $claps"
hears "not one or three, words, or two bangs that do not belong together" false "20:80 9:1" "20:80 300:1 20:80 300:1 20:80 9:1" "180:80 200:1 180:80 9:1" "20:80 200:1 20:80 9:1" "20:80 600:1 20:80 9:1" "20:80 300:1 20:35 9:1" "20:80 150:1 20:10 150:1 20:80 9:1"
# How loud these were every 40 ms, out of recordings (ESC-50, FLEURS) that used to pass for claps
hears "not typing, as loud as claps" false \
    "160:2 40:19 40:4 80:2 40:29 120:2 40:20 40:4 40:20 40:11 80:2 40:24 40:8 40:2 40:19 40:9 40:2 40:8 40:18 40:2 40:15 40:15 40:20 40:2 40:7 40:12 120:2 40:8 40:80 40:12 40:2 40:55 40:9 80:2 40:22" \
    "280:2 40:11 480:2 40:7 120:2 40:57 40:26 40:13 40:9 40:8 440:2 40:4 40:29 40:13 40:4 40:80" \
    "40:44 40:53 40:73 40:10 40:80 40:17 120:5 40:19 40:16 200:5 40:6 40:16 920:5"
hears "nor a mouse, a knock or talk" false "40:33 40:2 40:80 40:6 80:2 40:33 40:4 280:2 40:11 40:8 120:7 40:9 1000:4" "920:2 40:6 40:12 40:5 40:79 40:17 80:5 360:2 80:4 40:45 40:80 80:2" \
    "40:36 40:65 40:12 40:9 40:8 40:4 40:80 80:15 40:13 80:7 1320:2" "40:2 40:67 40:35 40:8 40:9 40:2 40:4 40:80 40:28 40:8 40:9 40:4 1320:2" \
    "40:7 40:38 40:44 40:80 40:64 40:34 40:16 40:78 40:71 40:77 40:43 40:10 40:5 1280:2" "40:23 40:16 40:38 40:59 40:26 40:17 40:35 40:49 40:80 40:55 40:36 40:19 1320:11"
ignores "unless that is switched on"
learns() { [ "$2" ] && notch hear "$2" > /dev/null; for _ in {1..20}; do [[ $(notch lesson) == "$3" ]] && echo "ok: $1" && return; sleep .1; done; notch lesson; fail "$1"; }
notch clap; learns "it wants to hear the user's own claps first" "" "Tepuk sekarang, microphone open"
notch apply accent '"purple"'; learns "but not once the settings are closed" "" ", microphone closed"; notch clap
learns "says when those were not two" "20:80 9:1" "Belum pas, tepuk lagi, microphone open"
learns "or that the microphone is set too loud" "40:99 40:99 40:99 40:99 40:99 200:1 40:99 40:99 40:99 40:99 40:99 9:1" "Kecilkan mikrofon, tepuk lagi, microphone open"; learns "and learns how loud they are" "$claps" ", microphone closed"
[[ $(jq .clap "$T/.config/nochi/settings.json") == 0.8 ]] && echo "ok: which survives a restart" || { cat "$T/.config/nochi/settings.json"; fail "loudness of the claps"; }
notch apply accent '"purple"'; learns "from then on it waits for them" "" ", microphone open"; claps="20:18 300:1 20:15 9:1" ignores "when they are far quieter than that, like keys"
claps="20:38 300:1 20:38 9:1" ignores "or only half as loud"; claps="20:80 9:1" ignores "when it is only one"
notch touch true; ignores "while the keyboard or mouse is in use"; notch touch false
for sign in true yes; do echo $sign > "$T/locked"; ignores "while the screen is locked ($sign)"; done; rm "$T/locked"
"$T/.local/bin/swaylock" & ignores "in front of another lock program"; kill $!; wait $! 2> /dev/null
notch hear "$claps" > /dev/null; expect "two claps start listening" '"phase":"listen"'; expect "and nothing said is nothing to report" '"phase":"idle","status":"","answer":""'
call talk; expect "but after a click it is" 'Cek mikrofonnya'
call ask one; expect "answer" '"answer":"one --append'
call ask two; expect "follow-up sent at once" '"answer":"two --resume s1"'
call ask "Port 5173 dan 21, Rp1.500, 9,7%, jam 14.30, v24.1.0, app.js di /a/b.md, **oke** ✅ 07"
says "reads an answer aloud, the way one says it" "Port lima ribu seratus tujuh puluh tiga dan dua puluh satu, seribu lima ratus rupiah, sembilan koma tujuh persen, jam empat belas tiga puluh, v dua puluh empat titik satu titik nol, app js di b md, oke nol tujuh"
rm "$T/said"; call ask reject; expect "rejected login" 'claude /login'
[[ ! -e $T/said ]] && ! kill -0 "$(cat "$T/voice.pid")" 2>/dev/null && echo "ok: a new command silences it, and an error is not read aloud" || fail "voice"
call talk; for _ in {1..30}; do [[ -s $T/nochi.wav ]] && break; sleep .1; done; sleep .3; call talk; expect "silence is not sent" '"answer":"Aku nggak menangkap'
ffmpeg -v error -f lavfi -i "sine=r=16000:d=2,volume='if(lt(t,1),1,0.12)':eval=frame" "$T/nochi.wav"; notch silenceOthers
loud() { ffmpeg -v error -ss "$1" -t 0.5 -i "$T/nochi.wav" -f s16le - | tr -d '\0' | wc -c; }
(( $(loud 0) > 9000 && $(loud 1.4) == 0 )) && echo "ok: somebody further away is left out of the recording" || { loud 0; loud 1.4; fail "silencing others"; }
for f in a b c d e; do echo $f > "$T/100% $f"; done; url="file://$T/100%25%20"; picture='application/octet-stream;name='
belly feed https://x.org text/plain; belly feed "file://$T/belly/../Notch.qml" ""; belly feed "${url}a ${url}a" ""; holds "a file is kept once, a link or a detour is not" "100% a||||"
belly feed https://x.org "$picture\"../run.sh\""; belly feed https://x.org "$picture\"../../cat.png\""; holds "a picture gets a safe name, a script is refused" "100% a|cat.png|||"
[[ $(find "$T" -name cat.png) == "$T/belly/"* ]] || fail "the picture was saved outside its folder"
belly feed "${url}b ${url}c ${url}d ${url}e" ""; holds "five slots, not more" "100% a|cat.png|100% b|100% c|100% d"
belly discard 0; holds "an emptied slot" "|cat.png|100% b|100% c|100% d"
[[ $(cat "$T"/100%*) == $'a\nb\nc\nd\ne' ]] && echo "ok: the files themselves are untouched" || fail "a file of the user changed"
quiet
stops "restarts" "$QS" -p "$T" kill
mkdir -p "$T/.config/nochi"; echo '{"modes":{"claude":"acceptEdits"},"projects":"~/kode","accent":"ungu"}' > "$T/.config/nochi/settings.json"
start; expect "loads again" '"phase":"idle"'; holds "the slots survive a restart" "|cat.png|100% b|100% c|100% d"
wears "a colour it does not know turns into purple" "#bfc1ff"
notch apply accent '"yellow"'; wears "another colour counts at once" "#fbd452"; sleep .3; expect "a new colour alone does not call the AI" '"phase":"idle"'
call ask five; expect "answers in another mode" '"answer":"five'
[[ $(cat "$T/.local/bin/claude.args") == *'--permission-mode acceptEdits --disallowedTools Bash(rm *) '* ]] && echo "ok: editing files does not allow to delete them for good" || fail "mode of Claude"
[[ $(cat "$T/.local/bin/claude.args") == *" --add-dir $T/kode "* ]] && echo "ok: Claude may work in the projects folder" || fail "projects folder"
mv "$T/.local/bin/claude" "$T"; call ask six; expect "says that Claude Code is missing" 'Claude Code belum terpasang'; mv "$T/claude" "$T/.local/bin"
stops "crashes" kill -KILL $pid; jq '{accent}' "$T/.config/nochi/settings.json" > "$T/accent"; mv "$T/accent" "$T/.config/nochi/settings.json"

page() { "$QS" -p "$T" ipc call settings "$@" 2>/dev/null; }
shows() {
    for _ in {1..40}; do
        [[ $(page state) == "$2" ]] && echo "ok: $1" && return
        sleep .1
    done
    page state; fail "$1"
}
keys="$T/.config/nochi/keys"
start; expect "Claude is the default" '"provider":"claude","model":"","mode":"auto"'; wears "the colour survives a crash" "#fbd452"
may() { for mode in "$@"; do "$QS" -p "$T" ipc call agent may "$mode" 2>/dev/null; done; }
[[ $(may plan acceptEdits auto unknown bypassPermissions) == "deny deny deny deny deny
allow deny deny deny deny
allow allow deny deny deny
allow allow deny deny deny
allow allow allow deny deny" ]] && echo "ok: opencode may do what the mode says" || { may plan acceptEdits auto unknown bypassPermissions; fail "modes of opencode"; }
page open; page pick google; shows "models that can use tools, newest first" "claude||auto|F2||google|new,old"
[[ "$(page price x-free 0)|$(page price x 0)|$(page price x 0.3)" == 'gratis||$0.30 / $1.50' ]] && echo "ok: a model without a known price is not called free" || fail "price"
page pick mistral; shows "a service without a key shows its models too" "claude||auto|F2||google|new,old"
[[ $(page save "") == "Isi dulu API key Mistral." && $(page save k) == "Pilih dulu modelnya.model" && ! -e $keys ]] && echo "ok: nothing is saved while something is missing, and it opens the models" || fail "incomplete settings"
[[ $(page others) == Mistral ]] && echo "ok: lists the other services that only need a key" || fail "other services: $(page others)"
page pick google; page choose model new; page choose mode plan; page choose voice M1; page save " rahasia " > /dev/null; shows "saves a service, model, mode, voice and key" "google|new|plan|M1|google|google|new,old"
[[ $(cat "$keys/google") == rahasia && $(stat -c %a "$keys/google") == 600 ]] && ! grep -r rahasia "$T/.config/nochi/settings.json" "$T/log" && echo "ok: only the user can read the key" || fail "key file"
page open; page paint pink; page choose voice F4; page save "" > /dev/null; shows "saves a voice along with a colour" "google|new|plan|F4|google|google|new,old"
stops "restarts, with opencode as well" "$QS" -p "$T" kill
start; expect "the settings survive a restart" '"provider":"google","model":"new","mode":"plan"'; wears "and so does the colour" "#ff9cb7"
for v in 1 2; do
    if (( v == 2 )); then
        touch "$T/.local/bin/opencode.2"; page open; page pick mistral; shows "opencode 2 lists the same" "google|new|plan|F4|google|google|new,old"
        [[ $(page others) == Mistral ]] || fail "other services in opencode 2: $(page others)"; page pick google; page save "" > /dev/null
    fi
    call ask three; expect "opencode $v answers, with the key as a file" "\"answer\":\"three --agent nochi --model google/new {file:$keys/google} deny deny exa\""
    call ask four; expect "follow-up in opencode $v" '"answer":"four --model google/new --session s2'
    call ask reject; expect "rejected key" 'menolak API key-nya'
    call ask gone; expect "a model that is gone" 'Model itu tidak tersedia'
    call ask offline; expect "no connection, tries again" 'Gemini tidak bisa dihubungi, mencoba lagi (1)'; expect "no connection, gives up" '"answer":"Gemini tidak bisa dihubungi'
    (( v == 2 )) && continue
    call ask loop; expect "a model that repeats itself is stopped" 'Sudah 100 langkah'
    call ask lost; expect "a conversation that is gone starts anew" 'Percakapan tadi sudah tidak ada'; expect "without its old session" '"session":""'
done
touch "$T/.local/bin/opencode.slow"; page open; page pick google; page forget; page save "" > /dev/null; shows "forgets a key, even before the services are listed" "google|new|plan|F4||google|new,old"; [[ ! -e $keys/google ]] || fail "the key is still there"
quiet
stops "crashes, with opencode as well" kill -KILL $pid
site=$here/docs/situs; html=$here/docs/index.html
lacks=$({ grep -oE '(href|src)="situs/[^"]+' "$html" | sed 's/.*"situs.//'; grep -oE 'voice: "[a-z]+' "$site/site.js" | sed 's/.*"\(.*\)/suara\/\1.m4a/'; } | while read -r file; do [[ -s $site/$file ]] || echo "$file"; done
    grep -ohE '(href="|url\()#[a-z-]+' "$html" "$site"/site.* | sed 's/.*#//' | sort -u | while read -r place; do grep -q "id=\"$place\"" "$html" || echo "#$place"; done
    grep -oE '(pale|second): "#[0-9a-f]{6}' "$here/Settings.qml" | sed 's/.*"//' | while read -r colour; do grep -q "$colour" "$site/site.css" || echo "$colour"; done)
[[ -z $lacks ]] && echo "ok: the website has all it names, and the colours of the app" || fail "the website lacks $lacks"
