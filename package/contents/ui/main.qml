import QtQuick
import QtQuick.Layouts

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras

PlasmoidItem {
    id: root

    readonly property bool hideToolbar: !mediaController.mediaPlayerOpen && Plasmoid.configuration.hideToolbar
    readonly property bool useBasic: Plasmoid.configuration.useBasic

    property int lastUsedIndex: -1
    property string lastUsedName: ""

    property Item toolBarItem: null
    property Item toolTipItem: null
    property Item popupItem: null

    Layout.minimumWidth: containerRect.width
    Layout.maximumHeight: containerRect.height

    Plasmoid.status: hideToolbar ? PlasmaCore.Types.HiddenStatus : PlasmaCore.Types.PassiveStatus

    StyleHelper {
        id: styleHelper

        onCurrentStyleChanged: {
            if (toolBarItem) {
                toolBarItem.destroy();
            }

            if (toolTipItem) {
                toolTipItem.destroy();
                toolTip.mainItem = null;
            }

            if (popupItem) {
                popupItem.destroy();
                popup.mainItem = null;
            }

            if (currentStyle) {
                // TODO: add error handling
                if (currentStyle.supportsToolTip) {
                    var toolTipItemComponent = Qt.createComponent(currentStyle.path + "/ToolTipItem.qml");
                    if (toolTipItemComponent.status == Component.Ready) {
                        toolTipItem = toolTipItemComponent.createObject(null, {
                            toolTip: toolTip,
                            mediaController: mediaController
                        });
                        toolTip.mainItem = toolTipItem;
                    }
                }

                if (currentStyle.supportsPopup) {
                    var popupItemComponent = Qt.createComponent(currentStyle.path + "/PopupItem.qml");
                    if (popupItemComponent.status == Component.Ready) {
                        popupItem = popupItemComponent.createObject(null, {
                            mediaController: mediaController
                        });
                        popup.mainItem = popupItem;
                    }
                }

                var toolBarItemComponent = Qt.createComponent(currentStyle.path + "/ToolBarItem.qml");
                if (toolBarItemComponent.status == Component.Ready) {
                    toolBarItem = toolBarItemComponent.createObject(containerRect, {
                        root: root,
                        mediaController: mediaController,
                        toolTip: toolTip,
                        popup: popup
                    });
                    toolBarItem.showContextMenu.connect(() => contextMenu.openRelative());
                }
            }
        }
    }

    MprisController { id: mediaController }

    Instantiator {
        model: mediaController.mpris2Model
        delegate: PlasmaExtras.MenuItem {
            required property int index
            required property var model

            text: model.identity + "      "
            icon: model.iconName == "emblem-favorite" ? "bookmark_add" : model.iconName
            checkable: true
            checked: mediaController.currentIndex == index
            onClicked: {
                root.lastUsedIndex = index;
                root.lastUsedName = model.identity;
                mediaController.currentIndex = index;
            }
        }
        onObjectAdded: (index, object) => {
            if (object.model.identity == root.lastUsedName) {
                mediaController.currentIndex = root.lastUsedIndex;
            }
            contextMenu.addMenuItem(object);
        }
        onObjectRemoved: (index, object) => contextMenu.removeMenuItem(object)
    }

    PlasmaExtras.Menu {
        id: contextMenu

        visualParent: toolBarItem?.contextMenuParent ?? containerRect
        placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
    }

    Item {
        id: containerRect

        width: root.hideToolbar ? 0 : (toolBarItem.width ?? 175)
        height: root.toolBarItem?.height ?? 25

        opacity: root.hideToolbar ? 0 : 1

        HoverHandler {
            id: hoverHandler
            enabled: styleHelper.currentStyle?.supportsToolTip ?? false
            onHoveredChanged: toolTipTimer.restart();
        }
    }

    Timer {
        id: toolTipTimer
        interval: hoverHandler.hovered ? 750 : 375
        onTriggered: {
            if (!hoverHandler.enabled) {
                return;
            }

            toolTip.display = hoverHandler.hovered && !popup.visible;
        }
    }

    Timer {
        id: volumePopupTimeout
        interval: 4000
        running: toolBarItem.volumePopup?.visible ?? false
        onTriggered: toolBarItem.volumePopup.visible = false;
    }

    PlasmaCore.Dialog {
        id: toolTip

        property bool display: false

        function visibilityCheck(value: bool) {
            if (styleHelper.currentStyle?.supportsToolTip ?? false) {
                return;
            }

            if (value) {
                toolTip.display = false;
            } else if (!value && hoverHandler.hovered) {
                toolTipTimer.restart();
            }
        }

        type: PlasmaCore.Dialog.Dock
        location: PlasmaCore.Types.Floating // to get rid of the slide animation
        backgroundHints: PlasmaCore.Types.NoBackground
        flags: Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
        appletInterface: root
        visualParent: root

        visible: (toolTipItem?.opacity ?? 0) > 0

        mainItem: root.toolTipItem
    }

    PlasmaCore.Dialog {
        id: popup

        type: PlasmaCore.Dialog.Dock
        location: PlasmaCore.Types.Floating // to get rid of the slide animation
        backgroundHints: PlasmaCore.Types.NoBackground
        flags: Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
        appletInterface: root
        visualParent: root

        visible: false
        onVisibleChanged: toolTip.visibilityCheck(visible)

        mainItem: root.popupItem
    }
}
