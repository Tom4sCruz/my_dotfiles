import QtQuick

// 2x2 counter, up to four
Grid {
    id: root
    property int count: 0
    property color color: "white"
    columns: 2
    spacing: 2
    Repeater {
        model: 4
        Rectangle {
            required property int index
            width: 5; height: 5; radius: 1.5
            color: index < root.count ? root.color : "transparent"
            border.width: index < root.count ? 0 : 1
            border.color: Qt.alpha(root.color, 0.5)
        }
    }
}
