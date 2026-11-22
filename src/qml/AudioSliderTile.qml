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
import org.kde.plasma.private.volume as PlasmaAudio

Item {
    id: root

    clip: true

    readonly property var backend: Plasmoid.backend

    signal clicked()
    signal detailsClicked()

    readonly property var currentSink: PlasmaAudio.PreferredDevice.sink
    readonly property real volumePercent: currentSink ? (currentSink.volume / 65536.0) : 0.0
    readonly property bool isMuted: currentSink ? currentSink.muted : false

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
                if (root.backend) root.backend.openAudioSettings();
            } else {
                root.clicked();
                root.detailsClicked();
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: CachyTheme.marginCard
        spacing: CachyTheme.spacingSmall

        // Header row: Título "Sonido" + Porcentaje + Botón detalles/salida
        RowLayout {
            Layout.fillWidth: true
            spacing: CachyTheme.spacingSmall

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: i18n("Sonido")
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: CachyPalette.text
                elide: Text.ElideRight
            }

            Text {
                text: Math.round(root.volumePercent * 100) + "%"
                font.pixelSize: 11
                color: CachyPalette.textSecondary
            }

            CachyToolbarButton {
                id: outputBtn
                iconName: "audio-speakers"
                tooltipText: i18n("Dispositivos de salida de audio")
                Layout.preferredWidth: 22
                Layout.preferredHeight: 22
                onClicked: {
                    root.clicked();
                    root.detailsClicked();
                }
            }
        }

        // Slider row: Thick Liquid Glass capsule slider (macOS Golden Gate)
        CachyCapsuleSlider {
            id: slider
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            from: 0.0
            to: 1.0
            stepSize: 0.01
            value: root.volumePercent

            iconName: {
                if (root.isMuted || root.volumePercent === 0) return "audio-volume-muted-symbolic";
                if (root.volumePercent < 0.33) return "audio-volume-low-symbolic";
                if (root.volumePercent < 0.66) return "audio-volume-medium-symbolic";
                return "audio-volume-high-symbolic";
            }

            onMoved: {
                if (root.currentSink) {
                    root.currentSink.volume = Math.round(value * 65536);
                }
            }
        }
    }
}
