/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: LGPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

QtObject {
    id: trayBridge

    property Item visualParent: null
    property var _trayRoleMap: ({})

    function getTrayRole(roleName: string, fallback: int): int {
        if (_trayRoleMap[roleName] !== undefined) {
            return _trayRoleMap[roleName];
        }
        const model = Plasmoid.systemTrayModel;
        if (model && typeof model.roleNames === "function") {
            const roles = model.roleNames();
            for (const k in roles) {
                _trayRoleMap[roles[k]] = Number(k);
            }
        }
        return (_trayRoleMap[roleName] !== undefined) ? _trayRoleMap[roleName] : fallback;
    }

    function extraRoleData(id: string, roleName: string, fallbackRole: int): var {
        const r = findTrayModelRow(id);
        if (r < 0) return undefined;
        const model = Plasmoid.systemTrayModel;
        if (!model) return undefined;
        const roleId = getTrayRole(roleName, fallbackRole);
        const idx = model.index(r, 0);
        return model.data(idx, roleId);
    }

    function findTrayModelRow(id: string): int {
        const model = Plasmoid.systemTrayModel;
        if (!model) return -1;
        const count = model.rowCount();
        for (let i = 0; i < count; ++i) {
            const idx = model.index(i, 0);
            if (model.data(idx, Qt.UserRole + 2) === id) {
                return i;
            }
        }
        const idRole = getTrayRole("Id", 371);
        for (let i = 0; i < count; ++i) {
            const idx = model.index(i, 0);
            if (model.data(idx, idRole) === id) {
                return i;
            }
        }
        const deRole = getTrayRole("DataEngineSource", 363);
        for (let i = 0; i < count; ++i) {
            const idx = model.index(i, 0);
            if (model.data(idx, deRole) === id) {
                return i;
            }
        }
        return -1;
    }

    function extraTitle(id: string): string {
        const r = findTrayModelRow(id);
        if (r < 0) return id;
        const idx = Plasmoid.systemTrayModel.index(r, 0);
        const t = extraRoleData(id, "Title", 375)
            || Plasmoid.systemTrayModel.data(idx, Qt.DisplayRole)
            || extraRoleData(id, "ToolTipTitle", 377);
        return (t && typeof t === "string" && t.length > 0) ? t : id;
    }

    function extraIcon(id: string): string {
        const r = findTrayModelRow(id);
        if (r < 0) return "application-x-executable";
        const iconName = extraRoleData(id, "IconName", 369);
        if (iconName && typeof iconName === "string" && iconName.length > 0) return iconName;
        const idx = Plasmoid.systemTrayModel.index(r, 0);
        return Plasmoid.systemTrayModel.data(idx, Qt.DecorationRole) || "application-x-executable";
    }

    function extraStatus(id: string): string {
        if (id === "Easy Effects" || id === "com.github.wwmm.easyeffects") {
            if (popup && popup.backend && popup.backend.easyEffectsPreset && popup.backend.easyEffectsPreset.length > 0) {
                return popup.backend.easyEffectsPreset;
            }
        }
        const sub = extraRoleData(id, "ToolTipSubTitle", 376);
        if (sub && typeof sub === "string" && sub.length > 0) return sub;
        const tt = extraRoleData(id, "ToolTipTitle", 377);
        const title = extraTitle(id);
        if (tt && typeof tt === "string" && tt.length > 0 && tt !== title) return tt;
        const r = findTrayModelRow(id);
        if (r >= 0) {
            const idx = Plasmoid.systemTrayModel.index(r, 0);
            const st = Plasmoid.systemTrayModel.data(idx, Qt.UserRole + 5);
            if (st === PlasmaCore.Types.ActiveStatus || st === "Active" || st === 1) {
                return i18n("Activo");
            }
        }
        return "";
    }

    function extraService(id: string): string {
        return extraRoleData(id, "DataEngineSource", 363) || "";
    }

    function activateExtra(id: string, visualItem: var, px: real, py: real): void {
        const s = extraService(id);
        if (!s) return;
        const itemIsMenu = Boolean(extraRoleData(id, "ItemIsMenu", 372));
        const target = visualItem || visualParent;
        const posX = (px !== undefined && !isNaN(px)) ? px : (target ? target.width / 2 : 0);
        const posY = (py !== undefined && !isNaN(py)) ? py : (target ? target.height / 2 : 0);
        const rawPos = target ? Plasmoid.popupPosition(target, Math.round(posX), Math.round(posY)) : Qt.point(0, 0);
        const pos = Qt.point(Math.round(rawPos.x), Math.round(rawPos.y));
        if (itemIsMenu) {
            Plasmoid.openContextMenu(s, pos, target);
        } else {
            Plasmoid.activate(s, pos, target);
        }
    }

    function openExtraMenu(id: string, visualItem: var, px: real, py: real): void {
        const s = extraService(id);
        if (!s) return;
        const target = visualItem || visualParent;
        const posX = (px !== undefined && !isNaN(px)) ? px : (target ? target.width / 2 : 0);
        const posY = (py !== undefined && !isNaN(py)) ? py : (target ? target.height / 2 : 0);
        const rawPos = target ? Plasmoid.popupPosition(target, Math.round(posX), Math.round(posY)) : Qt.point(0, 0);
        const pos = Qt.point(Math.round(rawPos.x), Math.round(rawPos.y));
        Plasmoid.openContextMenu(s, pos, target);
    }
}
