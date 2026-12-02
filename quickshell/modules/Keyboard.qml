import QtQuick

import Quickshell
import Quickshell.Io

import qs.components

Pill {
    id: root

    property string layout: ""

    icon: "keyboard_alt"
    text: layout

    MouseArea {
        acceptedButtons: Qt.LeftButton
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            switchLayout.running = true;
        }
    }
    Process {
        id: switchLayout

        command: ["hyprctl", "switchxkblayout", "current", "next"]

        onExited: {
            keyboardProcess.running = true;
        }
    }
    Process {
        id: keyboardProcess

        command: ["hyprctl", "devices", "-j"]

        stdout: StdioCollector {
            onStreamFinished: {
                const keyboards = JSON.parse(text).keyboards;
                const keyboard = keyboards.find(k => k.main);

                if (keyboard)
                    root.layout = keyboard.active_keymap;
            }
        }

        Component.onCompleted: running = true
    }
}
