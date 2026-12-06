import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Luna dibujada con su fase real + amanecer y atardecer (wttr.in, sin API key).
Card {
    id: root
    title: "Cielo"
    glyph: "moon"
    tint: Theme.yellow
    pill: moonName !== "" ? Math.round(illum * 100) + " %" : ""

    property string sunrise: "--:--"
    property string sunset: "--:--"
    property string moonName: ""
    property real illum: 0          // 0..1
    property bool waxing: true

    readonly property var phases: ({
        "New Moon": "Luna nueva", "Waxing Crescent": "Luna creciente",
        "First Quarter": "Cuarto creciente", "Waxing Gibbous": "Gibosa creciente",
        "Full Moon": "Luna llena", "Waning Gibbous": "Gibosa menguante",
        "Last Quarter": "Cuarto menguante", "Third Quarter": "Cuarto menguante",
        "Waning Crescent": "Luna menguante"
    })

    function to24(s) {
        const m = /(\d+):(\d+)\s*(AM|PM)/i.exec(s || "");
        if (!m) return s || "--:--";
        let h = Number(m[1]) % 12;
        if (m[3].toUpperCase() === "PM") h += 12;
        return (h < 10 ? "0" : "") + h + ":" + m[2];
    }

    onIllumChanged: moon.requestPaint()
    onWaxingChanged: moon.requestPaint()

    Process {
        id: fetch
        command: ["curl", "-sf", "--max-time", "10",
                  "https://wttr.in/" + Theme.weatherCity + "?format=j1"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const a = JSON.parse(text).weather[0].astronomy[0];
                    root.sunrise = root.to24(a.sunrise);
                    root.sunset = root.to24(a.sunset);
                    root.moonName = root.phases[a.moon_phase] || a.moon_phase;
                    root.waxing = !/Waning|Last|Third/.test(a.moon_phase);
                    root.illum = Number(a.moon_illumination) / 100;
                } catch (e) { console.warn("cielo:", e); }
            }
        }
    }
    Timer {
        interval: 60 * 60 * 1000
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: fetch.running = true
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 20 * Theme.u

        // Luna: disco oscuro + parte iluminada (media circunferencia + terminador elíptico)
        Canvas {
            id: moon
            Layout.preferredWidth: 70 * Theme.u
            Layout.preferredHeight: 70 * Theme.u
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const w = width, c = w / 2, r = c - 2;
                ctx.fillStyle = Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.14);
                ctx.beginPath(); ctx.arc(c, c, r, 0, Math.PI * 2); ctx.fill();

                const k = 1 - 2 * root.illum;          // 1 = nueva, -1 = llena
                ctx.save();
                if (!root.waxing) { ctx.translate(w, 0); ctx.scale(-1, 1); }
                ctx.fillStyle = Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.95);
                ctx.beginPath();
                ctx.arc(c, c, r, -Math.PI / 2, Math.PI / 2, false);      // borde derecho
                for (let i = 0; i <= 48; i++) {                         // terminador, de abajo a arriba
                    const t = Math.PI / 2 - Math.PI * i / 48;
                    ctx.lineTo(c + k * r * Math.cos(t), c + r * Math.sin(t));
                }
                ctx.closePath(); ctx.fill();
                ctx.restore();
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6 * Theme.u

            Text {
                text: root.moonName
                color: Theme.text
                renderType: Text.NativeRendering; font.family: Theme.fontDisplay
                font.pixelSize: Theme.px(20)
                font.weight: Font.Black
            }
            Repeater {
                model: [
                    { label: "Amanecer", time: root.sunrise },
                    { label: "Atardecer", time: root.sunset }
                ]
                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 22 * Theme.u
                    radius: height / 2
                    color: Theme.chip
                    Text {
                        anchors { left: parent.left; leftMargin: 12 * Theme.u; verticalCenter: parent.verticalCenter }
                        text: modelData.label
                        color: Theme.textDim
                        renderType: Text.NativeRendering; font.family: Theme.fontUi
                        font.pixelSize: Theme.px(10.5); font.weight: Font.Bold
                    }
                    Text {
                        anchors { right: parent.right; rightMargin: 12 * Theme.u; verticalCenter: parent.verticalCenter }
                        text: modelData.time
                        color: Theme.accent
                        renderType: Text.NativeRendering; font.family: Theme.fontUi
                        font.pixelSize: Theme.px(12); font.weight: Font.Black
                    }
                }
            }
        }
    }
}
