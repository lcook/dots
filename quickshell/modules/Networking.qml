import QtQuick

import Quickshell.Networking

import qs.components

Pill {
    id: root

    readonly property var activeWifiNetwork: wifi?.networks?.values?.find(network => network.connected) ?? null
    readonly property var devices: Networking.devices.values
    readonly property var wifi: devices.find(device => device.type === DeviceType.Wifi)
    readonly property bool wifiConnected: wifi?.connected ?? false
    readonly property var wired: devices.find(device => device.type === DeviceType.Wired)
    readonly property bool wiredConnected: wired?.connected ?? false

    icon: {
        if (wiredConnected)
            return "lan";
        if (wifiConnected)
            return "wifi";
        return "public_off";
    }
    text: {
        if (wiredConnected)
            return "Ethernet";
        if (wifiConnected)
            return activeWifiNetwork?.name || wifi.network?.name || "WiFi";
        return "Disconnected";
    }
}
