import QtQuick
import qs.sdk

YearBase {
    id: root
    minWidth: 360
    minHeight: 100
    maxWidth: 2400

    // everything is measured from one day's size, so the card scales as a whole
    readonly property real weeks: data_.weeks
    readonly property real k: Math.min(width / (weeks + 6.2), height / 13.2)
    readonly property real small: Math.max(8, k * 0.95)

    component Small: PluginText { font.pixelSize: root.small; opacity: 0.7 }
    component Arrow: PluginText {
        id: arrow
        property bool on: true
        signal go()
        font.pixelSize: root.small * 1.3
        opacity: !on ? 0.2 : area.containsMouse ? 1 : 0.6
        MouseArea { id: area; anchors.fill: parent; anchors.margins: -6; enabled: arrow.on && !root.editing; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: arrow.go() }
    }

    Glass {
        anchors.fill: parent
        strength: root.surfaceOpacity
    }

    Item {
        id: inside
        anchors.centerIn: parent
        width: (root.weeks + 3.4) * root.k
        height: 11.2 * root.k

        PluginText {
            id: title
            anchors.left: parent.left
            anchors.top: parent.top
            font.pixelSize: root.small * 1.25
            font.bold: true
            text: root.plugin ? root.plugin.t(root.rolling ? "title_last" : "title").replace("{d}", root.data_.used).replace("{y}", root.year) : ""
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: title.verticalCenter
            spacing: root.k * 0.7
            visible: !root.rolling
            Arrow { text: "‹"; on: root.canGoBack; onGo: root.back++ }
            Small { anchors.verticalCenter: parent.verticalCenter; opacity: 1; color: root.ink; font.bold: true; text: root.year }
            Arrow { text: "›"; on: root.back > 0; onGo: root.back-- }
        }

        Repeater {
            model: root.data_.months
            Small {
                required property var modelData
                x: grid.x + modelData.week * root.k
                y: root.k * 1.85
                text: Qt.locale().standaloneMonthName(modelData.month, Locale.ShortFormat).replace(".", "")
            }
        }
        Repeater {
            model: [0, 2, 4]
            Small {
                required property int modelData
                x: 0
                y: grid.y + (modelData + 0.4) * root.k - height / 2
                text: Qt.locale().standaloneDayName(modelData + 1, Locale.ShortFormat).replace(".", "")
            }
        }

        DayGrid {
            id: grid
            x: 3.4 * root.k
            y: 3.2 * root.k
            width: root.weeks * root.k
            height: 7 * root.k
            face: root
            z: 1
        }

        Small {
            x: grid.x
            y: grid.y + 7.15 * root.k
            text: root.plugin ? root.plugin.t("total").replace("{h}", Math.round(root.data_.total / 3600)) + (root.streak > 1 ? "  ·  " + root.plugin.t("streak").replace("{n}", root.streak) : "") : ""
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: root.k * 0.2
            y: grid.y + 7.15 * root.k
            spacing: root.k * 0.25
            Small { text: root.plugin ? root.plugin.t("less") : ""; rightPadding: root.k * 0.3 }
            Repeater {
                model: [0, 0.3, 0.52, 0.76, 1]
                Rectangle {
                    required property real modelData
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.k * 0.8
                    height: width
                    radius: root.shape === "dot" ? width / 2 : Math.min(width * 0.22, 4)
                    color: modelData > 0 ? Qt.alpha(root.ink, modelData) : grid.empty
                }
            }
            Small { text: root.plugin ? root.plugin.t("more") : ""; leftPadding: root.k * 0.3 }
        }
    }
}
