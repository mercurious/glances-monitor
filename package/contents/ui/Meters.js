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

// The asahi driver's gpu_stats (plus the helper's opp_hz_<state> lines) as an object of numbers.
function parseGpuStats(output) {
    const stats = {};
    for (const line of String(output || "").split("\n")) {
        const match = line.match(/^(\w+) (\d+)$/);
        if (match) stats[match[1]] = Number(match[2]);
    }
    return "time_in_state_0_ns" in stats || "messages" in stats ? stats : null;
}

// What the GPU did between two readings: load, the share of the time it was powered on (%); its
// mean clock while on (MHz, -1 unknown or off throughout); the firmware's filtered power (W);
// its hottest die sensor (°C). The firmware reports nothing while the GPU is off: a span
// without a message is 0% at 0 W. null before the second reading.
function gpuStats(previous, current) {
    if (!previous || !current || current.messages < previous.messages) return null;
    let total = 0, on = 0, hz = 0;
    for (const key in current) {
        const match = key.match(/^time_in_state_(\d+)_ns$/);
        if (!match) continue;
        const ns = current[key] - (previous[key] || 0);
        if (ns < 0) return null;
        total += ns;
        if (match[1] !== "0") {
            on += ns;
            hz += ns * (current["opp_hz_" + match[1]] || NaN);
        }
    }
    return {
        load: total > 0 ? 100 * on / total : 0,
        mhz: on > 0 && Number.isFinite(hz) ? hz / on / 1e6 : -1,
        watts: total > 0 && current.messages > previous.messages ? (current.power_mw || 0) / 1000 : 0,
        temp: current.temp_mc > 0 ? current.temp_mc / 1000 : -1
    };
}

function gpuLoad(rows) {
    const loads = rows.map(g => g.proc).filter(p => Number.isFinite(p) && p >= 0);
    return loads.length ? loads.reduce((a, b) => a + b) / loads.length : -1;
}
