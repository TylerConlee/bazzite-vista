import QtQuick
import QtQuick.Layouts

Image {
    required property Item mediaController

    width: implicitWidth
    height: implicitHeight

    source: "assets/frame.png"

    Rectangle {
        anchors.fill: parent

        color: "black"
        topRightRadius: 1
        topLeftRadius: 1

        z: -1
    }

    Item {
        id: design1

        anchors.fill: parent

        Item {
            id: bg

            anchors.fill: parent
            anchors.margins: 6

            Rectangle {
                anchors.fill: parent

                color: "black"
            }

            Image {
                anchors.fill: parent

                fillMode: Image.PreserveAspectCrop
                source: mediaController.albumArt

                opacity: 0.4
            }
        }

        ColumnLayout {
            anchors {
                top: parent.top
                right: parent.right
                left: parent.left

                margins: 6
                topMargin: 4
            }

            spacing: 0

            Text {
                Layout.fillWidth: true

                text: mediaController.artist
                color: "lightgreen"
                font.pointSize: 8
                elide: Text.ElideRight

                visible: text != ""
            }

            Text {
                Layout.fillWidth: true

                text: mediaController.track != "" ? mediaController.track : i18n("No media playing")
                color: "lightgreen"
                font.pointSize: 8
                elide: Text.ElideRight
            }
        }
    }
}
