.pragma library

// One segment per decade above 1 KiB/s. Positive trickles light the first.
function activity(bytes) {
    return bytes > 0 ? Math.min(100, 20 * (1 + Math.max(0, Math.log10(bytes / 1024)))) : 0;
}

function totals(rows, first, second) {
    let a = 0, b = 0;
    for (const row of rows) {
        a += row[first] || 0;
        b += row[second] || 0;
    }
    return rows.length ? [a, b] : [];
}

function diskRates(disks) {
    // Glances lists both drives and their partitions. Respect partition-only filters.
    const names = new Set(disks.map(d => d.disk_name));
    const drives = disks.filter(d => {
        const name = d.disk_name;
        if (/^(loop|ram|zram)\d+$/.test(name)) return false;
        const match = name.match(/^(.+\d)p\d+$/) || name.match(/^((?:sd|hd|vd|xvd)[a-z]+)\d+$/);
        return !match || !names.has(match[1]);
    });
    return totals(drives, 'read_bytes_rate_per_sec', 'write_bytes_rate_per_sec');
}

function localServer(url) {
    return /^https?:\/\/(?:localhost|127\.0\.0\.1|\[::1\])(?::\d+)?(?:\/|$)/i.test(url);
}

function parseSample(output) {
    const fields = String(output || "").trim().split(/\s+/).map(Number);
    return fields.length === 2 && fields.every(n => Number.isFinite(n) && n >= 0) ? fields : null;
}

function irqRate(previous, current) {
    if (!previous || !current || current[0] <= previous[0] || current[1] < previous[1]) return -1;
    return (current[1] - previous[1]) / (current[0] - previous[0]);
}

// Display scale only: 10, 40, 160, 640 and 2560 interrupts/s on five segments.
function irqLevel(rate) {
    return rate > 0 ? Math.min(100, 20 * (1 + Math.max(0, Math.log(rate / 10) / Math.log(4)))) : 0;
}

function gpuLoad(rows) {
    const loads = rows.map(g => g.proc).filter(p => Number.isFinite(p) && p >= 0);
    return loads.length ? loads.reduce((a, b) => a + b) / loads.length : -1;
}
