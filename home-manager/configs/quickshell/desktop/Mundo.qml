import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Reloj mundial: ciudades y zonas en Theme.worldClocks.
Card {
    id: root
    title: "Mundo"
    glyph: "globe"
    tint: Theme.blue

    property var times: []

    readonly property string script:
        "for z in " + Theme.worldClocks.map(c => c.tz).join(" ") + "; do TZ=$z date +%H:%M; done"

    Process {
        id: proc
        command: ["sh", "-c", root.script]
        stdout: StdioCollector {
            onStreamFinished: root.times = text.trim().split("\n")
        }
    }
    Timer {
        interval: 20 * 1000
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }

    Repeater {
        model: Theme.worldClocks
        delegate: Rectangle {
            required property var modelData
            required property int index
            Layout.fillWidth: true
            Layout.preferredHeight: 30 * Theme.u
            radius: height / 2
            color: Theme.chip

            Text {
                anchors { left: parent.left; leftMargin: 14 * Theme.u; verticalCenter: parent.verticalCenter }
                text: modelData.name
                color: Theme.textDim; renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(12); font.weight: Font.Bold
            }
            Text {
                anchors { right: parent.right; rightMargin: 14 * Theme.u; verticalCenter: parent.verticalCenter }
                text: root.times[index] ?? "--:--"
                color: Theme.accent; renderType: Text.NativeRendering; font.family: Theme.fontDisplay
                font.pixelSize: Theme.px(15); font.weight: Font.Black
            }
        }
    }
}
