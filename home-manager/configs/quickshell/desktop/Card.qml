import QtQuick
import QtQuick.Layouts

// Tarjeta estilo One UI: esquinas grandes, fondo oscuro translúcido, encabezado con
// ícono en círculo, título y una pastilla opcional a la derecha.
Rectangle {
    id: root
    property string title: ""
    property string glyph: ""
    property color tint: Theme.accent
    property string pill: ""
    default property alias content: body.data
    readonly property real pad: 24 * Theme.u

    implicitHeight: col.implicitHeight + pad * 2
    radius: 26 * Theme.u
    color: Theme.card
    border.width: 1
    border.color: Theme.cardBorder

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: root.pad }
        spacing: 14 * Theme.u

        RowLayout {
            Layout.fillWidth: true
            spacing: 8 * Theme.u

            Chip { glyph: root.glyph; tint: root.tint }
            Text {
                Layout.fillWidth: true
                text: root.title
                elide: Text.ElideRight
                color: Theme.text
                renderType: Text.NativeRendering; font.family: Theme.fontDisplay
                font.pixelSize: Theme.px(14)
                font.weight: Font.ExtraBold
            }
            Rectangle {
                visible: root.pill !== ""
                Layout.preferredHeight: 24 * Theme.u
                Layout.preferredWidth: pillText.implicitWidth + 22 * Theme.u
                radius: height / 2
                color: Theme.chip
                Text {
                    id: pillText
                    anchors.centerIn: parent
                    text: root.pill
                    color: Theme.textDim
                    renderType: Text.NativeRendering; font.family: Theme.fontUi
                    font.pixelSize: Theme.px(11)
                    font.weight: Font.Bold
                }
            }
        }
        ColumnLayout {
            id: body
            Layout.fillWidth: true
            spacing: 10 * Theme.u
        }
    }
}
