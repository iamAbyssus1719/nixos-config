pragma Singleton
import QtQuick
import Quickshell

Singleton {
    // ---------- Ajustes ----------
    readonly property string screenName: "HDMI-A-1"   // "" = todos los monitores
    readonly property real u: 1.25                     // escala general (1.0 = tamaño base)
    readonly property string weatherCity: "Cacalchen,Yucatan"
    readonly property string githubUser: "iamAbyssus1719"            // tu usuario; vacío = oculta el widget

    function px(n) { return Math.round(n * u); }     // tamaño de fuente entero
    readonly property real beatStrength: 0.07          // intensidad del pulso de la letra (0 = apagado)

    // ---------- Colores (tinta oscura sobre fondo crema) ----------
    readonly property color ink: "#1d2021"            // cambia solo esta línea para retocar todo
    readonly property color accent: ink
    readonly property color text: ink
    readonly property color textDim: Qt.rgba(ink.r, ink.g, ink.b, 0.58)
    readonly property color line: Qt.rgba(ink.r, ink.g, ink.b, 0.28)
    readonly property color barBg: Qt.rgba(ink.r, ink.g, ink.b, 0.12)

    // ---------- Tipografías ----------
    readonly property string fontDisplay: "Nunito"
    readonly property string fontUi: "Inter"
}
