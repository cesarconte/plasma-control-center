/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.cesar.pccui
import org.kde.plasma.plasmoid

Item {
    id: root

    clip: true

    readonly property var backend: Plasmoid.backend

    signal clicked()
    signal detailsClicked()

    readonly property real maxB: Math.max(1, root.backend ? root.backend.brightnessMax : 100)
    readonly property real curB: root.backend ? root.backend.brightness : 100
    readonly property real brightnessRatio: curB / maxB

    implicitWidth: Kirigami.Units.gridUnit * 12
    implicitHeight: Math.round(Kirigami.Units.gridUnit * 4.4)

    CardBackground {
        id: bg
        anchors.fill: parent
        interactive: true
        hovered: tileMouse.containsMouse || slider.hovered
        pressed: tileMouse.pressed
    }

    MouseArea {
        id: tileMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                if (root.backend) root.backend.openDisplaySettings();
            } else {
                root.clicked();
                root.detailsClicked();
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: PccTheme.marginCard
        spacing: PccTheme.spacingSmall

        // Header row: Título "Pantalla" + Porcentaje + Botón ajustes de pantalla
        RowLayout {
            Layout.fillWidth: true
            spacing: PccTheme.spacingSmall

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: i18n("Pantalla")
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: PccPalette.text
                elide: Text.ElideRight
            }

            Text {
                text: Math.round(root.brightnessRatio * 100) + "%"
                font.pixelSize: 11
                color: PccPalette.textSecondary
            }

            PccToolbarButton {
                id: displayBtn
                iconName: "preferences-desktop-display-randr"
                tooltipText: i18n("Ajustes de pantalla")
                Layout.preferredWidth: 22
                Layout.preferredHeight: 22
                onClicked: {
                    root.clicked();
                    root.detailsClicked();
                }
            }
        }

        // Slider row: Thick Liquid Glass capsule slider (macOS Golden Gate)
        PccCapsuleSlider {
            id: slider
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            from: 0.0
            to: 1.0
            stepSize: 0.01
            value: root.brightnessRatio

            iconName: (root.brightnessRatio < 0.33) ? "brightness-low-symbolic" : "brightness-high-symbolic"

            onMoved: {
                if (root.backend) {
                    root.backend.brightness = Math.round(value * root.maxB);
                }
            }
        }
    }
}
