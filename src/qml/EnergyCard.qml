/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import CachyOS.UI
import org.kde.plasma.plasmoid

Item {
    id: root

    clip: true

    readonly property var backend: Plasmoid.backend
    readonly property bool isPerformance: root.backend && root.backend.powerProfile === "performance"

    implicitWidth: Kirigami.Units.gridUnit * 12
    implicitHeight: Math.round(Kirigami.Units.gridUnit * 5.9)

    CardBackground {
        id: bg
        anchors.fill: parent
        interactive: true
        hovered: mouseArea.containsMouse
        pressed: mouseArea.pressed
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.backend) root.backend.cyclePowerProfile()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: CachyTheme.marginCard
        spacing: CachyTheme.spacingSmall

        // Icono circular grande superior
        Rectangle {
            Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 2.4)
            Layout.preferredHeight: Layout.preferredWidth
            radius: Layout.preferredWidth / 2
            color: root.isPerformance
                ? CachyTheme.accentColor
                : Qt.alpha(CachyPalette.text, 0.12)
            border.width: 1
            border.color: root.isPerformance ? Qt.alpha(CachyTheme.accentColor, 0.8) : CachyPalette.specularBorder

            Behavior on color {
                ColorAnimation { duration: CachyTheme.animFast }
            }

            Kirigami.Icon {
                anchors.centerIn: parent
                implicitWidth: Kirigami.Units.iconSizes.medium
                implicitHeight: implicitWidth
                source: {
                    if (!root.backend) return "battery-full-symbolic";
                    if (root.backend.powerProfile === "performance") return "speedometer-symbolic";
                    if (root.backend.powerProfile === "power-saver") return "battery-low-symbolic";
                    return "battery-full-symbolic";
                }
                isMask: true
                color: root.isPerformance ? "#FFFFFF" : CachyPalette.text
            }
        }

        Item {
            Layout.fillHeight: true
        }

        // Título y estado
        Text {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            text: i18n("Energía")
            font.pixelSize: 13
            font.weight: Font.DemiBold
            color: CachyPalette.text
            elide: Text.ElideRight
        }

        Text {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            text: {
                if (!root.backend) return i18n("Equilibrado");
                if (root.backend.powerProfile === "performance") return i18n("Rendimiento");
                if (root.backend.powerProfile === "power-saver") return i18n("Ahorro de energía");
                return i18n("Equilibrado");
            }
            font.pixelSize: 11
            color: CachyPalette.textSecondary
            elide: Text.ElideRight
        }
    }
}
