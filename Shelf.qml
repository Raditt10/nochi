import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Widgets

// Nochi's belly: five slots for files. A slot only remembers where a file is,
// so nothing in here may move, change or delete a file of the user.
Row {
    id: root

    required property var colours
    required property string folder // holds the list, and pictures from a browser

    readonly property var files: Array.from({ length: 5 }, (_, i) => saved.files[i] ?? "") // "" is an empty slot
    property string kinds // per slot: d folder, f file, - gone
    property var eating: [] // slots whose file is still on its way into the mouth
    readonly property Item next: slots.itemAt(eating[0] ?? -1)
    property Item pointed // the slot under the pointer
    property bool giving // a file is being dragged out
    property string note // shown for a moment
    property bool upset

    function toPath(url: string): string { // "" for anything but a file on this computer
        try {
            const path = decodeURIComponent(url.match(/^file:\/\/(?:localhost)?(\/.+)$/)?.[1] ?? "");
            return /[\0-\x1f]|\/\.\.?(?:\/|$)/.test(path) ? "" : path.replace(/\/+$/, ""); // with /../ a file can pose as one of ours
        } catch (e) { // the name is not UTF-8
            return "";
        }
    }

    function toUrl(path: string): string {
        return `file://${path.split("/").map(encodeURIComponent).join("/")}`;
    }

    function pathsIn(drag: var): var {
        return drag.urls.map(url => toPath(url.toString())).filter(Boolean);
    }

    // Browsers offer a picture as bytes with a name. Only pictures are saved, never a script or a program.
    function pictureName(format: string): string {
        const name = format.match(/^application\/octet-stream;name="(.+)"$/)?.[1].replace(/\\(.)/g, "$1") ?? "";
        const found = name.replace(/[\/\0-\x1f]/g, " ") // not `const [, stem, type] =`: Qt 6.10 fills what is missing with leftovers
            .match(/^[\s.]*(.*)(\.(?:png|jpe?g|gif|webp|avif|svg|bmp|ico|tiff?|heic|jxl))$/i);
        return found ? ([...found[1]].slice(0, 60).join("") || "gambar") + found[2] : "";
    }

    function say(text: string, isBad: bool): void {
        note = text;
        upset = isBad;
        silence.restart();
    }

    function wants(drag: var): bool {
        if (!(drag.supportedActions & Qt.CopyAction)) // the program would delete its file after a move
            return false;
        if (!pathsIn(drag).length && !drag.formats.some(pictureName)) // such as a browser tab that passes by
            return false;
        if (!files.includes(""))
            say("Perutku penuh, keluarkan satu dulu", true);
        return files.includes("");
    }

    function eat(drop: var): void {
        const paths = pathsIn(drop);
        if (paths.length) {
            keep(paths);
            return;
        }
        const format = drop.formats.find(pictureName);
        const bytes = drop.getDataAsArrayBuffer(format);
        if (bytes.byteLength) {
            picture.path = ""; // else it skips a picture that is the same as the last one
            picture.path = `${folder}/${Date.now()}/${pictureName(format)}`;
            picture.setData(bytes);
        } else {
            say("Gambarnya nggak sampai, coba lagi", true);
        }
    }

    function keep(paths: var): void {
        const list = files.slice();
        const fresh = [...new Set(paths)].filter(path => !list.includes(path));
        const free = list.map((path, i) => path ? -1 : i).filter(i => i >= 0).slice(0, fresh.length);
        free.forEach((slot, i) => list[slot] = fresh[i]);
        const left = fresh.length - free.length;
        say(!fresh.length ? "Itu sudah ada di perutku" : left ? `Nyam! ${free.length} masuk, ${left} nggak muat`
            : free.length > 1 ? `Nyam! ${free.length} file` : `Nyam! ${fresh[0].split("/").pop()}`, false);
        eating = eating.concat(free);
        saved.files = list;
    }

    function discard(slot: int): void {
        if (files[slot].startsWith(`${folder}/`)) // a browser picture, this can be the only copy
            Quickshell.execDetached(["sh", "-c", 'gio trash "$1" && rmdir "${1%/*}"', "sh", files[slot]]);
        saved.files = files.map((path, i) => i === slot ? "" : path);
    }

    spacing: 8
    onVisibleChanged: {
        if (visible)
            look.running = true;
    }

    FileView {
        path: `${root.folder}/shelf.json`
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: saved

            property list<string> files
        }
    }

    FileView {
        id: picture

        preload: false
        printErrors: false
        onSaved: root.keep([path])
        onSaveFailed: root.say("Gambarnya gagal kusimpan", true)
    }

    Process {
        id: look

        command: ["sh", "-c", 'for f; do [ -d "$f" ] && printf d || { [ -r "$f" ] && printf f || printf -; }; done', "sh", ...root.files]
        onCommandChanged: running = true
        stdout: StdioCollector { onStreamFinished: root.kinds = text }
    }

    Timer {
        id: silence

        interval: 2500
        onTriggered: root.eating.length ? restart() : root.note = ""
    }

    // How a file looks: its picture, or a sheet with a folded corner
    component Card: Item {
        id: card

        required property var colours
        property string path
        property string image
        property bool folder

        width: 74
        height: 56

        ClippingRectangle {
            anchors.fill: parent
            visible: card.image !== ""
            radius: 12
            color: "transparent"

            Image {
                anchors.fill: parent
                source: card.image
            }
        }

        Shape {
            anchors.centerIn: parent
            width: 40
            height: 33
            visible: card.folder
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: -1
                fillGradient: LinearGradient {
                    x2: 40
                    GradientStop { position: 0; color: card.colours.m3primaryFixedDim }
                    GradientStop { position: 1; color: card.colours.m3tertiaryFixedDim }
                }
                PathSvg { path: "M 5 0 L 13 0 Q 15 0 16.5 1.5 L 19 4 L 35 4 Q 40 4 40 9 L 40 28 Q 40 33 35 33 L 5 33 Q 0 33 0 28 L 0 5 Q 0 0 5 0 Z" }
            }
        }

        Shape {
            anchors.centerIn: parent
            width: 32
            height: 40
            visible: !card.image && !card.folder
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: -1
                fillColor: card.colours.m3inverseSurface
                PathSvg { path: "M 5 0 L 21 0 L 32 11 L 32 35 Q 32 40 27 40 L 5 40 Q 0 40 0 35 L 0 5 Q 0 0 5 0 Z" }
            }
            ShapePath {
                strokeWidth: -1
                fillGradient: LinearGradient {
                    x1: 21
                    x2: 32
                    GradientStop { position: 0; color: card.colours.m3primaryFixedDim }
                    GradientStop { position: 1; color: card.colours.m3tertiaryFixedDim }
                }
                PathSvg { path: "M 21 0 L 32 11 L 25 11 Q 21 11 21 7 Z" }
            }

            Text {
                x: 3
                y: 19
                width: 26
                text: card.path.match(/[^/]\.(\w{1,5})$/)?.[1].toUpperCase() ?? ""
                color: card.colours.m3inverseOnSurface
                horizontalAlignment: Text.AlignHCenter
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 6
                font.family: "Rubik"
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }
    }

    Repeater {
        id: slots

        model: 5 // never the list itself, because that would rebuild a slot while its file is being dragged

        Item {
            id: slot

            required property int index
            readonly property string path: root.files[index]
            readonly property string name: path.split("/").pop()
            readonly property string label: (gone ? "Aslinya hilang: " : "") + name
            readonly property bool full: path !== "" && !root.eating.includes(index)
            readonly property bool gone: full && root.kinds[index] === "-"
            property string image

            width: 74
            height: 74
            onPathChanged: image = ""

            Drag.dragType: Drag.Automatic
            Drag.supportedActions: Qt.CopyAction
            Drag.mimeData: ({ "text/uri-list": `${root.toUrl(path)}\r\n` })

            // Made by a program of its own, so a broken or huge picture cannot take the shell down.
            // It gets the open file and may open nothing else, because a file can pose as a playlist with links.
            Process {
                command: ["sh", "-c", `[ -f "$1" ] && timeout 10 ffmpeg -v quiet -protocol_whitelist fd -i fd: -frames:v 1 -vf \
                    "scale=148:112:force_original_aspect_ratio=increase,crop=148:112" -f image2pipe -c:v png - < "$1" | base64 -w0`, "sh", slot.path]
                onCommandChanged: running = slot.path !== ""
                stdout: StdioCollector { onStreamFinished: slot.image = text && `data:image/png;base64,${text}` }
            }

            Rectangle {
                width: 74
                height: 56
                radius: 12
                color: Qt.alpha(root.colours.m3onSurface, over.hovered && slot.full ? 0.14 : 0.06)
            }

            Card {
                id: card

                colours: root.colours
                path: slot.path
                image: slot.image
                folder: root.kinds[slot.index] === "d"
                opacity: slot.gone ? 0.35 : 1
                scale: slot.full ? 1 : 0

                Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
            }

            Text {
                y: 59
                width: 74
                visible: slot.full
                text: slot.name.replace(/(.)\.\w{1,5}$/, "$1") // the sheet shows the rest
                textFormat: Text.PlainText
                elide: Text.ElideMiddle
                horizontalAlignment: Text.AlignHCenter
                color: root.colours.m3onSurfaceVariant
                font.family: "Rubik"
                font.pixelSize: 11
            }

            HoverHandler {
                id: over

                enabled: slot.full
                onHoveredChanged: {
                    if (hovered)
                        root.pointed = slot;
                    else if (root.pointed === slot)
                        root.pointed = null;
                }
            }

            MouseArea {
                width: 74
                height: 56
                visible: slot.full && !slot.gone
                cursorShape: Qt.OpenHandCursor
                drag.target: Item {}
                drag.onActiveChanged: {
                    if (drag.active) {
                        root.giving = true;
                        slot.Drag.active = true; // returns when it is let go
                        slot.Drag.active = root.giving = false;
                    }
                }
                onPressed: card.grabToImage(result => slot.Drag.imageSource = result.url)
            }

            IconButton {
                x: 52
                y: 2
                width: 20
                visible: over.hovered
                colours: root.colours
                color: root.colours.m3surfaceContainerHighest
                icon: "close"
                label: `Keluarkan ${slot.name}`
                onClicked: root.discard(slot.index)
            }
        }
    }
}
