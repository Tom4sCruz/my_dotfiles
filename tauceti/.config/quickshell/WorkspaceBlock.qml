import QtQuick

// The block that marks a workspace in the bar, assembled from slabs (see Workspaces.qml).
Assemble {
    id: block
    property color fill: Theme.focus
    height: Theme.itemSize - 2 * Theme.pillInset
    edge: "left"
    Rectangle { anchors.fill: parent; radius: Theme.radiusSmall; color: block.fill }
}
