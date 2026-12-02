import QtQuick

import Quickshell
import Quickshell.Io

import qs.components
import qs.theme

Rectangle {
    id: root

    property real cpuFrequency: 0
    property real memoryTotal: 0
    property real memoryUsed: 0
    property int temperature: 0

    color: Theme.background
    implicitHeight: Theme.moduleHeight
    implicitWidth: hardwareRow.width
    radius: height

    Row {
        id: hardwareRow

        height: parent.height

        PillIcon {
            icon: "memory"
            iconBackground: root.color
        }
        Text {
            id: mem

            color: Theme.foreground
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            font.weight: theme.fontWeight
            height: parent.height
            text: root.memoryTotal > 0 ? ` ${root.memoryUsed.toFixed(1)}/${root.memoryTotal.toFixed(0)} GB` : "--"
            verticalAlignment: Text.AlignVCenter
            width: implicitWidth
        }
        PillIcon {
            icon: "thermostat"
            iconBackground: root.color
        }
        Text {
            color: Theme.foreground
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            font.weight: theme.fontWeight
            height: parent.height
            text: root.temperature > 0 ? ` ${root.temperature}°C` : "--"
            verticalAlignment: Text.AlignVCenter
            width: implicitWidth
        }
        PillIcon {
            icon: "speed"
            iconBackground: root.color
        }
        Text {
            color: Theme.foreground
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            font.weight: Theme.fontWeight
            height: parent.height
            text: root.cpuFrequency > 0 ? ` ${root.cpuFrequency.toFixed(2)} GHz` : "--"
            verticalAlignment: Text.AlignVCenter
            width: implicitWidth + 12
        }
    }
    Process {
        id: hardwareProcess

        command: ["bash", "-c", "read total available < <(awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2} END {print t, a}' /proc/meminfo);\n used=$(awk -v t=\"$total\" -v a=\"$available\" 'BEGIN {printf \"%.2f\", (t-a)/1048576}') ;\n total_gb=$(awk -v t=\"$total\" 'BEGIN {printf \"%.1f\", t/1048576}') ;\n freq_mhz=$(cat /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq 2>/dev/null || cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq 2>/dev/null);\n if [ -n \"$freq_mhz\" ]; then freq=$(awk -v m=\"$freq_mhz\" 'BEGIN {printf \"%.2f\", m/1000000}'); else freq=0; fi;\n temp=0; for f in /sys/class/hwmon/hwmon*/temp*_input /sys/class/thermal/thermal_zone*/temp; do if [ -r \"$f\" ]; then temp=$(($(cat \"$f\")/1000)); break; fi; done;\n            printf '%s|%s|%s|%s\\n' \"$used\" \"$total_gb\" \"$freq\" \"$temp\"\n"]

        stdout: StdioCollector {
            onStreamFinished: {
                const values = text.trim().split("|");
                if (values.length !== 4)
                    return;

                root.memoryUsed = parseFloat(values[0]) || 0;
                root.memoryTotal = parseFloat(values[1]) || 0;
                root.cpuFrequency = parseFloat(values[2]) || 0;
                root.temperature = parseInt(values[3]) || 0;
            }
        }

        Component.onCompleted: running = true
    }
    Timer {
        interval: 5000
        repeat: true
        running: true

        onTriggered: hardwareProcess.running = true
    }
}
