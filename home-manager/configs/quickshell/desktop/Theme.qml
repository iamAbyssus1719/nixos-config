pragma Singleton
import QtQuick
import Quickshell

Singleton {
    // ---------- Monitores y reparto de widgets ----------
    // Prefijos de nombre (hyprctl monitors). Cámbialos si tus puertos son otros.
    readonly property string centerPrefix: "HDMI"     // monitor principal (centro)
    readonly property string verticalPrefix: "DP"     // monitor vertical (DP-2)
    readonly property string laptopPrefix: "eDP"      // pantalla de la laptop

    readonly property var screenNames: Quickshell.screens.map(s => s.name)
    readonly property bool single: screenNames.length <= 1

    // Principal: HDMI; si no hay, la laptop; si no, la primera.
    readonly property string mainName:
        screenNames.find(n => n.startsWith(centerPrefix))
        ?? screenNames.find(n => n.startsWith(laptopPrefix))
        ?? (screenNames[0] ?? "")

    // "single" | "center" | "vertical" | "laptop"
    function roleOf(name) {
        if (single) return "single";
        if (name === mainName) return "center";
        return name.startsWith(verticalPrefix) ? "vertical" : "laptop";
    }
    function has(role) {
        return screenNames.some(n => roleOf(n) === role);
    }
    // En qué monitor van los widgets de un grupo ("vertical" o "laptop").
    // Si ese monitor no existe, se pasan al otro monitor secundario.
    function host(group) {
        const other = group === "vertical" ? "laptop" : "vertical";
        if (has(group)) return group;
        if (has(other)) return other;
        return "none";
    }

    // La barra lateral de Hyprland reserva 52 px a la izquierda; el dock abajo al centro.
    readonly property real barLeft: 52
    readonly property real dockBottom: 90

    // ---------- Ajustes ----------
    readonly property real u: 1.1      // escala general (antes 1.25)
    readonly property string weatherCity: "Cacalchen,Yucatan"
    readonly property string githubUser: "iamAbyssus1719"
    // Archivo de frases ("Diario de la soledad"): una por línea, junto a shell.qml.
    // Líneas vacías o que empiecen con # se ignoran. Opcional: "frase | autor"
    readonly property string quotesFile: Quickshell.shellDir + "/frases.txt"

    // Tareas: una por línea, junto a shell.qml. "[x] hecha", "[ ] pendiente" o texto suelto.
    readonly property string tasksFile: Quickshell.shellDir + "/tareas.txt"
    // Reloj mundial (nombre + zona horaria de `timedatectl list-timezones`)
    readonly property var worldClocks: [
        { name: "Madrid",    tz: "Europe/Madrid" },
        { name: "Nueva York", tz: "America/New_York" },
        { name: "Tokio",     tz: "Asia/Tokyo" }
    ]

    function px(n) {
        return Math.round(n * u)
    }

    // ---------- Colores: Gruvbox (dark) ----------
    // El fondo (wave.png) es gris cálido liso = bg1 de Gruvbox (#3c3836); la ilustración
    // aporta el resto: sol -> naranja, cielo -> púrpura/rosa, mar -> azul, espuma -> crema.
    readonly property color bg0h: "#1d2021"
    readonly property color bg: "#282828"        // bg0
    readonly property color bg1: "#3c3836"       // = color del fondo de pantalla
    readonly property color fg0: "#fbf1c7"       // blanco cálido (fg0)
    readonly property color fg: "#ebdbb2"        // fg1
    readonly property color grey: "#a89984"      // gray / fg4
    readonly property color red: "#fb4934"
    readonly property color orange: "#fe8019"
    readonly property color yellow: "#fabd2f"
    readonly property color green: "#b8bb26"
    readonly property color aqua: "#8ec07c"
    readonly property color blue: "#83a598"
    readonly property color purple: "#d3869b"

    readonly property color accent: fg0          // hora, temperatura, totales: blanco Gruvbox
    readonly property color text: fg
    readonly property color textDim: grey
    readonly property color line: Qt.rgba(fg.r, fg.g, fg.b, 0.22)
    readonly property color barBg: Qt.rgba(fg.r, fg.g, fg.b, 0.12)

    // ---------- Tarjetas estilo One UI ----------
    readonly property real cardAlpha: 0.82      // más alto = más oscuro/legible; más bajo = se ve más fondo
    readonly property color card: Qt.rgba(bg.r, bg.g, bg.b, cardAlpha)
    readonly property color cardBorder: Qt.rgba(fg.r, fg.g, fg.b, 0.10)
    readonly property color chip: Qt.rgba(fg.r, fg.g, fg.b, 0.08)
    readonly property color track: Qt.rgba(fg.r, fg.g, fg.b, 0.22)

    // Velo (no usado por defecto; por si quieres oscurecer bordes del fondo)
    readonly property color veil: Qt.rgba(bg0h.r, bg0h.g, bg0h.b, 0.74)
    readonly property color veilClear: Qt.rgba(bg0h.r, bg0h.g, bg0h.b, 0.0)

    // ---------- Tipografías ----------
    readonly property string fontDisplay: "Nunito"
    readonly property string fontUi: "Nunito"   // si prefieres Inter para texto chico, cámbialo aquí
}
