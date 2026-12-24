import QtQuick

// Icon-only on/off button (battery panel). Filled with onColor while on.
SquareButton {
    id: tog
    signal toggled()
    implicitHeight: 34
    onClicked: tog.toggled()
}
