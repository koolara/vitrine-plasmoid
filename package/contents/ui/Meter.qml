// A thin rounded track with one main fill and an optional lighter second
// segment (used for the reclaimable cache after the used memory).
import QtQuick
import "format.js" as Fmt

Item {
    id: root

    property VitrineTheme theme
    property real s: 1
    property real fraction: 0
    property real secondaryFraction: 0
    property color color: theme ? theme.gpu : "#A78BFA"
    property color secondaryColor: theme ? theme.fade(color, 0.32) : Qt.rgba(color.r, color.g, color.b, 0.32)
    property real barHeight: 6 * s
    property bool animate: theme ? theme.motion : true

    implicitHeight: barHeight
    readonly property real radius: barHeight / 2
    readonly property real gap: 2 * s

    property real shown: Fmt.clamp(fraction, 0, 1)
    property real shownSecondary: Fmt.clamp(secondaryFraction, 0, 1)

    Behavior on shown {
        enabled: root.animate
        SmoothedAnimation { velocity: 0.8; duration: 650 }
    }
    Behavior on shownSecondary {
        enabled: root.animate
        SmoothedAnimation { velocity: 0.8; duration: 650 }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.theme ? root.theme.track : Qt.rgba(1, 1, 1, 0.08)
    }

    Rectangle {
        x: 0
        y: 0
        width: root.shown <= 0.003 ? 0 : Math.max(root.barHeight, root.width * Math.min(1, root.shown))
        height: root.barHeight
        radius: root.radius
        color: root.color
    }

    // The second segment starts where the main one ends; it never spills past the track.
    Rectangle {
        readonly property real startX: Math.min(root.width, root.width * root.shown)
        readonly property real naturalWidth: root.width * root.shownSecondary
        x: startX <= 0.5 ? 0 : startX + root.gap
        y: 0
        width: root.shownSecondary <= 0.003 ? 0
            : Math.max(0, Math.min(root.width - x, naturalWidth - (startX <= 0.5 ? 0 : root.gap)))
        height: root.barHeight
        radius: root.radius
        color: root.secondaryColor
    }
}
