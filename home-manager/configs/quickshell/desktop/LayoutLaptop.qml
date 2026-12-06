import QtQuick
import QtQuick.Layouts

// Pantalla de la laptop (eDP): GitHub, tareas y reloj mundial.
// Si no hay monitor vertical, aquí también van Sistema, Cielo y Procesos.
Item {
    anchors.fill: parent
    readonly property bool takesVertical: Theme.host("vertical") === "laptop"

    ColumnLayout {
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom
                  leftMargin: Theme.barLeft + 24 * Theme.u; topMargin: 40 * Theme.u; bottomMargin: 34 * Theme.u }
        width: 350 * Theme.u
        spacing: 12 * Theme.u

        Github { Layout.fillWidth: true }
        Tareas { Layout.fillWidth: true }
        ColumnLayout {
            visible: takesVertical
            Layout.fillWidth: true
            spacing: 12 * Theme.u
            Procesos { Layout.fillWidth: true }
        }
        Item { Layout.fillHeight: true }
    }

    ColumnLayout {
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom
                  rightMargin: 48 * Theme.u; topMargin: 40 * Theme.u; bottomMargin: 34 * Theme.u }
        width: 380 * Theme.u
        spacing: 12 * Theme.u

        Mundo { Layout.fillWidth: true }
        ColumnLayout {
            visible: takesVertical
            Layout.fillWidth: true
            spacing: 12 * Theme.u
            SystemStats { Layout.fillWidth: true }
            Sky { Layout.fillWidth: true }
        }
        Item { Layout.fillHeight: true }
    }
}
