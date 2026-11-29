pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Nivel de graves del audio (0..1), leído con cava. Solo corre mientras suena música.
Singleton {
    id: root
    property bool active: false
    property real level: 0

    onActiveChanged: if (!active) level = 0

    function handle(line) {
        const v = line.split(";").filter(x => x !== "").map(Number);
        if (v.length < 3) return;
        const raw = Math.min(1, (v[0] * 0.5 + v[1] * 0.3 + v[2] * 0.2) / 100);
        // ataque rápido, caída suave
        level = Math.max(raw, level * 0.82);
    }

    Process {
        command: ["cava", "-p", Quickshell.shellPath("cava.conf")]
        running: root.active
        stdout: SplitParser { onRead: line => root.handle(line) }
    }
}
