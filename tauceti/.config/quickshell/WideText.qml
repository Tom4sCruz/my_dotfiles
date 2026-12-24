import QtQuick

// Display text: Archivo, expanded and bold.
Text {
    property int weight: 700
    color: Theme.fg
    font.family: Theme.wide
    font.variableAxes: Theme.wideAxes(weight)
    font.weight: weight
    font.pixelSize: 13
}
