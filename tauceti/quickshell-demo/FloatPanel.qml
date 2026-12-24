import QtQuick

// The one panel shape: a loose rounded rectangle with a hairline edge.
Rectangle {
    Tokens { id: t }
    color: t.pane
    radius: t.radius
    border { width: 1; color: t.hair }
}
