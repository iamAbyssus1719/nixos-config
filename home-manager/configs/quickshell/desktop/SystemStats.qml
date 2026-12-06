import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Card {
    id: root
    title: "Sistema"
    glyph: "sys"
    tint: Theme.blue
    pill: "Uptime " + fmtUp(uptime)

    property real cpu: 0          // 0..1
    property real ramUsed: 0      // MB
    property real ramTotal: 1     // MB
    property real disk: 0         // %
    property real temp: 0         // °C
    property real rxRate: 0       // B/s
    property real txRate: 0
    property real uptime: 0       // s
    property int batt: -1         // % (-1 = sin batería)
    property bool charging: false
    property var prevCpu: null
    property var prevNet: null
    readonly property int period: 2000

    // Una sola llamada a sh por ciclo; 7 líneas de salida.
    // La temperatura es la más alta entre los sensores que encuentre.
    // Última línea: "capacidad estado" de la batería, o "-1 None" si no hay (escritorio).
    readonly property string script:
        "head -1 /proc/stat;" +
        "free -m | awk '/^Mem:/{print $3\" \"$2}';" +
        "df -P / | awk 'NR==2{gsub(\"%\",\"\",$5);print $5}';" +
        "{ cat /sys/class/hwmon/hwmon*/temp1_input /sys/class/thermal/thermal_zone*/temp 2>/dev/null; echo 0; } | sort -n | tail -1;" +
        "awk 'NR>2 && $1!=\"lo:\"{rx+=$2;tx+=$10}END{print rx\" \"tx}' /proc/net/dev;" +
        "cut -d' ' -f1 /proc/uptime;" +
        "b=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -1);" +
        "if [ -n \"$b\" ]; then echo \"$(cat $b/capacity) $(cat $b/status)\"; else echo \"-1 None\"; fi"

    function fmtRate(b) {
        return b >= 1e6 ? (b / 1e6).toFixed(1) + " MB/s" : Math.round(b / 1e3) + " KB/s";
    }
    function fmtUp(s) {
        const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60);
        return h + " h " + (m < 10 ? "0" : "") + m;
    }

    function parse(out) {
        const l = out.trim().split("\n");
        if (l.length < 7) return;

        const c = l[0].trim().split(/\s+/).slice(1).map(Number);
        const idle = c[3] + c[4];
        const total = c.slice(0, 8).reduce((a, b) => a + b, 0);
        if (prevCpu) {
            const dt = total - prevCpu.total;
            cpu = dt > 0 ? 1 - (idle - prevCpu.idle) / dt : 0;
        }
        prevCpu = { idle: idle, total: total };

        const m = l[1].trim().split(" ").map(Number);
        ramUsed = m[0]; ramTotal = m[1];
        disk = Number(l[2]);
        temp = Number(l[3]) / 1000;

        const n = l[4].trim().split(" ").map(Number);
        if (prevNet) {
            rxRate = (n[0] - prevNet[0]) / (period / 1000);
            txRate = (n[1] - prevNet[1]) / (period / 1000);
        }
        prevNet = n;
        uptime = Number(l[5]);

        const bt = l[6].trim().split(" ");
        batt = Number(bt[0]);
        charging = bt[1] === "Charging";
    }

    Process {
        id: proc
        command: ["sh", "-c", root.script]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }
    Timer {
        interval: root.period
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }

    StatRow { label: "CPU"; barColor: Theme.accent; value: root.cpu; valueText: Math.round(root.cpu * 100) + " %" }
    StatRow {
        label: "RAM"
        barColor: Theme.blue
        value: root.ramUsed / root.ramTotal
        valueText: (root.ramUsed / 1024).toFixed(1) + " / " + (root.ramTotal / 1024).toFixed(1) + " Gi"
    }
    StatRow { label: "Disco"; barColor: Theme.yellow; value: root.disk / 100; valueText: Math.round(root.disk) + " %" }
    StatRow { label: "Temp"; barColor: root.temp >= 80 ? Theme.red : Theme.purple; value: root.temp / 100; valueText: Math.round(root.temp) + " °C" }
    StatRow {
        visible: root.batt >= 0
        label: "Batería"
        barColor: Theme.aqua
        value: root.batt / 100
        valueText: (root.charging ? "carga " : "") + root.batt + " %"
    }

    RowLayout {
        Layout.fillWidth: true
        Text {
            text: "↓ " + root.fmtRate(root.rxRate)
            color: Theme.textDim; renderType: Text.NativeRendering; font.family: Theme.fontUi; font.pixelSize: Theme.px(11)
        }
        Text {
            Layout.leftMargin: 16 * Theme.u
            text: "↑ " + root.fmtRate(root.txRate)
            color: Theme.textDim; renderType: Text.NativeRendering; font.family: Theme.fontUi; font.pixelSize: Theme.px(11)
        }
    }
}
