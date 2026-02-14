pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Dashboard

Item {
    id: root

    required property CpuProvider cpuProvider

    Rectangle {
        anchors.fill: parent
        color: "#16213e"
        radius: 12
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 4

        Text {
            text: "CPU Cores"
            font.pixelSize: 14
            font.weight: Font.Bold
            color: "#8888aa"
        }

        // Grid of core bars
        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: root.width > 180 ? 2 : 1
            rowSpacing: 3
            columnSpacing: 8

            // Use coreCount as model so delegates are stable (not recreated each update)
            Repeater {
                model: root.cpuProvider ? root.cpuProvider.coreCount : 0

                Item {
                    id: coreDelegate
                    Layout.fillWidth: true
                    Layout.preferredHeight: 14

                    required property int index

                    // Read usage by index from the list — binding updates when coreUsages changes
                    property real coreUsage: {
                        let usages = root.cpuProvider ? root.cpuProvider.coreUsages : []
                        return index < usages.length ? usages[index] : 0
                    }

                    property color barColor: coreUsage < 50 ? "#0fbcf9"
                                           : coreUsage < 80 ? "#ffc048"
                                           : "#ff4757"

                    RowLayout {
                        anchors.fill: parent
                        spacing: 4

                        Text {
                            Layout.preferredWidth: 18
                            text: coreDelegate.index
                            font.pixelSize: 9
                            font.family: "Menlo"
                            color: "#666688"
                            horizontalAlignment: Text.AlignRight
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 8
                            radius: 4
                            color: "#2a2a5e"

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: parent.width * Math.min(coreDelegate.coreUsage / 100, 1.0)
                                radius: parent.radius
                                color: coreDelegate.barColor

                                Behavior on width {
                                    NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
                                }
                                Behavior on color {
                                    ColorAnimation { duration: 200 }
                                }
                            }
                        }

                        Text {
                            Layout.preferredWidth: 28
                            text: Math.round(coreDelegate.coreUsage) + "%"
                            font.pixelSize: 9
                            font.family: "Menlo"
                            color: coreDelegate.barColor
                            horizontalAlignment: Text.AlignRight
                        }
                    }
                }
            }
        }
    }
}
