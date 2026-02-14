pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    required property double usage

    property color gaugeColor: {
        if (animatedUsage < 50)  return "#0fbcf9"
        if (animatedUsage < 80)  return "#ffc048"
        return "#ff4757"
    }

    property real gaugeWidth: 10
    property real radius: Math.min(width, height) / 2 - gaugeWidth - 16

    // Animated usage for smooth arc transitions
    property real animatedUsage: usage
    Behavior on animatedUsage {
        NumberAnimation { duration: 800; easing.type: Easing.OutCubic }
    }

    // Derived arc geometry — foreground starts at 12 o'clock, sweeps clockwise
    property real arcAngle: animatedUsage / 100 * 2 * Math.PI
    property real centerX: width / 2
    property real centerY: height / 2
    property real arcEndX: centerX + radius * Math.sin(arcAngle)
    property real arcEndY: centerY - radius * Math.cos(arcAngle)

    Rectangle {
        anchors.fill: parent
        color: "#16213e"
        radius: 12
    }

    // Background track: two half-circle arcs to form a clean full circle
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "#2a2a5e"
            strokeWidth: root.gaugeWidth
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap

            // Start at top (12 o'clock), draw right half down to bottom
            startX: root.centerX
            startY: root.centerY - root.radius

            PathArc {
                x: root.centerX
                y: root.centerY + root.radius
                radiusX: root.radius
                radiusY: root.radius
                direction: PathArc.Clockwise
            }

            // Continue from bottom back up to top (left half)
            PathArc {
                x: root.centerX
                y: root.centerY - root.radius
                radiusX: root.radius
                radiusY: root.radius
                direction: PathArc.Clockwise
            }
        }
    }

    // Foreground arc (usage portion)
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        visible: root.animatedUsage > 0.5

        ShapePath {
            strokeColor: root.gaugeColor
            strokeWidth: root.gaugeWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            startX: root.centerX
            startY: root.centerY - root.radius

            PathArc {
                x: root.arcEndX
                y: root.arcEndY
                radiusX: root.radius
                radiusY: root.radius
                useLargeArc: root.animatedUsage > 50
                direction: PathArc.Clockwise
            }
        }
    }

    // Center text
    Column {
        anchors.centerIn: parent
        spacing: 2

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Math.round(root.animatedUsage) + "%"
            font.pixelSize: root.radius * 0.45
            font.weight: Font.Bold
            color: root.gaugeColor

            Behavior on color { ColorAnimation { duration: 300 } }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "CPU"
            font.pixelSize: root.radius * 0.2
            color: "#8888aa"
        }
    }
}
