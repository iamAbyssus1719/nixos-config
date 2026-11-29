import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

// Letra sincronizada desde LRCLIB (lrclib.net). Se oculta si no hay letra para la canción.
ColumnLayout {
    id: root
    spacing: 5 * Theme.u

    readonly property var player: {
        const ps = Mpris.players.values;
        return ps.find(p => p.isPlaying) || ps[0] || null;
    }
    readonly property string trackKey: player ? player.trackArtist + " | " + player.trackTitle : ""

    property var lines: []          // [{ t: segundos, text: "..." }]
    property var cache: ({})
    property string fetchKey: ""
    property real curY: 0           // posición Y de la línea actual dentro del carril
    property bool resetting: false  // evita animar el salto al cambiar de canción
    onLinesChanged: { resetting = true; curY = 0; Qt.callLater(() => root.resetting = false); }
    visible: lines.length > 0 && player !== null

    // Línea actual según la posición del reproductor
    readonly property int idx: {
        if (!player || lines.length === 0) return -1;
        const p = player.position + 0.15;
        let i = -1;
        for (let k = 0; k < lines.length; k++) {
            if (lines[k].t <= p) i = k; else break;
        }
        return i;
    }

    function parseLrc(s) {
        const out = [];
        const rows = s.split("\n");
        for (let r = 0; r < rows.length; r++) {
            const raw = rows[r];
            const re = /\[(\d+):(\d+(?:\.\d+)?)\]/g;
            const stamps = [];
            let m;
            while ((m = re.exec(raw)) !== null) stamps.push(Number(m[1]) * 60 + Number(m[2]));
            if (stamps.length === 0) continue;
            const text = raw.replace(/\[[^\]]*\]/g, "").trim();
            for (let i = 0; i < stamps.length; i++) out.push({ t: stamps[i], text: text || "♪" });
        }
        out.sort((a, b) => a.t - b.t);
        return out;
    }

    function finish(l) {
        cache[fetchKey] = l;
        if (fetchKey === trackKey) lines = l;
    }

    onTrackKeyChanged: { lines = []; debounce.restart(); }
    Component.onCompleted: debounce.restart()

    // Espera un poco: al cambiar de canción la duración llega con retraso.
    Timer {
        id: debounce
        interval: 700
        onTriggered: {
            if (root.trackKey === "") return;
            root.fetchKey = root.trackKey;
            if (root.cache[root.fetchKey] !== undefined) {
                root.lines = root.cache[root.fetchKey];
                return;
            }
            getter.running = true;
        }
    }

    // 1) Búsqueda exacta por artista + título + duración
    Process {
        id: getter
        command: ["curl", "-sfG", "--max-time", "10", "-A", "quickshell-desktop",
                  "--data-urlencode", "artist_name=" + (root.player ? root.player.trackArtist : ""),
                  "--data-urlencode", "track_name=" + (root.player ? root.player.trackTitle : ""),
                  "--data-urlencode", "duration=" + Math.round(root.player ? root.player.length : 0),
                  "https://lrclib.net/api/get"]
        stdout: StdioCollector {
            onStreamFinished: {
                let l = [];
                try { l = root.parseLrc(JSON.parse(text).syncedLyrics || ""); } catch (e) {}
                if (l.length > 0) root.finish(l); else searcher.running = true;
            }
        }
    }

    // 2) Si no hay coincidencia exacta, búsqueda libre
    Process {
        id: searcher
        command: ["curl", "-sfG", "--max-time", "10", "-A", "quickshell-desktop",
                  "--data-urlencode", "q=" + root.trackKey.replace(" | ", " "),
                  "https://lrclib.net/api/search"]
        stdout: StdioCollector {
            onStreamFinished: {
                let l = [];
                try {
                    const hit = JSON.parse(text).find(x => x.syncedLyrics);
                    if (hit) l = root.parseLrc(hit.syncedLyrics);
                } catch (e) {}
                root.finish(l);
            }
        }
    }

    // Solo escucha el audio mientras la letra está visible y suena música.
    Binding {
        target: Beat
        property: "active"
        value: root.visible && root.player !== null && root.player.isPlaying
    }

    // La posición de Mpris hay que empujarla a mano.
    Timer {
        interval: 250
        repeat: true
        running: root.visible && root.player !== null && root.player.isPlaying
        onTriggered: root.player.positionChanged()
    }

    // Carril con todas las líneas: se desliza para dejar la actual en un punto fijo,
    // y cada línea anima su opacidad y tamaño según su distancia a la actual.
    Item {
        id: view
        Layout.fillWidth: true
        Layout.preferredHeight: 160 * Theme.u
        clip: true

        Column {
            id: track
            width: parent.width
            spacing: 8 * Theme.u
            y: 32 * Theme.u - root.curY

            Behavior on y {
                enabled: !root.resetting
                NumberAnimation { duration: 520; easing.type: Easing.OutCubic }
            }

            Repeater {
                model: root.lines
                delegate: Text {
                    id: line
                    required property var modelData
                    required property int index
                    readonly property int dist: index - root.idx
                    readonly property bool cur: dist === 0

                    width: track.width
                    text: modelData.text
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    color: Theme.text
                    renderType: Text.QtRendering
                    font.family: Theme.fontUi
                    font.pixelSize: Theme.px(18)
                    font.weight: Font.DemiBold
                    transformOrigin: Item.Left

                    // Pulso con los graves: solo la línea actual late
                    readonly property real beat: cur ? 1 + Beat.level * Theme.beatStrength : 1
                    transform: Scale {
                        origin.x: 0
                        origin.y: line.height / 2
                        xScale: line.beat
                        yScale: line.beat
                    }

                    scale: cur ? 1.0 : Math.round(Theme.px(18) * 0.76) / Theme.px(18)
                    opacity: cur ? 1.0
                           : dist === 1 ? 0.55
                           : dist === 2 ? 0.35
                           : dist === 3 ? 0.2
                           : dist === -1 ? 0.28 : 0.0

                    Behavior on scale { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
                    Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }

                    // Informa al carril dónde está la línea actual
                    Binding { target: root; property: "curY"; value: line.y; when: line.cur }
                }
            }
        }
    }
}
