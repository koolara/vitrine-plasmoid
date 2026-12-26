// A capsule track with a capsule fill that slides up from below it,
// and a white tick for the current clock (ftop's CoreBarsView).
import QtQuick

Item {
    id: root

    property FtopTheme theme
    property real s: 1
    property color color: "#5B9BFF"
    property real fraction: 0
    property real tickFraction: -1 // 0..1, or < 0 for no tick
    property bool animate: theme ? theme.motion : true

    readonly property color trackColor: theme ? theme.columnTrack : Qt.rgba(1, 1, 1, 0.08)
    readonly property color tickColor: theme ? Qt.rgba(theme.ink.r, theme.ink.g, theme.ink.b, 0.8) : Qt.rgba(1, 1, 1, 0.8)
    readonly property real cornerRadius: Math.min(8 * s, width / 2)
    readonly property real restHeight: 5 * s
    readonly property real tickHeight: Math.max(1.5, 2 * s)

    property real shown: Math.max(0, Math.min(1, fraction))
    Behavior on shown {
        enabled: root.animate
        SmoothedAnimation { velocity: 1.15; duration: 650 }
    }

    Rectangle {
        id: track
        anchors.fill: parent
        radius: root.cornerRadius
        color: root.trackColor
    }

    Rectangle {
        id: fill
        anchors.bottom: parent.bottom
        width: parent.width
        height: Math.max(Math.min(root.height, root.restHeight), root.height * root.shown)
        radius: root.cornerRadius
        color: root.color
        visible: root.height > 0
    }

    Rectangle {
        id: tick
        visible: root.tickFraction >= 0
        width: parent.width * 0.6
        height: root.tickHeight
        radius: height / 2
        color: root.tickColor
        x: (parent.width - width) / 2
        y: (parent.height - height) * (1 - Math.max(0, Math.min(1, root.tickFraction)))
        Behavior on y {
            enabled: root.animate
            SmoothedAnimation { velocity: 160 * root.s; duration: 650 }
        }
    }
}
