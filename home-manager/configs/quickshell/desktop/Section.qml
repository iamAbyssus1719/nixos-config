import QtQuick
import QtQuick.Layouts

// Bloque con título en versalitas y línea fina, como en la referencia.
ColumnLayout {
    id: root
    property string title: ""
    default property alias content: body.data
    spacing: 10 * Theme.u

    Text {
        text: root.title.toUpperCase()
        color: Theme.textDim
        renderType: Text.NativeRendering; font.family: Theme.fontUi
        font.pixelSize: Theme.px(11)
        font.weight: Font.Bold
        font.letterSpacing: 1.5 * Theme.u
    }
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: Theme.line
    }
    ColumnLayout {
        id: body
        Layout.fillWidth: true
        spacing: 8 * Theme.u
    }
}
