pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Dashboard

Item {
    id: root

    required property MemoryProvider memoryProvider

    property real usagePercent: memoryProvider ? memoryProvider.usagePercent : 0
    property color barColor: usagePercent < 70 ? "#0fbcf9"
                           : usagePercent < 90 ? "#ffc048"
                           : "#ff4757"

    Rectangle {
        anchors.fill: parent
        color: "#16213e"
        radius: 12

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 6

            Text {
                text: "Memory"
                font.pixelSize: 14
                font.weight: Font.Bold
                color: "#8888aa"
            }

            Item { Layout.fillHeight: true }

            // Large percentage display
            Text {
                text: Math.round(root.usagePercent) + "%"
                font.pixelSize: 42
                font.weight: Font.Bold
                color: root.barColor
                Layout.alignment: Qt.AlignHCenter

                Behavior on color { ColorAnimation { duration: 300 } }
            }

            // Horizontal bar
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 16
                radius: 8
                color: "#2a2a5e"

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: parent.width * Math.min(root.usagePercent / 100, 1.0)
                    radius: parent.radius
                    color: root.barColor

                    Behavior on width {
                        NumberAnimation { duration: 600; easing.type: Easing.OutCubic }
                    }
                    Behavior on color {
                        ColorAnimation { duration: 300 }
                    }
                }
            }

            Item { Layout.fillHeight: true }

            // Details
            Text {
                text: root.memoryProvider
                      ? root.memoryProvider.usedGb.toFixed(1) + " / "
                        + root.memoryProvider.totalGb.toFixed(0) + " GB"
                      : ""
                font.pixelSize: 13
                color: "#aaaacc"
                Layout.alignment: Qt.AlignHCenter
            }

            // Breakdown
            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                Column {
                    spacing: 2
                    Text {
                        text: "Wired"
                        font.pixelSize: 10
                        color: "#666688"
                    }
                    Text {
                        text: root.memoryProvider ? root.memoryProvider.wiredGb.toFixed(1) + " GB" : ""
                        font.pixelSize: 11
                        color: "#aaaacc"
                    }
                }

                Item { Layout.fillWidth: true }

                Column {
                    spacing: 2
                    Text {
                        text: "Compressed"
                        font.pixelSize: 10
                        color: "#666688"
                    }
                    Text {
                        text: root.memoryProvider ? root.memoryProvider.compressedGb.toFixed(1) + " GB" : ""
                        font.pixelSize: 11
                        color: "#aaaacc"
                    }
                }
            }
        }
    }
}
