// The glass card. Three meaningful formats, one design system:
//   Compact  — three essentials (small size)
//   Standard — NVIDIA hero + iGPU + memory, meta lines, hero sparkline (default)
//   Extended — same stack, larger type, sparklines on every block, extra meta
// Each format has its own design box; the card picks the one that fits.
import QtQuick
import "format.js" as Fmt

Item {
    id: root

    property VitrineTheme theme
    property var hub
    property bool showIgpu: true

    readonly property bool hasIgpu: root.showIgpu && hub.igReady
    readonly property bool hasNv: hub.hasNvidia

    // Design boxes are the card without its shadow margin:
    // Compact 260x170, Standard 468x348, Extended 616x404.
    readonly property int tier: {
        var ext = Math.min((width - 40) / 616, (height - 40) / 404)
        if (ext >= 0.90)
            return 2
        var std = Math.min((width - 36) / 468, (height - 36) / 348)
        return std >= 0.86 ? 1 : 0
    }
    readonly property real shadowMargin: tier === 2 ? 20 : tier === 1 ? 18 : 10
    readonly property real w: Math.max(0, width - 2 * shadowMargin)
    readonly property real h: Math.max(0, height - 2 * shadowMargin)
    readonly property real s: {
        if (tier === 2)
            return Fmt.clamp(Math.min(w / 616, h / 404), 0.90, 1.8)
        if (tier === 1)
            return Fmt.clamp(Math.min(w / 468, h / 348), 0.86, 1.7)
        return Fmt.clamp(Math.min(w / 260, h / 170), 0.60, 1.7)
    }
    readonly property real padX: (tier === 2 ? 28 : tier === 1 ? 24 : 16) * s
    readonly property real padY: (tier === 2 ? 26 : tier === 1 ? 22 : 14) * s
    readonly property real iw: Math.max(0, w - 2 * padX)
    readonly property real ih: Math.max(0, h - 2 * padY)
    readonly property real cardRadius: (tier === 0 ? 22 : 26) * Math.max(0.85, Math.min(1.25, s))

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

        StackedLayout {
            anchors.fill: parent
            visible: root.tier >= 1
            theme: root.theme
            hub: root.hub
            s: root.s
            extended: root.tier === 2
            showIgpu: root.showIgpu
            hasIgpu: root.hasIgpu
            hasNv: root.hasNv
        }

        CompactLayout {
            anchors.fill: parent
            visible: root.tier === 0
            theme: root.theme
            hub: root.hub
            s: root.s
            showIgpu: root.showIgpu
            hasIgpu: root.hasIgpu
            hasNv: root.hasNv
        }
    }
}
