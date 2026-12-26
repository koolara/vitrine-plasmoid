// Design tokens. See DESIGN.md for the rules behind them.
// Colour = resource: NVIDIA is always violet, Intel iGPU always blue,
// memory always green; amber / red exist only as warning states.
import QtQuick

QtObject {
    id: theme

    property bool dark: true
    property bool motion: true
    property string fontFamily: "Noto Sans"
    readonly property string localeName: Qt.locale().name

    // ------------------------------------------------------------------ ink
    readonly property color ink: dark ? "#F4F5F7" : "#0F172A"
    // Main figures, meta values.
    readonly property color inkStrong: Qt.rgba(ink.r, ink.g, ink.b, dark ? 0.88 : 0.86)
    // Labels, units, supporting text.
    readonly property color inkSecondary: Qt.rgba(ink.r, ink.g, ink.b, dark ? 0.68 : 0.66)
    // Separators and the quietest notes.
    readonly property color inkTertiary: Qt.rgba(ink.r, ink.g, ink.b, dark ? 0.42 : 0.38)
    // Bar tracks.
    readonly property color track: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(ink.r, ink.g, ink.b, 0.08)

    // ------------------------------------------------------------------ resources
    readonly property color gpu: dark ? "#A78BFA" : "#7C3AED"      // NVIDIA
    readonly property color igpu: dark ? "#60A5FA" : "#2563EB"     // Intel iGPU
    readonly property color memory: dark ? "#34D399" : "#059669"   // RAM
    // State colours: only for pressure / warnings.
    readonly property color warning: dark ? "#FBBF24" : "#D97706"
    readonly property color critical: dark ? "#F87171" : "#DC2626"

    // ------------------------------------------------------------------ glass card
    readonly property color glassTop: dark ? Qt.rgba(0.114, 0.118, 0.149, 0.94) : Qt.rgba(1, 1, 1, 0.90)
    readonly property color glassBottom: dark ? Qt.rgba(0.075, 0.078, 0.098, 0.96) : Qt.rgba(0.945, 0.953, 0.969, 0.93)
    readonly property color glassBorder: dark ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(0.059, 0.09, 0.165, 0.09)
    readonly property color glassSheen: dark ? Qt.rgba(1, 1, 1, 0.04) : Qt.rgba(1, 1, 1, 0.65)
    readonly property color shadow: dark ? "#66000000" : "#33000000"

    function fade(c, factor) {
        return Qt.rgba(c.r, c.g, c.b, c.a * factor)
    }

    function pressureColor(level) {
        return level === 2 ? critical : level === 1 ? warning : memory
    }

    // UI words follow the system language: Russian or English.
    function tr(ru, en) {
        return localeName.toLowerCase().indexOf("ru") === 0 ? ru : en
    }

    function pressureLabel(level) {
        return level === 2 ? tr("Критично", "Critical") : level === 1 ? tr("Повышено", "Elevated") : tr("Норма", "Normal")
    }
}
