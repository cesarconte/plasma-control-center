/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: LGPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.kde.kirigami as Kirigami
import CachyOS.UI
import org.kde.plasma.plasmoid

Item {
    id: gridEngine

    property Flickable flickable: null
    property var allItems: []
    property int modelTick: 0

    readonly property int columns: 4
    readonly property int margin: CachyTheme.spacingLarge
    readonly property int gap: CachyTheme.spacingLarge
    readonly property real cell: Math.max(1, (width - gap * (columns - 1)) / columns)
    readonly property real rowHeight: Math.round(Math.max(cell * 0.72, Kirigami.Units.gridUnit * 3.5))

    property string draggedId: ""
    property int targetDropIndex: -1
    property real dragX: 0
    property real dragY: 0
    property real dragGrabX: 0
    property real dragGrabY: 0
    property real autoScrollStep: 0

    readonly property var board: computeBoard(allItems, modelTick, Plasmoid.configuration.controlCenterTileOrder, (typeof root !== "undefined") ? root.ccTileSizeMap : null)

    Timer {
        id: autoScrollTimer
        interval: 16
        repeat: true
        running: gridEngine.draggedId !== "" && gridEngine.autoScrollStep !== 0
        onTriggered: {
            if (!gridEngine.flickable) return;
            const fl = gridEngine.flickable;
            const maxY = Math.max(0, fl.contentHeight - fl.height);
            const oldY = fl.contentY;
            const newY = Math.max(0, Math.min(maxY, oldY + gridEngine.autoScrollStep));
            const delta = newY - oldY;
            if (Math.abs(delta) > 0.1) {
                fl.contentY = newY;
                gridEngine.dragY += delta;
                const curSlot = gridEngine.slotRect(gridEngine.draggedId);
                const centerX = gridEngine.dragX + curSlot.width / 2;
                const centerY = gridEngine.dragY + curSlot.height / 2;
                gridEngine.targetDropIndex = gridEngine.targetIndexAt(centerX, centerY);
            }
        }
    }

    function computeBoard(items, tick, userOrder, sizes) {
        const order = Array.from(userOrder || []);
        const sorted = Array.from(items || []);
        const weight = id => {
            const pos = order.indexOf(id);
            return pos >= 0 ? pos : order.length + items.indexOf(id);
        };
        sorted.sort((a, b) => weight(a) - weight(b));

        const occupied = [];
        const isFree = (r, c, rows, cols) => {
            for (let rr = r; rr < r + rows; ++rr) {
                for (let cc = c; cc < c + cols; ++cc) {
                    if (occupied[rr] && occupied[rr][cc]) {
                        return false;
                    }
                }
            }
            return true;
        };

        const slots = {};
        let usedRows = 0;

        for (const id of sorted) {
            const size = (typeof root !== "undefined") ? root.ccTileSize(id) : "medium";
            const cols = (typeof root !== "undefined") ? root.tileColumns(size) : 2;
            const rows = (typeof root !== "undefined") ? root.tileRows(size) : 1;
            let placed = false;

            for (let r = 0; !placed; ++r) {
                for (let c = 0; c + cols <= columns; ++c) {
                    if (isFree(r, c, rows, cols)) {
                        for (let rr = r; rr < r + rows; ++rr) {
                            occupied[rr] = occupied[rr] || [];
                            for (let cc = c; cc < c + cols; ++cc) {
                                occupied[rr][cc] = true;
                            }
                        }
                        slots[id] = { c: c, r: r, cols: cols, rows: rows };
                        usedRows = Math.max(usedRows, r + rows);
                        placed = true;
                        break;
                    }
                }
            }
        }

        return {
            slots: slots,
            order: sorted,
            rowCount: usedRows
        };
    }

    function slotRect(id: string): rect {
        const s = board.slots[id];
        if (!s) {
            return Qt.rect(0, 0, cell, rowHeight);
        }
        return Qt.rect(
            s.c * (cell + gap),
            s.r * (rowHeight + gap),
            s.cols * cell + (s.cols - 1) * gap,
            s.rows * rowHeight + (s.rows - 1) * gap
        );
    }

    function moveTileToIndex(fromId: string, toIndex: int): void {
        const order = Array.from(board.order);
        const fromIdx = order.indexOf(fromId);
        if (fromIdx < 0 || toIndex < 0 || toIndex >= order.length || fromIdx === toIndex) {
            return;
        }
        order.splice(fromIdx, 1);
        order.splice(toIndex, 0, fromId);
        Plasmoid.configuration.controlCenterTileOrder = order;
        modelTick++;
    }

    function moveTileByOffset(id: string, delta: int): void {
        const order = Array.from(board.order);
        const fromIdx = order.indexOf(id);
        if (fromIdx < 0) return;
        const toIdx = Math.max(0, Math.min(order.length - 1, fromIdx + delta));
        moveTileToIndex(id, toIdx);
    }

    function targetIndexAt(px: real, py: real): int {
        const order = board.order;
        if (order.length <= 1) return 0;

        for (let i = 0; i < order.length; ++i) {
            const rc = slotRect(order[i]);
            if (px >= rc.x && px <= rc.x + rc.width && py >= rc.y && py <= rc.y + rc.height) {
                return i;
            }
        }

        let bestIdx = 0;
        let bestDist = Infinity;
        for (let i = 0; i < order.length; ++i) {
            const rc = slotRect(order[i]);
            const cx = rc.x + rc.width / 2;
            const cy = rc.y + rc.height / 2;
            const d = Math.hypot(px - cx, py - cy);
            if (d < bestDist) {
                bestDist = d;
                bestIdx = i;
            }
        }
        return bestIdx;
    }

    function beginDrag(id: string, grabX: real, grabY: real): void {
        draggedId = id;
        dragGrabX = grabX;
        dragGrabY = grabY;
        targetDropIndex = board.order.indexOf(id);
        const rc = slotRect(id);
        dragX = rc.x;
        dragY = rc.y;
        autoScrollStep = 0;
    }

    function dragTo(id: string, px: real, py: real): void {
        if (draggedId !== id) return;
        dragX = px - dragGrabX;
        dragY = py - dragGrabY;

        if (gridEngine.flickable) {
            const edgeZone = Kirigami.Units.gridUnit * 2;
            const viewTop = flickable.contentY;
            const viewBottom = flickable.contentY + flickable.height;
            if (py - viewTop < edgeZone && flickable.contentY > 0) {
                autoScrollStep = -Math.max(2, (edgeZone - (py - viewTop)) * 0.25);
            } else if (viewBottom - py < edgeZone && flickable.contentY < flickable.contentHeight - flickable.height) {
                autoScrollStep = Math.max(2, (edgeZone - (viewBottom - py)) * 0.25);
            } else {
                autoScrollStep = 0;
            }
        }

        const curSlot = slotRect(id);
        const centerX = dragX + curSlot.width / 2;
        const centerY = dragY + curSlot.height / 2;
        targetDropIndex = targetIndexAt(centerX, centerY);
    }

    function endDrag(): void {
        if (draggedId !== "" && targetDropIndex >= 0) {
            const fromIndex = board.order.indexOf(draggedId);
            if (fromIndex >= 0 && targetDropIndex !== fromIndex) {
                moveTileToIndex(draggedId, targetDropIndex);
            }
        }
        draggedId = "";
        targetDropIndex = -1;
        autoScrollStep = 0;
    }

    // Visual placeholder showing target drop slot
    Rectangle {
        id: dropPlaceholder
        visible: gridEngine.draggedId !== "" && gridEngine.targetDropIndex >= 0
        readonly property rect targetRect: {
            if (gridEngine.draggedId === "" || gridEngine.targetDropIndex < 0) return Qt.rect(0, 0, 0, 0);
            const order = gridEngine.board.order;
            if (order.length === 0) return Qt.rect(0, 0, 0, 0);
            const idx = Math.max(0, Math.min(order.length - 1, gridEngine.targetDropIndex));
            const targetId = order[idx];
            const targetRc = gridEngine.slotRect(targetId);
            const draggedRc = gridEngine.slotRect(gridEngine.draggedId);
            return Qt.rect(targetRc.x, targetRc.y, draggedRc.width, draggedRc.height);
        }
        x: targetRect.x
        y: targetRect.y
        width: targetRect.width
        height: targetRect.height
        z: 10
        radius: Math.min(Kirigami.Units.gridUnit * 1.1, height / 2)
        color: Qt.alpha(CachyTheme.accentColor, 0.22)
        border.width: 2
        border.color: CachyPalette.accentText

        Behavior on x { NumberAnimation { duration: CachyTheme.animFast; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: CachyTheme.animFast; easing.type: Easing.OutCubic } }
        Behavior on width { NumberAnimation { duration: CachyTheme.animFast; easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: CachyTheme.animFast; easing.type: Easing.OutCubic } }
    }
}
