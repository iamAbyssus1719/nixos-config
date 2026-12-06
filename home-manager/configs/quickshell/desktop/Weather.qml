import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Card {
    id: root
    title: "Clima"
    glyph: "sun"
    tint: Theme.yellow
    pill: Theme.weatherCity.split(",")[0]

    property string temp: "--"
    property string desc: ""
    property string feels: ""
    property string humidity: ""
    property var days: []

    Process {
        id: fetch
        command: ["curl", "-sf", "--max-time", "10",
                  "https://wttr.in/" + Theme.weatherCity + "?format=j1&lang=es"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const j = JSON.parse(text);
                    const c = j.current_condition[0];
                    root.temp = c.temp_C;
                    root.desc = (c.lang_es && c.lang_es.length) ? c.lang_es[0].value : c.weatherDesc[0].value;
                    root.feels = c.FeelsLikeC;
                    root.humidity = c.humidity;
                    root.days = j.weather.map(d => ({
                        label: Qt.locale("es_MX").toString(new Date(d.date + "T12:00:00"), "ddd"),
                        max: d.maxtempC
                    }));
                } catch (e) {
                    console.warn("clima:", e);
                }
            }
        }
    }
    Timer {
        interval: 15 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: fetch.running = true
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 14 * Theme.u

        Text {
            text: root.temp + "°"
            color: Theme.accent
            renderType: Text.NativeRendering; font.family: Theme.fontDisplay
            font.pixelSize: Theme.px(62)
            font.weight: Font.Black
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2 * Theme.u
            Text {
                Layout.fillWidth: true
                text: root.desc
                elide: Text.ElideRight
                color: Theme.text
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(14)
                font.weight: Font.ExtraBold
            }
            Text {
                Layout.fillWidth: true
                text: "Sensación " + root.feels + "° · Humedad " + root.humidity + "%"
                elide: Text.ElideRight
                color: Theme.textDim
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(11)
                font.weight: Font.DemiBold
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8 * Theme.u
        Repeater {
            model: root.days
            delegate: Rectangle {
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: 32 * Theme.u
                radius: height / 2
                color: Theme.chip
                Text {
                    anchors { left: parent.left; leftMargin: 14 * Theme.u; verticalCenter: parent.verticalCenter }
                    text: modelData.label
                    color: Theme.textDim
                    renderType: Text.NativeRendering; font.family: Theme.fontUi
                    font.pixelSize: Theme.px(11); font.weight: Font.Bold
                }
                Text {
                    anchors { right: parent.right; rightMargin: 14 * Theme.u; verticalCenter: parent.verticalCenter }
                    text: modelData.max + "°"
                    color: Theme.text
                    renderType: Text.NativeRendering; font.family: Theme.fontUi
                    font.pixelSize: Theme.px(13); font.weight: Font.Black
                }
            }
        }
    }
}
