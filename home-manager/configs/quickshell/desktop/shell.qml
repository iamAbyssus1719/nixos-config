import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

ShellRoot {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData
            visible: Theme.screenName === "" || modelData.name === Theme.screenName

            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            // Bottom: encima del fondo (swww) y debajo de tus ventanas.
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "desktop-widgets"
            anchors { top: true; bottom: true; left: true; right: true }

            // Centro: fecha + hora
            Clock {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 15 * Theme.u
            }

            // Izquierda: clima, pendientes, música
            ColumnLayout {
                anchors { left: parent.left; top: parent.top; bottom: parent.bottom
                          leftMargin: 64 * Theme.u; topMargin: 56 * Theme.u; bottomMargin: 56 * Theme.u }
                width: 340 * Theme.u
                spacing: 52 * Theme.u

                Weather { Layout.fillWidth: true }
                Todo { Layout.fillWidth: true }
                Item { Layout.fillHeight: true }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 14 * Theme.u
                    Lyrics { Layout.fillWidth: true }
                    NowPlaying { Layout.fillWidth: true }
                }
            }

            // Derecha: agenda, sistema, GitHub
            ColumnLayout {
                anchors { right: parent.right; top: parent.top; bottom: parent.bottom
                          rightMargin: 64 * Theme.u; topMargin: 56 * Theme.u; bottomMargin: 56 * Theme.u }
                width: 380 * Theme.u
                spacing: 56 * Theme.u

                Agenda { Layout.fillWidth: true }
                SystemStats { Layout.fillWidth: true }
                Item { Layout.fillHeight: true }
                Github { Layout.fillWidth: true }
            }
        }
    }
}
