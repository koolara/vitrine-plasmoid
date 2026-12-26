// [badge] 21.5 / 36 GB
// A badge, an emphasised figure and its unit, laid out like ftop's `figure(...)`.
import QtQuick

Item {
    id: root

    property FtopTheme theme
    property real s: 1

    property string glyph: "layers"
    property color tint: "#5B9BFF"
    property real ringFraction: 0
    property bool showRing: true
    property bool showBadge: true

    property string valueText: "—"
    property string unitText: ""
    // An optional note pinned to the right edge of the figure's own width
    // (memory pressure: "Норма").
    property string trailingText: ""
    property real trailingSize: unitSize * 0.93
    property color valueColor: theme ? theme.ink : "#F3F4F6"
    property color unitColor: theme ? theme.secondary : Qt.rgba(1, 1, 1, 0.66)

    property real valueSize: 22.5 * s
    property real unitSize: 14 * s
    property real badgeSize: 26 * s
    property real glyphSize: 13.5 * s
    property real ringWidth: 2.8 * s
    property real leadGap: 8 * s
    property real unitGap: 3 * s
    property int valueWeight: Font.DemiBold

    property alias baselineItem: valueItem

    implicitWidth: unitItem.visible ? unitItem.x + unitItem.implicitWidth : valueItem.x + valueItem.implicitWidth
    implicitHeight: Math.max(showBadge ? badgeItem.height : 0, valueItem.implicitHeight)

    Badge {
        id: badgeItem
        visible: root.showBadge
        x: 0
        anchors.verticalCenter: parent.verticalCenter
        theme: root.theme
        diameter: root.badgeSize
        glyphSize: root.glyphSize
        ringWidth: root.ringWidth
        glyph: root.glyph
        tint: root.tint
        fraction: root.ringFraction
        showRing: root.showRing
    }

    Text {
        id: valueItem
        x: root.showBadge ? root.badgeSize + root.leadGap : 0
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.unitText.length > 0 ? -root.unitSize * 0.06 : 0
        text: root.valueText
        color: root.valueColor
        font.family: root.theme ? root.theme.fontFamily : "Noto Sans"
        font.pixelSize: root.valueSize
        font.weight: root.valueWeight
        textFormat: Text.PlainText
        renderType: Text.QtRendering
    }

    Text {
        id: unitItem
        visible: root.unitText.length > 0
        x: valueItem.x + valueItem.implicitWidth + root.unitGap
        anchors.baseline: valueItem.baseline
        text: root.unitText
        color: root.unitColor
        font.family: root.theme ? root.theme.fontFamily : "Noto Sans"
        font.pixelSize: root.unitSize
        font.weight: Font.Normal
        textFormat: Text.PlainText
        renderType: Text.QtRendering
    }

    Text {
        id: trailingItem
        visible: root.trailingText.length > 0
        anchors.right: parent.right
        anchors.baseline: valueItem.baseline
        text: root.trailingText
        color: root.unitColor
        font.family: root.theme ? root.theme.fontFamily : "Noto Sans"
        font.pixelSize: root.trailingSize
        font.weight: Font.Normal
        textFormat: Text.PlainText
        renderType: Text.QtRendering
    }
}
