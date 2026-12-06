import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Mpris

// Tarjeta del reproductor: letra sincronizada, barra ondulada, portada y controles.
Card {
    id: root
    title: "En reproducción"
    glyph: "note"
    tint: Theme.blue

    // Prefiere el reproductor que esté sonando; si no, el primero.
    readonly property var player: {
        const ps = Mpris.players.values;
        return ps.find(p => p.isPlaying) || ps[0] || null;
    }
    visible: player !== null

    function fmt(s) {
        s = Math.max(0, Math.floor(s || 0));
        const m = Math.floor(s / 60), r = s % 60;
        return m + ":" + (r < 10 ? "0" : "") + r;
    }

    // La posición no se actualiza sola en Mpris: hay que empujarla.
    Timer {
        interval: 500
        repeat: true
        running: root.player !== null && root.player.isPlaying
        onTriggered: root.player.positionChanged()
    }

    Lyrics { Layout.fillWidth: true }

    // Progreso
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        WaveBar {
            Layout.fillWidth: true
            Layout.preferredHeight: 20 * Theme.u
            playing: root.player !== null && root.player.isPlaying
            progress: root.player && root.player.length > 0
                      ? Math.min(1, root.player.position / root.player.length) : 0
            onSeek: frac => {
                if (root.player && root.player.canSeek && root.player.length > 0)
                    root.player.position = frac * root.player.length;
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: root.fmt(root.player ? root.player.position : 0)
                color: Theme.textDim
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(10); font.weight: Font.Bold
            }
            Item { Layout.fillWidth: true }
            Text {
                text: root.fmt(root.player ? root.player.length : 0)
                color: Theme.textDim
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(10); font.weight: Font.Bold
            }
        }
    }

    // Portada + título + controles
    RowLayout {
        Layout.fillWidth: true
        spacing: 14 * Theme.u

        Item {
            Layout.preferredWidth: 60 * Theme.u
            Layout.preferredHeight: 60 * Theme.u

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
                Rectangle { anchors.fill: parent; radius: 16 * Theme.u }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2 * Theme.u
            Text {
                Layout.fillWidth: true
                text: root.player ? root.player.trackTitle : ""
                elide: Text.ElideRight
                color: Theme.text
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(14)
                font.weight: Font.ExtraBold
            }
            Text {
                Layout.fillWidth: true
                text: root.player ? root.player.trackArtist : ""
                elide: Text.ElideRight
                color: Theme.textDim
                renderType: Text.NativeRendering; font.family: Theme.fontUi
                font.pixelSize: Theme.px(11)
                font.weight: Font.DemiBold
            }
        }

        RowLayout {
            spacing: 6 * Theme.u
            MediaBtn { kind: "prev"; onClicked: root.player.previous() }
            MediaBtn {
                filled: true
                kind: root.player && root.player.isPlaying ? "pause" : "play"
                onClicked: root.player.togglePlaying()
            }
            MediaBtn { kind: "next"; onClicked: root.player.next() }
        }
    }
}
