import QtQuick
import Quickshell
import Quickshell.Io

// Carries out a task: Claude Code for Claude, opencode for every other AI service.
Scope {
    id: root

    required property string home
    required property string projects // "" if there is no such folder
    required property string instructions
    required property string provider // "claude", or what opencode calls the service
    required property string model // "" is the one Claude Code is set to
    required property string label // what people call the service
    required property string keyFile // "" uses the login of Claude Code or opencode

    // What it may do, in the names of Claude Code: plan, acceptEdits, auto or bypassPermissions. Its other modes wait for somebody to say yes.
    required property string mode

    // Cannot be undone, so refused where nothing checks them: Claude Code only looks at every action in "auto" and "plan". Deleting goes through the trash, see prompt.md.
    // shortcut: this stops mistakes, not a model that looks for a way around it, use a sandbox if that is ever needed
    readonly property var refused: ["rm *", "shred *", "git push *--force*", "git push *-f*", "git reset *--hard*", "git clean *"]

    // The same modes for opencode, the last rule that fits counts
    readonly property var allowed: {
        if (mode === "plan" || mode === "acceptEdits")
            return { "*": "deny", read: "allow", glob: "allow", grep: "allow", list: "allow", webfetch: "allow", websearch: "allow", external_directory: "allow",
                edit: mode === "plan" ? "deny" : "allow" };
        const rules = {
            "*": "allow",
            question: "deny", // nobody can answer
            task: "deny" // the steps and costs of a sub-agent are not counted, and rules in the user's own settings could loosen what it may do
        };
        if (mode !== "bypassPermissions")
            rules.bash = Object.assign({ "*": "allow" }, ...refused.map(command => ({ [command]: "deny" })));
        return rules;
    }

    property string status
    property string session // empty it to start a new conversation
    property real cost // in dollars, stays 0 with a login
    readonly property alias running: agent.running

    property bool active // a task has not been answered yet
    property string reply
    property string problem
    property int steps
    property int tries

    signal finished(answer: string, isError: bool)

    function run(prompt: string): void {
        agent.prompt = prompt;
        status = `“${prompt}”`; // what was heard, until the first step replaces it
        reply = problem = "";
        cost = steps = tries = 0;
        active = agent.queued = true;
        agent.running = !agent.running; // the previous run needs a second to exit after its answer
    }

    function stop(): void {
        active = agent.queued = agent.running = false;
    }

    function finish(answer: string, isError: bool): void {
        active = false;
        finished(answer, isError);
    }

    function giveUp(answer: string): void {
        agent.running = false;
        finish(answer, true);
    }

    function describe(tool: string, input: var): string {
        const file = (input.file_path ?? input.filePath ?? input.path ?? "").split("/").pop();
        switch (tool.toLowerCase()) {
        case "bash":
        case "shell": return input.description || input.command;
        case "read": return `Membaca ${file}`;
        case "edit":
        case "write": return `Mengubah ${file}`;
        case "glob":
        case "grep":
        case "websearch": return `Mencari ${input.query ?? input.pattern}`;
        case "webfetch": return `Membuka ${input.url}`;
        case "todowrite": return "Menyusun langkah";
        default: return input.description || tool.split("__").pop();
        }
    }

    // Every service words its errors in its own way, and a refused key can be a 400, 401 or 403.
    function reason(text: string): string {
        return [
            [/session not found|no conversation found/i, "Percakapan tadi sudah tidak ada. Ulangi perintahnya, ya."],
            [/api.?key|unauthori[sz]ed|authenticat|\(40[13]\)/i, `${label} menolak API key-nya. Ganti lewat pengaturan, ikon gerigi.`],
            [/quota|credit|billing|balance|\(402\)/i, `Kuota atau saldo ${label} habis.`],
            [/rate.?limit|too many|overloaded|unavailable|high demand|\((429|5\d\d)\)/i, `${label} sedang penuh.`],
            [/unable to connect|cannot connect|typo in the url|timed? ?out/i, `${label} tidak bisa dihubungi. Cek internetnya.`],
            [/not.?found|not exist|not supported|no endpoints|\(404\)/i, `Model itu tidak tersedia di ${label}. Cek API key dan modelnya di pengaturan, ikon gerigi.`]
        ].find(known => known[0].test(text))?.[1] ?? "";
    }

    function explain(): string {
        return [reason(problem), problem.slice(0, 300)].filter(Boolean).join("\n\n");
    }

    function onEvent(line: string): void {
        // Tool results can hold whole screenshots and are not shown, so skip the big ones unparsed.
        if (!active || agent.queued || !line.startsWith("{") || line.length > 100000 && /^{"type":"(user|tool_use)"/.test(line))
            return;
        const event = JSON.parse(line);
        if (provider === "claude")
            onClaude(event);
        else
            onOpencode(event);
    }

    function onClaude(event: var): void {
        session = event.session_id ?? session;
        if (event.type === "assistant") {
            for (const block of event.message.content) {
                if (block.type === "tool_use")
                    status = describe(block.name, block.input);
                else if (block.type === "text" && block.text.trim())
                    status = block.text.trim().split("\n")[0];
            }
        } else if (event.subtype === "api_retry") {
            if (event.error_status === 401) // Claude Code would keep retrying for minutes
                giveUp(keyFile ? reason("(401)")
                    : "Login Claude Code habis. Jalankan `claude /login` di terminal, atau pasang API key lewat pengaturan, ikon gerigi.");
            else
                status = `Claude belum menjawab, mencoba lagi (${event.attempt}/${event.max_retries})…`;
        } else if (event.type === "result") {
            cost = keyFile ? event.total_cost_usd ?? 0 : 0;
            finish(event.result || event.errors?.join("\n") || event.subtype, event.is_error);
        }
    }

    function onOpencode(event: var): void {
        const { part, error } = event;
        session = event.sessionID;
        if (event.type === "retry") {
            again(error.message);
            return;
        }
        patience.stop();
        tries = 0;
        switch (event.type) {
        case "step_start":
            reply = "";
            if (++steps > 100) // opencode lets a confused model repeat itself for ever, and the user pays for it
                giveUp("Sudah 100 langkah, jadi aku berhenti dulu supaya tagihannya nggak membengkak. Bilang \"lanjutkan\" kalau mau diteruskan.");
            break;
        case "text":
            reply += `${part.text.trim()}\n\n`;
            status = part.text.trim().split("\n")[0] || status;
            break;
        case "tool_use": // shortcut: sent when the step is done, use `opencode serve` if the running one must be shown
            status = describe(part.tool, part.state.input ?? {});
            break;
        case "step_finish":
            cost += part.cost ?? 0;
            break;
        case "error":
            if (error.name !== "UnknownError" || !problem) { // that one only points to the log, see onLog
                const code = error.status ?? error.data?.statusCode;
                problem = (error.message ?? error.data?.message ?? error.name).replace("Model unavailable", "Model not found") + (code ? ` (${code})` : "");
            }
        }
    }

    // opencode tries again for ever when a service does not answer
    function again(failure: string): void {
        problem = failure;
        status = `${(reason(failure) || `${label} belum menjawab.`).split(/\.( |$)/)[0]}, mencoba lagi (${++tries})…`;
        if (!patience.running)
            patience.start();
    }

    // Version 1 of opencode only says so in its log
    function onLog(line: string): void {
        if (!active || agent.queued)
            return;
        const failure = line.match(/ message="stream error" .* error\.error="(?:\w+: )?(.*)"$/)?.[1];
        const missing = line.match(/ProviderModelNotFoundError: ([^"]*)/)?.[1];
        if (failure) {
            again(failure);
        } else if (missing) {
            problem = missing;
        } else if (!line.startsWith("timestamp=")) {
            problem = `${problem}\n${line.replace(/\x1b\[\d*m/g, "")}`.trim();
            if (/session not found|no conversation found/i.test(line))
                session = "";
        }
    }

    onActiveChanged: {
        if (!active)
            patience.stop();
    }

    Timer {
        id: patience

        interval: 60000
        onTriggered: root.giveUp(root.explain())
    }

    Process {
        id: agent

        property string prompt
        property bool queued

        // Stopping ends the program and what it is running. An app that an earlier step opened is not below it any more and stays.
        readonly property var leash: ["setpriv", "--pdeathsig", "TERM", "bash", "-c",
            'set -m; end() { for child in $(pgrep -P $1); do end $child; done; kill $1 2>/dev/null; }; "$@" & trap "end $!" TERM; wait $!; wait $!', "bash"]
        readonly property var claude: ["claude", "-p", "--output-format", "stream-json", "--verbose",
            "--permission-mode", root.mode, ...(root.mode === "acceptEdits" ? ["--disallowedTools", ...root.refused.map(command => `Bash(${command})`)] : []),
            ...(root.projects ? ["--add-dir", root.projects] : []), ...(root.model ? ["--model", root.model] : []),
            "--append-system-prompt-file", root.instructions,
            ...(root.keyFile ? ["--settings", JSON.stringify({ apiKeyHelper: `cat '${root.keyFile}'` })] : []),
            ...(root.session ? ["--resume", root.session] : [])]
        // Version 2 needs a server of its own, because the shared one does not know the rules and the key below
        readonly property var opencode: ["bash", "-c",
            'case $(opencode --version < /dev/null) in 1.*) set -- --pure --print-logs --log-level ERROR --dir "$PWD" "$@" ;; *) set -- --standalone "$@" ;; esac; exec opencode run "$@"', "bash",
            "--format", "json", "--title", "Nochi", "--agent", "nochi", "--model", `${root.provider}/${root.model}`,
            ...(root.session ? ["--session", root.session] : [])]

        workingDirectory: root.home
        // Twice, because restarting the shell kills its processes outright. That hits the first one, and the second cleans up.
        command: [...leash, ...leash, ...(root.provider === "claude" ? claude : opencode)]
        environment: ({
            PATH: `${root.home}/.local/bin:${root.home}/.opencode/bin:${Quickshell.env("PATH")}`, // where their installers put them, a shell started at login may not look there
            OPENCODE_DISABLE_FFF: "1", // or every run leaves a library of 5 MB in /tmp, which can be memory. It searches with ripgrep instead.
            OPENCODE_DISABLE_AUTOUPDATE: "1",
            OPENCODE_ENABLE_EXA: "1", // web search in version 1
            OPENCODE_CONFIG_CONTENT: JSON.stringify({
                share: "disabled",
                snapshot: false,
                websearch: { provider: "exa" }, // version 2 would ask which one, and nobody can answer
                instructions: [root.instructions],
                permission: root.allowed,
                agent: { nochi: { mode: "primary", permission: root.allowed } }, // comes last, or rules in the user's own settings could loosen it
                provider: root.keyFile ? { [root.provider]: { options: { apiKey: `{file:${root.keyFile}}` } } } : {}
            })
        })
        stdinEnabled: true
        stdout: SplitParser { onRead: line => root.onEvent(line) }
        stderr: SplitParser { onRead: line => root.onLog(line) }
        onStarted: {
            queued = false;
            write(prompt);
            stdinEnabled = false;
        }
        onExited: code => {
            stdinEnabled = true;
            if (queued)
                running = true;
            else if (root.active && root.reply && !code)
                root.finish(root.reply.trim(), false);
            else if (root.active && code === 127)
                root.finish(`${root.provider === "claude" ? "Claude Code" : "opencode"} belum terpasang. Pasang dulu, atau pilih AI lain di pengaturan.`, true);
            else if (root.active)
                root.finish(root.explain() || (code ? `${root.label} berhenti (kode ${code}).` : `${root.label} tidak memberi jawaban. Coba lagi, atau pilih model lain.`), true);
        }
    }
}
