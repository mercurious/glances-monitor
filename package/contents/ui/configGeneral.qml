import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "Glances.js" as Glances

KCM.SimpleKCM {
    id: page
    property alias cfg_lcdPanel: lcd.checked
    property string cfg_meterOrder
    property string cfg_hiddenMeters
    readonly property var order: cfg_meterOrder.split(",").filter(Boolean)
    readonly property var names: ({
        cpu: i18n("CPU"), gpu: i18n("GPU load or activity"), mem: i18n("RAM"),
        swap: i18n("Swap"), fs: i18n("Disk space (/)"),
        disk: i18n("Disk read / write"), net: i18n("Network down / up")
    })

    function moveMeter(from, to) {
        const keys = order.slice();
        keys.splice(to, 0, keys.splice(from, 1)[0]);
        cfg_meterOrder = keys.join(",");
    }

    function showMeter(key, show) {
        const hidden = cfg_hiddenMeters.split(",").filter(k => k && k !== key);
        if (!show) hidden.push(key);
        cfg_hiddenMeters = hidden.join(",");
    }
    property alias cfg_apiUrl: apiUrl.text
    property alias cfg_dashboardUrl: dashboardUrl.text
    property alias cfg_label: label.text
    property alias cfg_interval: interval.value
    property string cfg_panelMetrics

    readonly property var metricChoices: [
        { key: "cpu", text: i18n("CPU %") },
        { key: "gpu", text: i18n("GPU load or activity") },
        { key: "mem", text: i18n("RAM used") },
        { key: "load", text: i18n("Load (1 min)") },
        { key: "temp", text: i18n("Temperature") },
        { key: "net", text: i18n("Network rate") }
    ]

    property string detected: ""

    // Looks at the server once the URL stops changing, and says which API version it speaks.
    function detect() {
        const url = apiUrl.text;
        if (url.trim() === "") {
            detected = "";
            return;
        }
        detected = i18n("Checking…");
        Glances.detect(Glances.baseUrl(url), Glances.versionHint(url), Glances.fetchJson, function (version) {
            if (url === apiUrl.text) {
                detected = version === 0 ? i18n("No Glances API v4 or v5 answers here") : i18n("Glances API v%1 detected", version);
            }
        });
    }

    Timer {
        id: detectTimer
        interval: 600
        onTriggered: detect()
    }
    Component.onCompleted: detect()

    function hasMetric(key) {
        return cfg_panelMetrics.split(",").indexOf(key) !== -1;
    }

    function setMetric(key, on) {
        // Keep the canonical order of metricChoices.
        const current = cfg_panelMetrics.split(",").filter(k => k !== "");
        const wanted = metricChoices.map(m => m.key).filter(k => k === key ? on : current.indexOf(k) !== -1);
        cfg_panelMetrics = wanted.join(",");
    }

    Kirigami.FormLayout {
        QQC2.TextField {
            id: apiUrl
            Kirigami.FormData.label: i18n("Glances API URL:")
            placeholderText: "http://host:61208"
            Layout.fillWidth: true
            onTextChanged: detectTimer.restart()
        }
        QQC2.Label {
            visible: detected !== ""
            text: detected
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            Layout.fillWidth: true
        }
        QQC2.TextField {
            id: label
            Kirigami.FormData.label: i18n("Name:")
            placeholderText: i18n("Server hostname")
        }
        QQC2.TextField {
            id: dashboardUrl
            Kirigami.FormData.label: i18n("Dashboard link:")
            placeholderText: i18n("Optional, e.g. the Glances web UI")
            Layout.fillWidth: true
        }
        QQC2.SpinBox {
            id: interval
            Kirigami.FormData.label: i18n("Refresh (seconds):")
            from: 2
            to: 60
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Panel")
        }
        QQC2.CheckBox {
            id: lcd
            text: i18n("Use LCD meters instead of text")
        }
        ColumnLayout {
            visible: lcd.checked
            spacing: 0
            Repeater {
                model: page.order.length
                RowLayout {
                    id: entry
                    required property int index
                    readonly property string key: page.order[index]
                    Kirigami.Icon {
                        Layout.preferredWidth: Kirigami.Units.iconSizes.small
                        Layout.preferredHeight: Kirigami.Units.iconSizes.small
                        source: Qt.resolvedUrl("icons/" + entry.key + ".svg")
                        isMask: true
                    }
                    QQC2.CheckBox {
                        Layout.fillWidth: true
                        text: page.names[entry.key]
                        checked: !page.cfg_hiddenMeters.split(",").includes(entry.key)
                        onToggled: page.showMeter(entry.key, checked)
                    }
                    QQC2.ToolButton {
                        icon.name: "go-up"
                        text: i18n("Move %1 up", page.names[entry.key])
                        display: QQC2.AbstractButton.IconOnly
                        enabled: entry.index > 0
                        onClicked: page.moveMeter(entry.index, entry.index - 1)
                    }
                    QQC2.ToolButton {
                        icon.name: "go-down"
                        text: i18n("Move %1 down", page.names[entry.key])
                        display: QQC2.AbstractButton.IconOnly
                        enabled: entry.index < page.order.length - 1
                        onClicked: page.moveMeter(entry.index, entry.index + 1)
                    }
                }
            }
        }
        ColumnLayout {
            visible: !lcd.checked
            Kirigami.FormData.label: i18n("Show:")
            Repeater {
                model: page.metricChoices
                QQC2.CheckBox {
                    required property var modelData
                    text: modelData.text
                    checked: page.hasMetric(modelData.key)
                    onToggled: page.setMetric(modelData.key, checked)
                }
            }
        }
    }
}
