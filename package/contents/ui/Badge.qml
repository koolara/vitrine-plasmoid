// The round mark in front of a figure. A badge with an arc is a gauge:
// the arc starts at the top and runs clockwise up to `fraction`.
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property FtopTheme theme
    property real diameter: 26
    property real glyphSize: diameter * 0.52
    property real ringWidth: diameter * 0.105
    property string glyph: "layers"
    property color tint: "#5B9BFF"
    property real fraction: 0
    property bool showRing: true
    property bool animate: theme ? theme.motion : true

    readonly property color discColor: theme ? theme.badgeDisc : Qt.rgba(1, 1, 1, 0.11)
    readonly property color ringTrackColor: theme ? theme.ringTrack : Qt.rgba(1, 1, 1, 0.15)

    property real shown: Math.max(0, Math.min(1, fraction))
    Behavior on shown {
        enabled: root.animate
        SmoothedAnimation { velocity: 1.1; duration: 600 }
    }

    implicitWidth: diameter
    implicitHeight: diameter

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: root.discColor
    }

    Shape {
        anchors.fill: parent
        visible: root.showRing
        antialiasing: true

        // Unlit ring.
        ShapePath {
            strokeColor: root.ringTrackColor
            strokeWidth: root.ringWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.diameter / 2
                centerY: root.diameter / 2
                radiusX: (root.diameter - root.ringWidth) / 2
                radiusY: radiusX
                startAngle: -90
                sweepAngle: 359.9
            }
        }
        // Lit arc.
        ShapePath {
            strokeColor: root.shown > 0.004 ? root.tint : "transparent"
            strokeWidth: root.ringWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.diameter / 2
                centerY: root.diameter / 2
                radiusX: (root.diameter - root.ringWidth) / 2
                radiusY: radiusX
                startAngle: -90
                sweepAngle: 360 * Math.min(0.9995, Math.max(0.004, root.shown))
            }
        }
    }

    Glyph {
        anchors.centerIn: parent
        glyph: root.glyph
        color: root.tint
        size: root.glyphSize
    }
}
