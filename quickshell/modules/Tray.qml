import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray

import qs.components
import qs.theme

Pill {
    id: root

    property var window

    implicitWidth: row.implicitWidth + 35
    visible: SystemTray.items.values.length > 0

    RowLayout {
        id: row

        anchors.centerIn: parent

        Repeater {
            model: SystemTray.items

            delegate: Item {
                required property SystemTrayItem modelData

                Layout.preferredHeight: 16
                Layout.preferredWidth: 16

                Image {
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    source: modelData.icon
                    sourceSize.height: 16
                    sourceSize.width: 16
                }
                MouseArea {
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton) {
                            modelData.activate();
                        } else if (mouse.button === Qt.RightButton) {
                            if (modelData.hasMenu && root.window) {
                                var pos = mapToItem(root.window.contentItem, 0, height);
                                modelData.display(root.window, pos.x, pos.y);
                            }
                        }
                    }
                }
            }
        }
    }
}
