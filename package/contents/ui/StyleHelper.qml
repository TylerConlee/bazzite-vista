// forked from Win Gadgets's clock gadget

import QtQuick
import QtCore

import Qt.labs.folderlistmodel

import org.kde.plasma.plasmoid

Item {
    id: root

    property list<FolderListModel> folderModels
    property list<var> styles

    // the style set in settings
    property string currentStyleId: Plasmoid.configuration.currentStyle
    onCurrentStyleIdChanged: updateStyles();
    property var currentStyle: null

    // the style we're looking for
    property string selectedId: ""
    onSelectedIdChanged: reloadSelectedStyle();

    property var selectedStyle: null

    function reloadSelectedStyle() {
        if (root.selectedId != "") {
            for (var idx in root.styles) {
                var style = root.styles[idx];
                if (style.id == root.selectedId) {
                    root.selectedStyle = style;
                }
            }
        }
    }

    function updateStyles() {
        root.styles.length = 0;
        root.selectedStyle = null;
        root.currentStyle = null;

        for (var i = 0; i < root.folderModels.length; i++) {
            var model = root.folderModels[i];
            for (var it = 0; it < model.count; it++) {

                var id = model.get(it, "fileBaseName");
                var path = model.get(it, "filePath");

                metaDataReader.location = "file://" + path + "/metadata.ini";
                var name = metaDataReader.value("name", "Unknown");
                var description = metaDataReader.value("description", "Unknown");
                var supportsToolTip = metaDataReader.value("supportsToolTip", false);
                var supportsPopup = metaDataReader.value("supportsPopup", false);
                var supportsPlayerIcon = metaDataReader.value("supportsPlayerIcon", false);
                var hasBasicVariant = metaDataReader.value("hasBasicVariant", false);

                var item = {
                    id: id,
                    path: path,
                    name: name,
                    description: description,
                    supportsToolTip: supportsToolTip,
                    supportsPopup: supportsPopup,
                    supportsPlayerIcon: supportsPlayerIcon,
                    hasBasicVariant: hasBasicVariant
                };

                styles.push(item);

                if (!root.currentStyle && id == currentStyleId) {
                    root.currentStyle = item;
                }
            }
        }

        reloadSelectedStyle();
    }

    Component.onCompleted: {
        var standardPaths = StandardPaths.standardLocations(StandardPaths.GenericDataLocation);

        for (var path in standardPaths) {
            var evalPath = standardPaths[path] + "/wmptoolbar/styles";
            var folderListModel = folderModel.createObject(root, { folder: evalPath, rootFolder: evalPath });
            if (folderListModel != null) {
                if (folderListModel.folder == evalPath) {
                    root.folderModels.push(folderListModel);
                }
            }
        }

        updateStyles();
    }

    Settings { id: metaDataReader }

    Component {
        id: folderModel

        FolderListModel {
            id: folderListModel

            showDirs: true
            showFiles: false

            onStatusChanged: {
                if (folderListModel.status == FolderListModel.Ready) {
                    root.updateStyles();
                }
            }
            onCountChanged: root.updateStyles();
        }
    }
}
