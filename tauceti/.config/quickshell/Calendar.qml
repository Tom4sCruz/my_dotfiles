import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: cal
    spacing: 10

    readonly property date today: new Date()
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()

    readonly property var monthNames: ["January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"]
    readonly property var dayNames: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

    function shift(delta) {
        const d = new Date(viewYear, viewMonth + delta, 1);
        viewYear = d.getFullYear();
        viewMonth = d.getMonth();
    }

    // 6 weeks x 7 days, Monday first
    function cells() {
        const first = new Date(viewYear, viewMonth, 1);
        const offset = (first.getDay() + 6) % 7;
        const out = [];
        for (let i = 0; i < 42; i++) {
            const d = new Date(viewYear, viewMonth, 1 - offset + i);
            out.push({
                day: d.getDate(),
                inMonth: d.getMonth() === viewMonth,
                isToday: d.getFullYear() === today.getFullYear()
                    && d.getMonth() === today.getMonth()
                    && d.getDate() === today.getDate()
            });
        }
        return out;
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 2

        DecodeText {
            value: cal.monthNames[cal.viewMonth] + " " + cal.viewYear
            Layout.fillWidth: true
            Layout.leftMargin: 4
        }
        BlockButton { kind: "quiet"; icon: "left"; iconSize: 14; implicitWidth: 28; implicitHeight: 26; onClicked: cal.shift(-1) }
        Item { implicitWidth: 6 }
        BlockButton { kind: "quiet"; icon: "right"; iconSize: 14; implicitWidth: 28; implicitHeight: 26; onClicked: cal.shift(1) }
    }

    Item {
        implicitWidth: grid.implicitWidth
        implicitHeight: grid.implicitHeight

        GridLayout {
            id: grid
            anchors.centerIn: parent
            columns: 7
            rowSpacing: 3
            columnSpacing: 4

            Repeater {
                model: cal.dayNames
                StyledText {
                    required property string modelData
                    text: modelData
                    color: Theme.dim
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    Layout.preferredWidth: 30
                }
            }

            Repeater {
                model: cal.cells()
                Item {
                    required property var modelData
                    Layout.preferredWidth: 30
                    Layout.preferredHeight: 32

                    // today: lime block
                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusSmall
                        visible: parent.modelData.isToday
                        color: Theme.focus
                    }

                    StyledText {
                        anchors.centerIn: parent
                        text: parent.modelData.day
                        color: parent.modelData.isToday ? Theme.bg : parent.modelData.inMonth ? Theme.fg : Theme.dim
                        opacity: parent.modelData.inMonth ? 1 : 0.5
                        font.weight: parent.modelData.isToday ? Font.ExtraBold : Font.Medium
                    }
                }
            }
        }
    }
}
