// The panel strip: the same three resources and the same colours, nothing else.
// "● GPU 34%   ● iGPU 12%   ● RAM 25%" in a glass pill.
import QtQuick
import "format.js" as Fmt

Item {
    id: pill

    property VitrineTheme theme
    property var hub
    property bool showIgpu: true

    readonly property bool showIg: (pill.showIgpu && hub.igReady) || (pill.showIgpu && !hub.discoveryTimedOut)
    readonly property bool showNv: hub.hasNvidia || !hub.discoveryTimedOut
    readonly property real ps: Fmt.clamp(height / 28, 1.0, 1.45)
    readonly property real padX: 12 * ps
    readonly property real preferredWidth: contentRow.implicitWidth + 2 * padX
    readonly property color pressureColor: theme.pressureColor(hub.pressureLevel)

    GlassBackground {
        anchors.fill: parent
        radius: height / 2
        theme: pill.theme
        shadow: false
    }

    component PillEntry: Item {
        id: entry

        property VitrineTheme theme
        property real s: 1
        property color accent: theme.gpu
        property string label: ""
        property string valueText: "—"
        property string unitText: "%"

        implicitWidth: labelItem.x + labelItem.implicitWidth + 5 * s + valueItem.implicitWidth + 1 * s + unitItem.implicitWidth
        implicitHeight: Math.max(labelItem.implicitHeight, valueItem.implicitHeight)
        width: implicitWidth
        height: implicitHeight

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: 0
            width: 6.5 * entry.s
            height: width
            radius: width / 2
            color: entry.accent
        }
        Text {
            id: labelItem
            x: 6.5 * entry.s + 6 * entry.s
            anchors.verticalCenter: parent.verticalCenter
            text: entry.label
            color: entry.theme.inkSecondary
            font.family: entry.theme.fontFamily
            font.pixelSize: 12 * entry.s
            font.weight: Font.Medium
            textFormat: Text.PlainText
        }
        Text {
            id: valueItem
            x: labelItem.x + labelItem.implicitWidth + 5 * entry.s
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -0.5 * entry.s
            text: entry.valueText
            color: entry.theme.ink
            font.family: entry.theme.fontFamily
            font.pixelSize: 13.5 * entry.s
            font.weight: Font.DemiBold
            textFormat: Text.PlainText
        }
        Text {
            id: unitItem
            x: valueItem.x + valueItem.implicitWidth + 1 * entry.s
            anchors.baseline: valueItem.baseline
            text: entry.unitText
            color: entry.theme.inkSecondary
            font.family: entry.theme.fontFamily
            font.pixelSize: 10.5 * entry.s
            font.weight: Font.Medium
            textFormat: Text.PlainText
        }
    }

    Row {
        id: contentRow
        x: pill.padX
        anchors.verticalCenter: parent.verticalCenter
        spacing: 15 * pill.ps

        PillEntry {
            visible: pill.showNv
            theme: pill.theme
            s: pill.ps
            accent: pill.theme.gpu
            label: "GPU"
            valueText: pill.hub.hasNvidia ? Fmt.percent(pill.hub.nvUsagePct) : "—"
            unitText: pill.hub.hasNvidia ? "%" : ""
        }
        PillEntry {
            visible: pill.showIg
            theme: pill.theme
            s: pill.ps
            accent: pill.theme.igpu
            label: "iGPU"
            valueText: pill.hub.igReady ? Fmt.percent(pill.hub.igUsagePct) : "—"
            unitText: pill.hub.igReady ? "%" : ""
        }
        PillEntry {
            theme: pill.theme
            s: pill.ps
            accent: pill.pressureColor
            label: "RAM"
            valueText: pill.hub.memReady ? Fmt.percent(pill.hub.memUsedFraction * 100) : "—"
            unitText: pill.hub.memReady ? "%" : ""
        }
    }
}
