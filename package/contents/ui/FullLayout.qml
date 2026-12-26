// Full tier: designed on a 426 x 160 inner box (460 x 190 card).
// Left: the GPU column block. Right: memory on top, detail cells at the bottom.
import QtQuick

Item {
    id: layout

    property FtopTheme theme
    property var hub
    property real s: 1
    property bool showStats: true
    property bool hasIgpu: true
    property bool hasNv: true

    readonly property real leftW: hasIgpu ? (hasNv ? 160 : 80) * s : 84 * s
    readonly property real colGap: 20 * s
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
    }

    MemoryModule {
        x: layout.rightX
        y: 0
        width: layout.rightW
        theme: layout.theme
        hub: layout.hub
        s: layout.s
        detail: true
        pressureWord: layout.rightW >= 232 * layout.s
        swapWidth: 88 * layout.s
    }

    StatGrid {
        visible: layout.showStats && layout.hasNv
        x: layout.rightX
        y: layout.height - height
        width: layout.rightW
        theme: layout.theme
        hub: layout.hub
        s: layout.s
        compact: false
    }
}
