// The compact strip for the panel: mini capsule columns, then the GPU, iGPU and
// memory figures — ftop's menu-bar strip. It keeps the glass pill look of the card.
import QtQuick
import "format.js" as Fmt

Item {
    id: pill

    property FtopTheme theme
    property var hub
    property bool showIgpu: true
    readonly property bool hasIgpu: pill.showIgpu && hub.igReady

    readonly property real ps: Fmt.clamp(height / 28, 0.72, 1.7)
    readonly property real padX: (8 + 2) * ps
    readonly property real preferredWidth: contentRow.implicitWidth + 2 * padX
    readonly property real colH: Math.max(8, height - 10 * ps)

    GlassBackground {
        anchors.fill: parent
        radius: height / 2
        theme: pill.theme
        shadow: false
    }

    Row {
        id: contentRow
        x: pill.padX
        anchors.verticalCenter: parent.verticalCenter
        spacing: 9 * pill.ps

        // Mini columns: the discrete GPU's reading first, then the iGPU's.
        Item {
            visible: pill.hub.hasNvidia
            anchors.verticalCenter: parent.verticalCenter
            width: 4.5 * pill.ps + 2.5 * pill.ps + 2.5 * pill.ps
            height: pill.colH

            CapsuleColumn {
                x: 0
                y: 0
                width: 4.5 * pill.ps
                height: pill.colH
                theme: pill.theme
                s: pill.ps
                color: pill.theme.gpu
                fraction: pill.hub.hasNvidia ? pill.hub.nvUsagePct / 100 : 0
                tickFraction: pill.hub.hasNvidia ? pill.hub.nvClockFraction : -1
            }
            CapsuleColumn {
                visible: pill.hasIgpu
                x: 4.5 * pill.ps + 2.5 * pill.ps
                y: 0
                width: 2.5 * pill.ps
                height: pill.colH
                theme: pill.theme
                s: pill.ps
                color: pill.theme.igpu
                fraction: pill.hub.igReady ? pill.hub.igUsagePct / 100 : 0
                tickFraction: pill.hub.igReady ? pill.hub.igClockFraction : -1
            }
        }

        Figure {
            visible: pill.hub.hasNvidia
            anchors.verticalCenter: parent.verticalCenter
            theme: pill.theme
            s: pill.ps
            glyph: "layers"
            tint: pill.theme.gpu
            ringFraction: pill.hub.hasNvidia ? pill.hub.nvUsagePct / 100 : 0
            valueText: pill.hub.hasNvidia ? Fmt.percent(pill.hub.nvUsagePct) : "—"
            unitText: "%"
            badgeSize: 16 * pill.ps
            glyphSize: 8.6 * pill.ps
            ringWidth: 1.9 * pill.ps
            valueSize: 13.5 * pill.ps
            unitSize: 10 * pill.ps
            leadGap: 4.5 * pill.ps
            unitGap: 1.5 * pill.ps
        }

        Figure {
            visible: pill.hasIgpu
            anchors.verticalCenter: parent.verticalCenter
            theme: pill.theme
            s: pill.ps
            glyph: "chip"
            tint: pill.theme.igpu
            ringFraction: pill.hub.igReady ? pill.hub.igUsagePct / 100 : 0
            valueText: pill.hub.igReady ? Fmt.percent(pill.hub.igUsagePct) : "—"
            unitText: "%"
            badgeSize: 16 * pill.ps
            glyphSize: 8.6 * pill.ps
            ringWidth: 1.9 * pill.ps
            valueSize: 13.5 * pill.ps
            unitSize: 10 * pill.ps
            leadGap: 4.5 * pill.ps
            unitGap: 1.5 * pill.ps
        }

        Figure {
            anchors.verticalCenter: parent.verticalCenter
            theme: pill.theme
            s: pill.ps
            glyph: "memory"
            tint: pill.theme.pressureColor(pill.hub.pressureLevel)
            ringFraction: pill.hub.memReady ? pill.hub.memUsedFraction : 0
            valueText: pill.hub.memReady ? Fmt.percent(pill.hub.memUsedFraction * 100) : "—"
            unitText: "%"
            badgeSize: 16 * pill.ps
            glyphSize: 8.6 * pill.ps
            ringWidth: 1.9 * pill.ps
            valueSize: 13.5 * pill.ps
            unitSize: 10 * pill.ps
            leadGap: 4.5 * pill.ps
            unitGap: 1.0 * pill.ps
            unitColor: pill.theme.secondary
        }
    }
}
