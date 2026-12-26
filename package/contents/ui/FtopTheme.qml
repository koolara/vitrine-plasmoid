// Design tokens, derived from ftop's Theme.swift (dark & light, Sea / Graphite / Warm).
import QtQuick

QtObject {
    id: theme

    property bool dark: true
    property string palette: "sea"
    property bool motion: true
    property string fontFamily: "Noto Sans"

    readonly property color ink: dark ? "#F3F4F6" : "#111827"
    readonly property color secondary: Qt.rgba(ink.r, ink.g, ink.b, 0.66)
    // Horizontal tracks (memory bar).
    readonly property color track: dark ? Qt.rgba(1, 1, 1, 0.13) : Qt.rgba(ink.r, ink.g, ink.b, 0.10)
    // Behind a capsule column: fainter than other tracks, so the fill carries the shape.
    readonly property color columnTrack: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(ink.r, ink.g, ink.b, 0.065)
    // The disc behind a badge's glyph.
    readonly property color badgeDisc: dark ? Qt.rgba(1, 1, 1, 0.11) : Qt.rgba(ink.r, ink.g, ink.b, 0.08)
    // The unlit part of a ring.
    readonly property color ringTrack: dark ? Qt.rgba(1, 1, 1, 0.15) : Qt.rgba(ink.r, ink.g, ink.b, 0.10)

    readonly property color normal: dark ? "#4FD17F" : "#1C9A50"
    readonly property color warning: dark ? "#F0B54A" : "#B26A00"
    readonly property color critical: dark ? "#FF6B5E" : "#D23F31"

    // Discrete GPU (NVIDIA) — ftop's GPU color.
    readonly property color gpu: {
        switch (palette) {
        case "graphite": return dark ? "#C9B98F" : "#8A6D2F"
        case "warm": return dark ? "#FF8FC4" : "#B83280"
        default: return dark ? "#B294FF" : "#7A4FD6"
        }
    }
    // Integrated GPU (Intel) — ftop's performance color.
    readonly property color igpu: {
        switch (palette) {
        case "graphite": return dark ? "#F3F4F6" : "#1F2937"
        case "warm": return dark ? "#FF8468" : "#DC4A2B"
        default: return dark ? "#5B9BFF" : "#1F5FE0"
        }
    }
    // A second accent (ftop's efficiency color), used for a third GPU if one ever appears.
    readonly property color accent2: {
        switch (palette) {
        case "graphite": return dark ? "#9AA1AD" : "#6B7280"
        case "warm": return dark ? "#FFC857" : "#B9770A"
        default: return dark ? "#45D1BD" : "#0B8F7E"
        }
    }

    // Glass card.
    readonly property color glassTop: dark ? Qt.rgba(0.153, 0.165, 0.216, 0.91) : Qt.rgba(1, 1, 1, 0.84)
    readonly property color glassMid: dark ? Qt.rgba(0.110, 0.118, 0.157, 0.93) : Qt.rgba(0.976, 0.98, 0.992, 0.88)
    readonly property color glassBottom: dark ? Qt.rgba(0.078, 0.082, 0.106, 0.95) : Qt.rgba(0.937, 0.945, 0.965, 0.92)
    readonly property color glassBorder: dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0.067, 0.094, 0.153, 0.12)
    readonly property color glassSheen: dark ? Qt.rgba(1, 1, 1, 0.055) : Qt.rgba(1, 1, 1, 0.55)
    readonly property color shadow: dark ? "#73000000" : "#4D000000"

    function fade(c, factor) {
        return Qt.rgba(c.r, c.g, c.b, c.a * factor)
    }

    function pressureColor(level) {
        return level === 2 ? critical : level === 1 ? warning : normal
    }

    function pressureLabel(level) {
        return level === 2 ? "Критично" : level === 1 ? "Повышено" : "Норма"
    }
}
