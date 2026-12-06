import QtQuick

// Círculo de color con un ícono sencillo dibujado (sun, git, sys, moon, quote, note).
Item {
    id: root
    property string glyph: ""
    property color tint: Theme.accent
    implicitWidth: 30 * Theme.u
    implicitHeight: 30 * Theme.u

    onGlyphChanged: cv.requestPaint()
    onTintChanged: cv.requestPaint()

    Canvas {
        id: cv
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.scale(width / 30, height / 30);
            const t = root.tint, TAU = Math.PI * 2;
            ctx.fillStyle = Qt.rgba(t.r, t.g, t.b, 0.24);
            ctx.beginPath(); ctx.arc(15, 15, 15, 0, TAU); ctx.fill();
            ctx.fillStyle = t; ctx.strokeStyle = t; ctx.lineWidth = 1.7; ctx.lineCap = "round";

            if (root.glyph === "sun") {
                ctx.beginPath(); ctx.arc(15, 15, 4.6, 0, TAU); ctx.fill();
                for (let k = 0; k < 8; k++) {
                    const a = k * Math.PI / 4;
                    ctx.beginPath();
                    ctx.moveTo(15 + 7.2 * Math.cos(a), 15 + 7.2 * Math.sin(a));
                    ctx.lineTo(15 + 9.8 * Math.cos(a), 15 + 9.8 * Math.sin(a));
                    ctx.stroke();
                }
            } else if (root.glyph === "git") {
                const pts = [[11, 10], [11, 20], [19, 15]];
                for (let i = 0; i < 3; i++) { ctx.beginPath(); ctx.arc(pts[i][0], pts[i][1], 2.7, 0, TAU); ctx.stroke(); }
                ctx.beginPath(); ctx.moveTo(11, 12.7); ctx.lineTo(11, 17.3); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(11, 16.5); ctx.lineTo(16.4, 15.2); ctx.stroke();
            } else if (root.glyph === "sys") {
                ctx.strokeRect(9, 9, 12, 12);
                ctx.fillRect(12.5, 12.5, 5, 5);
            } else if (root.glyph === "moon") {
                ctx.beginPath(); ctx.arc(15, 15, 6, 0, TAU); ctx.stroke();
                ctx.beginPath(); ctx.arc(15, 15, 6, -Math.PI / 2, Math.PI / 2, false); ctx.closePath(); ctx.fill();
            } else if (root.glyph === "quote") {
                ctx.font = "bold 24px Nunito";
                ctx.textAlign = "center"; ctx.textBaseline = "middle";
                ctx.fillText("\u201C", 15, 19);
            } else if (root.glyph === "cal") {
                ctx.strokeRect(9, 10.5, 12, 11);
                ctx.beginPath(); ctx.moveTo(9, 14.5); ctx.lineTo(21, 14.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(12.5, 8.5); ctx.lineTo(12.5, 11.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(17.5, 8.5); ctx.lineTo(17.5, 11.5); ctx.stroke();
            } else if (root.glyph === "proc") {
                ctx.fillRect(9, 16, 3, 5); ctx.fillRect(13.5, 12, 3, 9); ctx.fillRect(18, 9, 3, 12);
            } else if (root.glyph === "task") {
                ctx.beginPath(); ctx.moveTo(10, 15.5); ctx.lineTo(13.5, 19); ctx.lineTo(20.5, 11); ctx.stroke();
            } else if (root.glyph === "globe") {
                ctx.beginPath(); ctx.arc(15, 15, 6, 0, TAU); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(9, 15); ctx.lineTo(21, 15); ctx.stroke();
                ctx.beginPath(); ctx.ellipse(12.5, 9, 5, 12); ctx.stroke();
            } else if (root.glyph === "note") {
                ctx.beginPath(); ctx.arc(12, 19.5, 3, 0, TAU); ctx.fill();
                ctx.beginPath(); ctx.moveTo(14.8, 19); ctx.lineTo(14.8, 9.5); ctx.lineTo(20.5, 12); ctx.stroke();
            }
        }
    }
}
