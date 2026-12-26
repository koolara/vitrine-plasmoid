// One resource in the stack: label + meta line, big figure + unit (+ sparkline),
// one meter, and optionally a second quiet meter row (VRAM).
// The same anatomy is used for NVIDIA, Intel iGPU and memory, at two
// typographic levels: hero (NVIDIA in Standard/Extended) and supporting rows.
import QtQuick

Item {
    id: block

    property VitrineTheme theme
    property real s: 1
    property color accent: theme ? theme.gpu : "#A78BFA"
    property string label: ""
    property bool hero: false
    // Figure size in px at s = 1; 0 picks the default for the level (40 hero / 26 supporting).
    property real valuePx: 0

    property string valueText: "—"
    property string unitText: ""

    // Right side of the label row: ["48 °C", "31 W", "1.56 GHz"].
    property var metaParts: []

    // Coloured state word right after the figure: "Норма".
    property string stateText: ""
    property color stateColor: theme ? theme.inkSecondary : "#999999"

    property real fraction: 0
    property real secondaryFraction: 0
    property color secondaryColor: theme ? theme.fade(accent, 0.32) : Qt.rgba(accent.r, accent.g, accent.b, 0.32)
    property bool showMeter: true

    // Sparkline in the right half of the figure row.
    property var sparkValues: []
    property bool showSparkline: false
    property real sparkWidth: (hero ? 128 : 150) * s
    property real sparkHeight: 40 * s

    // Quiet second meter row under the main meter (VRAM in the hero block).
    property bool showExtraMeter: false
    property string extraLabel: "VRAM"
    property real extraFraction: 0
    property string extraValueText: ""

    // ------------------------------------------------------------------ type scale
    readonly property real labelSize: 13 * s
    readonly property real metaSize: 13 * s
    readonly property real valueSize: (valuePx > 0 ? valuePx : (hero ? 40 : 26)) * s
    readonly property real unitSize: (hero ? 17 : 14) * s
    readonly property real extraSize: 12.5 * s
    readonly property real dotSize: 7 * s

    readonly property real gapLabelValue: (hero ? 5 : 3) * s
    readonly property real gapValueMeter: (hero ? 11 : 8) * s
    readonly property real meterHeight: (hero ? 8 : 6) * s
    readonly property real gapMeterExtra: 10 * s
    readonly property real extraRowHeight: 18 * s

    implicitHeight: {
        var h = header.height + gapLabelValue + valueRow.height
        if (showMeter)
            h += gapValueMeter + meter.height
        if (showExtraMeter)
            h += gapMeterExtra + extraRow.height
        return h
    }

    // ------------------------------------------------------------------ label row
    Item {
        id: header
        x: 0
        y: 0
        width: parent.width
        height: Math.max(labelGroup.height, metaRow.implicitHeight)

        Item {
            id: labelGroup
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: block.dotSize + 8 * block.s + labelText.implicitWidth
            height: labelText.implicitHeight

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: 0
                width: block.dotSize
                height: block.dotSize
                radius: width / 2
                color: block.accent
            }
            Text {
                id: labelText
                anchors.left: parent.left
                anchors.leftMargin: block.dotSize + 8 * block.s
                anchors.verticalCenter: parent.verticalCenter
                text: block.label
                color: block.theme.inkSecondary
                font.family: block.theme.fontFamily
                font.pixelSize: block.labelSize
                font.weight: Font.Medium
                textFormat: Text.PlainText
            }
        }

        Row {
            id: metaRow
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8 * block.s

            Repeater {
                model: block.metaParts
                delegate: Row {
                    required property string modelData
                    required property int index
                    spacing: 8 * block.s

                    Text {
                        text: parent.modelData
                        color: block.theme.inkSecondary
                        font.family: block.theme.fontFamily
                        font.pixelSize: block.metaSize
                        font.weight: Font.Normal
                        textFormat: Text.PlainText
                    }
                    Text {
                        visible: parent.index < block.metaParts.length - 1
                        text: "·"
                        color: block.theme.inkTertiary
                        font.family: block.theme.fontFamily
                        font.pixelSize: block.metaSize
                        font.weight: Font.Normal
                        textFormat: Text.PlainText
                    }
                }
            }
        }
    }

    // ------------------------------------------------------------------ figure row
    Item {
        id: valueRow
        x: 0
        y: header.height + block.gapLabelValue
        width: parent.width
        height: Math.max(valueItem.implicitHeight, block.showSparkline ? block.sparkHeight : 0)

        Text {
            id: valueItem
            x: 0
            anchors.verticalCenter: parent.verticalCenter
            text: block.valueText
            color: block.theme.ink
            font.family: block.theme.fontFamily
            font.pixelSize: block.valueSize
            font.weight: Font.DemiBold
            textFormat: Text.PlainText
        }

        Text {
            id: unitItem
            visible: block.unitText.length > 0
            x: valueItem.x + valueItem.implicitWidth + (block.hero ? 5 : 4) * block.s
            anchors.baseline: valueItem.baseline
            text: block.unitText
            color: block.theme.inkSecondary
            font.family: block.theme.fontFamily
            font.pixelSize: block.unitSize
            font.weight: Font.Medium
            textFormat: Text.PlainText
        }

        Text {
            visible: block.stateText.length > 0
            x: (block.unitText.length > 0 ? unitItem.x + unitItem.implicitWidth : valueItem.x + valueItem.implicitWidth) + 10 * block.s
            anchors.baseline: valueItem.baseline
            text: block.stateText
            color: block.stateColor
            font.family: block.theme.fontFamily
            font.pixelSize: block.labelSize
            font.weight: Font.Medium
            textFormat: Text.PlainText
        }

        Sparkline {
            visible: block.showSparkline
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: block.sparkWidth
            height: block.sparkHeight
            color: block.accent
            lineWidth: 2 * block.s
            values: block.sparkValues
        }
    }

    // ------------------------------------------------------------------ meters
    Meter {
        id: meter
        visible: block.showMeter
        x: 0
        y: valueRow.y + valueRow.height + block.gapValueMeter
        width: parent.width
        s: block.s
        theme: block.theme
        barHeight: block.meterHeight
        fraction: block.fraction
        secondaryFraction: block.secondaryFraction
        color: block.accent
        secondaryColor: block.secondaryColor
    }

    // VRAM: label, a quiet bar and "used / total".
    Item {
        id: extraRow
        visible: block.showExtraMeter
        x: 0
        y: meter.y + meter.height + block.gapMeterExtra
        width: parent.width
        height: visible ? block.extraRowHeight : 0

        Text {
            id: extraLabelItem
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: block.extraLabel
            color: block.theme.inkSecondary
            font.family: block.theme.fontFamily
            font.pixelSize: block.extraSize
            font.weight: Font.Normal
            textFormat: Text.PlainText
        }

        Text {
            id: extraValueItem
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: block.extraValueText
            color: block.theme.inkStrong
            font.family: block.theme.fontFamily
            font.pixelSize: block.extraSize
            font.weight: Font.Medium
            textFormat: Text.PlainText
        }

        Meter {
            anchors.left: extraLabelItem.right
            anchors.right: extraValueItem.left
            anchors.leftMargin: 10 * block.s
            anchors.rightMargin: 10 * block.s
            anchors.verticalCenter: parent.verticalCenter
            s: block.s
            theme: block.theme
            barHeight: 4 * block.s
            fraction: block.extraFraction
            color: block.theme.fade(block.accent, 0.5)
        }
    }
}
