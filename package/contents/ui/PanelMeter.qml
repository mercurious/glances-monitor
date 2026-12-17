pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.impl as ControlsImpl
import org.kde.kirigami as Kirigami
import "Meters.js" as Meters

Row {
    id: meter
    required property string metric
    required property var readings
    required property bool vertical
    readonly property int count: vertical ? 4 : 5
    readonly property int blockHeight: vertical ? 2 : 3
    readonly property color ink: Kirigami.Theme.textColor
    readonly property bool paired: metric === "disk" || metric === "net"
    spacing: vertical ? 2 : 4

    ControlsImpl.IconImage {
        anchors.verticalCenter: parent.verticalCenter
        width: meter.vertical ? 14 : 16
        height: width
        source: Qt.resolvedUrl("icons/" + meter.metric + ".svg")
        sourceSize: Qt.size(width, height)
        color: meter.ink
    }
    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        Repeater {
            model: meter.paired ? 2 : 1
            delegate: Column {
                id: bar
                required property int index
                readonly property real value: meter.readings[index] || 0
                readonly property real percent: meter.paired ? Meters.activity(value) : value
                readonly property int lit: percent > 0 ? Math.max(1, Math.round(percent * meter.count / 100)) : 0
                spacing: 1
                Repeater {
                    model: meter.count
                    delegate: Rectangle {
                        required property int index
                        width: meter.vertical ? 5 : 6
                        height: meter.blockHeight
                        color: index >= meter.count - bar.lit ? meter.ink : Qt.alpha(meter.ink, 0.2)
                    }
                }
            }
        }
    }
}
