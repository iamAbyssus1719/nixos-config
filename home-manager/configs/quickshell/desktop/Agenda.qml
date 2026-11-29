import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Lee agenda.txt, formato: hora|título|cuándo   (ej. 19:30|Clase de redes|Hoy)
Section {
    id: root
    title: "Agenda"
    property var items: []

    FileView {
        path: Quickshell.shellPath("agenda.txt")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.items = text().split("\n")
            .filter(l => l.trim() !== "" && !l.trim().startsWith("#"))
            .map(l => {
                const p = l.split("|");
                return { time: (p[0] || "").trim(), title: (p[1] || "").trim(), when: (p[2] || "").trim() };
            })
    }

    Repeater {
        model: root.items
        delegate: RowLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: 14 * Theme.u

            Text {
                Layout.preferredWidth: 44 * Theme.u
                text: modelData.time
                color: Theme.text
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(12)
                font.weight: Font.Bold
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Text {
                    Layout.fillWidth: true
                    text: modelData.title
                    elide: Text.ElideRight
                    color: Theme.text
                    renderType: Text.NativeRendering; font.family: Theme.fontUi
                    font.pixelSize: Theme.px(12)
                }
                Text {
                    text: modelData.when
                    color: Theme.textDim
                    renderType: Text.NativeRendering; font.family: Theme.fontUi
                    font.pixelSize: Theme.px(10)
                }
            }
        }
    }
}
