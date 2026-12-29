// Nochi's page: the bar is a desktop bar, and Nochi lives in the notch under it. Nothing here listens or runs anything, it plays examples.
const $ = (selector, root = document) => root.querySelector(selector);
const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];
const clamp = (x, min = 0, max = 1) => Math.min(max, Math.max(min, x));
const calm = matchMedia("(prefers-reduced-motion: reduce)");
const lenis = new Lenis({ anchors: true, smoothKeyboard: true }); // else a key does nothing while the page still glides

/* ── The face, with the numbers of Face.qml ─────────────────────────────── */

// Up the side of the head, around the tip of the ear and down to the crown: x (from the middle) and y of every point
const RESTING = [20.6, 19, 18.2, 14.4, 16.4, 10.2, 15.2, 7, 14, 3.4, 12, 2.4, 10, 1.4, 8.2, 4.2, 6.4, 6.8, 5, 8.8, 3, 9.4, 0, 9.4];
const UPRIGHT = [20.6, 19, 18.3, 14.4, 16.5, 10.2, 15.5, 6, 14.3, 0.8, 12.6, -0.1, 10.9, -1, 8.7, 2.8, 6.8, 6.2, 5.3, 8.7, 3, 9.4, 0, 9.4];
const DROOPING = [20.6, 20, 19.4, 16, 18.2, 12.6, 18.5, 11, 20.1, 9.2, 19.4, 7.4, 18.7, 5.6, 15, 6.4, 12, 8.2, 9.2, 9.9, 5, 10.8, 0, 10.8];
const JAW = "M3.4 26C3.4 19 5.8 14.4 7.6 10.2L40.4 10.2C42.2 14.4 44.6 19 44.6 26C44.6 33.4 37.4 36 24 36C10.6 36 3.4 33.4 3.4 26Z";
const TONGUE = "M14.5 35.2C15 30.6 19 28.8 24 28.8C29 28.8 33 30.6 33.5 35.2C30.5 35.8 27.4 36 24 36C20.6 36 17.5 35.8 14.5 35.2Z";
const EYES = { listen: [7, 12], think: [6, 9], work: [6.2, 7] };
const SHUT = ["happy", "sad", "sleep"];

function side(sign, up, out) {
    const pose = up > 0 ? UPRIGHT : DROOPING, points = [];
    for (let i = 0; i < 24; i += 2) {
        const between = j => RESTING[j] + (pose[j] - RESTING[j]) * Math.abs(up);
        points.push(`${(24 + sign * (between(i) + (i > 4 && i < 18 ? out : 0))).toFixed(2)} ${between(i + 1).toFixed(2)}`);
    }
    return sign < 0 ? points : points.slice(0, -1).reverse();
}

// A value that swings to where it should be
class Spring {
    constructor(x, stiffness = 190, damping = 13) { Object.assign(this, { x, to: x, v: 0, stiffness, damping }); }
    step(dt) {
        if (calm.matches) return this.x = this.to;
        this.v += ((this.to - this.x) * this.stiffness - this.v * this.damping) * dt;
        return this.x += this.v * dt;
    }
}

const pointer = { x: innerWidth / 2, y: innerHeight * 0.6, at: -1e9 };
addEventListener("pointermove", e => Object.assign(pointer, { x: e.clientX, y: e.clientY, at: performance.now() }), { passive: true });

class Face {
    constructor(svg, mood = "idle") {
        this.svg = svg;
        svg.setAttribute("viewBox", "0 0 48 44");
        svg.setAttribute("aria-hidden", "true");
        svg.innerHTML = `<g><g class="head"><ellipse class="glow" cx="24" rx="29" ry="13" fill="url(#f-glow)"/><path d="${JAW}" fill="url(#f-lip)"/>
            <g><path d="${JAW}" fill="url(#f-throat)"/><path d="${TONGUE}" fill="#f4b2e2"/></g><path fill="url(#f-rim)"/><path transform="translate(0 .5)" fill="url(#f-head)"/></g>
            ${[-1, 1].map(() => `<g class="eye"><ellipse cx="6" cy="7" fill="url(#f-eye)"/><path fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></g>`).join("")}</g>`;
        this.body = svg.firstChild;
        const [head, left, right] = this.body.children;
        [this.glow, this.lip, this.throat, this.rim, this.skin] = head.children;
        this.eyes = [left, right];
        this.ears = [new Spring(0), new Spring(0)];
        this.tilt = new Spring(0, 90, 9);
        this.squash = new Spring(0, 420, 14);
        this.lift = new Spring(0, 260, 12);
        this.look = [new Spring(0, 160, 24), new Spring(0, 160, 24)];
        this.reach = new Spring(3, 160, 24); // on their own the eyes have more room
        this.open = [new Spring(5.8, 260, 22), new Spring(10.6, 260, 22)];
        this.shut = new Spring(0, 240, 22);
        this.mouth = new Spring(0, 320, 26);
        this.springs = [...this.ears, this.tilt, this.squash, this.lift, ...this.look, this.reach, ...this.open, this.shut, this.mouth];
        this.lid = 1;
        this.level = 0; // of what it hears
        this.loudness = 0; // of its own voice
        this.phase = Math.random() * 9;
        this.nextBlink = 1 + Math.random() * 3;
        this.wander = [0, 0];
        this.mood = mood;
        this.step(0, 0); // whole from the first paint on
    }

    get mood() { return this.name; }
    set mood(name) {
        if (name === this.name) return;
        this.name = name;
        if (SHUT.includes(name)) this.smile = name;
        this.squash.v += 2.2; // soft like mochi
        if (name === "happy") this.lift.v += 46;
    }

    get moving() { return this.lid < 1 || this.springs.some(spring => Math.abs(spring.v) > 0.05); }

    nod() { this.lift.v -= 26; this.flick(); }
    flick() { this.ears[Math.random() < 0.5 ? 0 : 1].v -= 9; }

    step(dt, time) {
        const { name, loudness } = this, still = calm.matches;
        const breath = still ? 0 : (1 - Math.cos((time + this.phase) * 1.8)) / 2;

        // It looks at the pointer, and around when that rests
        if (time > (this.nextLook ?? 0)) {
            this.nextLook = time + 1.6 + Math.random() * 3;
            this.wander = Math.random() < 0.4 ? [0, 0] : [Math.random() * 1.6 - 0.8, Math.random() - 0.35];
        }
        const watching = performance.now() - pointer.at < 4000;
        if (watching) {
            const box = this.svg.getBoundingClientRect(), dx = pointer.x - box.x - box.width / 2, dy = pointer.y - box.y - box.height / 2;
            const far = Math.hypot(dx, dy) / 260 + 0.35;
            this.look[0].to = clamp(dx / 260 / far, -1, 1);
            this.look[1].to = clamp(dy / 260 / far, -1, 1);
        } else {
            this.look[0].to = still ? 0 : this.wander[0];
            this.look[1].to = still ? 0 : this.wander[1];
        }
        const x = this.look[0].step(dt), y = this.look[1].step(dt);

        if (!still && time > this.nextBlink && !SHUT.includes(name)) {
            const t = (time - this.nextBlink) / 0.2;
            this.lid = t < 0.35 ? 1 - t / 0.35 : Math.min(1, (t - 0.35) / 0.65);
            if (t >= 1) {
                this.lid = 1;
                this.nextBlink = time + 2 + Math.random() * 4;
                if (Math.random() < 0.35) this.flick();
            }
        }

        const poses = { listen: [0.75 + this.level * 0.5, 0.75 + this.level * 0.3], think: [0.8, -0.6], work: [0.25, 0.25], happy: [0.35, 0.35], sad: [-1, -1], sleep: [-0.5, -0.5] };
        const [l, r] = poses[name] ?? (watching && this.svg.closest(":hover") ? [0.6, 0.6] : [0, 0]);
        this.ears[0].to = l + loudness * 0.5;
        this.ears[1].to = r + loudness * 0.5;
        const up = this.ears.map(ear => clamp(ear.step(dt), -1.2, 1.35));
        const outline = `M3.4 26C${side(-1, up[0], x * 0.5).join(" ")} ${side(1, up[1], -x * 0.5).join(" ")} 44.6 26C44.6 33.4 37.4 36 24 36C10.6 36 3.4 33.4 3.4 26Z`;
        this.rim.setAttribute("d", outline);
        this.skin.setAttribute("d", outline);

        this.mouth.to = this.wide ?? 0;
        const jaw = Math.max(0, this.mouth.step(dt), loudness * 0.7) * 11;
        this.lip.setAttribute("transform", `translate(0 ${(3 + jaw).toFixed(2)})`);
        this.throat.setAttribute("transform", `translate(0 ${jaw.toFixed(2)})`);
        this.throat.style.visibility = jaw > 0.1 ? "" : "hidden";
        this.glow.setAttribute("cy", (34 + jaw).toFixed(2));
        this.glow.style.opacity = 0.62 + breath * 0.15 + Math.max(this.level, loudness) * 0.3;

        this.tilt.to = ({ listen: 4, think: -5, sad: 3, sleep: 4 }[name] ?? 0) + x * 3;
        this.squash.to = this.lift.to = 0;
        const squash = this.squash.step(dt), lift = Math.max(-3, this.lift.step(dt)), hidden = this.svg.classList.contains("peeking");
        this.body.setAttribute("transform", `translate(0 ${(-lift - loudness * 1.4).toFixed(2)}) rotate(${(hidden ? 0 : this.tilt.step(dt)).toFixed(2)} 24 34)
            translate(24 39) scale(${(1 + squash * 0.7 - breath * 0.01).toFixed(4)} ${(1 - squash + breath * 0.02).toFixed(4)}) translate(-24 -39)`);

        const [w, h] = EYES[name] ?? [5.8, 10.6];
        this.open[0].to = w;
        this.open[1].to = h;
        this.shut.to = SHUT.includes(name) ? 1 : 0;
        this.reach.to = hidden ? 8 : 3;
        const turn = x * this.reach.step(dt);
        const wide = this.open[0].step(dt), high = this.open[1].step(dt), shut = clamp(this.shut.step(dt));
        this.eyes.forEach((eye, i) => {
            const sign = i ? 1 : -1, [oval, line] = eye.children;
            eye.setAttribute("transform", `translate(${(24 + sign * 6.7 + turn).toFixed(2)} ${(23 + y * 2).toFixed(2)}) scale(${-sign} 1) translate(-6 -7)`);
            oval.style.display = shut < 0.35 ? "" : "none";
            line.style.display = shut < 0.35 ? "none" : "";
            if (shut < 0.35) {
                oval.setAttribute("rx", (wide / 2 * (1 - 0.18 * Math.max(0, sign * x))).toFixed(2));
                oval.setAttribute("ry", Math.max(1.2, high / 2 * this.lid * (1 - shut / 0.35)).toFixed(2));
            } else {
                const b = (shut - 0.35) / 0.65;
                line.setAttribute("d", this.smile === "sad" ? `M3.4 ${7 - 3.7 * b}L8.8 7L3.4 ${7 + 3.7 * b}`
                    : this.smile === "sleep" ? `M${3 - b} 7Q6 ${7 + 3.8 * b} ${9 + b} 7`
                    : `M${3 - 1.2 * b} ${7 + 2 * b}Q6 ${7 - 4.4 * b} ${9 + 1.2 * b} ${7 + 2 * b}`);
            }
        });
    }
}

/* ── One clock for every face that can be seen ──────────────────────────── */

const seen = new Map(); // svg → Face
const awake = new Set();
const watcher = new IntersectionObserver(entries => entries.forEach(e => awake[e.isIntersecting ? "add" : "delete"](seen.get(e.target))));
function addFace(svg, mood) {
    const face = new Face(svg, mood);
    seen.set(svg, face);
    watcher.observe(svg);
    return face;
}
const ticks = new Set();
let last = 0;
requestAnimationFrame(function tick(now) {
    requestAnimationFrame(tick);
    lenis.raf(now);
    // Breath and light are so slow that 20 frames a second look smooth, as in the app
    if (now - last < 48 && voice.paused && phase !== "listen" && ![...awake].some(face => face.moving)) return;
    const dt = Math.min(0.05, (now - last) / 1000), time = now / 1000;
    last = now;
    ticks.forEach(run => run(dt, time));
    awake.forEach(face => face.step(dt, time));
    if (!calm.matches) $("#f-lip").setAttribute("gradientTransform", `translate(${(-time * 5) % 84} 0)`); // the light wanders along every lip
});

const notch = $("#notch"), nochi = addFace($(".face", notch));

/* ── The notch, with the words and sizes of Notch.qml ───────────────────── */

const label = $(".label", notch), reply = $(".reply", notch), clock = $(".time", notch), voice = $("#suara");
const WIDTH = { peek: 118, listen: 338, work: 430, done: 500, shelf: 430 }; // 290 for all others
const MOOD = { listen: "listen", think: "think", work: "work", done: "happy", note: "happy" };
$(".waves", notch).innerHTML = "<i></i>".repeat(28);
const bars = $$(".waves i", notch), levels = Array(28).fill(0);
let phase, began = 0, nextLevel = 0;

function show(name, text = "", answer = "", mood = MOOD[name]) {
    if (["listen", "work"].includes(name) && name !== phase) began = performance.now();
    phase = notch.dataset.phase = name;
    label.textContent = text;
    reply.textContent = answer;
    $(".face", notch).classList.toggle("peeking", name === "peek");
    nochi.mood = mood ?? "idle";
    fit();
}

function fit() {
    const room = innerWidth - 40, width = Math.min(WIDTH[phase] ?? 290, room);
    const size = place !== "mulai" ? 1.25 : chapter < 0 ? Math.min(2.1, innerHeight / 400) : Math.min(1.75, innerHeight / 515); // large where it plays the lead
    reply.style.width = `${width - 92}px`;
    const height = phase === "peek" ? 25 : phase === "shelf" ? 142 : phase === "done" ? 58 + reply.offsetHeight : 46;
    notch.style.setProperty("--w", `${width}px`);
    notch.style.setProperty("--h", `${height}px`);
    notch.style.setProperty("--s", Math.min(size, room / width));
}
addEventListener("resize", fit);

ticks.add((dt, time) => {
    if (phase === "listen" && time > nextLevel) {
        nextLevel = time + 0.07;
        levels.shift();
        levels.push(clamp((0.55 + 0.45 * Math.sin(time * 11)) * (0.35 + Math.random() * 0.75) * (Math.sin(time * 1.7) > -0.8 ? 1 : 0.1)));
        bars.forEach((bar, i) => {
            bar.style.scale = `1 ${0.1 + 0.9 * levels[i]}`;
            bar.style.opacity = 0.35 + 0.65 * i / 27;
        });
    }
    nochi.level = phase === "listen" ? levels[27] : 0;
    nochi.loudness = voice.paused || voice.muted ? 0 : (spoken[Math.floor(voice.currentTime * 20)] ?? 0) / 9;
    const seconds = Math.floor((performance.now() - began) / 1000);
    if (phase === "listen" || phase === "work") clock.textContent = seconds ? `0:${String(seconds % 60).padStart(2, "0")}` : "";
    else if (phase !== "done") clock.textContent = "";
});

// Does one thing after another, until something else begins
let turn = 0;
const wait = ms => new Promise(done => setTimeout(done, ms));
async function play(...steps) {
    const mine = ++turn;
    for (const [act, ms] of steps) {
        act();
        await wait(ms);
        if (mine !== turn) return false;
    }
    return true;
}

/* ── Four examples, and how loud each answer is, twenty times a second ──── */

const EXAMPLES = [
    { voice: "kopi", steps: ["Membaca package.json", "Menjalankan server toko kopi"],
        answer: "Siap! Toko kopinya udah jalan, dan barusan aku buka di browser yaa.",
        loud: "11112799100000117818198157887983899997645675496625543354547347462698326655541000000" },
    { voice: "unduhan", steps: ["Mengukur isi Downloads"],
        answer: "Yang paling besar video liburanmu, hampir tiga giga. Mau aku pindahin ke folder Video?",
        loud: "287398776387315698784797334215756624496574574100000169915177898744198661668951100000" },
    { voice: "kereta", steps: ["Mencari jadwal kereta ke Bandung", "Membuka halaman jadwalnya"],
        answer: "Ketemu! Halaman jadwalnya udah aku buka, tinggal kamu pilih jamnya.",
        loud: "1618559920000012789588791798567788615354056411046587256686136666158534521000000" },
    { voice: "volume", steps: ["Mengatur volume"],
        answer: "Sip, volumenya sekarang tiga puluh persen.",
        loud: "1248701399877852287651459145445227721100000" }
];
const [COFFEE] = EXAMPLES;
$$(".ask button").forEach((button, i) => {
    const example = EXAMPLES[i];
    example.ask = button.textContent; // the page has the words, in their quotation marks
    button.insertAdjacentHTML("afterbegin", `<svg viewBox="0 0 60 40" aria-hidden="true"><path d="${wave(example.loud)}"/></svg>`);
    button.addEventListener("click", () => {
        demo(example);
        button.classList.add("on");
    });
});
let spoken = "", busy = false;

function speak(example) {
    spoken = example.loud;
    voice.muted = false;
    voice.currentTime = 0;
    voice.play().catch(() => {}); // the answer can be read too
}

// Has to be called by a click: a browser lets only a player speak that a click has started
function wake(example) {
    voice.src = `situs/suara/${example.voice}.m4a`;
    voice.muted = true;
    voice.play().catch(() => {});
}

function quiet() {
    busy = false;
    voice.pause();
    $$(".ask .on").forEach(button => button.classList.remove("on"));
}

async function demo(example) {
    quiet();
    wake(example);
    busy = true;
    $("#kabar").textContent = `Contoh. Perintah: ${example.ask} Jawaban Nochi: ${example.answer}`;
    const finished = await play(
        [() => show("listen"), 2600],
        [() => show("think", "Menyalin ucapanmu…"), 900],
        [() => show("work", example.ask), 1300],
        ...example.steps.map(step => [() => show("work", step), 1200]),
        [() => { show("done", "Beres", example.answer); speak(example); }, 7500]
    );
    if (finished) {
        quiet();
        rest();
    }
}

$(".talk").addEventListener("click", () => {
    nochi.nod();
    if (busy) {
        quiet();
        rest();
    } else demo(COFFEE);
});
$(".hear").addEventListener("click", () => {
    quiet();
    rest(); // ends an example that is still going on
    wake(COFFEE);
    speak(COFFEE);
});

// Seven bars, as loud as the answer is there
function wave(loud) {
    return Array.from({ length: 7 }, (_, i) => {
        const part = [...loud.slice(i * loud.length / 7.7, (i + 1) * loud.length / 7.7)];
        const half = 2 + 15 * part.reduce((sum, level) => sum + +level, 0) / part.length / 9;
        return `M${4 + i * 8.6} ${20 - half}V${20 + half}`;
    }).join("");
}

/* ── Where the reader is ────────────────────────────────────────────────── */

const STORY = [
    () => show("peek"),
    () => play([() => show("idle", "Klik, lalu bicara"), 900], [() => show("listen"), 0]),
    () => play([() => show("think", "Menyalin ucapanmu…"), 1100], [() => show("work", COFFEE.ask), 0]),
    () => play(...COFFEE.steps.map(step => [() => show("work", step), 1500]), [() => show("work", "Membuka localhost:5173"), 0]),
    () => show("done", "Beres", COFFEE.answer)
];
const sections = $$("main > section"), chapters = $$(".chapters li"), links = $$(".bar nav a");
let place, chapter, near = false;

function rest() {
    turn++;
    if (place === "mulai" && chapter >= 0) STORY[Math.min(chapter, 4)]();
    else if (place === "fitur") eaten.some(Boolean) ? show("shelf", "Klik file untuk mengeluarkannya") : show("idle", "Seret file ke sini");
    else show(place === "mulai" || near ? "idle" : "peek", "Klik, lalu bicara");
}

function arrive() {
    const at = sections.findLast(section => section.getBoundingClientRect().top < innerHeight * 0.55)?.id ?? "mulai";
    const part = at === "mulai" ? Math.min(4, Math.floor((scrollY / innerHeight - 0.45) / 0.9)) : 9;
    if (at === place && part === chapter) return;
    place = at;
    chapter = part;
    document.body.dataset.chapter = part;
    chapters.forEach((item, i) => item.classList.toggle("on", i === part));
    const current = at === "mulai" ? (part >= 0 ? "#cara" : "") : at === "privasi" ? "#privasi" : at === "pasang" ? "" : "#fitur";
    links.forEach(link => link.classList.toggle("on", link.hash === current));
    if (busy) fit();
    else rest();
}
lenis.on("scroll", arrive); // not the event of the window: a link jumps there first, for one frame
addEventListener("resize", arrive);

notch.addEventListener("pointerenter", () => { near = true; if (phase === "peek" && !busy) rest(); });
notch.addEventListener("pointerleave", () => { near = false; if (phase === "idle" && !busy) rest(); });

/* ── Files: drag one to Nochi, or click it ──────────────────────────────── */

const shelf = $(".shelf", notch), eaten = Array(5).fill(null);

function drawShelf() {
    shelf.replaceChildren(...eaten.map((file, slot) => {
        const button = document.createElement("button");
        button.type = "button";
        button.disabled = !file;
        if (file) {
            button.append($(".icon", file).cloneNode(true));
            button.setAttribute("aria-label", `Keluarkan ${file.dataset.name}`);
            button.addEventListener("click", () => {
                eaten[slot] = null;
                file.disabled = false;
                nochi.nod();
                drawShelf();
                rest();
            });
        }
        return button;
    }));
}
drawShelf();

async function eat(file) {
    const icon = $(".icon", file), from = icon.getBoundingClientRect();
    file.disabled = true;
    quiet();
    busy = true;
    const mine = ++turn;
    show("shelf", "Aaa… lepas di sini", "", "listen");
    nochi.wide = 1;
    await wait(calm.matches ? 0 : 380); // until the notch has its shape
    const to = nochi.svg.getBoundingClientRect(), bite = icon.cloneNode(true);
    bite.classList.add("fly");
    Object.assign(bite.style, { left: `${from.x}px`, top: `${from.y}px`, width: `${from.width}px`, height: `${from.height}px` });
    document.body.append(bite);
    const x = to.x + to.width / 2 - from.x - from.width / 2, y = to.y + to.height * 0.75 - from.y - from.height / 2;
    await bite.animate([{}, { opacity: 1, offset: 0.85 }, { transform: `translate(${x}px, ${y}px) scale(${to.width * 0.4 / from.width})`, opacity: 0 }],
        { duration: calm.matches ? 1 : 520, easing: "cubic-bezier(.5, 0, .75, .5)" }).finished;
    bite.remove();
    nochi.wide = 0;
    nochi.nod();
    eaten[eaten.indexOf(null)] = file;
    drawShelf();
    if (mine !== turn) return;
    $("#kabar").textContent = `Nyam! ${file.dataset.name}`;
    if (await play([() => show("shelf", `Nyam! ${file.dataset.name}`, "", "happy"), 1500])) {
        busy = false;
        rest();
    }
}

$$(".file").forEach(file => {
    let start, moved;
    const reach = e => { // is it over Nochi?
        const box = notch.getBoundingClientRect();
        return e.clientX > box.left - 60 && e.clientX < box.right + 60 && e.clientY < box.bottom + 70;
    };
    file.addEventListener("pointerdown", e => {
        moved = false;
        if (e.pointerType === "touch" || e.button) return; // a finger scrolls the page, and a tap is a click
        start = e;
        file.setPointerCapture(e.pointerId);
    });
    file.addEventListener("pointermove", e => {
        if (!start) return;
        const x = e.clientX - start.clientX, y = e.clientY - start.clientY;
        if (!moved && Math.hypot(x, y) < 6) return;
        if (!moved) {
            moved = true;
            quiet();
            busy = true;
            turn++;
            show("shelf", "Aaa… lepas di sini", "", "listen");
            file.classList.add("held");
        }
        file.style.translate = `${x}px ${y}px`;
        nochi.wide = reach(e) ? 1 : 0.25;
    });
    const drop = e => {
        if (!start) return;
        start = null;
        if (!moved) return;
        file.classList.remove("held");
        const caught = e.type === "pointerup" && reach(e);
        if (caught) eat(file).then(() => file.style.translate = "");
        else {
            const back = file.animate([{ translate: file.style.translate }, { translate: "0 0" }], { duration: 420, easing: "cubic-bezier(.3, 1.35, .5, 1)" });
            file.style.translate = "";
            nochi.wide = 0;
            busy = false;
            back.finished.then(() => busy || rest());
        }
    };
    file.addEventListener("pointerup", drop);
    file.addEventListener("pointercancel", drop);
    file.addEventListener("click", () => moved || eat(file));
});

/* ── Two claps: a click is one, and Nochi waits for exactly two ─────────── */

const strip = $(".strip"), trace = $("path", strip), caption = $("span", strip), sounds = Array(160).fill(0);
let claps = 0, clap = [], nextSound = 0, hush;

strip.addEventListener("click", () => {
    claps++;
    clap = [1, 0.55, 0.25, 0.1];
    clearTimeout(hush);
    hush = setTimeout(async () => {
        const two = claps === 2;
        $("#kabar").textContent = caption.textContent = two ? "Dua tepukan. Nochi mendengarkan." : claps === 1 ? "Cuma satu. Nochi diam saja." : "Kebanyakan. Nochi menunggu tepat dua.";
        claps = 0;
        if (!two) return;
        quiet();
        busy = true;
        if (await play([() => show("listen"), 3200])) {
            busy = false;
            rest();
        }
    }, claps === 1 ? 800 : 400);
});

ticks.add((dt, time) => {
    if (place !== "tepuk" || time < nextSound || calm.matches && !clap.length) return;
    nextSound = time + 0.045;
    sounds.pop();
    sounds.unshift(clap.shift() ?? 0.02 + Math.random() * 0.05);
    const middle = strip.clientWidth / 2, high = strip.clientHeight;
    trace.setAttribute("d", sounds.slice(0, middle / 11).flatMap((level, i) => [i, -i].map(side => `M${middle + side * 11} ${high * (0.45 - 0.4 * level)}v${high * 0.8 * level}`)).join(""));
});

/* ── Colours, commands to copy, and the big one at the end ──────────────── */

async function tell(text) { // Nochi says it in the notch
    quiet();
    busy = true;
    $("#kabar").textContent = text;
    if (await play([() => show("note", text), 1900])) {
        busy = false;
        rest();
    }
}

$$(".panels button").forEach(panel => panel.addEventListener("click", () => {
    document.documentElement.dataset.color = panel.dataset.color;
    $$(".panels button").forEach(other => other.setAttribute("aria-pressed", other === panel));
    tell(`Sekarang aku ${panel.dataset.color}`);
}));

$$("figure").forEach(figure => {
    const button = document.createElement("button");
    button.type = "button";
    button.className = "copy";
    button.textContent = "Salin";
    button.setAttribute("aria-label", `Salin perintah: ${$("figcaption", figure).textContent}`);
    button.addEventListener("click", async () => {
        try {
            await navigator.clipboard.writeText($("code", figure).textContent);
            tell("Tersalin, tempel di terminal");
        } catch { // not allowed here
            getSelection().selectAllChildren($("code", figure));
            tell("Tekan Ctrl+C untuk menyalin");
        }
    });
    figure.append(button);
});

const big = addFace($("#besar"));
big.svg.addEventListener("click", () => big.nod());

arrive();
