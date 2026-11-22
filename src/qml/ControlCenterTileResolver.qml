/*
    SPDX-FileCopyrightText: 2026 Cesar <yugurta@gmail.com>
    SPDX-License-Identifier: LGPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import CachyOS.UI
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.plasma.plasmoid
import org.kde.plasma.private.volume as PlasmaAudio

Item {
    id: tileResolver

    required property QtObject trayBridge

    PlasmaNM.Handler {
        id: nmHandler
    }

    function resolveComponent(itemId: string): Component {
        switch (itemId) {
        case "wifi": return wifiComponent;
        case "bluetooth": return bluetoothComponent;
        case "airplanemode": return airplaneModeComponent;
        case "airdrop": return airdropComponent;
        case "focus": return focusComponent;
        case "nightlight": return nightLightComponent;
        case "darkmode": return darkModeComponent;
        case "energy": return energyComponent;
        case "kscreen": return kscreenComponent;
        case "brightness": return brightnessComponent;
        case "volume": return volumeComponent;
        default: return extraTileComponent;
        }
    }

    Component {
        id: wifiComponent
        Loader {
            anchors.fill: parent
            sourceComponent: (root.ccTileSize("wifi") === "small") ? wifiSmall : wifiPill
            Component {
                id: wifiSmall
                CircleButton {
                    anchors.fill: parent
                    iconName: (popup.backend && popup.backend.wifiEnabled) ? "network-wireless-connected-symbolic" : "network-wireless-disconnected-symbolic"
                    active: popup.backend ? popup.backend.wifiEnabled : false
                    toolTipText: {
                        if (!popup.backend || !popup.backend.wifiEnabled) return i18n("Wi-Fi desactivado");
                        const ssid = popup.backend.wifiSsid;
                        return (ssid && ssid.length > 0) ? `Wi-Fi: ${ssid}` : i18n("Wi-Fi activado");
                    }
                    onClicked: if (popup.backend) popup.backend.toggleWifi()
                }
            }
            Component {
                id: wifiPill
                ConnectivityPill {
                    anchors.fill: parent
                    iconName: (popup.backend && popup.backend.wifiEnabled) ? "network-wireless-connected-symbolic" : "network-wireless-disconnected-symbolic"
                    title: i18n("Wi-Fi")
                    statusText: {
                        if (!popup.backend || !popup.backend.wifiEnabled) return i18n("Desactivado");
                        const ssid = popup.backend.wifiSsid;
                        return (ssid && ssid.length > 0) ? ssid : i18n("Activado");
                    }
                    active: popup.backend ? popup.backend.wifiEnabled : false
                    onToggled: if (popup.backend) popup.backend.toggleWifi()
                    onDetailsClicked: if (popup.backend) popup.backend.openNetworkSettings()
                }
            }
        }
    }

    Component {
        id: bluetoothComponent
        Loader {
            anchors.fill: parent
            sourceComponent: (root.ccTileSize("bluetooth") === "small") ? btSmall : btPill
            Component {
                id: btSmall
                CircleButton {
                    anchors.fill: parent
                    iconName: (popup.backend && popup.backend.bluetoothEnabled) ? "preferences-system-bluetooth-symbolic" : "bluetooth-disabled-symbolic"
                    active: popup.backend ? popup.backend.bluetoothEnabled : false
                    toolTipText: {
                        if (!popup.backend || !popup.backend.bluetoothEnabled) return i18n("Bluetooth desactivado");
                        const dev = popup.backend.bluetoothDevice;
                        return (dev && dev.length > 0) ? `Bluetooth: ${dev}` : i18n("Bluetooth activado");
                    }
                    onClicked: if (popup.backend) popup.backend.toggleBluetooth()
                }
            }
            Component {
                id: btPill
                ConnectivityPill {
                    anchors.fill: parent
                    iconName: (popup.backend && popup.backend.bluetoothEnabled) ? "preferences-system-bluetooth-symbolic" : "bluetooth-disabled-symbolic"
                    title: i18n("Bluetooth")
                    statusText: {
                        if (!popup.backend || !popup.backend.bluetoothEnabled) return i18n("Desactivado");
                        const dev = popup.backend.bluetoothDevice;
                        return (dev && dev.length > 0) ? dev : i18n("Activado");
                    }
                    active: popup.backend ? popup.backend.bluetoothEnabled : false
                    onToggled: if (popup.backend) popup.backend.toggleBluetooth()
                    onDetailsClicked: if (popup.backend) popup.backend.openBluetoothSettings()
                }
            }
        }
    }

    Component {
        id: airplaneModeComponent
        Loader {
            anchors.fill: parent
            sourceComponent: (root.ccTileSize("airplanemode") === "small") ? apSmall : apPill
            Component {
                id: apSmall
                CircleButton {
                    anchors.fill: parent
                    iconName: (nmHandler && PlasmaNM.Configuration.airplaneModeEnabled) ? "network-flightmode-on" : "network-flightmode-off"
                    active: nmHandler ? PlasmaNM.Configuration.airplaneModeEnabled : false
                    toolTipText: (nmHandler && PlasmaNM.Configuration.airplaneModeEnabled) ? i18n("Modo Avión: Activo") : i18n("Modo Avión: Inactivo")
                    onClicked: if (nmHandler) nmHandler.enableAirplaneMode(!PlasmaNM.Configuration.airplaneModeEnabled)
                }
            }
            Component {
                id: apPill
                QuickToggleTile {
                    anchors.fill: parent
                    iconName: (nmHandler && PlasmaNM.Configuration.airplaneModeEnabled) ? "network-flightmode-on" : "network-flightmode-off"
                    title: i18n("Modo Avión")
                    statusText: (nmHandler && PlasmaNM.Configuration.airplaneModeEnabled) ? i18n("Activo") : i18n("Inactivo")
                    active: nmHandler ? PlasmaNM.Configuration.airplaneModeEnabled : false
                    onToggled: if (nmHandler) nmHandler.enableAirplaneMode(!PlasmaNM.Configuration.airplaneModeEnabled)
                }
            }
        }
    }

    Component {
        id: airdropComponent
        Loader {
            anchors.fill: parent
            sourceComponent: (root.ccTileSize("airdrop") === "small") ? airdropSmall : airdropPill
            Component {
                id: airdropSmall
                CircleButton {
                    anchors.fill: parent
                    iconName: "kdeconnect-symbolic"
                    toolTipText: (popup.backend && popup.backend.kdeConnectConnected && popup.backend.kdeConnectDevice.length > 0)
                        ? i18n("KDE Connect: %1", popup.backend.kdeConnectDevice)
                        : i18n("KDE Connect")
                    active: popup.backend ? popup.backend.kdeConnectConnected : false
                    onClicked: if (popup.backend) popup.backend.openKdeConnect()
                }
            }
            Component {
                id: airdropPill
                ConnectivityPill {
                    anchors.fill: parent
                    iconName: "kdeconnect-symbolic"
                    title: i18n("KDE Connect")
                    statusText: {
                        if (popup.backend && popup.backend.kdeConnectConnected && popup.backend.kdeConnectDevice.length > 0) {
                            return popup.backend.kdeConnectDevice;
                        }
                        return i18n("Desconectado");
                    }
                    active: popup.backend ? popup.backend.kdeConnectConnected : false
                    onToggled: if (popup.backend) popup.backend.openKdeConnect()
                    onDetailsClicked: if (popup.backend) popup.backend.openKdeConnect()
                }
            }
        }
    }

    Component {
        id: focusComponent
        Loader {
            anchors.fill: parent
            sourceComponent: (root.ccTileSize("focus") === "small") ? focusSmall : focusPill
            Component {
                id: focusSmall
                CircleButton {
                    anchors.fill: parent
                    iconName: popup.notificationsInhibited ? "notifications-disabled-symbolic" : "notifications-symbolic"
                    active: popup.notificationsInhibited
                    activeColor: "#AF52DE"
                    toolTipText: popup.notificationsInhibited ? i18n("Concentración: No molestar") : i18n("Concentración: Desactivado")
                    onClicked: popup.toggleDoNotDisturb()
                }
            }
            Component {
                id: focusPill
                FocusPill {
                    anchors.fill: parent
                    active: popup.notificationsInhibited
                    activeColor: "#AF52DE"
                    statusText: popup.notificationsInhibited ? i18n("No molestar") : i18n("Desactivado")
                    onToggled: popup.toggleDoNotDisturb()
                }
            }
        }
    }

    Component {
        id: nightLightComponent
        Loader {
            anchors.fill: parent
            sourceComponent: (root.ccTileSize("nightlight") === "small") ? nlSmall : nlPill
            Component {
                id: nlSmall
                CircleButton {
                    anchors.fill: parent
                    iconName: "weather-clear-night-symbolic"
                    active: popup.backend ? popup.backend.nightLightActive : false
                    activeColor: "#FF9F0A"
                    toolTipText: (popup.backend && popup.backend.nightLightActive)
                        ? i18n("Luz nocturna: Activa")
                        : i18n("Luz nocturna: Inactiva")
                    onClicked: if (popup.backend) popup.backend.toggleNightLight()
                }
            }
            Component {
                id: nlPill
                QuickToggleTile {
                    anchors.fill: parent
                    iconName: "weather-clear-night-symbolic"
                    title: i18n("Luz nocturna")
                    statusText: (popup.backend && popup.backend.nightLightActive) ? i18n("Activa") : i18n("Inactiva")
                    active: popup.backend ? popup.backend.nightLightActive : false
                    activeColor: "#FF9F0A"
                    onToggled: if (popup.backend) popup.backend.toggleNightLight()
                }
            }
        }
    }

    Component {
        id: darkModeComponent
        Loader {
            anchors.fill: parent
            sourceComponent: (root.ccTileSize("darkmode") === "small") ? dmSmall : dmPill
            Component {
                id: dmSmall
                CircleButton {
                    anchors.fill: parent
                    iconName: (popup.backend && popup.backend.darkMode) ? "weather-clear-night-symbolic" : "weather-clear-symbolic"
                    active: popup.backend ? (popup.backend.themeMode === "dark" || popup.backend.themeMode === "auto") : false
                    toolTipText: {
                        if (!popup.backend) return i18n("Aspecto: Modo claro");
                        if (popup.backend.themeMode === "auto") return i18n("Aspecto: Automático");
                        if (popup.backend.themeMode === "dark") return i18n("Aspecto: Modo oscuro");
                        return i18n("Aspecto: Modo claro");
                    }
                    onClicked: if (popup.backend) popup.backend.cycleThemeMode()
                }
            }
            Component {
                id: dmPill
                QuickToggleTile {
                    anchors.fill: parent
                    iconName: (popup.backend && popup.backend.darkMode) ? "weather-clear-night-symbolic" : "weather-clear-symbolic"
                    title: i18n("Aspecto")
                    statusText: {
                        if (!popup.backend) return i18n("Modo claro");
                        if (popup.backend.themeMode === "auto") return i18n("Automático");
                        if (popup.backend.themeMode === "dark") return i18n("Modo oscuro");
                        return i18n("Modo claro");
                    }
                    active: popup.backend ? (popup.backend.themeMode === "dark" || popup.backend.themeMode === "auto") : false
                    onToggled: if (popup.backend) popup.backend.cycleThemeMode()
                }
            }
        }
    }

    Component {
        id: energyComponent
        Loader {
            anchors.fill: parent
            sourceComponent: {
                const s = root.ccTileSize("energy");
                if (s === "small") return energySmall;
                if (s === "large") return energyCard;
                return energyPill;
            }
            Component {
                id: energySmall
                CircleButton {
                    anchors.fill: parent
                    iconName: {
                        if (!popup.backend) return "battery-full-symbolic";
                        if (popup.backend.powerProfile === "performance") return "speedometer";
                        if (popup.backend.powerProfile === "power-saver") return "battery-low-symbolic";
                        return "battery-full-symbolic";
                    }
                    active: popup.backend ? (popup.backend.powerProfile === "performance") : false
                    toolTipText: {
                        if (!popup.backend) return i18n("Energía: Equilibrado");
                        if (popup.backend.powerProfile === "performance") return i18n("Energía: Rendimiento");
                        if (popup.backend.powerProfile === "power-saver") return i18n("Energía: Ahorro");
                        return i18n("Energía: Equilibrado");
                    }
                    onClicked: if (popup.backend) popup.backend.cyclePowerProfile()
                }
            }
            Component {
                id: energyCard
                EnergyCard {
                    anchors.fill: parent
                }
            }
            Component {
                id: energyPill
                QuickToggleTile {
                    anchors.fill: parent
                    iconName: {
                        if (!popup.backend) return "battery-full-symbolic";
                        if (popup.backend.powerProfile === "performance") return "speedometer";
                        if (popup.backend.powerProfile === "power-saver") return "battery-low-symbolic";
                        return "battery-full-symbolic";
                    }
                    title: i18n("Energía")
                    statusText: {
                        if (!popup.backend) return i18n("Equilibrado");
                        if (popup.backend.powerProfile === "performance") return i18n("Rendimiento");
                        if (popup.backend.powerProfile === "power-saver") return i18n("Ahorro de energía");
                        return i18n("Equilibrado");
                    }
                    active: popup.backend ? (popup.backend.powerProfile === "performance") : false
                    onToggled: if (popup.backend) popup.backend.cyclePowerProfile()
                }
            }
        }
    }

    Component {
        id: kscreenComponent
        Loader {
            anchors.fill: parent
            sourceComponent: (root.ccTileSize("kscreen") === "small") ? ksSmall : ksPill
            Component {
                id: ksSmall
                CircleButton {
                    anchors.fill: parent
                    iconName: "preferences-desktop-display-randr-symbolic"
                    toolTipText: i18n("Pantalla: Disposición y monitores")
                    active: true
                    onClicked: if (popup.backend) popup.backend.openDisplaySettings()
                }
            }
            Component {
                id: ksPill
                QuickToggleTile {
                    anchors.fill: parent
                    iconName: "preferences-desktop-display-randr-symbolic"
                    title: i18n("Pantalla")
                    statusText: i18n("Monitores")
                    active: true
                    onToggled: if (popup.backend) popup.backend.openDisplaySettings()
                }
            }
        }
    }

    Component {
        id: brightnessComponent
        Loader {
            anchors.fill: parent
            sourceComponent: (root.ccTileSize("brightness") === "small") ? brightSmall : brightFull
            Component {
                id: brightSmall
                CircleButton {
                    anchors.fill: parent
                    iconName: {
                        const maxB = Math.max(1, popup.backend ? popup.backend.brightnessMax : 100);
                        const curB = popup.backend ? popup.backend.brightness : 100;
                        const ratio = curB / maxB;
                        return (ratio < 0.33) ? "brightness-low-symbolic" : "brightness-high-symbolic";
                    }
                    active: true
                    toolTipText: {
                        const maxB = Math.max(1, popup.backend ? popup.backend.brightnessMax : 100);
                        const curB = popup.backend ? popup.backend.brightness : 100;
                        return i18n("Brillo: %1%", Math.round((curB / maxB) * 100));
                    }
                    onClicked: if (popup.backend) popup.backend.openDisplaySettings()
                }
            }
            Component {
                id: brightFull
                BrightnessSliderTile {
                    anchors.fill: parent
                    visible: popup.backend ? popup.backend.brightnessAvailable : true
                    onDetailsClicked: if (popup.backend) popup.backend.openDisplaySettings()
                }
            }
        }
    }

    Component {
        id: volumeComponent
        Loader {
            anchors.fill: parent
            sourceComponent: (root.ccTileSize("volume") === "small") ? volSmall : volFull
            Component {
                id: volSmall
                CircleButton {
                    anchors.fill: parent
                    iconName: {
                        const sink = PlasmaAudio.PreferredDevice.sink;
                        const isMuted = sink ? sink.muted : false;
                        const vol = sink ? (sink.volume / 65536.0) : 0.0;
                        if (isMuted || vol === 0) return "audio-volume-muted-symbolic";
                        if (vol < 0.33) return "audio-volume-low-symbolic";
                        if (vol < 0.66) return "audio-volume-medium-symbolic";
                        return "audio-volume-high-symbolic";
                    }
                    active: true
                    toolTipText: {
                        const sink = PlasmaAudio.PreferredDevice.sink;
                        const vol = sink ? Math.round((sink.volume / 65536.0) * 100) : 0;
                        return i18n("Sonido: %1%", vol);
                    }
                    onClicked: {
                        const sink = PlasmaAudio.PreferredDevice.sink;
                        if (sink) sink.muted = !sink.muted;
                    }
                    onRightClicked: if (popup.backend) popup.backend.openAudioSettings()
                }
            }
            Component {
                id: volFull
                AudioSliderTile {
                    anchors.fill: parent
                    onDetailsClicked: if (popup.backend) popup.backend.openAudioSettings()
                }
            }
        }
    }

    Component {
        id: extraTileComponent
        Item {
            id: extraTileRoot
            property string extraItemId: ""
            anchors.fill: parent

            readonly property var itemInfo: (extraItemId && typeof Plasmoid.extraItemInfo === "function")
                ? Plasmoid.extraItemInfo(extraItemId)
                : ({})
            readonly property string tileTitle: (itemInfo && itemInfo.title) ? itemInfo.title : trayBridge.extraTitle(extraItemId)
            readonly property string tileIcon: {
                if (extraItemId === "Easy Effects" || extraItemId === "com.github.wwmm.easyeffects" || tileTitle === "Easy Effects") {
                    return "com.github.wwmm.easyeffects-symbolic";
                }
                const ic = (itemInfo && itemInfo.iconName) ? itemInfo.iconName : trayBridge.extraIcon(extraItemId);
                return ic || "application-x-executable";
            }
            readonly property string tileStatus: {
                if (extraItemId === "Easy Effects" || extraItemId === "com.github.wwmm.easyeffects" || tileTitle === "Easy Effects") {
                    if (popup && popup.backend && popup.backend.easyEffectsPreset && popup.backend.easyEffectsPreset.length > 0) {
                        return popup.backend.easyEffectsPreset;
                    }
                }
                if (itemInfo && itemInfo.toolTipSubTitle && itemInfo.toolTipSubTitle.length > 0) {
                    return itemInfo.toolTipSubTitle;
                }
                const s = itemInfo ? itemInfo.status : "";
                if (s === "Active" || s === 1 || s === PlasmaCore.Types.ActiveStatus) {
                    return i18n("Activo");
                }
                return trayBridge.extraStatus(extraItemId);
            }

            Loader {
                anchors.fill: parent
                sourceComponent: {
                    const sz = root.ccTileSize(extraTileRoot.extraItemId);
                    if (sz === "small") return extraSmall;
                    if (sz === "large") return extraLarge;
                    return extraPill;
                }

                Component {
                    id: extraSmall
                    Item {
                        id: smallItem
                        anchors.fill: parent

                        CircleButton {
                            id: circleBtn
                            anchors.fill: parent
                            iconName: extraTileRoot.tileIcon
                            toolTipText: (extraTileRoot.tileStatus.length > 0)
                                ? (extraTileRoot.tileTitle + ": " + extraTileRoot.tileStatus)
                                : extraTileRoot.tileTitle
                            active: true
                            onClicked: {
                                const pos = Plasmoid.popupPosition(circleBtn, Math.round(circleBtn.width / 2), Math.round(circleBtn.height / 2));
                                Plasmoid.activateItemId(extraTileRoot.extraItemId, pos, circleBtn);
                            }
                            onRightClicked: mouse => {
                                const pos = Plasmoid.popupPosition(circleBtn, Math.round(mouse.x), Math.round(mouse.y));
                                Plasmoid.openContextMenuForItemId(extraTileRoot.extraItemId, pos, circleBtn);
                            }
                        }
                    }
                }

                Component {
                    id: extraLarge
                    Item {
                        id: largeItem
                        anchors.fill: parent

                        CardBackground {
                            id: cardLargeBg
                            anchors.fill: parent
                            interactive: true
                            hovered: largeMouse.containsMouse
                            pressed: largeMouse.pressed
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: CachyTheme.marginCard
                            spacing: CachyTheme.spacingSmall

                            Rectangle {
                                Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 2.4)
                                Layout.preferredHeight: Layout.preferredWidth
                                radius: Layout.preferredWidth / 2
                                color: CachyTheme.accentColor
                                border.width: 1
                                border.color: Qt.alpha(CachyTheme.accentColor, 0.8)

                                Behavior on color {
                                    ColorAnimation { duration: CachyTheme.animFast }
                                }

                                Kirigami.Icon {
                                    anchors.centerIn: parent
                                    implicitWidth: Kirigami.Units.iconSizes.medium
                                    implicitHeight: implicitWidth
                                    source: extraTileRoot.tileIcon
                                    isMask: true
                                    color: "#FFFFFF"
                                }
                            }

                            Item {
                                Layout.fillHeight: true
                            }

                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                text: extraTileRoot.tileTitle
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                color: CachyPalette.text
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                text: extraTileRoot.tileStatus
                                font.pixelSize: 11
                                color: CachyPalette.textSecondary
                                elide: Text.ElideRight
                                visible: text.length > 0
                            }
                        }

                        MouseArea {
                            id: largeMouse
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: mouse => {
                                const pos = Plasmoid.popupPosition(largeItem, Math.round(mouse.x), Math.round(mouse.y));
                                if (mouse.button === Qt.RightButton) {
                                    Plasmoid.openContextMenuForItemId(extraTileRoot.extraItemId, pos, largeItem);
                                } else {
                                    Plasmoid.activateItemId(extraTileRoot.extraItemId, pos, largeItem);
                                }
                            }
                        }

                        PlasmaComponents3.ToolTip {
                            delay: 450
                            text: {
                                const t = extraTileRoot.tileTitle;
                                const s = extraTileRoot.tileStatus;
                                return (s && s.length > 0 && s !== t) ? (t + " (" + s + ")") : t;
                            }
                            visible: largeItem.hovered || largeMouse.containsMouse
                        }
                    }
                }

                Component {
                    id: extraPill
                    ConnectivityPill {
                        anchors.fill: parent
                        iconName: extraTileRoot.tileIcon
                        title: extraTileRoot.tileTitle
                        statusText: extraTileRoot.tileStatus
                        active: true
                        onToggled: {
                            const pos = Plasmoid.popupPosition(this, Math.round(width / 2), Math.round(height / 2));
                            Plasmoid.activateItemId(extraTileRoot.extraItemId, pos, this);
                        }
                        onDetailsClicked: {
                            const pos = Plasmoid.popupPosition(this, Math.round(width / 2), Math.round(height / 2));
                            Plasmoid.openContextMenuForItemId(extraTileRoot.extraItemId, pos, this);
                        }
                    }
                }
            }
        }
    }
}
