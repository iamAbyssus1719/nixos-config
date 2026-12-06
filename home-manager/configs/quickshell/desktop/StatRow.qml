import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property string label: ""
    property real value: 0
    property string valueText: ""
    property color barColor: Theme.green

    Layout.fillWidth: true
    spacing: 12 * Theme.u

    Text {
        Layout.preferredWidth: 52 * Theme.u
        text: root.label
        color: Theme.textDim
        renderType: Text.NativeRendering; font.family: Theme.fontUi
        font.pixelSize: Theme.px(12)
        font.weight: Font.Bold
    }
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 8 * Theme.u
        radius: height / 2
        color: Theme.barBg
        Rectangle {
            width: Math.max(parent.height, parent.width * Math.max(0, Math.min(1, root.value)))
            height: parent.height
            radius: height / 2
            color: root.barColor
            Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
        }
    }
    Text {
        Layout.preferredWidth: 96 * Theme.u
        horizontalAlignment: Text.AlignRight
        text: root.valueText
        color: Theme.text
        renderType: Text.NativeRendering; font.family: Theme.fontUi
        font.pixelSize: Theme.px(12)
        font.weight: Font.Bold
    }
}
