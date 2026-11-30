
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    // ---------- Detección automática de pantalla ----------
    readonly property var externalScreen: Quickshell.screens.find(
        s => s.name.startsWith("HDMI")
    )

    readonly property var laptopScreen: Quickshell.screens.find(
        s => s.name.startsWith("eDP")
    )

    readonly property var activeScreen: externalScreen ?? laptopScreen

    readonly property string screenName: activeScreen?.name ?? ""

    // ---------- Ajustes ----------
    readonly property real u: 1.25
    readonly property string weatherCity: "Cacalchen,Yucatan"
    readonly property string githubUser: "iamAbyssus1719"

    function px(n) {
        return Math.round(n * u)
    }

    // ---------- Colores ----------
    readonly property color ink: "#282828"
    readonly property color accent: ink
    readonly property color text: ink
    readonly property color textDim: Qt.rgba(ink.r, ink.g, ink.b, 0.58)
    readonly property color line: Qt.rgba(ink.r, ink.g, ink.b, 0.28)
    readonly property color barBg: Qt.rgba(ink.r, ink.g, ink.b, 0.12)

    // ---------- Tipografías ----------
    readonly property string fontDisplay: "Nunito"
    readonly property string fontUi: "Inter"
}
