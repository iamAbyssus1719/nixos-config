import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Lee todo.txt (una tarea por línea): "[ ] texto" o "[x] texto". Se recarga solo al guardar.
Section {
    id: root
    title: "Pendientes"
    property var items: []

    FileView {
        path: Quickshell.shellPath("todo.txt")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.items = text().split("\n")
            .filter(l => l.trim() !== "")
            .map(l => ({ done: /^\[x\]/i.test(l.trim()), label: l.trim().replace(/^\[[ xX]\]\s*/, "") }))
    }

    Repeater {
        model: root.items
        delegate: RowLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: 10 * Theme.u

            Rectangle {
                Layout.preferredWidth: 10 * Theme.u
                Layout.preferredHeight: 10 * Theme.u
                radius: width / 2
                color: modelData.done ? Theme.accent : "transparent"
                border.width: 1
                border.color: modelData.done ? Theme.accent : Theme.textDim
            }
            Text {
                Layout.fillWidth: true
                text: modelData.label
                elide: Text.ElideRight
                color: modelData.done ? Theme.textDim : Theme.text
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(12)
                font.strikeout: modelData.done
            }
        }
    }
}
