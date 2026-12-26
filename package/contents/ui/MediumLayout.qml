// Medium tier: designed on a 308 x 122 inner box (340 x 150 card).
// The same two columns, with compact cells and no legend line.
import QtQuick

Item {
    id: layout

    property FtopTheme theme
    property var hub
    property real s: 1
    property bool showStats: true
    property bool hasIgpu: true
    property bool hasNv: true

    readonly property real leftW: hasIgpu ? (hasNv ? 132 : 80) * s : 84 * s
    readonly property real colGap: 14 * s
    readonly property real rightX: leftW + colGap
    readonly property real rightW: Math.max(0, width - rightX)

    ColumnBlock {
        x: 0
        y: 0
        width: Math.min(layout.leftW, layout.width)
        height: layout.height
        theme: layout.theme
        hub: layout.hub
        s: layout.s
        hasIgpu: layout.hasIgpu
        hasNv: layout.hasNv
        compact: true
    }

    MemoryModule {
        x: layout.rightX
        y: 0
        width: layout.rightW
        theme: layout.theme
        hub: layout.hub
        s: layout.s
        detail: false
        pressureWord: false
        swapWidth: 64 * layout.s
    }

    StatGrid {
        visible: layout.showStats && layout.hasNv
        x: layout.rightX
        y: layout.height - height
        width: layout.rightW
        theme: layout.theme
        hub: layout.hub
        s: layout.s
        compact: true
    }
}
