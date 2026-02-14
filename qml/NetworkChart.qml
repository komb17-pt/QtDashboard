pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtGraphs
import Dashboard

Item {
    id: root

    required property NetworkProvider networkProvider

    property int historySeconds: 60
    property int sampleCount: 0
    property real maxSpeedKb: 10

    // EMA smoothing state
    property real smoothDl: 0
    property real smoothUl: 0
    property real alpha: 0.35  // 0 = fully smooth, 1 = no smoothing

    Rectangle {
        anchors.fill: parent
        color: "#16213e"
        radius: 12
    }

    // Title + legend overlay
    RowLayout {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 12
        z: 1

        Text {
            text: "Network"
            font.pixelSize: 14
            font.weight: Font.Bold
            color: "#8888aa"
        }

        Item { Layout.fillWidth: true }

        Row {
            spacing: 4
            Rectangle { width: 10; height: 10; radius: 2; color: "#0fbcf9"; anchors.verticalCenter: parent.verticalCenter }
            Text {
                text: root.networkProvider ? root.networkProvider.downloadFormatted : "0 B/s"
                color: "#0fbcf9"
                font.pixelSize: 11
            }
        }
        Row {
            spacing: 4
            Rectangle { width: 10; height: 10; radius: 2; color: "#2ed573"; anchors.verticalCenter: parent.verticalCenter }
            Text {
                text: root.networkProvider ? root.networkProvider.uploadFormatted : "0 B/s"
                color: "#2ed573"
                font.pixelSize: 11
            }
        }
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
            seriesColors: ["#0fbcf9", "#2ed573"]
        }

        axisX: ValueAxis {
            min: 0
            max: root.historySeconds
            labelsVisible: false
        }

        axisY: ValueAxis {
            id: speedAxis
            min: 0
            max: root.maxSpeedKb
            labelDecimals: 0
        }

        LineSeries {
            id: downloadLine
            name: "Download"
            color: "#0fbcf9"
            width: 2
        }

        LineSeries {
            id: uploadLine
            name: "Upload"
            color: "#2ed573"
            width: 2
        }
    }

    Component.onCompleted: {
        for (let i = 0; i < historySeconds; ++i) {
            downloadLine.append(i, 0)
            uploadLine.append(i, 0)
        }
    }

    Connections {
        target: root.networkProvider
        function onSpeedChanged() {
            root.sampleCount++

            // Raw KB/s values
            let rawDl = root.networkProvider.downloadSpeed / 1024
            let rawUl = root.networkProvider.uploadSpeed / 1024

            // Apply exponential moving average for smooth curves
            root.smoothDl = root.alpha * rawDl + (1 - root.alpha) * root.smoothDl
            root.smoothUl = root.alpha * rawUl + (1 - root.alpha) * root.smoothUl

            let dlKb = root.smoothDl
            let ulKb = root.smoothUl

            // Auto-scale Y axis
            let peak = Math.max(dlKb, ulKb, 1)
            if (peak > root.maxSpeedKb * 0.8) {
                root.maxSpeedKb = peak * 1.5
            }
            // Gradually shrink scale if traffic subsides
            if (root.sampleCount % 10 === 0 && peak < root.maxSpeedKb * 0.2) {
                root.maxSpeedKb = Math.max(peak * 3, 10)
            }

            if (root.sampleCount <= root.historySeconds) {
                downloadLine.replace(root.sampleCount - 1, root.sampleCount - 1, dlKb)
                uploadLine.replace(root.sampleCount - 1, root.sampleCount - 1, ulKb)
            } else {
                for (let i = 0; i < root.historySeconds - 1; ++i) {
                    downloadLine.replace(i, i, downloadLine.at(i + 1).y)
                    uploadLine.replace(i, i, uploadLine.at(i + 1).y)
                }
                downloadLine.replace(root.historySeconds - 1, root.historySeconds - 1, dlKb)
                uploadLine.replace(root.historySeconds - 1, root.historySeconds - 1, ulKb)
            }
        }
    }
}
