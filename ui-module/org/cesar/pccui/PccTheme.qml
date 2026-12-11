/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma Singleton

import QtQuick
import org.kde.kirigami as Kirigami

// Design tokens built purely on Plasma/Kirigami: follow the user's colour scheme.
QtObject {
    readonly property SystemPalette palette: SystemPalette { colorGroup: SystemPalette.Active }

    readonly property color accentColor: palette.highlight

    readonly property int animFast: Kirigami.Units.shortDuration
    readonly property int animNormal: Kirigami.Units.longDuration

    readonly property int spacingSmall: Kirigami.Units.smallSpacing
    readonly property int spacingMedium: Kirigami.Units.largeSpacing
    readonly property int spacingLarge: Kirigami.Units.gridUnit
    readonly property int marginCard: Kirigami.Units.largeSpacing

    function withAlpha(c: color, a: real): color {
        return Qt.alpha(c, a);
    }
}
