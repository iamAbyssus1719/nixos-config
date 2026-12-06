import QtQuick
import QtQuick.Layouts

// Monitor del centro (HDMI): clima, frase, hora, calendario y música.
Item {
    anchors.fill: parent

    ColumnLayout {
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom
                  leftMargin: Theme.barLeft + 24 * Theme.u; topMargin: 40 * Theme.u; bottomMargin: 34 * Theme.u }
        width: 350 * Theme.u
        spacing: 12 * Theme.u

        Weather { Layout.fillWidth: true }
        Quote { Layout.fillWidth: true }
        Item { Layout.fillHeight: true }
        Clock { Layout.alignment: Qt.AlignLeft; Layout.leftMargin: 6 * Theme.u }
    }

    ColumnLayout {
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom
                  rightMargin: 48 * Theme.u; topMargin: 40 * Theme.u; bottomMargin: 48 * Theme.u }
        width: 380 * Theme.u
        spacing: 12 * Theme.u

        Calendar { Layout.fillWidth: true }
        Item { Layout.fillHeight: true }
        NowPlaying { Layout.fillWidth: true }
    }
}
