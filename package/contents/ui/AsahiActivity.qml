import QtQuick
import org.kde.plasma.plasma5support as Plasma5Support
import "Meters.js" as Meters

Item {
    id: collector
    required property int interval
    property real rate: -1
    property var previous: null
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
            const sample = Meters.parseSample(data.stdout);
            collector.rate = Meters.irqRate(collector.previous, sample);
            collector.previous = sample;
            // No readable Asahi mailbox: don't keep spawning a process.
            if (sample) next.start();
        }
    }
    Timer {
        id: next
        interval: collector.rate < 0 ? 1000 : collector.interval
        onTriggered: source.connectSource(collector.command)
    }
    Component.onCompleted: source.connectSource(command)
}
