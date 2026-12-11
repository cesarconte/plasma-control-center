/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.components as PlasmaComponents3

PlasmaComponents3.Button {
    id: control

    property string iconName: ""
    // Rounded "pill" look
    property bool pillStyle: false
    // Highlight the button with the accent colour
    property bool accent: false

    icon.name: iconName
    highlighted: accent
}
