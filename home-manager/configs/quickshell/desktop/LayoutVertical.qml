import QtQuick
import QtQuick.Layouts

// Monitor vertical (DP-2, 1080x1920): Sistema y Procesos arriba, Cielo abajo.
// El centro queda libre para la ilustración. Si no hay laptop, GitHub, Tareas y Mundo caen aquí.
Item {
    anchors.fill: parent
    readonly property bool takesLaptop: Theme.host("laptop") === "vertical"
    readonly property real colW: 400 * Theme.u
    readonly property real gap: 14 * Theme.u

    // Arriba
    RowLayout {
        anchors { top: parent.top; horizontalCenter: parent.horizontalCenter
                  topMargin: 40 * Theme.u }
        spacing: gap

        ColumnLayout {
            Layout.preferredWidth: colW
            Layout.alignment: Qt.AlignTop
            spacing: gap
            SystemStats { Layout.fillWidth: true }
        }
        ColumnLayout {
            Layout.preferredWidth: colW
            Layout.alignment: Qt.AlignTop
            spacing: gap
            Procesos { Layout.fillWidth: true }
            ColumnLayout {
                visible: takesLaptop
                Layout.fillWidth: true
                spacing: gap
                Mundo { Layout.fillWidth: true }
            }
        }
    }

    // Abajo (por encima del dock)
    RowLayout {
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter
                  bottomMargin: Theme.dockBottom }
        spacing: gap

        ColumnLayout {
            Layout.preferredWidth: colW
            Layout.alignment: Qt.AlignBottom
            spacing: gap
            Sky { Layout.fillWidth: true }
        }
        ColumnLayout {
            visible: takesLaptop
            Layout.preferredWidth: colW
            Layout.alignment: Qt.AlignBottom
            spacing: gap
            Github { Layout.fillWidth: true }
            Tareas { Layout.fillWidth: true }
        }
    }
}
