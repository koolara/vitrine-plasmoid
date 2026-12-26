// The added readings, two per row: VRAM and temperature, then power and memory clock.
// Every cell is a small round badge in front of its figure, like ftop's detailRows.
import QtQuick
import "format.js" as Fmt

Item {
    id: grid

    property FtopTheme theme
    property var hub
    property real s: 1
    property bool compact: false

    readonly property real badgeSize: (compact ? 22 : 26) * s
    readonly property real glyphSize: (compact ? 11.5 : 13.5) * s
    readonly property real valueSize: (compact ? 14.5 : 15) * s
    readonly property real unitSize: (compact ? 12 : 12.3) * s
    readonly property real leadGap: (compact ? 6 : 8) * s
    readonly property real unitGap: (compact ? 2.5 : 3) * s
    readonly property real rowGap: (compact ? 8 : 8) * s

    readonly property bool hasNv: hub.hasNvidia
    readonly property bool vramReady: hub.hasNvidia && hub.nvVramTotal > 0

    implicitHeight: badgeSize * 2 + rowGap

    component Cell: Figure {
        theme: grid.theme
        s: grid.s
        badgeSize: grid.badgeSize
        glyphSize: grid.glyphSize
        valueSize: grid.valueSize
        unitSize: grid.unitSize
        leadGap: grid.leadGap
        unitGap: grid.unitGap
        ringWidth: 2.6 * grid.s
        showRing: false
        valueWeight: Font.DemiBold
    }

    Column {
        x: 0
        y: 0
        spacing: grid.rowGap

        // VRAM in use (and its total where there is room).
        Cell {
            glyph: "layers"
            tint: grid.theme.gpu
            valueText: grid.vramReady ? Fmt.gigabytes(grid.hub.nvVramUsed) : "—"
            unitText: grid.vramReady ? (grid.compact ? "GB" : "/ " + Fmt.gigabytesTotal(grid.hub.nvVramTotal) + " GB") : ""
        }

        // Power draw of the discrete GPU.
        Cell {
            glyph: "bolt"
            tint: grid.theme.gpu
            valueText: grid.hub.nvHasPower ? Fmt.watts(grid.hub.nvPowerW, grid.compact) : "—"
            unitText: grid.hub.nvHasPower ? "W" : ""
        }
    }

    Column {
        anchors.right: parent.right
        y: 0
        spacing: grid.rowGap

        // Temperature.
        Cell {
            glyph: "thermometer"
            tint: grid.theme.secondary
            valueText: grid.hub.nvHasTemp ? Fmt.degrees(grid.hub.nvTempC) : "—"
            unitText: ""
        }

        // Memory clock (core clock is under the GPU column).
        Cell {
            glyph: "clock"
            tint: grid.theme.secondary
            valueText: {
                if (grid.hub.nvHasMemClock)
                    return Fmt.gigahertz(grid.hub.nvMemClockMhz)
                if (grid.hub.nvHasClock)
                    return Fmt.gigahertz(grid.hub.nvClockMhz)
                return "—"
            }
            unitText: (grid.hub.nvHasMemClock || grid.hub.nvHasClock) ? "GHz" : ""
        }
    }
}
