import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Mpris

Section {
    id: root
    title: "En reproducción"

    // Prefiere el reproductor que esté sonando; si no, el primero.
    readonly property var player: {
        const ps = Mpris.players.values;
        return ps.find(p => p.isPlaying) || ps[0] || null;
    }
    visible: player !== null

    // La posición no se actualiza sola en Mpris: hay que empujarla.
    Timer {
        interval: 500
        repeat: true
        running: root.player !== null && root.player.isPlaying
        onTriggered: root.player.positionChanged()
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 14 * Theme.u

        Item {
            Layout.preferredWidth: 56 * Theme.u
            Layout.preferredHeight: 56 * Theme.u

            Image {
                id: cover
                anchors.fill: parent
                source: root.player ? root.player.trackArtUrl : ""
                fillMode: Image.PreserveAspectCrop
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: mask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1.0
                }
            }
            Item {
                id: mask
                anchors.fill: parent
                visible: false
                layer.enabled: true
                Rectangle { anchors.fill: parent; radius: width / 2 }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3 * Theme.u

            Text {
                Layout.fillWidth: true
                text: root.player ? root.player.trackTitle : ""
                elide: Text.ElideRight
                color: Theme.text
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(14)
                font.weight: Font.DemiBold
            }
            Text {
                Layout.fillWidth: true
                text: root.player ? root.player.trackArtist : ""
                elide: Text.ElideRight
                color: Theme.textDim
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(11)
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 2 * Theme.u
                color: Theme.barBg
                Rectangle {
                    height: parent.height
                    width: parent.width * (root.player && root.player.length > 0
                           ? Math.min(1, root.player.position / root.player.length) : 0)
                    color: Theme.text
                }
            }
            RowLayout {
                spacing: 18 * Theme.u
                Ctl { text: "⏮"; onClicked: root.player.previous() }
                Ctl { text: root.player && root.player.isPlaying ? "⏸" : "▶"; onClicked: root.player.togglePlaying() }
                Ctl { text: "⏭"; onClicked: root.player.next() }
            }
        }
    }
}
