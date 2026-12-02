import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.components

import qs.theme

Pill {
    implicitWidth: row.implicitWidth + 35

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: 10

        Repeater {
            model: 5

            Rectangle {
                readonly property bool hasClients: workspace?.toplevels.values.length > 0
                required property int index
                readonly property var workspace: Hyprland.workspaces.values.find(w => w.id === workspaceId)
                readonly property int workspaceId: index + 1

                border.color: workspace?.urgent ? Theme.urgent : "transparent"
                border.width: 3
                color: hasClients ? Theme.accent : "#322A23"
                implicitHeight: 15
                implicitWidth: workspace?.active ? 40 : 20
                radius: width

                Behavior on implicitWidth {
                    NumberAnimation {
                        duration: 300
                        easing.type: Easing.OutQuint
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = '" + workspaceId + "' })")
                }
            }
        }
    }
}
