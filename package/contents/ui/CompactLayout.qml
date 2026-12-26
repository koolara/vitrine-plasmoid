// Compact format: only the three essentials. One line per resource
// (dot + label, figure right) and a thin meter under it. No meta, no graphs.
import QtQuick
import "format.js" as Fmt

Item {
    id: layout

    property VitrineTheme theme
    property var hub
    property real s: 1
    property bool showIgpu: true
    property bool hasIgpu: true
    property bool hasNv: true

    readonly property bool showNv: layout.hasNv || !layout.hub.discoveryTimedOut
    readonly property bool showIg: layout.hasIgpu || (layout.showIgpu && !layout.hub.discoveryTimedOut)
    readonly property color pressureColor: theme.pressureColor(hub.pressureLevel)

    component CompactRow: Item {
        id: row

        property VitrineTheme theme
        property real s: 1
        property color accent: theme.igpu
        property string label: ""
        property string valueText: "—"
        property string unitText: ""
        property real fraction: 0
        property real secondaryFraction: 0
        property color secondaryColor: theme.fade(accent, 0.32)
        property real gapAfter: 12 * s

        implicitHeight: headerRow.height + 6 * s + 5 * s
        height: implicitHeight

        Item {
            id: headerRow
            x: 0
            y: 0
            width: parent.width
            height: valueItem.implicitHeight

            Item {
                anchors.left: parent.left
                anchors.bottom: valueItem.bottom
                anchors.bottomMargin: 3 * row.s
                width: 6.5 * row.s + 7 * row.s + rowLabel.implicitWidth
                height: rowLabel.implicitHeight

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 0
                    width: 6.5 * row.s
                    height: width
                    radius: width / 2
                    color: row.accent
                }
                Text {
                    id: rowLabel
                    anchors.left: parent.left
                    anchors.leftMargin: 6.5 * row.s + 7 * row.s
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.label
                    color: row.theme.inkSecondary
                    font.family: row.theme.fontFamily
                    font.pixelSize: 12.5 * row.s
                    font.weight: Font.Medium
                    textFormat: Text.PlainText
                }
            }

            Text {
                id: unitItem
                visible: row.unitText.length > 0
                anchors.right: parent.right
                anchors.baseline: valueItem.baseline
                text: row.unitText
                color: row.theme.inkSecondary
                font.family: row.theme.fontFamily
                font.pixelSize: 12.5 * row.s
                font.weight: Font.Medium
                textFormat: Text.PlainText
            }

            Text {
                id: valueItem
                anchors.right: unitItem.visible ? unitItem.left : parent.right
                anchors.rightMargin: unitItem.visible ? 3 * row.s : 0
                anchors.bottom: parent.bottom
                text: row.valueText
                color: row.theme.ink
                font.family: row.theme.fontFamily
                font.pixelSize: 21 * row.s
                font.weight: Font.DemiBold
                textFormat: Text.PlainText
            }
        }

        Meter {
            x: 0
            y: headerRow.height + 6 * row.s
            width: parent.width
            s: row.s
            theme: row.theme
            barHeight: 5 * row.s
            fraction: row.fraction
            secondaryFraction: row.secondaryFraction
            color: row.accent
            secondaryColor: row.secondaryColor
        }
    }

    Column {
        x: 0
        y: 0
        width: parent.width
        spacing: 12 * layout.s

        CompactRow {
            visible: layout.showNv
            width: parent.width
            theme: layout.theme
            s: layout.s
            accent: layout.theme.gpu
            label: "NVIDIA GPU"
            valueText: layout.hub.hasNvidia ? Fmt.percent(layout.hub.nvUsagePct) : "—"
            unitText: layout.hub.hasNvidia ? "%" : ""
            fraction: layout.hub.hasNvidia ? layout.hub.nvUsagePct / 100 : 0
        }

        CompactRow {
            visible: layout.showIg
            width: parent.width
            theme: layout.theme
            s: layout.s
            accent: layout.theme.igpu
            label: layout.hub.igLabel || "Intel iGPU"
            valueText: layout.hub.igReady ? Fmt.percent(layout.hub.igUsagePct) : "—"
            unitText: layout.hub.igReady ? "%" : ""
            fraction: layout.hub.igReady ? layout.hub.igUsagePct / 100 : 0
        }

        CompactRow {
            width: parent.width
            theme: layout.theme
            s: layout.s
            accent: layout.pressureColor
            label: layout.theme.tr("Память", "Memory")
            valueText: layout.hub.memReady ? Fmt.gigabytes(layout.hub.memUsed) : "—"
            unitText: layout.hub.memReady ? "/ " + Fmt.gigabytesTotal(layout.hub.memTotal) + " GB" : ""
            fraction: layout.hub.memUsedFraction
            secondaryFraction: layout.hub.memCacheFraction
            secondaryColor: layout.theme.fade(layout.pressureColor, 0.32)
        }
    }
}
