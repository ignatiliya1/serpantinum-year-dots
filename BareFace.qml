import QtQuick

YearBase {
    id: root
    minWidth: 200
    minHeight: 30
    maxWidth: 3000

    DayGrid {
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height / 7 * root.data_.weeks)
        height: width / root.data_.weeks * 7
        face: root
    }
}
