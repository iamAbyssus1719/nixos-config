import QtQuick

Text {
    id: root
    signal clicked()

    color: Theme.text
    renderType: Text.NativeRendering; font.family: Theme.fontUi
    font.pixelSize: Theme.px(15)
    opacity: ma.containsMouse ? 1 : 0.7

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
