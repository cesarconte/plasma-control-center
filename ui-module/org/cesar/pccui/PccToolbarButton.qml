/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.components as PlasmaComponents3

PlasmaComponents3.ToolButton {
    id: control

    property string iconName: ""
    property string tooltipText: ""

    icon.name: iconName
    display: PlasmaComponents3.AbstractButton.IconOnly

    PlasmaComponents3.ToolTip {
        text: control.tooltipText
        visible: control.hovered && text.length > 0
    }
}
