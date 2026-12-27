import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// Nochi's voice: reads an answer aloud, on this computer, with Supertonic (one of the engines in VoiceStudio).
Scope {
    id: root

    required property string engine // the folder with the program and its model

    readonly property real pitch: 1 // a higher one sounds younger
    readonly property real speed: 1.1

    readonly property alias speaking: speech.running
    readonly property real level: Math.max(0, Math.min(1, (Math.max(0, ...ear.peaks) - 0.35) * 1.8)) // peaks are cube roots

    function say(text: string, character: string): void { // a file in tts/voice_styles, or "" to stay silent
        speech.text = character && spoken(text);
        speech.character = character;
        if (speech.text) {
            speech.queued = true;
            speech.running = !speech.running;
        }
    }

    function stop(): void {
        speech.queued = speech.running = false;
    }

    function words(n: real): string {
        if (n < 12)
            return ["nol", "satu", "dua", "tiga", "empat", "lima", "enam", "tujuh", "delapan", "sembilan", "sepuluh", "sebelas"][n];
        if (n < 20)
            return `${words(n - 10)} belas`;
        const [size, name] = [[1e12, "triliun"], [1e9, "miliar"], [1e6, "juta"], [1000, "ribu"], [100, "ratus"], [10, "puluh"]].find(unit => n >= unit[0]);
        const head = size <= 1000 && n < 2 * size ? `se${name}` : `${words(Math.floor(n / size))} ${name}`;
        return n % size ? `${head} ${words(n % size)}` : head;
    }

    // The engine garbles digits, and an answer can hold things nobody says aloud, so it gets the text as one would say it.
    function spoken(text: string): string {
        const digits = number => [...number].map(digit => words(Number(digit))).join(" ");
        return text
            .replace(/```[\s\S]*?```/g, "")
            .replace(/\[([^\]]+)\]\([^)]*\)/g, "$1") // a link by its text
            .replace(/https?:\/\/(?:www\.)?([^\s\/)]+)[^\s)]*/g, "$1") // an address by its domain
            .replace(/(^|[\s("'`])~?(?:\/[^\s\/]+)*\/([^\s\/]+)/g, "$1$2") // a path by its last name
            .replace(/([^\s.,:;!?])[^\S\n]*\n/g, "$1.\n")
            .replace(/Rp\.? ?(\d[\d.,]*\d|\d)( (?:ribu|juta|miliar|triliun))?/g, "$1$2 rupiah")
            .replace(/\d+(?:[.:]\d+)+/g, number => {
                const parts = number.split(/[.:]/);
                return parts.slice(1).every(part => part.length === 3) ? parts.join("") // 150.000
                    : parts.length === 2 && parts[1].length === 2 ? parts.join(" ") // 14.30
                    : parts.join(" titik "); // 24.1.0
            })
            .replace(/(\d),(\d+)/g, (_, whole, part) => `${whole} koma ${digits(part)}`)
            .replace(/\d+/g, number => ` ${number.length > 12 || /^0\d/.test(number) ? digits(number) : words(Number(number))} `)
            .replace(/%/g, " persen ")
            .replace(/\.(?=[a-z])/gi, " ") // server.js
            .replace(/[–—]/g, ", ")
            .replace(/[^a-z\u00c0-\u024f\u0300-\u036f\s.,:;!?'"()&+-]/gi, " ") // Qt ignores \p{L} without a warning
            .replace(/\s+/g, " ").replace(/ (?=[.,:;!?)])/g, "").trim();
    }

    Process {
        id: speech

        property string text
        property string character
        property bool queued

        // The player dies with the program, so stopping it is silence at once. The pitch comes from playing it faster.
        command: ["setpriv", "--pdeathsig", "TERM", `${root.engine}/suara`, root.engine, character, root.speed / root.pitch,
            `exec setpriv --pdeathsig TERM pw-cat --playback --raw --channels 2 --rate ${Math.round(44100 * root.pitch)} \
                -P '{ node.name = nochi application.name = Nochi media.name = Suara }' -`]
        stdinEnabled: true
        onStarted: {
            queued = false;
            write(text);
            stdinEnabled = false;
        }
        onExited: {
            stdinEnabled = true;
            if (queued)
                running = true;
        }
    }

    PwObjectTracker { objects: [ear.node] }

    PwNodePeakMonitor { // only measures stereo
        id: ear

        node: Pipewire.nodes.values.find(node => node.name === "nochi") ?? null
        enabled: root.speaking
    }
}
