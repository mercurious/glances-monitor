import QtQuick
import org.kde.plasma.plasma5support as Plasma5Support
import "Meters.js" as Meters

Item {
    id: collector
    required property int interval
    // Interrupts a second from the firmware mailbox; -1 unknown, and unused with stats.
    property real rate: -1
    property var previous: null
    // With the driver's gpu_stats: {load, mhz, watts, temp} over the last interval; else null.
    property var stats: null
    property var previousStats: null
    readonly property string command: {
        const path = decodeURIComponent(Qt.resolvedUrl("../tools/asahi-activity.sh").toString().replace(/^file:\/\//, ""));
        return "/bin/sh '" + path.replace(/'/g, "'\\''") + "'";
    }

    Plasma5Support.DataSource {
        id: source
        engine: "executable"
        connectedSources: []
        onNewData: function(name, data) {
            disconnectSource(name);
            const reading = Meters.parseGpuStats(data.stdout);
            collector.stats = Meters.gpuStats(collector.previousStats, reading);
            collector.previousStats = reading;
            const sample = reading ? null : Meters.parseSample(data.stdout);
            collector.rate = Meters.irqRate(collector.previous, sample);
            collector.previous = sample;
            // No readable Asahi statistics or mailbox: don't keep spawning a process.
            if (reading || sample) next.start();
        }
    }
    Timer {
        id: next
        interval: collector.rate < 0 && !collector.stats ? 1000 : collector.interval
        onTriggered: source.connectSource(collector.command)
    }
    Component.onCompleted: source.connectSource(command)
}
