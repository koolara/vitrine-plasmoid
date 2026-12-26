// The two GPU modules: a wide capsule column for the discrete NVIDIA GPU
// and a slimmer one for the Intel iGPU, each headed by its gauge badge and
// closed by its current clock in GHz — ftop's core/GPU column block.
import QtQuick
import "format.js" as Fmt

Item {
    id: block

    property FtopTheme theme
    property var hub
    property real s: 1
    property bool hasIgpu: true
    property bool hasNv: true
    property bool compact: false

    readonly property real nvColW: (compact ? 52 : 60) * s
    readonly property real igColW: (compact ? 34 : 40) * s
    readonly property real colGap: (compact ? 12 : 16) * s
    readonly property real igX: hasNv ? nvColW + colGap : 0
    readonly property real footprint: (!hasNv && hasIgpu) ? 80 * s : hasIgpu ? (compact ? 132 : 160) * s : 84 * s
    readonly property real headerH: 26 * s
    readonly property real colsTop: headerH + 8 * s
    readonly property real labelH: 20 * s
    readonly property real colHeight: Math.max(0, height - colsTop - labelH)

    // ------------------------------------------------------------------ NVIDIA
    Figure {
        visible: block.hasNv
        x: 0
        y: 0
        theme: block.theme
        s: block.s
        glyph: "layers"
        tint: block.theme.gpu
        ringFraction: block.hub.hasNvidia ? block.hub.nvUsagePct / 100 : 0
        valueText: block.hub.hasNvidia ? Fmt.percent(block.hub.nvUsagePct) : "—"
        unitText: "%"
    }

    CapsuleColumn {
        id: nvColumn
        visible: block.hasNv
        x: 0
        y: block.colsTop
        width: block.nvColW
        height: block.colHeight
        theme: block.theme
        s: block.s
        color: block.theme.gpu
        fraction: block.hub.hasNvidia ? block.hub.nvUsagePct / 100 : 0
        tickFraction: block.hub.hasNvidia ? block.hub.nvClockFraction : -1
    }

    Text {
        visible: block.hasNv
        x: 0
        y: block.colsTop + block.colHeight + 5 * block.s
        width: block.nvColW
        horizontalAlignment: Text.AlignHCenter
        text: block.hub.nvHasClock ? Fmt.gigahertz(block.hub.nvClockMhz) : "—"
        color: block.theme.secondary
        font.family: block.theme.fontFamily
        font.pixelSize: 11.3 * block.s
        textFormat: Text.PlainText
    }

    // ------------------------------------------------------------------ Intel iGPU
    Figure {
        visible: block.hasIgpu
        x: block.igX
        y: 0
        theme: block.theme
        s: block.s
        glyph: "chip"
        tint: block.theme.igpu
        ringFraction: block.hub.igReady ? block.hub.igUsagePct / 100 : 0
        valueText: block.hub.igReady ? Fmt.percent(block.hub.igUsagePct) : "—"
        unitText: "%"
    }

    CapsuleColumn {
        visible: block.hasIgpu
        x: block.igX
        y: block.colsTop
        width: block.igColW
        height: block.colHeight
        theme: block.theme
        s: block.s
        color: block.theme.igpu
        fraction: block.hub.igReady ? block.hub.igUsagePct / 100 : 0
        tickFraction: block.hub.igReady ? block.hub.igClockFraction : -1
    }

    Text {
        visible: block.hasIgpu
        x: block.igX
        y: block.colsTop + block.colHeight + 5 * block.s
        width: block.igColW
        horizontalAlignment: Text.AlignHCenter
        text: block.hub.igHasClock ? Fmt.gigahertz(block.hub.igClockMhz) : "—"
        color: block.theme.secondary
        font.family: block.theme.fontFamily
        font.pixelSize: 11.3 * block.s
        textFormat: Text.PlainText
    }
}
