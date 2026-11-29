import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: root
    spacing: 0

    SystemClock { id: clock; precision: SystemClock.Seconds }

    readonly property string dateText: {
        const s = Qt.locale("es_MX").toString(clock.date, "dddd d 'de' MMMM");
        return s.charAt(0).toUpperCase() + s.slice(1);
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: root.dateText
        color: Theme.accent
        renderType: Text.NativeRendering; font.family: Theme.fontUi
        font.pixelSize: Theme.px(19)
        font.weight: Font.DemiBold
    }
    Text {
        Layout.alignment: Qt.AlignHCenter
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: Theme.accent
        renderType: Text.NativeRendering; font.family: Theme.fontDisplay
        font.pixelSize: Theme.px(56)
        font.weight: Font.Black
    }
}
