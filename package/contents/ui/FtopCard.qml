// The floating glass card. It picks the layout that fits its size, like ftop:
// Full, Medium or Small, each with its own design box and scale.
import QtQuick
import "format.js" as Fmt

Item {
    id: root

    property FtopTheme theme
    property var hub
    property bool showStats: true
    property bool showIgpu: true

    readonly property bool hasIgpu: root.showIgpu && hub.igReady
    readonly property bool hasNv: hub.hasNvidia

    readonly property int tier: {
        // Each tier is measured against its own design box and shadow margin,
        // so `tier` never depends on values that depend on it.
        var full = Math.min((width - 36) / 460, (height - 36) / 190)
        if (full >= 0.86)
            return 2
        var medium = Math.min((width - 30) / 340, (height - 30) / 150)
        return medium >= 0.72 ? 1 : 0
    }
    readonly property real shadowMargin: tier === 2 ? 18 : tier === 1 ? 15 : 8
    readonly property real w: Math.max(0, width - 2 * shadowMargin)
    readonly property real h: Math.max(0, height - 2 * shadowMargin)
    readonly property real s: {
        if (tier === 2)
            return Fmt.clamp(Math.min(w / 460, h / 190), 0.86, 1.9)
        if (tier === 1)
            return Fmt.clamp(Math.min(w / 340, h / 150), 0.72, 1.65)
        return Fmt.clamp(Math.min(w / 232, h / 84), 0.62, 1.6)
    }
    readonly property real padX: (tier === 2 ? 17 : tier === 1 ? 16 : 13) * s
    readonly property real padY: (tier === 2 ? 15 : tier === 1 ? 14 : 11) * s
    readonly property real iw: Math.max(0, w - 2 * padX)
    readonly property real ih: Math.max(0, h - 2 * padY)
    readonly property real cardRadius: (tier === 2 ? 26 : tier === 1 ? 24 : 22) * Math.max(0.82, Math.min(1.3, s))

    GlassBackground {
        x: root.shadowMargin
        y: root.shadowMargin
        width: root.w
        height: root.h
        radius: root.cardRadius
        theme: root.theme
        shadow: true
    }

    Item {
        x: root.shadowMargin + root.padX
        y: root.shadowMargin + root.padY
        width: root.iw
        height: root.ih

        FullLayout {
            anchors.fill: parent
            visible: root.tier === 2
            theme: root.theme
            hub: root.hub
            s: root.s
            showStats: root.showStats
            hasIgpu: root.hasIgpu
            hasNv: root.hasNv
        }

        MediumLayout {
            anchors.fill: parent
            visible: root.tier === 1
            theme: root.theme
            hub: root.hub
            s: root.s
            showStats: root.showStats
            hasIgpu: root.hasIgpu
            hasNv: root.hasNv
        }

        SmallLayout {
            anchors.fill: parent
            visible: root.tier === 0
            theme: root.theme
            hub: root.hub
            s: root.s
            hasIgpu: root.hasIgpu
            hasNv: root.hasNv
        }
    }
}
