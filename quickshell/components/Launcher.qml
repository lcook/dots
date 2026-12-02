import QtQuick
import QtQuick.Controls

import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import qs.theme

PanelWindow {
    id: root

    property string ipcTarget: "launcher"
    property var items: []
    property var launchCallback: function (index) {
        root.results[index]?.execute?.();
        root.close();
    }
    property string placeholderText: "Search..."
    property var results: []
    property var searchCallback: function (query) {
        const normalized = query.toLowerCase().trim();
        root.results = normalized === "" ? root.items : root.items.filter(item => {
            const name = (item.name ?? item).toString().toLowerCase();
            return name.includes(normalized);
        });
        root.selectedIndex = 0;
    }
    property int selectedIndex: 0

    function close() {
        launcher.yOffset = -root.height;
        overlay.opacity = 0;
        closeTimer.restart();
    }
    function launch(index) {
        if (results.length !== 0)
            launchCallback(index);
    }
    function moveSelection(direction) {
        if (results.length === 0)
            return;
        selectedIndex += direction;
        if (selectedIndex < 0)
            selectedIndex = results.length - 1;
        if (selectedIndex >= results.length)
            selectedIndex = 0;

        resultsList.positionViewAtIndex(selectedIndex, ListView.Contain);
    }
    function open() {
        closeTimer.stop();
        visible = true;
        results = items;
        search.text = "";
        selectedIndex = 0;
        overlay.opacity = 1;
        launcher.yOffset = -root.height;

        Qt.callLater(function () {
            launcher.yOffset = 0;
        });

        search.forceActiveFocus();
    }
    function toggle() {
        visible ? close() : open();
    }

    WlrLayershell.aboveWindows: true
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: false

    IpcHandler {
        function toggle() {
            root.toggle();
        }

        target: root.ipcTarget
    }
    anchors {
        bottom: true
        left: true
        right: true
        top: true
    }
    Rectangle {
        id: overlay

        anchors.fill: parent
        color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.9)
        opacity: 0

        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }
    Item {
        id: launcher

        property real yOffset: -root.height

        anchors.centerIn: parent
        height: 70 + resultsContainer.height
        width: 500

        transform: Translate {
            y: launcher.yOffset
        }
        Behavior on yOffset {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutCubic
            }
        }

        Row {
            id: inputRow

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            height: 70
            width: parent.width

            TextField {
                id: search

                color: Theme.foreground
                focus: true
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                height: parent.height
                placeholderText: root.placeholderText
                placeholderTextColor: Qt.rgba(Theme.foreground.r, Theme.foreground.g, Theme.foreground.b, 0.8)
                width: parent.width - 50

                background: Rectangle {
                    color: "transparent"
                }

                Keys.onDownPressed: root.moveSelection(1)
                Keys.onEnterPressed: root.launch(root.selectedIndex)
                Keys.onEscapePressed: root.close()
                Keys.onReturnPressed: root.launch(root.selectedIndex)
                Keys.onUpPressed: root.moveSelection(-1)
                onTextChanged: root.searchCallback(text)
            }
        }
        Item {
            id: resultsContainer

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: inputRow.bottom
            clip: true
            height: Math.min(resultsList.contentHeight, 8 * 32)

            Behavior on height {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            ListView {
                id: resultsList

                anchors.fill: parent
                clip: true
                interactive: false
                model: root.results

                Behavior on contentY {
                    NumberAnimation {
                        duration: 150
                        easing.type: Easing.OutCubic
                    }
                }
                delegate: Item {
                    required property int index
                    required property var modelData

                    height: 20
                    width: resultsList.width

                    Text {
                        anchors.fill: parent
                        color: root.selectedIndex === index ? Theme.accent : Theme.foreground
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                        opacity: root.selectedIndex === index ? 1 : 0.55
                        text: modelData.name ?? modelData
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
    Timer {
        id: closeTimer

        interval: 300

        onTriggered: root.visible = false
    }
}
