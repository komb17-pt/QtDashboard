pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Material
import Dashboard

ApplicationWindow {
    id: root
    width: 1280
    height: 860
    visible: true
    title: "System Monitor"

    Material.theme: Material.Dark
    Material.accent: Material.Teal

    color: "#1a1a2e"

    SystemMonitor { id: monitor }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12

        // Row 1: CPU Gauge | CPU Chart
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 200
            Layout.maximumHeight: 200
            spacing: 12

            CpuGauge {
                Layout.preferredWidth: 220
                Layout.minimumWidth: 220
                Layout.maximumWidth: 220
                Layout.fillHeight: true
                usage: monitor.cpu.usage
            }

            CpuChart {
                Layout.fillWidth: true
                Layout.fillHeight: true
                cpuProvider: monitor.cpu
            }
        }

        // Row 2: CPU Cores | Memory | Network
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 200
            Layout.maximumHeight: 200
            spacing: 12

            CpuCores {
                Layout.preferredWidth: 220
                Layout.minimumWidth: 220
                Layout.maximumWidth: 220
                Layout.fillHeight: true
                cpuProvider: monitor.cpu
            }

            MemoryBar {
                Layout.preferredWidth: 240
                Layout.minimumWidth: 240
                Layout.maximumWidth: 240
                Layout.fillHeight: true
                memoryProvider: monitor.memory
            }

            NetworkChart {
                Layout.fillWidth: true
                Layout.fillHeight: true
                networkProvider: monitor.network
            }
        }

        // Row 3: Process List
        ProcessList {
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: monitor.processes
        }
    }
}
