import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Section {
    id: root
    title: "GitHub · " + Theme.githubUser
    visible: Theme.githubUser !== ""

    property var cells: []      // niveles 0..4, últimas 16 semanas
    property int total: 0       // contribuciones del último año
    property int repos: 0
    property int followers: 0

    function levelColor(l) {
        if (l <= 0) return Theme.barBg;
        const a = [0.35, 0.55, 0.8, 1.0][Math.min(l, 4) - 1];
        return Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, a);
    }

    Process {
        id: contrib
        command: ["curl", "-sf", "--max-time", "15",
                  "https://github-contributions-api.jogruber.de/v4/" + Theme.githubUser + "?y=last"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const all = JSON.parse(text).contributions;
                    root.total = all.reduce((a, c) => a + c.count, 0);
                    root.cells = all.slice(-112).map(c => Number(c.level));
                } catch (e) { console.warn("github:", e); }
            }
        }
    }
    Process {
        id: user
        command: ["curl", "-sf", "--max-time", "15", "https://api.github.com/users/" + Theme.githubUser]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const j = JSON.parse(text);
                    root.repos = j.public_repos;
                    root.followers = j.followers;
                } catch (e) { console.warn("github:", e); }
            }
        }
    }
    Timer {
        interval: 30 * 60 * 1000
        running: Theme.githubUser !== ""
        repeat: true
        triggeredOnStart: true
        onTriggered: { contrib.running = true; user.running = true; }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 18 * Theme.u

        Grid {
            rows: 7
            flow: Grid.TopToBottom
            spacing: 3 * Theme.u
            Repeater {
                model: root.cells
                delegate: Rectangle {
                    required property var modelData
                    width: 10 * Theme.u
                    height: 10 * Theme.u
                    radius: 2 * Theme.u
                    color: root.levelColor(modelData)
                }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2 * Theme.u
            Text {
                text: root.total
                color: Theme.accent
                renderType: Text.NativeRendering; font.family: Theme.fontDisplay
                font.pixelSize: Theme.px(26)
                font.weight: Font.Black
            }
            Text {
                text: "contrib. / año"
                color: Theme.textDim; renderType: Text.NativeRendering; font.family: Theme.fontUi; font.pixelSize: Theme.px(10)
            }
            Text {
                Layout.topMargin: 6 * Theme.u
                text: root.repos + " repos · " + root.followers + " seguidores"
                color: Theme.text; renderType: Text.NativeRendering; font.family: Theme.fontUi; font.pixelSize: Theme.px(11)
            }
        }
    }
}
