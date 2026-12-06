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
        console.log("[letra]", fetchKey, "->", l.length, "líneas");
        cache[fetchKey] = l;
        if (fetchKey === trackKey) lines = l;
    }

    // Quita "(feat. ...)", "[Live]", "- Remastered", etc. para buscar mejor
    function cleanTitle(t) {
        return t.replace(/\s*[\(\[][^\)\]]*[\)\]]/g, "")
                .replace(/\s+-\s+(remaster|live|radio|single|deluxe|acoustic|version|mono|stereo).*$/i, "")
                .trim();
    }
    function mainArtist(a) { return a.split(/,|&|;| feat\.| ft\./i)[0].trim(); }

    // Elige el resultado con letra sincronizada y duración más cercana
    function pick(arr) {
        const ok = arr.filter(x => x.syncedLyrics);
        if (ok.length === 0) return [];
        const len = player ? player.length : 0;
        if (len > 0) ok.sort((a, b) => Math.abs(a.duration - len) - Math.abs(b.duration - len));
        return parseLrc(ok[0].syncedLyrics);
    }

    // Comando curl; omite los parámetros vacíos
    function lrclib(path, params) {
        const c = ["curl", "-sfG", "--max-time", "10", "-A", "quickshell-desktop"];
        for (const k in params) {
            if (params[k] !== "" && params[k] !== "0") c.push("--data-urlencode", k + "=" + params[k]);
        }
        c.push("https://lrclib.net/api/" + path);
        return c;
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

    readonly property string rawTitle: player ? player.trackTitle : ""
    readonly property string rawArtist: player ? player.trackArtist : ""

    // 1) Coincidencia exacta: artista + título + duración
    Process {
        id: getter
        command: root.lrclib("get", {
            artist_name: root.rawArtist,
            track_name: root.rawTitle,
            duration: String(Math.round(root.player ? root.player.length : 0))
        })
        stdout: StdioCollector {
            onStreamFinished: {
                let l = [];
                try { l = root.parseLrc(JSON.parse(text).syncedLyrics || ""); } catch (e) {}
                if (l.length > 0) root.finish(l); else searchFields.running = true;
            }
        }
    }

    // 2) Búsqueda por campos con título y artista limpios
    Process {
        id: searchFields
        command: root.lrclib("search", {
            track_name: root.cleanTitle(root.rawTitle),
            artist_name: root.mainArtist(root.rawArtist)
        })
        stdout: StdioCollector {
            onStreamFinished: {
                let l = [];
                try { l = root.pick(JSON.parse(text)); } catch (e) {}
                if (l.length > 0) root.finish(l); else searchFree.running = true;
            }
        }
    }

    // 3) Búsqueda libre
    Process {
        id: searchFree
        command: root.lrclib("search", {
            q: (root.cleanTitle(root.rawTitle) + " " + root.mainArtist(root.rawArtist)).trim()
        })
        stdout: StdioCollector {
            onStreamFinished: {
                let l = [];
                try { l = root.pick(JSON.parse(text)); } catch (e) {}
                root.finish(l);
            }
        }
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
        Layout.preferredHeight: 124 * Theme.u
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
                    font.weight: Font.ExtraBold
                    transformOrigin: Item.Left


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
