//@ pragma ShellId nochi
import QtQuick
import Quickshell
import Quickshell.Wayland

// Nochi in a window of its own, for every desktop but caelestia, where it is part of the frame (caelestia.patch). ./nochi starts it.
// It hangs from the top of the screen, or from the bar that is there.
ShellRoot {
    FontLoader { source: Qt.resolvedUrl("fonts/Rubik.ttf") }
    FontLoader { source: Qt.resolvedUrl("fonts/MaterialSymbolsRounded.ttf") }

    PanelWindow {
        id: window

        // GNOME draws its bar over every window and does not say where it ends.
        // shortcut: takes all that is reserved for the top bar, read _NET_WORKAREA when somebody has a dock at the bottom
        readonly property int bar: /GNOME/.test(Quickshell.env("XDG_CURRENT_DESKTOP")) ? Math.max(0, notch.Screen.height - notch.Screen.desktopAvailableHeight) : 0

        anchors.top: true
        margins.top: bar
        exclusiveZone: 0 // below the bars, without pushing windows away
        implicitWidth: 600
        implicitHeight: 420
        color: "transparent"
        focusable: notch.keyboardFocus !== WlrKeyboardFocus.None
        mask: Region { item: body }

        Component.onCompleted: {
            if (WlrLayershell) { // not on X11
                WlrLayershell.namespace = "nochi";
                WlrLayershell.layer = Qt.binding(() => notch.resting ? WlrLayer.Top : WlrLayer.Overlay); // over a fullscreen window only with something to show
                WlrLayershell.keyboardFocus = Qt.binding(() => notch.keyboardFocus);
            }
        }

        Rectangle {
            id: body

            anchors.horizontalCenter: parent.horizontalCenter
            width: notch.width
            height: notch.height
            color: notch.colours.m3surface
            bottomLeftRadius: Math.min(24, height / 2)
            bottomRightRadius: bottomLeftRadius

            Notch {
                id: notch

                width: implicitWidth
                height: implicitHeight
                colours: ({
                    m3surface: "#101014",
                    m3onSurface: "#e6e1e9",
                    m3onSurfaceVariant: "#cac4d0",
                    m3surfaceContainerHighest: "#36343b",
                    m3outline: "#948f99",
                    m3primary: "#cfbdfe",
                    m3onPrimary: "#36275d",
                    m3primaryFixedDim: "#c4c0ff",
                    m3tertiaryFixedDim: "#f5b5e0",
                    m3inverseSurface: "#e6e1e9",
                    m3inverseOnSurface: "#322f35",
                    m3error: "#ffb4ab"
                })
            }
        }
    }
}
