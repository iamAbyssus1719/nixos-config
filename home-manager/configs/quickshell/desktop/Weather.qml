import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Section {
    id: root
    title: "Clima"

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
            font.pixelSize: Theme.px(54)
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
                font.pixelSize: Theme.px(13)
                font.weight: Font.DemiBold
            }
            Text {
                Layout.fillWidth: true
                text: "Sensación " + root.feels + "° · Humedad " + root.humidity + "%"
                elide: Text.ElideRight
                color: Theme.textDim
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(11)
            }
        }
    }

    RowLayout {
        spacing: 22 * Theme.u
        Repeater {
            model: root.days
            delegate: ColumnLayout {
                required property var modelData
                spacing: 0
                Text {
                    text: modelData.label
                    color: Theme.textDim
                    renderType: Text.NativeRendering; font.family: Theme.fontUi
                    font.pixelSize: Theme.px(10)
                }
                Text {
                    text: modelData.max + "°"
                    color: Theme.text
                    renderType: Text.NativeRendering; font.family: Theme.fontUi
                    font.pixelSize: Theme.px(13)
                    font.weight: Font.Bold
                }
            }
        }
    }
}
