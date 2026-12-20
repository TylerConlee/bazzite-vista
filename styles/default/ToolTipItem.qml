import QtQuick
import QtQuick.Layouts

Image {
    id: toolTipItem

    required property var toolTip
    required property Item mediaController

    source: "assets/tooltip.png"

    opacity: toolTip.display
    Behavior on opacity {
        NumberAnimation { duration: 250 }
    }

    Rectangle {
        anchors.fill: parent

        color: "black"
        topRightRadius: 1
        topLeftRadius: 1

        z: -1
    }

    ColumnLayout {
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top

            leftMargin: 6
            rightMargin: 6
            topMargin: 4
        }

        spacing: 0

        Text {
            Layout.fillWidth: true

            text: mediaController.artist
            color: "white"
            font.pointSize: 8
            elide: Text.ElideRight

            visible: text != ""

        }

        Text {
            Layout.fillWidth: true

            text: mediaController.track != "" ? mediaController.track : i18n("No media playing")
            color: "white"
            font.pointSize: 8
            elide: Text.ElideRight
        }
    }
}
