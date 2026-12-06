import QtQuick
import QtQuick.Layouts
import Quickshell

// Fecha + hora gruesa (Nunito Black), sin tarjeta, como la pantalla de bloqueo de One UI.
ColumnLayout {
    id: root
    spacing: -6 * Theme.u

    SystemClock { id: clock; precision: SystemClock.Seconds }

    readonly property string dateText: Qt.locale("es_MX").toString(clock.date, "dddd d 'de' MMMM").toUpperCase()

    Text {
        Layout.alignment: Qt.AlignLeft
        text: root.dateText
        color: Theme.textDim
        renderType: Text.NativeRendering; font.family: Theme.fontUi
        font.pixelSize: Theme.px(18)
        font.weight: Font.ExtraBold
        font.letterSpacing: 2 * Theme.u
    }
    Text {
        Layout.alignment: Qt.AlignLeft
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: Theme.accent
        renderType: Text.NativeRendering; font.family: Theme.fontDisplay
        font.pixelSize: Theme.px(150)
        font.weight: Font.Black
    }
}
