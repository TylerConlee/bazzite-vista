import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmaCore.ToolTipArea {
    id: barRoot

    required property Item mediaController
    required property var toolTip
    required property var popup
    required property PlasmoidItem root

    readonly property alias contextMenuParent: contextBtn

    signal showContextMenu()

    location: PlasmaCore.Types.Floating
    mainText: "Player: " + mediaController.identity
    subText: "Track: " + mediaController.track + " by " + mediaController.artist

    y: -2

    width: 240
    height: 40

    Image {
        id: bg
        anchors.fill: parent
        source: "assets/background.png"
    }

    QQC2.Button {
        id: contextBtn

        anchors {
            left: parent.left
            leftMargin: 18
            verticalCenter: parent.verticalCenter
            verticalCenterOffset: 2
        }

        width: 27
        height: width

        enabled: mediaController.mediaPlayerOpen
        onClicked: barRoot.showContextMenu();
        background: Image {
            readonly property int verticalOffset: {
                if (contextBtn.enabled) {
                    if (contextBtn.pressed && contextBtn.hovered) {
                        return 2
                    } else if (contextBtn.hovered) {
                        return 1;
                    } else {
                        return 0;
                    }
                } else {
                    return 3;
                }
            }

            width: contextBtn.width
            height: contextBtn.height

            source: "assets/contextmenu.png"
            sourceClipRect: Qt.rect(0, height * verticalOffset, width, height)
        }
    }

    RowLayout {
        anchors {
            top: parent.top
            horizontalCenter: parent.horizontalCenter
            horizontalCenterOffset: -1
        }

        spacing: -4

        QQC2.Button {
            id: prevBtn

            Layout.preferredWidth: 51
            Layout.preferredHeight: 26
            Layout.bottomMargin: 4

            enabled: mediaController.canGoPrevious
            onClicked: mediaController.previous();
            background: Image {
                readonly property int verticalOffset: {
                    if (prevBtn.enabled) {
                        if (prevBtn.pressed && prevBtn.hovered) {
                            return 2
                        } else if (prevBtn.hovered) {
                            return 1;
                        } else {
                            return 0;
                        }
                    } else {
                        return 3;
                    }
                }

                width: prevBtn.width
                height: prevBtn.height

                source: "assets/previous.png"
                sourceClipRect: Qt.rect(0, height * verticalOffset, width, height)
            }
        }

        QQC2.Button {
            id: playBtn

            Layout.preferredWidth: 52
            Layout.preferredHeight: 46

            enabled: mediaController.canPlay && mediaController.canPause
            onClicked: mediaController.togglePlaying();
            background: Image {
                readonly property int horizontalOffset: {
                    if (mediaController.isPlaying) {
                        return 1;
                    } else {
                        return 0;
                    }
                }
                readonly property int verticalOffset: {
                    if (playBtn.enabled) {
                        if (playBtn.pressed && playBtn.hovered) {
                            return 2
                        } else if (playBtn.hovered) {
                            return 1;
                        } else {
                            return 0;
                        }
                    } else {
                        return 3;
                    }
                }

                width: playBtn.width
                height: playBtn.height

                source: "assets/play.png"
                sourceClipRect: Qt.rect(width * horizontalOffset, height * verticalOffset, width, height)
            }
        }

        QQC2.Button {
            id: nextBtn

            Layout.preferredWidth: 51
            Layout.preferredHeight: 26
            Layout.bottomMargin: 4

            enabled: mediaController.canGoNext
            onClicked: mediaController.next();
            background: Image {
                readonly property int verticalOffset: {
                    if (nextBtn.enabled) {
                        if (nextBtn.pressed && nextBtn.hovered) {
                            return 2
                        } else if (nextBtn.hovered) {
                            return 1;
                        } else {
                            return 0;
                        }
                    } else {
                        return 3;
                    }
                }

                width: nextBtn.width
                height: nextBtn.height

                source: "assets/next.png"
                sourceClipRect: Qt.rect(0, height * verticalOffset, width, height)
            }
        }
    }

    Text {
        anchors {
            right: parent.right
            rightMargin: 18
            verticalCenter: parent.verticalCenter
        }

        text: KCoreAddons.Format.formatDuration(mediaController.position / 1000, KCoreAddons.FormatTypes.FoldHours);
        color: "white"

        visible: mediaController.mediaPlayerOpen

        Timer {
            interval: 1000 * mediaController.playbackRate
            running: mediaController.isPlaying
            repeat: true
            onTriggered: mediaController.refreshPosition();
        }
    }
}
