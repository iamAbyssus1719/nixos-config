import QtQuick
import QtQuick.Layouts
import Quickshell

// Calendario del mes (semana empieza en lunes), con el día de hoy resaltado.
Card {
    id: root
    title: "Calendario"
    glyph: "cal"
    tint: Theme.accent
    pill: cap(Qt.locale("es_MX").toString(clock.date, "MMMM")) + " " + year

    SystemClock { id: clock; precision: SystemClock.Minutes }

    readonly property int year: clock.date.getFullYear()
    readonly property int month: clock.date.getMonth()
    readonly property int today: clock.date.getDate()
    readonly property int offset: (new Date(year, month, 1).getDay() + 6) % 7
    readonly property int days: new Date(year, month + 1, 0).getDate()
    readonly property int rows: Math.ceil((offset + days) / 7)
    readonly property real cell: Math.max(1, (width - pad * 2) / 7)
    readonly property var heads: ["L", "M", "M", "J", "V", "S", "D"]

    function cap(s) { return s.charAt(0).toUpperCase() + s.slice(1); }

    Grid {
        columns: 7
        rowSpacing: 2 * Theme.u
        columnSpacing: 0
        Layout.fillWidth: true

        Repeater {
            model: 7 + root.rows * 7
            delegate: Item {
                id: cellItem
                required property int index
                readonly property int dayNum: index - 7 - root.offset + 1
                readonly property bool head: index < 7
                readonly property bool valid: !head && dayNum >= 1 && dayNum <= root.days
                readonly property bool isToday: valid && dayNum === root.today

                width: root.cell
                height: 28 * Theme.u

                Rectangle {
                    anchors.centerIn: parent
                    width: 26 * Theme.u
                    height: width
                    radius: width / 2
                    visible: cellItem.isToday
                    color: Theme.accent
                }
                Text {
                    anchors.centerIn: parent
                    text: cellItem.head ? root.heads[cellItem.index] : (cellItem.valid ? cellItem.dayNum : "")
                    color: cellItem.head ? Theme.textDim
                         : cellItem.isToday ? Theme.bg
                         : (cellItem.index % 7 >= 5 ? Theme.textDim : Theme.text)
                    renderType: Text.NativeRendering; font.family: Theme.fontUi
                    font.pixelSize: Theme.px(cellItem.head ? 11 : 12.5)
                    font.weight: cellItem.isToday || cellItem.head ? Font.Black : Font.Bold
                }
            }
        }
    }
}
