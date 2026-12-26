// The memory bar: used + cache (faded, like ftop's "Compressed") on a track,
// and the swap meter as an outlined capsule on the side.
import QtQuick

Item {
    id: bar

    property FtopTheme theme
    property real s: 1
    property real usedFraction: 0
    property real cacheFraction: 0
    property real swapFraction: 0
    property color fillColor: theme ? theme.normal : "#4FD17F"
    property real barHeight: 8 * s
    property real gapWidth: 8 * s
    property real swapWidth: 84 * s
    property bool showSwap: true
    property bool animate: theme ? theme.motion : true

    implicitHeight: barHeight
    readonly property real mainWidth: Math.max(0, width - (showSwap ? gapWidth + swapWidth : 0))

    property real fUsed: clamp01(usedFraction)
    property real fCache: clamp01(cacheFraction)
    property real fSwap: clamp01(swapFraction)
    property real shownUsed: fUsed
    property real shownCache: fCache
    property real shownSwap: fSwap

    function clamp01(v) { return Math.max(0, Math.min(1, v || 0)) }

    Behavior on shownUsed { enabled: bar.animate; SmoothedAnimation { velocity: 0.75; duration: 700 } }
    Behavior on shownCache { enabled: bar.animate; SmoothedAnimation { velocity: 0.75; duration: 700 } }
    Behavior on shownSwap { enabled: bar.animate; SmoothedAnimation { velocity: 0.75; duration: 700 } }

    // Main track.
    Rectangle {
        x: 0
        y: 0
        width: bar.mainWidth
        height: bar.barHeight
        radius: height / 2
        color: bar.theme ? bar.theme.track : Qt.rgba(1, 1, 1, 0.13)
    }

    // Used segment.
    Rectangle {
        x: 0
        y: 0
        width: bar.shownUsed <= 0.003 ? 0 : Math.max(bar.barHeight, bar.mainWidth * Math.min(1, bar.shownUsed))
        height: bar.barHeight
        radius: height / 2
        color: bar.fillColor
    }

    // Cache segment: the pressure colour, lighter.
    Rectangle {
        x: Math.min(bar.mainWidth, bar.mainWidth * bar.shownUsed)
        y: 0
        width: bar.shownCache <= 0.003 ? 0 : Math.max(0, Math.min(bar.mainWidth - x, bar.mainWidth * bar.shownCache))
        height: bar.barHeight
        radius: height / 2
        color: bar.theme ? bar.theme.fade(bar.fillColor, 0.45) : Qt.rgba(bar.fillColor.r, bar.fillColor.g, bar.fillColor.b, 0.45)
    }

    // Swap: outlined capsule with a secondary fill.
    Rectangle {
        visible: bar.showSwap
        x: bar.mainWidth + bar.gapWidth
        y: 0
        width: bar.swapWidth
        height: bar.barHeight
        radius: height / 2
        color: "transparent"
        border.width: 1
        border.color: bar.theme ? bar.theme.fade(bar.theme.secondary, 0.75) : Qt.rgba(1, 1, 1, 0.5)

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: bar.shownSwap <= 0.005 ? 0 : Math.max(height, Math.min(parent.width, parent.width * bar.shownSwap))
            radius: height / 2
            color: bar.theme ? bar.theme.secondary : Qt.rgba(1, 1, 1, 0.5)
            visible: bar.shownSwap > 0.005
        }
    }
}
