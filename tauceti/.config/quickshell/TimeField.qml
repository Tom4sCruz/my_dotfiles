import QtQuick

// Two-digit field of the timer panel; clicking selects it so typing replaces the value.
Rectangle {
    id: field
    property string unit: "m"
    property int value: 0
    property alias input: input
    width: 36
    height: 32
    radius: Theme.radiusSmall
    color: input.activeFocus ? Theme.hover : fieldMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.05) : "transparent"
    border.width: input.activeFocus ? 1 : 0
    border.color: Theme.focus
    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    onValueChanged: if (!input.activeFocus) input.text = Countdown.pad(value)
    Component.onCompleted: input.text = Countdown.pad(value)

    TextInput {
        id: input
        anchors.centerIn: parent
        color: Theme.fg
        selectionColor: Theme.focus
        selectedTextColor: Theme.bg
        font.family: Theme.wide
        font.variableAxes: Theme.wideAxes(700)
        font.pixelSize: 16
        font.weight: Font.Bold
        maximumLength: 2
        activeFocusOnTab: true
        validator: IntValidator { bottom: 0; top: field.unit === "h" ? 99 : 59 }
        onActiveFocusChanged: activeFocus ? selectAll() : (text = Countdown.pad(field.value))
        onTextEdited: if (text !== "") Countdown.setUnit(field.unit, parseInt(text))
        Keys.onReturnPressed: { focus = false; Countdown.start(); }
        Keys.onEnterPressed: { focus = false; Countdown.start(); }
        Keys.onEscapePressed: focus = false
    }
    MouseArea {
        id: fieldMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.IBeamCursor
        onClicked: { input.forceActiveFocus(); input.selectAll(); }
    }
}
