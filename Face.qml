import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

// Nochi's face, drawn in a 48x40 box. Its mark is how it moves: both ears speak along with every mood, and the head turns to what it looks at.
// Its glowing lip is a jaw: it drops to open the mouth.
Item {
    id: root

    property string mood: "idle" // idle, listen, think, work, happy, sad, sleep
    property bool peeking // only the eyes show, as two small lights, the head stays behind the frame
    property bool attentive // somebody is near
    property point look: Qt.point(0, 0) // where it looks, -1..1 on each axis
    property point gaze // where its eyes are, on the way there
    property real reach: peeking ? 8 : 3 // how far they go to the side, on their own they have more room
    readonly property real turn: gaze.x * reach
    property real level: 0 // mic level 0..1, moves the ears
    property real loudness: 0 // of its own voice 0..1, moves the mouth
    property color accent: "#bfc1ff"
    property color accent2: "#f4b2e2"
    property color eyes: "white"
    property real lid: 1
    property real mouth: 0 // 0 shut, 1 wide open
    readonly property alias throat: throat // what is in here slides in behind the upper head

    readonly property real jaw: Math.max(mouth, loudness * 0.7) * 11
    property string smile: "happy" // the last mood with shut eyes, they open from its shape
    readonly property bool shut: mood === smile
    property real clock // in seconds, stands still while the head is away
    property real flow // moves the light along the lip, 0..1
    readonly property real breath: (1 - Math.cos(clock * 1.8)) / 2

    // One skin over head and ears, so an ear that moves pulls it along. Each row goes up the side of the head, around the tip
    // of the ear and down to the crown: x (from the middle of the head) and y of every point. A pose lies between two rows.
    readonly property var resting: [20.6, 19, 18.2, 14.4, 16.4, 10.2, 15.2, 7, 14, 3.4, 12, 2.4, 10, 1.4, 8.2, 4.2, 6.4, 6.8, 5, 8.8, 3, 9.4, 0, 9.4]
    readonly property var upright: [20.6, 19, 18.3, 14.4, 16.5, 10.2, 15.5, 6, 14.3, 0.8, 12.6, -0.1, 10.9, -1, 8.7, 2.8, 6.8, 6.2, 5.3, 8.7, 3, 9.4, 0, 9.4]
    readonly property var drooping: [20.6, 20, 19.4, 16, 18.2, 12.6, 18.5, 11, 20.1, 9.2, 19.4, 7.4, 18.7, 5.6, 15, 6.4, 12, 8.2, 9.2, 9.9, 5, 10.8, 0, 10.8]
    readonly property string outline: `M 3.4 26 C ${side(leftEar).join(" ")} ${side(rightEar).reverse().join(" ")} 44.6 26 C 44.6 33.4 37.4 36 24 36 C 10.6 36 3.4 33.4 3.4 26 Z`

    function side(ear: var): var {
        const pose = ear.up > 0 ? upright : drooping;
        const points = [];
        for (let i = 0; i < resting.length; i += 2) {
            const between = j => resting[j] + (pose[j] - resting[j]) * Math.abs(ear.up);
            const loose = i > 4 && i < 18 ? ear.out : 0; // the foot stays where it is
            points.push(`${(24 + ear.side * (between(i) + loose)).toFixed(2)} ${between(i + 1).toFixed(2)}`);
        }
        return ear.side < 0 ? points : points.slice(0, -1); // the crown is in the left one
    }

    implicitWidth: 48
    implicitHeight: 40

    function blink(): void {
        blinking.restart();
        if (!peeking && Math.random() < 0.35)
            flick();
    }

    function flick(): void {
        (Math.random() < 0.5 ? leftEar : rightEar).flick();
    }

    function nod(): void {
        nodding.restart();
        flick();
    }

    onMoodChanged: {
        if (["happy", "sad", "sleep"].includes(mood))
            smile = mood;
        squish.restart();
        if (mood === "happy")
            hop.restart();
        else if (mood === "sad")
            shake.restart();
    }

    Behavior on eyes { ColorAnimation { duration: 200 } }
    Behavior on reach { NumberAnimation { duration: 200 } }

    // On their own the eyes are so small that 25 steps a second look smooth, and they may have to follow the pointer all day
    Timer {
        interval: root.peeking ? 40 : 16
        repeat: true
        running: root.gaze.x !== root.look.x || root.gaze.y !== root.look.y
        onTriggered: {
            const x = root.look.x - root.gaze.x;
            const y = root.look.y - root.gaze.y;
            const part = root.peeking ? 0.5 : 0.25;
            root.gaze = Math.hypot(x, y) < 0.01 ? root.look : Qt.point(root.gaze.x + x * part, root.gaze.y + y * part);
        }
    }

    SequentialAnimation {
        id: blinking

        NumberAnimation { target: root; property: "lid"; to: 0; duration: 70 }
        NumberAnimation { target: root; property: "lid"; to: 1; duration: 130 }
    }

    // Soft like mochi: flattens and springs back
    SequentialAnimation {
        id: squish

        NumberAnimation { target: body; property: "squash"; to: 0.12; duration: 90; easing.type: Easing.OutQuad }
        NumberAnimation { target: body; property: "squash"; to: 0; duration: 520; easing.type: Easing.OutElastic }
    }

    SequentialAnimation {
        id: hop

        NumberAnimation { target: body; property: "lift"; to: 0; duration: 90 }
        NumberAnimation { target: body; property: "lift"; to: 3; duration: 150; easing.type: Easing.OutQuad }
        NumberAnimation { target: body; property: "lift"; to: 0; duration: 420; easing.type: Easing.OutBounce }
    }

    SequentialAnimation {
        id: nodding

        NumberAnimation { target: body; property: "lift"; to: -1.8; duration: 110; easing.type: Easing.OutQuad }
        NumberAnimation { target: body; property: "lift"; to: 0; duration: 320; easing.type: Easing.OutBack }
    }

    SequentialAnimation {
        id: shake

        NumberAnimation { target: body; property: "sway"; to: -2.2; duration: 90; easing.type: Easing.OutQuad }
        NumberAnimation { target: body; property: "sway"; to: 2; duration: 130; easing.type: Easing.InOutQuad }
        NumberAnimation { target: body; property: "sway"; to: -1.2; duration: 130; easing.type: Easing.InOutQuad }
        NumberAnimation { target: body; property: "sway"; to: 0; duration: 160; easing.type: Easing.OutQuad }
    }

    // It breathes, and the light on its lip wanders, faster while it works. Both are so slow that 20 frames a second look smooth, at a third of the load.
    Timer {
        interval: 50
        repeat: true
        running: !root.peeking
        onTriggered: {
            root.clock += 0.05;
            root.flow = (root.flow + (["think", "work"].includes(root.mood) ? 0.022 : 0.004)) % 1;
        }
    }

    component Ear: Item {
        id: ear

        required property int side // -1 left, 1 right

        property real pose: ({ // 1 upright, -1 drooping
            listen: 0.75 + root.level * (side < 0 ? 0.5 : 0.3),
            think: side < 0 ? 0.8 : -0.6,
            work: 0.25,
            happy: 0.35,
            sad: -1,
            sleep: -0.5
        })[root.mood] ?? (root.attentive ? 0.6 : 0)
        property real twitch
        readonly property real up: pose + root.loudness * 0.5 - twitch
        property real out: root.peeking ? 0 : -side * root.gaze.x * 0.5 // the head turns under them

        function flick(): void {
            flicking.restart();
        }

        Behavior on pose { SpringAnimation { spring: 4.5; damping: 0.28; epsilon: 0.01 } }

        SequentialAnimation {
            id: flicking

            NumberAnimation { target: ear; property: "twitch"; to: 0.55; duration: 60; easing.type: Easing.OutQuad }
            NumberAnimation { target: ear; property: "twitch"; to: 0; duration: 420; easing.type: Easing.OutElastic }
        }
    }

    Ear { id: leftEar; side: -1 }
    Ear { id: rightEar; side: 1 }

    component Head: ShapePath {
        strokeWidth: -1
        PathSvg { path: root.outline }
    }

    component Jaw: ShapePath { // the head without its ears
        strokeWidth: -1
        PathSvg { path: "M 3.4 26 C 3.4 19 5.8 14.4 7.6 10.2 L 40.4 10.2 C 42.2 14.4 44.6 19 44.6 26 C 44.6 33.4 37.4 36 24 36 C 10.6 36 3.4 33.4 3.4 26 Z" }
    }

    component Light: RectangularShadow {
        property real strength: 1

        anchors.centerIn: parent
        radius: width / 2
        color: Qt.tint(Qt.hsla(root.accent.hslHue, 1, 0.7, 1), Qt.alpha(root.accent2, 0.25)) // a pale colour fades to grey on black
        opacity: root.peeking ? strength : 0

        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    component Eye: Item {
        id: eye

        required property int side

        readonly property size open: ({
            listen: Qt.size(7, 12),
            think: Qt.size(6, 9),
            work: Qt.size(6.2, 7)
        })[root.mood] ?? Qt.size(5.8, 10.6)
        property real openWidth: open.width
        property real openHeight: open.height
        property real shut: root.shut ? 1 : 0 // an eye closes to a line, and the line bends into a smile

        width: 12
        height: 14
        x: 18 + side * 6.7 + root.turn
        y: 16 + root.gaze.y * 2
        transform: Scale { origin.x: 6; xScale: -eye.side * (1 - 0.18 * Math.max(0, eye.side * root.gaze.x)) } // the far one is narrower

        Behavior on openWidth { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
        Behavior on openHeight { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
        Behavior on shut { NumberAnimation { duration: 300; easing.type: Easing.OutBack } }

        // Close around the eye and further out, but gone before the edge of the notch
        Light { width: eye.openWidth + 3 * eye.shut; height: oval.ry * 1.1; blur: 8 }
        Light { width: eye.openWidth + 3 * eye.shut; height: oval.ry * 2; blur: 6 }

        Shape {
            id: oval

            readonly property real ry: Math.max(1.2, eye.openHeight / 2 * root.lid * (1 - eye.shut / 0.35))

            anchors.fill: parent
            visible: eye.shut < 0.35
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: -1
                fillGradient: LinearGradient {
                    y1: 7 - oval.ry
                    y2: 7 + oval.ry
                    GradientStop { position: 0.35; color: root.eyes }
                    GradientStop { position: 1; color: Qt.tint(root.eyes, Qt.alpha(root.accent, 0.55)) }
                }
                PathAngleArc { centerX: 6; centerY: 7; radiusX: eye.openWidth / 2; radiusY: oval.ry; sweepAngle: 360 }
            }

            Light { width: 1.8; height: oval.ry; blur: 3; color: "white"; strength: root.eyes.hslLightness } // white hot, but not in the dark eyes of a light theme
        }

        Shape {
            anchors.fill: parent
            visible: !oval.visible
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: 2.4
                strokeColor: root.eyes
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg {
                    path: {
                        const b = (eye.shut - 0.35) / 0.65;
                        if (root.smile === "sad")
                            return `M 3.4 ${7 - 3.7 * b} L 8.8 7 L 3.4 ${7 + 3.7 * b}`;
                        if (root.smile === "sleep")
                            return `M ${3 - b} 7 Q 6 ${7 + 3.8 * b} ${9 + b} 7`;
                        return `M ${3 - 1.2 * b} ${7 + 2 * b} Q 6 ${7 - 4.4 * b} ${9 + 1.2 * b} ${7 + 2 * b}`;
                    }
                }
            }
        }
    }

    Item {
        id: body

        property real squash
        property real lift
        property real sway
        property real tilt: root.peeking ? 0 : (({ listen: 4, think: -5, sad: 3, sleep: 4 })[root.mood] ?? 0) + root.look.x * 3

        anchors.fill: parent
        transform: [
            Scale { origin.x: 24; origin.y: 39; xScale: 1 + body.squash * 0.7 - root.breath * 0.01; yScale: 1 - body.squash + root.breath * 0.02 },
            Rotation { origin.x: 24; origin.y: 34; angle: body.tilt },
            Translate { x: body.sway; y: -body.lift - root.loudness * 1.4 }
        ]

        Behavior on tilt { SpringAnimation { spring: 3; damping: 0.24; epsilon: 0.05 } }

        Item {
            anchors.fill: parent
            opacity: root.peeking ? 0 : 1

            Behavior on opacity { NumberAnimation { duration: 200 } }

            // Glowing lip under the head
            RectangularShadow {
                x: 8
                y: 30 + root.jaw
                width: 32
                height: 8
                radius: 4
                blur: 14
                color: Qt.tint(root.accent, Qt.alpha(root.accent2, 0.5))
                opacity: 0.5 + root.breath * 0.12 + Math.max(root.level, root.loudness) * 0.3
            }

            Shape {
                y: 3 + root.jaw
                preferredRendererType: Shape.CurveRenderer

                Jaw {
                    fillGradient: LinearGradient {
                        x1: 3 + root.flow * 84
                        x2: 45 + root.flow * 84
                        spread: ShapeGradient.ReflectSpread
                        GradientStop { position: 0; color: root.accent }
                        GradientStop { position: 1; color: root.accent2 }
                    }
                }
            }

            Item {
                id: throat

                anchors.fill: parent

                Shape {
                    y: root.jaw
                    visible: root.jaw > 0
                    preferredRendererType: Shape.CurveRenderer

                    Jaw {
                        fillGradient: LinearGradient {
                            y1: 22
                            y2: 36
                            GradientStop { position: 0; color: "#1c0716" }
                            GradientStop { position: 1; color: "#7a2450" }
                        }
                    }

                    // Tongue, pink whatever colour Nochi has
                    ShapePath {
                        strokeWidth: -1
                        fillColor: "#f4b2e2"
                        PathSvg { path: "M 14.5 35.2 C 15 30.6 19 28.8 24 28.8 C 29 28.8 33 30.6 33.5 35.2 C 30.5 35.8 27.4 36 24 36 C 20.6 36 17.5 35.8 14.5 35.2 Z" }
                    }
                }
            }

            // Glossy black head, with light from above on its edge so it stands out on the black notch
            Shape {
                preferredRendererType: Shape.CurveRenderer

                Head {
                    fillGradient: LinearGradient {
                        y2: 16
                        GradientStop { position: 0; color: "#8f8fa6" }
                        GradientStop { position: 1; color: "#14141b" }
                    }
                }
            }
            Shape {
                y: 0.5
                preferredRendererType: Shape.CurveRenderer

                Head {
                    fillGradient: LinearGradient {
                        y1: 1
                        y2: 36
                        GradientStop { position: 0; color: "#3d3d4c" }
                        GradientStop { position: 0.42; color: "#17171f" }
                        GradientStop { position: 1; color: "#050508" }
                    }
                }
            }
        }

        Eye { side: -1 }
        Eye { side: 1 }
    }
}
