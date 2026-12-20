/*
    SPDX-FileCopyrightText: 2013 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

import org.kde.plasma.plasmoid

KCM.SimpleKCM {
    id: root

    property alias cfg_toolbarIcon: toolbarIcon.currentIndex
    property alias cfg_currentStyle: currentStyle.currentValue
    property string cfg_customIcon
    property alias cfg_hideToolbar: hideToolbar.checked
    property alias cfg_useBasic: useBasic.checked

    component CustomGroupBox: GroupBox {
        id: gbox
        label: Label {
            id: lbl
            x: gbox.leftPadding + 2
            y: lbl.implicitHeight / 2 - gbox.bottomPadding - 1
            width: lbl.implicitWidth
            text: gbox.title
            elide: Text.ElideRight
            Rectangle {
                anchors.fill: parent
                anchors.leftMargin: -2
                anchors.rightMargin: -2
                color: Kirigami.Theme.backgroundColor
                z: -1
            }
        }
        background: Rectangle {
            y: gbox.topPadding - gbox.bottomPadding*2
            width: parent.width
            height: parent.height - gbox.topPadding + gbox.bottomPadding*2
            color: "transparent"
            border.color: "#d5dfe5"
            radius: 3
        }
    }

    StyleHelper { id: styleHelper }

    ColumnLayout {
        anchors.right: parent.right
        anchors.left: parent.left

        CustomGroupBox {
            Layout.fillWidth: true

            title: i18n("Appearance")

            RowLayout {
                anchors.fill: parent

                Rectangle {
                    width: 256
                    height: width

                    clip: true

                    color: "transparent"

                    border.width: 1
                    border.color: Qt.rgba(0, 0, 0, 0.5)

                    Image {
                        anchors.centerIn: parent
                        source: styleHelper.selectedStyle ? styleHelper.selectedStyle.path + "/preview" : ""
                    }
                }

                ColumnLayout {
                    RowLayout {
                        Text {
                            text: "Name:"
                        }

                        Text {
                            Layout.fillWidth: true

                            text: styleHelper.selectedStyle?.name ?? "Unknown"
                            wrapMode: Text.WordWrap
                        }
                    }

                    RowLayout {
                        Text {
                            text: "Description:"
                        }

                        Text {
                            Layout.fillWidth: true

                            text: styleHelper.selectedStyle?.description ?? "Unknown"
                            wrapMode: Text.WordWrap
                        }
                    }

                    Item { Layout.fillHeight: true }

                    ComboBox {
                        id: currentStyle

                        Layout.preferredWidth: 175

                        model: styleHelper.styles
                        valueRole: "id"
                        textRole: "name"

                        onCurrentValueChanged: styleHelper.selectedId = currentValue;
                    }
                }
            }
        }

        CustomGroupBox {
            Layout.fillWidth: true

            title: i18n("Tweaks")

            ColumnLayout {
                anchors.fill: parent

                ColumnLayout {
                    // BUG FIXME: despite supportsPlayerIcon and hasBasicVariant being set to false, the
                    //            properties are still true? what?
                    enabled: styleHelper.selectedStyle?.supportsPlayerIcon ?? false

                    RowLayout {
                        Layout.fillWidth: true

                        Text { Layout.fillWidth: true;  text: i18n("Icon to show in toolbar:"); opacity: enabled ? 1.0 : 0.5 }

                        ComboBox {
                            id: toolbarIcon

                            model: [
                                i18n("Default texture icon"),
                                i18n("Media player icon"),
                                i18n("Album art"),
                                i18n("Custom icon")
                            ]
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        visible: toolbarIcon.currentIndex == 3

                        Text { Layout.fillWidth: true; text: i18n("Path to custom icon:"); opacity: enabled ? 1.0 : 0.5 }

                        TextField {
                            id: customIcon

                            text: Plasmoid.configuration.customIcon
                            inputMethodHints: Qt.ImhNoPredictiveText
                            onTextChanged: root.cfg_customIcon = text;
                        }
                    }
                }

                CheckBox {
                    id: useBasic
                    text: i18n("Use basic variant")
                    enabled: styleHelper.selectedStyle?.hasBasicVariant ?? false
                }
            }
        }
        CustomGroupBox {
            Layout.fillWidth: true

            title: i18n("Behavior")

            ColumnLayout {
                CheckBox {
                    id: hideToolbar
                    text: i18n("Hide toolbar when there is no multimedia app running")
                }
            }
        }
    }
}
