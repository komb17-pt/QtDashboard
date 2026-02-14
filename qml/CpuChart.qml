pragma ComponentBehavior: Bound
import QtQuick
import QtGraphs
import Dashboard

Item {
    id: root

    required property CpuProvider cpuProvider

    property int historySeconds: 60
    property int sampleCount: 0

    Rectangle {
        anchors.fill: parent
        color: "#16213e"
        radius: 12
    }

    Text {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 12
        text: "CPU Usage"
        font.pixelSize: 14
        font.weight: Font.Bold
        color: "#8888aa"
        z: 1
    }

    GraphsView {
        anchors.fill: parent
        anchors.margins: 8
        anchors.topMargin: 32

        theme: GraphsTheme {
            colorScheme: GraphsTheme.ColorScheme.Dark
            plotAreaBackgroundColor: "#16213e"
            backgroundColor: "transparent"
            grid.mainColor: "#2a2a5e"
            grid.subColor: "#1e1e4a"
            axisX.labelTextColor: "#8888aa"
            axisY.labelTextColor: "#8888aa"
            seriesColors: ["#0fbcf9"]
        }

        axisX: ValueAxis {
            min: 0
            max: root.historySeconds
            tickInterval: 10
            labelDecimals: 0
            labelsVisible: false
        }

        axisY: ValueAxis {
            min: 0
            max: 100
            tickInterval: 25
            labelDecimals: 0
        }

        LineSeries {
            id: cpuLine
            color: "#0fbcf9"
            width: 2
        }
    }

    Component.onCompleted: {
        for (let i = 0; i < historySeconds; ++i) {
            cpuLine.append(i, 0)
        }
    }

    Connections {
        target: root.cpuProvider
        function onUsageChanged() {
            root.sampleCount++

            if (root.sampleCount <= root.historySeconds) {
                cpuLine.replace(root.sampleCount - 1,
                               root.sampleCount - 1,
                               root.cpuProvider.usage)
            } else {
                for (let i = 0; i < root.historySeconds - 1; ++i) {
                    let next = cpuLine.at(i + 1)
                    cpuLine.replace(i, i, next.y)
                }
                cpuLine.replace(root.historySeconds - 1,
                               root.historySeconds - 1,
                               root.cpuProvider.usage)
            }
        }
    }
}
