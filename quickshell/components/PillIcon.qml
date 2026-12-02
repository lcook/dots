import QtQuick

import qs.theme

Rectangle {
    id: root

    property string icon: ""
    property color iconBackground: Theme.background
    property color iconColor: Theme.accent

    color: root.iconBackground
    height: parent.height
    radius: height
    width: height

    Text {
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: 6
        color: root.iconColor
        font.family: Theme.iconFont
        font.pixelSize: Theme.iconSize
        font.variableAxes: Theme.iconAxes
        text: root.icon
    }
}
