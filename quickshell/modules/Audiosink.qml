import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

import qs.components

Pill {
    readonly property bool bluetooth: ready && ((sink.properties && Object.keys(sink.properties).some(key => key.toLowerCase().includes("bluez") || key.toLowerCase().includes("bluetooth"))) || String(sink.name || "").startsWith("bluez_"))
    readonly property string bluetoothName: {
        if (!bluetooth)
            return "";

        if (sink.description)
            return sink.description;
        if (sink.nickname)
            return sink.nickname;

        const properties = sink.properties || {};
        return properties["device.name"] || properties["device.nick"] || sink.name;
    }
    readonly property bool muted: ready && sink.audio.muted
    readonly property bool ready: sink && sink.ready
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property int vol: ready ? Math.round(sink.audio.volume * 100) : 0

    icon: {
        if (bluetooth && muted)
            return "bluetooth_disabled";
        if (bluetooth)
            return "bluetooth";
        if (muted)
            return "volume_off";

        if (vol === 0)
            return "volume_mute";
        if (vol < 34)
            return "volume_down";

        return "volume_up";
    }
    text: {
        if (!ready)
            return "_";
        if (muted)
            return bluetooth ? `${bluetoothName} (Muted)` : "Muted";

        return bluetooth ? `${bluetoothName} (${vol}%)` : vol + "%";
    }

    MouseArea {
        acceptedButtons: Qt.LeftButton
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            if (ready) {
                sink.audio.muted = !sink.audio.muted;
            }
        }
        onWheel: wheel => {
            if (!ready)
                return;

            let step = 0.01;
            let currentVol = sink.audio.volume;

            if (wheel.angleDelta.y > 0) {
                sink.audio.volume = Math.min(1.0, currentVol + step);
            } else if (wheel.angleDelta.y < 0) {
                sink.audio.volume = Math.max(0.0, currentVol - step);
            }
        }
    }
    PwObjectTracker {
        objects: [sink]
    }
}
