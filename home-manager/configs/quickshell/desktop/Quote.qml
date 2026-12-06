import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// "Diario de la soledad": una frase por día, tomada de Theme.quotesFile (frases.txt).
// Formato: una frase por línea; "# comentario" y líneas vacías se ignoran;
// "frase | autor" muestra el autor debajo. La frase cambia sola a medianoche.
Card {
    id: root
    title: "Diario de la soledad"
    glyph: "quote"
    tint: Theme.accent

    property var quotes: []
    property int day: 0
    readonly property var current: quotes.length > 0 ? quotes[day % quotes.length] : null

    function today() {
        const d = new Date();
        return Math.floor((d.getTime() / 1000 - d.getTimezoneOffset() * 60) / 86400);
    }

    function parse(out) {
        const q = [];
        const rows = out.split("\n");
        for (let i = 0; i < rows.length; i++) {
            const r = rows[i].trim();
            if (r === "" || r[0] === "#") continue;
            const p = r.split("|");
            q.push({ text: p[0].trim(), author: p.length > 1 ? p.slice(1).join("|").trim() : "" });
        }
        quotes = q;
        day = today();
    }

    Process {
        id: proc
        command: ["sh", "-c", "cat \"" + Theme.quotesFile + "\" 2>/dev/null"]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }
    // Relee el archivo cada 10 min (así detecta frases nuevas y el cambio de día)
    Timer {
        interval: 10 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }

    Text {
        Layout.fillWidth: true
        text: root.current ? "“" + root.current.text + "”" : "Agrega frases en\n" + Theme.quotesFile
        color: root.current ? Theme.text : Theme.textDim
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering; font.family: Theme.fontDisplay
        font.pixelSize: Theme.px(root.current ? 17 : 11)
        font.weight: Font.Bold
        lineHeight: 1.15
    }
    Text {
        visible: root.current !== null && root.current.author !== ""
        text: root.current ? "— " + root.current.author : ""
        color: Theme.textDim
        renderType: Text.NativeRendering; font.family: Theme.fontUi
        font.pixelSize: Theme.px(11)
    }
}
