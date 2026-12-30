.pragma library

function key(date) {
    const two = n => String(n).padStart(2, "0");
    return date.getFullYear() + "-" + two(date.getMonth() + 1) + "-" + two(date.getDate());
}

// `last --time-format iso reboot shutdown`: seconds the PC was on, for each day
function readLast(text, now) {
    const starts = [], ends = [];
    for (const line of text.split("\n")) {
        const found = line.match(/^(reboot|shutdown)\s.*?(\d{4}-\d\d-\d\dT\S+)\s*(.*)$/);
        if (!found) continue;
        const at = Date.parse(found[2]);
        if (isNaN(at)) continue;
        if (found[1] === "shutdown") { ends.push(at); continue; }
        const span = found[3].match(/\((?:(\d+)\+)?(\d+):(\d+)\)/);
        starts.push({ at: at, span: span ? ((Number(span[1] || 0) * 24 + Number(span[2])) * 60 + Number(span[3])) * 60000 : -1 });
    }
    starts.sort((a, b) => a.at - b.at);
    ends.sort((a, b) => a - b);
    const days = {};
    starts.forEach((start, i) => {
        const next = i + 1 < starts.length ? starts[i + 1].at : now;
        // a session that was cut off lasts at most until the next start
        const down = ends.find(at => at >= start.at);
        let end = start.span >= 0 ? start.at + start.span : down !== undefined ? down : next;
        end = Math.min(end, next, now);
        for (let at = start.at; at < end;) {
            const day = new Date(at), midnight = new Date(day.getFullYear(), day.getMonth(), day.getDate() + 1).getTime();
            const until = Math.min(end, midnight);
            days[key(day)] = (days[key(day)] || 0) + Math.round((until - at) / 1000);
            at = until;
        }
    });
    return days;
}

// The weeks to draw, from Monday. Each cell: { key, level: 0-4, seconds, later }, or null outside the year.
function grid(days, year, rolling, now) {
    const today = key(now);
    const first = rolling ? new Date(now.getFullYear(), now.getMonth(), now.getDate() - 364) : new Date(year, 0, 1);
    const last = rolling ? now : new Date(year, 11, 31);
    const cells = [], months = [];
    const lead = (first.getDay() + 6) % 7;
    for (let i = 0; i < lead; i++) cells.push(null);
    let used = 0, total = 0;
    const from = key(first), to = key(last), amounts = [];
    for (let d = first; key(d) <= to; d = new Date(d.getFullYear(), d.getMonth(), d.getDate() + 1)) {
        const name = key(d), seconds = days[name] || 0;
        if (d.getDate() === 1 || cells.length === lead) months.push({ week: Math.floor(cells.length / 7), month: d.getMonth(), day: d.getDate() });
        cells.push({ key: name, seconds: seconds, later: name > today, level: 0 });
        if (seconds > 0) { used++; total += seconds; amounts.push(seconds); }
    }
    // like GitHub: each brightness has about a quarter of the days
    amounts.sort((a, b) => a - b);
    const at = share => amounts[Math.min(amounts.length - 1, Math.floor(amounts.length * share))];
    for (const cell of cells) {
        if (cell && cell.seconds > 0) cell.level = amounts.length < 4 ? 4 : cell.seconds >= at(0.75) ? 4 : cell.seconds >= at(0.5) ? 3 : cell.seconds >= at(0.25) ? 2 : 1;
    }
    // no room for the first month's name if the next one starts right after it
    if (months.length > 1 && months[1].week - months[0].week < 3) months.shift();
    return { cells: cells, weeks: Math.ceil(cells.length / 7), months: months, used: used, total: total };
}

// days in a row until today; today may still be empty
function streak(days, now) {
    let count = 0, d = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    if (!days[key(d)]) d = new Date(d.getFullYear(), d.getMonth(), d.getDate() - 1);
    while (days[key(d)] > 0) { count++; d = new Date(d.getFullYear(), d.getMonth(), d.getDate() - 1); }
    return count;
}

// for the picker, before there is any data
function sample(now) {
    const days = {};
    for (let i = 0; i < 365; i++) {
        const v = Math.sin((i + 1) * 12.9898) * 43758.5453, r = v - Math.floor(v);
        if (r > 0.25) days[key(new Date(now.getFullYear(), now.getMonth(), now.getDate() - i))] = Math.round(r * 36000);
    }
    return days;
}
