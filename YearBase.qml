// What both looks share: the year that is shown and its days.
import QtQuick
import qs.sdk
import "days.js" as Days

Widget {
    id: root

    property string shape: "square"
    property string tone: "accent"
    property bool rolling: false
    property real surfaceOpacity: 1

    readonly property var main: plugin ? plugin.main : null
    readonly property date now: main ? main.now : new Date()
    readonly property int thisYear: now.getFullYear()
    property int back: 0                 // years before this one
    readonly property int year: thisYear - back
    readonly property var days: previewMode || !main ? Days.sample(now) : main.days
    readonly property var data_: Days.grid(days, year, rolling, now)
    readonly property int streak: back > 0 ? 0 : Days.streak(days, now)      // the one going on now
    readonly property color ink: !plugin ? "white" : tone === "green" ? "#40c463" : plugin.theme.mauve
    readonly property bool canGoBack: !rolling && main !== null && year > main.firstYear
}
