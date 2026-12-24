import QtQuick

// The one panel shape: a loose rounded rectangle with a hairline edge.
Rectangle {
    color: Theme.pane
    radius: Theme.radius
    border { width: 1; color: Theme.hair }
}
