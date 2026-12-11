/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.cesar.pccui

Item {
    id: root

    clip: true

    property string iconName: ""
    property string title: ""
    property string statusText: ""
    property bool active: false
    property color activeColor: PccTheme.accentColor

    signal toggled()
    signal detailsClicked()

    implicitWidth: Kirigami.Units.gridUnit * 12
    implicitHeight: Math.round(Kirigami.Units.gridUnit * 3.2)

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
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                root.detailsClicked();
            } else {
                root.toggled();
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: PccTheme.marginCard
        spacing: PccTheme.spacingMedium

        // Icono circular consistente
        Rectangle {
            Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 2.0)
            Layout.preferredHeight: Layout.preferredWidth
            radius: Layout.preferredWidth / 2
            color: root.active ? root.activeColor : Qt.alpha(PccPalette.text, 0.12)
            border.width: 1
            border.color: root.active ? Qt.alpha(root.activeColor, 0.8) : PccPalette.specularBorder

            Behavior on color {
                ColorAnimation { duration: PccTheme.animFast }
            }

            Kirigami.Icon {
                anchors.centerIn: parent
                implicitWidth: Kirigami.Units.iconSizes.smallMedium
                implicitHeight: implicitWidth
                source: root.iconName
                isMask: true
                color: root.active ? "#FFFFFF" : PccPalette.text
            }
        }

        // Título y estado
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: root.title
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: PccPalette.text
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: root.statusText
                font.pixelSize: 11
                color: PccPalette.textSecondary
                elide: Text.ElideRight
            }
        }
    }
}
