// Knows how long the PC was used on each day. Two programs tell it, both only read:
// `last` (from util-linux) for when the PC was on, and Serpantinum's own `serpantinum-core screentime` for active time.
// What was seen once is kept in the plugin's folder, so it stays when those logs are cleaned up.
import QtQuick
import Quickshell.Io
import qs
import qs.sdk
import "days.js" as Days

PluginMain {
    id: root

    property var kept: ({ "on": {}, "active": {} })
    property bool ready: false
    property date now: new Date()
    readonly property string source: plugin ? plugin.setting("count", "on") : "on"
    property bool noLog: false            // no login log here: active time is all there is
    readonly property bool active: source === "active" || noLog
    readonly property var days: kept[active ? "active" : "on"]
    readonly property int firstYear: Object.keys(days).reduce((least, day) => Math.min(least, Number(day.slice(0, 4))), now.getFullYear())

    function add(kind, found) {
        const next = Object.assign({}, kept[kind]);
        let changed = false;
        for (const day in found) {
            if (!(found[day] > (next[day] || 0))) continue;
            next[day] = found[day];
            changed = true;
        }
        if (!changed) return;
        kept = Object.assign({}, kept, { [kind]: next });
        file.setText(JSON.stringify(kept) + "\n");
    }

    function look() {
        if (!ready || !plugin.permissions.has("exec")) return;
        now = new Date();
        if (active) {
            const months = [now];
            // the month before too, for the days since the PC was last on
            months.push(new Date(now.getFullYear(), now.getMonth(), 0));
            for (const month of months) plugin.exec([Caching.coreBinary, "screentime", "stats", Days.key(month), "--db-dir", Caching.getStateDir("focustime")], (code, out) => {
                if (code !== 0) return;
                try {
                    const found = {};
                    for (const day of JSON.parse(out).month || []) if (day.date && day.total > 0) found[day.date] = day.total;
                    root.add("active", found);
                } catch (e) { root.plugin.log.warn("screen time: " + e); }
            });
        } else plugin.exec(["last", "-x", "--time-format", "iso", "reboot", "shutdown"], (code, out, err) => {
            const found = code === 0 ? Days.readLast(out, Date.now()) : {};
            root.add("on", found);
            if (Object.keys(root.kept.on).length > 0) return;
            root.plugin.log.warn("no login log, using active time: " + err);
            root.noLog = true;
            root.look();
        });
    }
    onSourceChanged: { noLog = false; Qt.callLater(look); }

    FileView {
        id: file
        path: root.plugin ? root.plugin.dataDir + "/days.json" : ""
        blockLoading: true
        atomicWrites: true
        printErrors: false
    }
    onLoaded: {
        try {
            const old = JSON.parse(file.text());
            kept = { "on": old.on || {}, "active": old.active || {} };
        } catch (e) {}
        ready = true;
        look();
    }
    Timer { interval: 600000; running: root.ready; repeat: true; onTriggered: root.look() }

    Ipc {
        function status() { return { "source": root.active ? "active" : "on", "days": Object.keys(root.days).length, "first": Object.keys(root.days).sort()[0] || "" }; }
    }
}
