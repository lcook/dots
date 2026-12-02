import QtQuick
import QtQuick.Layouts

import qs.theme

Rectangle {
    id: root

    property string icon: ""
    property color iconColor: Theme.accent
    property bool invert: false
    property string text: ""

    color: root.invert ? Theme.accent : Theme.background
    implicitHeight: Theme.moduleHeight
    implicitWidth: row.width
    radius: height

    Row {
        id: row

        height: parent.height

        PillIcon {
            icon: root.icon
            iconBackground: root.color
            iconColor: root.invert ? Theme.background : Theme.accent
            visible: root.icon !== "" && root.text !== ""
        }
        Text {
            color: root.invert ? Theme.background : Theme.foreground
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            font.weight: Theme.fontWeight
            height: parent.height
            horizontalAlignment: Text.AlignHCenter
            text: root.text
            verticalAlignment: Text.AlignVCenter
            visible: root.text !== ""
            width: implicitWidth + (root.icon !== "" ? 20 : 30)
        }
    }
}
