// The days themselves, drawn once and again only when something changes.
import QtQuick
import qs.sdk

Item {
    id: grid

    required property var face
    readonly property var info: face.data_
    readonly property real step: Math.min(width / Math.max(1, info.weeks), height / 7)
    readonly property real cell: step * (face.shape === "dot" ? 0.74 : 0.8)
    readonly property color empty: face.plugin ? Qt.alpha(face.plugin.theme.text, 0.1) : "#333"
    readonly property color ink: face.ink
    readonly property string today: face.main ? Qt.formatDate(face.now, "yyyy-MM-dd") : ""
    property var over: null              // the day under the mouse
    property point overAt: Qt.point(0, 0)

    implicitWidth: step * info.weeks
    implicitHeight: step * 7

    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const size = grid.cell, round = grid.face.shape === "dot" ? size / 2 : Math.min(size * 0.22, 4);
            const shades = [grid.empty].concat([0.3, 0.52, 0.76, 1].map(a => Qt.alpha(grid.ink, a)));
            grid.info.cells.forEach((day, i) => {
                if (!day) return;
                const x = Math.floor(i / 7) * grid.step, y = (i % 7) * grid.step;
                ctx.globalAlpha = day.later ? 0.45 : 1;
                ctx.fillStyle = shades[day.level];
                ctx.beginPath();
                ctx.roundedRect(x, y, size, size, round, round);
                ctx.fill();
                if (day.key === grid.today) {
                    ctx.strokeStyle = grid.face.plugin.theme.text;
                    ctx.lineWidth = Math.max(1, size * 0.1);
                    ctx.beginPath();
                    ctx.roundedRect(x + ctx.lineWidth / 2, y + ctx.lineWidth / 2, size - ctx.lineWidth, size - ctx.lineWidth, round, round);
                    ctx.stroke();
                }
            });
        }
    }
    onInfoChanged: canvas.requestPaint()
    onStepChanged: canvas.requestPaint()
    onCellChanged: canvas.requestPaint()
    onEmptyChanged: canvas.requestPaint()
    onInkChanged: canvas.requestPaint()
    onTodayChanged: canvas.requestPaint()

    HoverHandler {
        enabled: !grid.face.editing && !grid.face.previewMode
        onPointChanged: {
            const week = Math.floor(point.position.x / grid.step), row = Math.floor(point.position.y / grid.step);
            const day = hovered && row >= 0 && row < 7 && week >= 0 ? grid.info.cells[week * 7 + row] : null;
            grid.over = day && !day.later ? day : null;
            grid.overAt = Qt.point((week + 0.4) * grid.step, row * grid.step);
        }
        onHoveredChanged: if (!hovered) grid.over = null
    }

    Rectangle {
        visible: grid.over !== null
        z: 5
        width: tip.implicitWidth + 16
        height: tip.implicitHeight + 8
        x: Math.max(0, Math.min(grid.width - width, grid.overAt.x - width / 2))
        y: grid.overAt.y > height + 4 ? grid.overAt.y - height - 4 : grid.overAt.y + grid.step + 4
        radius: Math.min(height / 2, grid.face.plugin ? grid.face.plugin.theme.borderRadius : 6)
        color: grid.face.plugin ? grid.face.plugin.theme.surface1 : "#222"
        PluginText {
            id: tip
            anchors.centerIn: parent
            font.pixelSize: 12
            text: {
                const day = grid.over;
                if (!day) return "";
                const parts = day.key.split("-").map(Number), t = grid.face.plugin.t;
                const date = new Date(parts[0], parts[1] - 1, parts[2]).toLocaleDateString(Qt.locale(), "d MMMM");
                const minutes = Math.round(day.seconds / 60);
                return date + "  ·  " + (minutes ? t("hm").replace("{h}", Math.floor(minutes / 60)).replace("{m}", minutes % 60) : t("nothing"));
            }
        }
    }
}
