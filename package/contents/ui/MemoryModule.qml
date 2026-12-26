// Memory: gauge badge + "used / total GB", the pressure word, the used+cache bar
// with the outlined swap capsule beside it, and the Cache / Swap legend.
import QtQuick
import "format.js" as Fmt

Item {
    id: mem

    property FtopTheme theme
    property var hub
    property real s: 1
    property bool detail: true
    property bool pressureWord: true
    property real swapWidth: 86 * s

    readonly property real badgeSize: 26 * s
    readonly property real barTop: badgeSize + 8 * s
    readonly property real barHeight: 8 * s
    readonly property real detailTop: barTop + barHeight + 8 * s
    readonly property color fillColor: theme.pressureColor(hub.pressureLevel)

    implicitHeight: mem.detail ? detailTop + 16 * s : barTop + barHeight

    Figure {
        id: headerFigure
        x: 0
        y: 0
        width: parent.width
        theme: mem.theme
        s: mem.s
        glyph: "memory"
        tint: mem.fillColor
        ringFraction: mem.hub.memReady ? mem.hub.memUsedFraction : 0
        valueText: mem.hub.memReady ? Fmt.gigabytes(mem.hub.memUsed) : "—"
        unitText: mem.hub.memReady ? "/ " + Fmt.gigabytesTotal(mem.hub.memTotal) + " GB" : ""
        trailingText: (mem.pressureWord && mem.hub.memReady) ? mem.theme.pressureLabel(mem.hub.pressureLevel) : ""
    }

    MemoryBar {
        x: 0
        y: mem.barTop
        width: parent.width
        s: mem.s
        theme: mem.theme
        usedFraction: mem.hub.memUsedFraction
        cacheFraction: mem.hub.memCacheFraction
        swapFraction: mem.hub.swapFraction
        fillColor: mem.fillColor
        barHeight: mem.barHeight
        swapWidth: mem.swapWidth
        showSwap: true
    }

    // Legend: "Кэш 42.7 GB" on the left, "Подкачка 0.01 GB" against the right edge.
    Item {
        visible: mem.detail
        x: 0
        y: mem.detailTop
        width: parent.width
        height: 16 * mem.s

        Row {
            spacing: 4 * mem.s
            Text {
                text: "Кэш"
                color: mem.theme.secondary
                font.family: mem.theme.fontFamily
                font.pixelSize: 12.3 * mem.s
            }
            Text {
                text: Fmt.gigabytes(mem.hub.memCache) + " GB"
                color: mem.theme.ink
                font.family: mem.theme.fontFamily
                font.pixelSize: 12.3 * mem.s
                font.weight: Font.DemiBold
            }
        }

        Row {
            anchors.right: parent.right
            spacing: 4 * mem.s
            Text {
                text: "Подкачка"
                color: mem.theme.secondary
                font.family: mem.theme.fontFamily
                font.pixelSize: 12.3 * mem.s
            }
            Text {
                text: Fmt.gigabytes(mem.hub.swapUsed) + " GB"
                color: mem.theme.ink
                font.family: mem.theme.fontFamily
                font.pixelSize: 12.3 * mem.s
                font.weight: Font.DemiBold
            }
        }
    }
}
