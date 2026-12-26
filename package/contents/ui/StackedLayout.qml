// Standard and Extended formats — one vertical stack of resource blocks:
// NVIDIA (hero), Intel iGPU, memory. Extended adds sparklines to the iGPU and
// memory rows, the memory clock to the hero meta, and larger type.
import QtQuick
import "format.js" as Fmt

Item {
    id: layout

    property VitrineTheme theme
    property var hub
    property real s: 1
    property bool extended: false
    property bool showIgpu: true
    property bool hasIgpu: true
    property bool hasNv: true

    readonly property bool showNv: layout.hasNv || !layout.hub.discoveryTimedOut
    readonly property bool showIg: layout.hasIgpu || (layout.showIgpu && !layout.hub.discoveryTimedOut)
    readonly property real blockGap: (extended ? 24 : 18) * s
    readonly property color pressureColor: theme.pressureColor(hub.pressureLevel)
    readonly property bool vramReady: hub.nvVramTotal > 0

    // ------------------------------------------------------------------ meta lines
    function nvMeta(ext) {
        var a = []
        if (hub.nvHasTemp)
            a.push(Fmt.degrees(hub.nvTempC))
        if (hub.nvHasPower)
            a.push(Fmt.watts(hub.nvPowerW, true) + " W")
        if (hub.nvHasClock)
            a.push(theme.tr("частота", "clock") + " " + Fmt.gigahertz(hub.nvClockMhz) + " GHz")
        if (ext && hub.nvHasMemClock)
            a.push(theme.tr("память", "memory") + " " + Fmt.gigahertz(hub.nvMemClockMhz) + " GHz")
        return a
    }

    function igMeta() {
        var a = []
        if (hub.igHasClock)
            a.push(theme.tr("частота", "clock") + " " + Fmt.gigahertz(hub.igClockMhz) + " GHz")
        return a
    }

    function memMeta() {
        return [theme.tr("Кэш", "Cache") + " " + Fmt.gigabytes(hub.memCache) + " GB",
                theme.tr("Подкачка", "Swap") + " " + Fmt.gigabytes(hub.swapUsed) + " GB"]
    }

    Column {
        x: 0
        y: 0
        width: parent.width
        spacing: layout.blockGap

        // -------------------------------------------------------------- NVIDIA GPU
        MetricBlock {
            visible: layout.showNv
            width: parent.width
            theme: layout.theme
            s: layout.s
            hero: true
            valuePx: layout.extended ? 44 : 40
            accent: layout.theme.gpu
            label: "NVIDIA GPU"
            valueText: layout.hub.hasNvidia ? Fmt.percent(layout.hub.nvUsagePct) : "—"
            unitText: layout.hub.hasNvidia ? "%" : ""
            metaParts: layout.nvMeta(layout.extended)
            fraction: layout.hub.hasNvidia ? layout.hub.nvUsagePct / 100 : 0
            showSparkline: true
            sparkValues: layout.hub.nvHistory
            sparkWidth: (layout.extended ? 200 : 128) * layout.s
            sparkHeight: (layout.extended ? 62 : 40) * layout.s
            showExtraMeter: true
            extraLabel: "VRAM"
            extraFraction: layout.vramReady ? layout.hub.nvVramUsed / layout.hub.nvVramTotal : 0
            extraValueText: layout.vramReady
                ? Fmt.gigabytes(layout.hub.nvVramUsed) + " / " + Fmt.gigabytesTotal(layout.hub.nvVramTotal) + " GB"
                : "—"
        }

        // -------------------------------------------------------------- Intel iGPU
        MetricBlock {
            visible: layout.showIg
            width: parent.width
            theme: layout.theme
            s: layout.s
            hero: layout.extended
            valuePx: layout.extended ? 30 : 0
            accent: layout.theme.igpu
            label: layout.hub.igLabel || "Intel iGPU"
            valueText: layout.hub.igReady ? Fmt.percent(layout.hub.igUsagePct) : "—"
            unitText: layout.hub.igReady ? "%" : ""
            metaParts: layout.igMeta()
            fraction: layout.hub.igReady ? layout.hub.igUsagePct / 100 : 0
            showSparkline: layout.extended
            sparkValues: layout.hub.igHistory
            sparkWidth: 160 * layout.s
            sparkHeight: 44 * layout.s
        }

        // -------------------------------------------------------------- Memory
        MetricBlock {
            width: parent.width
            theme: layout.theme
            s: layout.s
            hero: layout.extended
            valuePx: layout.extended ? 30 : 0
            accent: layout.pressureColor
            label: layout.theme.tr("Память", "Memory")
            valueText: layout.hub.memReady ? Fmt.gigabytes(layout.hub.memUsed) : "—"
            unitText: layout.hub.memReady ? "/ " + Fmt.gigabytesTotal(layout.hub.memTotal) + " GB" : ""
            stateText: layout.hub.memReady ? layout.theme.pressureLabel(layout.hub.pressureLevel) : ""
            stateColor: layout.pressureColor
            metaParts: layout.memMeta()
            fraction: layout.hub.memUsedFraction
            secondaryFraction: layout.hub.memCacheFraction
            secondaryColor: layout.theme.fade(layout.pressureColor, 0.32)
            showSparkline: layout.extended
            sparkValues: layout.hub.memHistory
            sparkWidth: 160 * layout.s
            sparkHeight: 44 * layout.s
        }
    }
}
