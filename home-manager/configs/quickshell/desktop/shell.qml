import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Estilo One UI + Gruvbox sobre wave.png (ola retro, círculo centrado).
// Reparto por monitor (ver Theme.qml para los prefijos de nombre):
//  - Un solo monitor  -> LayoutSingle:   clima, GitHub, frase, hora | sistema, música
//  - HDMI (centro)    -> LayoutCenter:   clima, frase, hora | calendario, música
//  - DP (vertical)    -> LayoutVertical: sistema, procesos, cielo
//  - eDP (laptop)     -> LayoutLaptop:   GitHub, tareas, reloj mundial
// Si falta un monitor secundario, sus widgets pasan al otro secundario.
ShellRoot {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            readonly property string role: Theme.roleOf(modelData.name)

            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            // Bottom: encima del fondo (swww) y debajo de tus ventanas.
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "desktop-widgets"
            anchors { top: true; bottom: true; left: true; right: true }

            Component { id: single;   LayoutSingle {} }
            Component { id: center;   LayoutCenter {} }
            Component { id: vertical; LayoutVertical {} }
            Component { id: laptop;   LayoutLaptop {} }

            Loader {
                anchors.fill: parent
                sourceComponent: win.role === "single" ? single
                               : win.role === "center" ? center
                               : win.role === "vertical" ? vertical
                               : laptop
            }
        }
    }
}
