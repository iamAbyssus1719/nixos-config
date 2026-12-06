import QtQuick

// Botón de reproductor dibujado (prev, next, play, pause). "filled" = círculo verde.
Item {
    id: root
    property string kind: "play"
    property bool filled: false
    signal clicked()

    implicitWidth: (filled ? 40 : 28) * Theme.u
    implicitHeight: implicitWidth
    opacity: ma.containsMouse ? 1 : 0.85

    onKindChanged: cv.requestPaint()

    Canvas {
        id: cv
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.scale(width / 40, height / 40);
            if (root.filled) {
                ctx.fillStyle = Theme.accent;
                ctx.beginPath(); ctx.arc(20, 20, 20, 0, Math.PI * 2); ctx.fill();
            }
            ctx.fillStyle = root.filled ? Theme.bg : Theme.text;
            if (root.kind === "play") {
                ctx.beginPath(); ctx.moveTo(15, 11); ctx.lineTo(15, 29); ctx.lineTo(29, 20); ctx.closePath(); ctx.fill();
            } else if (root.kind === "pause") {
                ctx.fillRect(14, 11, 4.5, 18); ctx.fillRect(21.5, 11, 4.5, 18);
            } else if (root.kind === "prev") {
                ctx.fillRect(10, 11, 3, 18);
                ctx.beginPath(); ctx.moveTo(29, 11); ctx.lineTo(29, 29); ctx.lineTo(15, 20); ctx.closePath(); ctx.fill();
            } else if (root.kind === "next") {
                ctx.fillRect(27, 11, 3, 18);
                ctx.beginPath(); ctx.moveTo(11, 11); ctx.lineTo(11, 29); ctx.lineTo(25, 20); ctx.closePath(); ctx.fill();
            }
        }
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
