import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Lista de tareas leída de tareas.txt (una por línea):
//   [ ] pendiente      [x] hecha      texto suelto = pendiente      # comentario
Card {
    id: root
    title: "Tareas"
    glyph: "task"
    tint: Theme.green
    pill: items.length > 0 ? doneCount + "/" + items.length : ""

    property var items: []
    readonly property int doneCount: items.filter(i => i.done).length
    readonly property int maxItems: 7

    function parse(out) {
        const q = [];
        const rows = out.split("\n");
        for (let i = 0; i < rows.length; i++) {
            const r = rows[i].trim();
            if (r === "" || r[0] === "#") continue;
            const m = /^(?:[-*]\s*)?(?:\[( |x|X)\]\s*)?(.*)$/.exec(r);
            if (!m || m[2] === "") continue;
            q.push({ text: m[2], done: m[1] === "x" || m[1] === "X" });
        }
        items = q;
    }

    Process {
        id: proc
        command: ["sh", "-c", "cat \"" + Theme.tasksFile + "\" 2>/dev/null"]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }
    Timer {
        interval: 30 * 1000
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }

    Text {
        visible: root.items.length === 0
        Layout.fillWidth: true
        text: "Agrega tareas en\n" + Theme.tasksFile
        wrapMode: Text.WordWrap
        color: Theme.textDim; renderType: Text.NativeRendering; font.family: Theme.fontUi
        font.pixelSize: Theme.px(11)
    }

    Repeater {
        model: root.items.slice(0, root.maxItems)
        delegate: RowLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: 10 * Theme.u

            Rectangle {
                Layout.preferredWidth: 16 * Theme.u
                Layout.preferredHeight: 16 * Theme.u
                radius: 6 * Theme.u
                color: modelData.done ? Theme.green : "transparent"
                border.width: modelData.done ? 0 : Math.max(1, 1.6 * Theme.u)
                border.color: Theme.textDim
                Text {
                    anchors.centerIn: parent
                    visible: modelData.done
                    text: "✓"
                    color: Theme.bg
                    font.pixelSize: Theme.px(11); font.weight: Font.Black
                }
            }
            Text {
                Layout.fillWidth: true
                text: modelData.text
                elide: Text.ElideRight
                color: modelData.done ? Theme.textDim : Theme.text
                font.strikeout: modelData.done
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(13); font.weight: Font.Bold
            }
        }
    }
}
