/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Controls.Basic as Basic
import org.kde.kirigami as Kirigami

// Thick capsule slider with a leading icon.
Basic.Slider {
    id: control

    property string iconName: ""

    implicitHeight: 32
    leftPadding: 0
    rightPadding: 0
    topPadding: 0
    bottomPadding: 0

    background: Rectangle {
        radius: height / 2
        color: Qt.alpha(Kirigami.Theme.textColor, 0.15)
        border.width: 1
        border.color: Qt.alpha(Kirigami.Theme.textColor, 0.18)
        clip: true

        Rectangle {
            width: Math.max(parent.height, control.visualPosition * parent.width)
            height: parent.height
            radius: height / 2
            color: Kirigami.Theme.highlightColor
        }

        Kirigami.Icon {
            anchors.verticalCenter: parent.verticalCenter
            x: Kirigami.Units.smallSpacing * 2
            width: Kirigami.Units.iconSizes.small
            height: width
            source: control.iconName
            isMask: true
            color: Kirigami.Theme.highlightedTextColor
        }
    }

    handle: Item {
        implicitWidth: 0
        implicitHeight: 0
    }
}
