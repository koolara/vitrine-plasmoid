// Small tier: designed on a 206 x 62 inner box (232 x 84 card).
// Two rows of figures: GPUs down the left, memory (gauge + bar) against the right edge.
import QtQuick
import "format.js" as Fmt

Item {
    id: layout

    property FtopTheme theme
    property var hub
    property real s: 1
    property bool hasIgpu: true
    property bool hasNv: true

    readonly property real badgeSize: 22 * s
    readonly property real valueSize: 19 * s
    readonly property real unitSize: 12 * s
    readonly property real glyphSize: 11.5 * s
    readonly property real ringWidth: 2.4 * s
    readonly property real leadGap: 6 * s
    readonly property real row2Y: 34 * s
    readonly property real memBarW: 118 * s

    // Discrete GPU.
    Figure {
        visible: layout.hasNv
        x: 0
        y: 0
        theme: layout.theme
        s: layout.s
        glyph: "layers"
        tint: layout.theme.gpu
        ringFraction: layout.hub.hasNvidia ? layout.hub.nvUsagePct / 100 : 0
        valueText: layout.hub.hasNvidia ? Fmt.percent(layout.hub.nvUsagePct) : "—"
        unitText: "%"
        badgeSize: layout.badgeSize
        glyphSize: layout.glyphSize
        ringWidth: layout.ringWidth
        valueSize: layout.valueSize
        unitSize: layout.unitSize
        leadGap: layout.leadGap
        unitGap: 2.5 * layout.s
    }

    // Integrated GPU.
    Figure {
        visible: layout.hasIgpu
        x: 0
        y: layout.row2Y
        theme: layout.theme
        s: layout.s
        glyph: "chip"
        tint: layout.theme.igpu
        ringFraction: layout.hub.igReady ? layout.hub.igUsagePct / 100 : 0
        valueText: layout.hub.igReady ? Fmt.percent(layout.hub.igUsagePct) : "—"
        unitText: "%"
        badgeSize: layout.badgeSize
        glyphSize: layout.glyphSize
        ringWidth: layout.ringWidth
        valueSize: layout.valueSize
        unitSize: layout.unitSize
        leadGap: layout.leadGap
        unitGap: 2.5 * layout.s
    }

    // Memory figure, right aligned.
    Figure {
        anchors.right: parent.right
        y: 0
        theme: layout.theme
        s: layout.s
        glyph: "memory"
        tint: layout.theme.pressureColor(layout.hub.pressureLevel)
        ringFraction: layout.hub.memReady ? layout.hub.memUsedFraction : 0
        valueText: layout.hub.memReady ? Fmt.gigabytes(layout.hub.memUsed) : "—"
        unitText: layout.hub.memReady ? "/ " + Fmt.gigabytesTotal(layout.hub.memTotal) + " GB" : ""
        badgeSize: layout.badgeSize
        glyphSize: layout.glyphSize
        ringWidth: layout.ringWidth
        valueSize: layout.valueSize
        unitSize: layout.unitSize
        leadGap: layout.leadGap
        unitGap: 2.5 * layout.s
    }

    // Memory bar under the memory figure.
    MemoryBar {
        anchors.right: parent.right
        y: layout.row2Y + 13 * layout.s - height / 2
        width: Math.min(layout.memBarW, layout.width)
        s: layout.s
        theme: layout.theme
        usedFraction: layout.hub.memUsedFraction
        cacheFraction: layout.hub.memCacheFraction
        fillColor: layout.theme.pressureColor(layout.hub.pressureLevel)
        barHeight: 7 * layout.s
        showSwap: false
        gapWidth: 0
        swapWidth: 0
    }
}
