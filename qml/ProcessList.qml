pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Material
import Dashboard

Item {
    id: root

    required property ProcessModel model

    Rectangle {
        anchors.fill: parent
        color: "#16213e"
        radius: 12

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 0

            Text {
                text: "Top Processes"
                font.pixelSize: 14
                font.weight: Font.Bold
                color: "#8888aa"
                Layout.bottomMargin: 8
            }

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    Layout.preferredWidth: 60
                    text: "PID"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    color: "#666688"
                }
                Text {
                    Layout.fillWidth: true
                    text: "Name"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    color: "#666688"
                }
                Text {
                    Layout.preferredWidth: 70
                    text: "CPU %"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    color: "#666688"
                    horizontalAlignment: Text.AlignRight
                }
                Text {
                    Layout.preferredWidth: 70
                    text: "Memory"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    color: "#666688"
                    horizontalAlignment: Text.AlignRight
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#2a2a5e"
                Layout.topMargin: 4
                Layout.bottomMargin: 4
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: root.model

                delegate: RowLayout {
                    id: delegateRow
                    width: ListView.view ? ListView.view.width : 0
                    height: 26
                    spacing: 8

                    required property int pid
                    required property string name
                    required property double cpuPercent
                    required property double memoryMb

                    Text {
                        Layout.preferredWidth: 60
                        text: delegateRow.pid
                        font.pixelSize: 12
                        font.family: "Menlo"
                        color: "#aaaacc"
                    }
                    Text {
                        Layout.fillWidth: true
                        text: delegateRow.name
                        font.pixelSize: 12
                        color: "#ccccee"
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.preferredWidth: 70
                        text: delegateRow.cpuPercent.toFixed(1) + "%"
                        font.pixelSize: 12
                        font.family: "Menlo"
                        color: delegateRow.cpuPercent > 50 ? "#ff4757"
                             : delegateRow.cpuPercent > 20 ? "#ffc048"
                             : "#aaaacc"
                        horizontalAlignment: Text.AlignRight
                    }
                    Text {
                        Layout.preferredWidth: 70
                        text: delegateRow.memoryMb >= 1024
                              ? (delegateRow.memoryMb / 1024).toFixed(1) + " GB"
                              : delegateRow.memoryMb.toFixed(0) + " MB"
                        font.pixelSize: 12
                        font.family: "Menlo"
                        color: "#aaaacc"
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }
        }
    }
}
