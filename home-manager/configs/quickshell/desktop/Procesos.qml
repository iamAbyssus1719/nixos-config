import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Los 5 procesos que más CPU usan (top, segunda muestra para que sea instantáneo).
Card {
    id: root
    title: "Procesos"
    glyph: "proc"
    tint: Theme.purple
    pill: "top CPU"

    property var rows: []

    readonly property string script:
        "top -b -n 2 -d 1 -o %CPU | awk -v n=$(nproc) " +
        "'/^top -/{t++} t==2 && $1 ~ /^[0-9]+$/ {printf \"%s|%.1f|%s\\n\", $12, $9/n, $10; if (++c==5) exit}'"

    Process {
        id: proc
        command: ["sh", "-c", root.script]
        stdout: StdioCollector {
            onStreamFinished: {
                root.rows = text.trim().split("\n").filter(l => l !== "").map(l => {
                    const p = l.split("|");
                    return { name: p[0], cpu: Number(p[1]), mem: Number(p[2]) };
                });
            }
        }
    }
    Timer {
        interval: 5000
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: { if (!proc.running) proc.running = true; }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10 * Theme.u
        Text {
            Layout.fillWidth: true
            text: "Proceso"
            color: Theme.textDim; renderType: Text.NativeRendering; font.family: Theme.fontUi
            font.pixelSize: Theme.px(10.5); font.weight: Font.Bold
        }
        Text {
            Layout.preferredWidth: 46 * Theme.u
            horizontalAlignment: Text.AlignRight
            text: "CPU"
            color: Theme.textDim; renderType: Text.NativeRendering; font.family: Theme.fontUi
            font.pixelSize: Theme.px(10.5); font.weight: Font.Bold
        }
        Text {
            Layout.preferredWidth: 46 * Theme.u
            horizontalAlignment: Text.AlignRight
            text: "RAM"
            color: Theme.textDim; renderType: Text.NativeRendering; font.family: Theme.fontUi
            font.pixelSize: Theme.px(10.5); font.weight: Font.Bold
        }
    }

    Repeater {
        model: root.rows
        delegate: RowLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: 10 * Theme.u

            Text {
                Layout.fillWidth: true
                text: modelData.name
                elide: Text.ElideRight
                color: Theme.text; renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(12.5); font.weight: Font.Bold
            }
            Rectangle {
                Layout.preferredWidth: 46 * Theme.u
                Layout.preferredHeight: 6 * Theme.u
                radius: height / 2
                color: Theme.barBg
                Rectangle {
                    width: Math.max(parent.height, parent.width * Math.min(1, modelData.cpu / 100))
                    height: parent.height
                    radius: height / 2
                    color: Theme.purple
                }
            }
            Text {
                Layout.preferredWidth: 46 * Theme.u
                horizontalAlignment: Text.AlignRight
                text: modelData.cpu.toFixed(0) + " %"
                color: Theme.text; renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(12); font.weight: Font.Bold
            }
            Text {
                Layout.preferredWidth: 46 * Theme.u
                horizontalAlignment: Text.AlignRight
                text: modelData.mem.toFixed(0) + " %"
                color: Theme.textDim; renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(12); font.weight: Font.Bold
            }
        }
    }
}
