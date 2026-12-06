import QtQuick

// Barra de progreso estilo One UI 7: lo reproducido va ondulado (y la onda se mueve
// mientras suena), lo que falta va recto, con una bolita al final.
Canvas {
    id: c
    property real progress: 0          // 0..1
    property bool playing: false
    property real phase: 0
    property color fill: Theme.accent
    property color track: Theme.track
    signal seek(real frac)

    implicitHeight: 20 * Theme.u

    onProgressChanged: requestPaint()
    onPhaseChanged: requestPaint()
    onWidthChanged: requestPaint()

    NumberAnimation on phase {
        from: 0; to: Math.PI * 2
        duration: 1500
        loops: Animation.Infinite
        running: c.playing && c.visible
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const w = width, cy = height / 2, u = Theme.u;
        const lw = 4 * u, r = 7 * u, wl = 17 * u;
        const xe = r + (w - 2 * r) * Math.max(0, Math.min(1, progress));

        ctx.lineCap = "round"; ctx.lineJoin = "round"; ctx.lineWidth = lw;

        // lo que falta: línea recta
        ctx.strokeStyle = track;
        ctx.beginPath(); ctx.moveTo(xe, cy); ctx.lineTo(w - lw / 2, cy); ctx.stroke();

        // lo reproducido: onda
        ctx.strokeStyle = fill;
        ctx.beginPath();
        for (let x = lw / 2; x <= xe; x += 1.5) {
            const env = Math.min(1, (xe - x) / (14 * u)) * Math.min(1, x / (10 * u) + 0.35);
            const y = cy + 3.6 * u * env * Math.sin(2 * Math.PI * x / wl - phase);
            if (x === lw / 2) ctx.moveTo(x, y); else ctx.lineTo(x, y);
        }
        ctx.stroke();

        // bolita
        ctx.fillStyle = fill;
        ctx.beginPath(); ctx.arc(xe, cy, r, 0, Math.PI * 2); ctx.fill();
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => c.seek(Math.max(0, Math.min(1, mouse.x / width)))
    }
}
