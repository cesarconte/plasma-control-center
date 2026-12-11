/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma Singleton

import QtQuick

// Colours derived from the active Plasma colour scheme.
QtObject {
    readonly property SystemPalette sys: SystemPalette { colorGroup: SystemPalette.Active }

    readonly property color text: sys.windowText
    readonly property color textSecondary: Qt.alpha(sys.windowText, 0.65)
    readonly property color cardBackground: Qt.alpha(sys.windowText, 0.10)
    readonly property color specularBorder: Qt.alpha(sys.windowText, 0.18)
    readonly property color dividerColor: Qt.alpha(sys.windowText, 0.15)
}
