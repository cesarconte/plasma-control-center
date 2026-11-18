/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: LGPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import CachyOS.UI
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmaComponents3.ScrollView {
    id: controlCenterView

    property alias layout: ccTasks

    hoverEnabled: true
    background: null
    contentWidth: availableWidth
    implicitHeight: visible ? (ccTasks.height + ccTasks.margin) : 0

    onVisibleChanged: {
        if (visible) {
            ccTasks.modelTick++;
            if (popup && popup.backend) {
                popup.backend.refreshAll();
            }
        }
    }

    ControlCenterTrayBridge {
        id: trayBridge
        visualParent: controlCenterView
    }

    ControlCenterTileResolver {
        id: tileResolver
        trayBridge: trayBridge
    }

    Flickable {
        id: flickable

        anchors.fill: parent
        contentWidth: width
        contentHeight: ccTasks.height + ccTasks.margin
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds
        interactive: ccTasks.draggedId === ""
        clip: true

        Item {
            id: ccTasks
            clip: true

            readonly property int columns: gridEngine.columns
            readonly property int margin: gridEngine.margin
            readonly property int gap: gridEngine.gap
            readonly property real cell: gridEngine.cell
            readonly property real rowHeight: gridEngine.rowHeight

            // Dragging state (edit mode) aliased to grid engine
            property alias draggedId: gridEngine.draggedId
            property alias targetDropIndex: gridEngine.targetDropIndex
            property alias dragX: gridEngine.dragX
            property alias dragY: gridEngine.dragY
            property alias dragGrabX: gridEngine.dragGrabX
            property alias dragGrabY: gridEngine.dragGrabY
            property alias autoScrollStep: gridEngine.autoScrollStep

            property int modelTick: 0
            readonly property real scrollBarReserve: 0

            x: margin
            width: controlCenterView.width - margin * 2 - scrollBarReserve
            height: gridEngine.board.rowCount > 0 ? gridEngine.board.rowCount * (rowHeight + gap) - gap : 0

            activeFocusOnTab: true

            readonly property var builtInItems: [
                "wifi", "bluetooth", "airplanemode", "airdrop", "focus",
                "nightlight", "darkmode", "energy", "kscreen",
                "brightness", "volume"
            ]

            function isTileVisible(id: string): bool {
                const extra = Array.from(Plasmoid.configuration.extraItems || []);
                const shown = Array.from(Plasmoid.configuration.shownItems || []);
                const ccItems = Array.from(Plasmoid.configuration.controlCenterItems || []);
                const disabledSni = Array.from(Plasmoid.configuration.disabledStatusNotifiers || []);

                if (disabledSni.includes(id) || shown.includes(id)) {
                    return false;
                }

                const pluginMap = {
                    "darkmode": "org.cesar.plasmacontrolcenter.darkmode",
                    "focus": "org.cesar.plasmacontrolcenter.donotdisturb",
                    "airplanemode": "org.cesar.plasmacontrolcenter.airplanemode",
                    "airdrop": "org.kde.kdeconnect",
                    "energy": "org.kde.plasma.battery",
                    "volume": "org.kde.plasma.volume",
                    "brightness": "org.kde.plasma.brightness",
                    "wifi": "org.kde.plasma.networkmanagement",
                    "bluetooth": "org.kde.plasma.bluetooth",
                    "nightlight": "org.kde.plasma.nightcolorcontrol",
                    "kscreen": "org.kde.kscreen"
                };

                const pluginId = pluginMap[id];
                if (pluginId) {
                    if (disabledSni.includes(pluginId) || shown.includes(pluginId)) {
                        return false;
                    }
                    const modularPlugins = [
                        "org.cesar.plasmacontrolcenter.darkmode",
                        "org.cesar.plasmacontrolcenter.donotdisturb",
                        "org.cesar.plasmacontrolcenter.airplanemode"
                    ];
                    if (modularPlugins.includes(pluginId)) {
                        if (!extra.includes(pluginId)) return false;
                    }
                    if (ccItems.length > 0 && !ccItems.includes(pluginId) && !ccItems.includes(id)) {
                        return false;
                    }
                } else {
                    if (ccItems.length > 0 && !ccItems.includes(id)) {
                        return false;
                    }
                }

                return true;
            }

            readonly property var builtInVisible: {
                modelTick;
                return builtInItems.filter(id => isTileVisible(id));
            }

            readonly property var extraVisible: {
                modelTick;
                const list = [];
                const ccItems = Array.from(Plasmoid.configuration.controlCenterItems || []);
                const builtInPluginIds = [
                    "wifi", "bluetooth", "airdrop", "airplanemode", "focus", "nightlight", "darkmode", "energy", "brightness", "volume", "kscreen",
                    "org.cesar.plasmacontrolcenter.darkmode",
                    "org.cesar.plasmacontrolcenter.donotdisturb",
                    "org.cesar.plasmacontrolcenter.airplanemode",
                    "org.kde.plasma.battery",
                    "org.kde.plasma.networkmanagement",
                    "org.kde.plasma.bluetooth",
                    "org.kde.plasma.volume",
                    "org.kde.plasma.brightness",
                    "org.kde.plasma.nightcolorcontrol",
                    "org.kde.kscreen",
                    "org.kde.kdeconnect"
                ];
                for (const item of ccItems) {
                    if (!builtInPluginIds.includes(item) && !list.includes(item) && isTileVisible(item)) {
                        list.push(item);
                    }
                }
                return list;
            }

            readonly property var allItems: builtInVisible.concat(extraVisible)

            // Grid engine delegation
            ControlCenterGridEngine {
                id: gridEngine
                flickable: flickable
                allItems: ccTasks.allItems
                modelTick: ccTasks.modelTick
                width: ccTasks.width
                height: ccTasks.height
            }

            readonly property var board: gridEngine.board
            function slotRect(id: string): rect { return gridEngine.slotRect(id); }
            function moveTileToIndex(fromId: string, toIndex: int): void { gridEngine.moveTileToIndex(fromId, toIndex); }
            function moveTileByOffset(id: string, delta: int): void { gridEngine.moveTileByOffset(id, delta); }
            function targetIndexAt(px: real, py: real): int { return gridEngine.targetIndexAt(px, py); }
            function beginDrag(id: string, grabX: real, grabY: real): void { gridEngine.beginDrag(id, grabX, grabY); }
            function dragTo(id: string, px: real, py: real): void { gridEngine.dragTo(id, px, py); }
            function endDrag(): void { gridEngine.endDrag(); }

            // Tray bridge delegation
            function extraTitle(id: string): string { return trayBridge.extraTitle(id); }
            function extraIcon(id: string): string { return trayBridge.extraIcon(id); }
            function extraStatus(id: string): string { return trayBridge.extraStatus(id); }
            function extraService(id: string): string { return trayBridge.extraService(id); }
            function activateExtra(id: string, visualItem: var, px: real, py: real): void { trayBridge.activateExtra(id, visualItem, px, py); }
            function openExtraMenu(id: string, visualItem: var, px: real, py: real): void { trayBridge.openExtraMenu(id, visualItem, px, py); }

            Connections {
                target: Plasmoid.configuration
                function onControlCenterTileOrderChanged() { ccTasks.modelTick++; }
                function onControlCenterTileSizesChanged() { ccTasks.modelTick++; }
                function onControlCenterItemsChanged() { ccTasks.modelTick++; }
                function onExtraItemsChanged() { ccTasks.modelTick++; }
                function onShownItemsChanged() { ccTasks.modelTick++; }
                function onHiddenItemsChanged() { ccTasks.modelTick++; }
                function onDisabledStatusNotifiersChanged() { ccTasks.modelTick++; }
            }

            Connections {
                target: Plasmoid.systemTrayModel
                function onRowsInserted() { ccTasks.modelTick++; }
                function onRowsRemoved() { ccTasks.modelTick++; }
                function onModelReset() { ccTasks.modelTick++; }
                function onDataChanged() { ccTasks.modelTick++; }
            }

            Connections {
                target: (typeof root !== "undefined") ? root.controlCenterExtraModel : null
                function onCountChanged() { ccTasks.modelTick++; }
            }

            // Repeater of Control Center Tiles
            Repeater {
                id: tileRepeater
                model: ccTasks.allItems

                delegate: Item {
                    id: ccTile
                    required property int index
                    required property string modelData

                    readonly property string itemId: modelData
                    readonly property rect tileRect: ccTasks.slotRect(itemId)
                    readonly property bool dragged: ccTasks.draggedId === itemId

                    x: dragged ? ccTasks.dragX : tileRect.x
                    y: dragged ? ccTasks.dragY : tileRect.y
                    width: tileRect.width
                    height: tileRect.height
                    z: dragged ? 100 : 1
                    scale: dragged ? 1.05 : 1
                    opacity: dragged ? 0.92 : 1

                    Behavior on x { enabled: !ccTile.dragged; NumberAnimation { duration: CachyTheme.animNormal; easing.type: Easing.OutCubic } }
                    Behavior on y { enabled: !ccTile.dragged; NumberAnimation { duration: CachyTheme.animNormal; easing.type: Easing.OutCubic } }
                    Behavior on width { NumberAnimation { duration: CachyTheme.animFast; easing.type: Easing.OutCubic } }
                    Behavior on height { NumberAnimation { duration: CachyTheme.animFast; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: CachyTheme.animFast; easing.type: Easing.OutCubic } }

                    Loader {
                        id: tileLoader
                        anchors.fill: parent
                        sourceComponent: tileResolver.resolveComponent(ccTile.itemId)
                        onLoaded: {
                            if (item && item.hasOwnProperty("extraItemId")) {
                                item.extraItemId = ccTile.itemId;
                            }
                        }
                    }

                    TileEditOverlay {
                        itemId: ccTile.itemId
                        boardLayout: ccTasks
                    }
                }
            }
        }
    }
}
