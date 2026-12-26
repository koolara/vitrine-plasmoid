// Plausible readings for the standalone preview (same API as SensorHub.qml),
// so the design can be screenshotted without touching ksystemstats.
import QtQuick

Item {
    id: hub

    visible: false
    width: 0
    height: 0

    property int refreshMs: 1000
    property bool wantIgpu: true
    property int tick: -1

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: hub.tick++
    }

    readonly property bool hasNvidia: true
    readonly property real nvUsagePct: [53, 47, 44, 58, 64, 61, 55, 49, 42, 38, 45, 52][(tick + 12) % 12]
    readonly property real nvClockMhz: 1450 + [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0][(tick + 12) % 12] * 90
    readonly property real nvClockMaxMhz: 2100
    readonly property real nvClockFraction: nvClockMhz / nvClockMaxMhz
    readonly property bool nvHasClock: true
    readonly property real nvVramUsed: (4.2 + 0.12 * ((tick + 12) % 6)) * 1073741824
    readonly property real nvVramTotal: 8 * 1073741824
    readonly property bool nvHasTemp: true
    readonly property real nvTempC: 52 + ((tick + 12) % 5)
    readonly property bool nvHasMemClock: true
    readonly property real nvMemClockMhz: 7001
    readonly property bool nvHasPower: true
    readonly property real nvPowerW: 46.5 + ((tick + 12) % 7) * 3.2
    readonly property bool igReady: true
    readonly property real igUsagePct: [12, 9, 7, 11, 16, 21, 18, 14, 10, 8, 13, 15][(tick + 12) % 12]
    readonly property bool igHasClock: true
    readonly property real igClockMhz: 350 + ((tick + 12) % 9) * 75
    readonly property real igClockFraction: -1
    readonly property bool memReady: true
    readonly property real memTotal: 67123253248
    readonly property real memUsed: (15.4 + 0.22 * ((tick + 12) % 5)) * 1073741824
    readonly property real memCache: 38.6 * 1073741824
    readonly property real swapTotal: 68 * 1073741824
    readonly property real swapUsed: 0.02 * 1073741824
    readonly property real memUsedFraction: memUsed / memTotal
    readonly property real memCacheFraction: Math.min(memCache / memTotal, 1 - memUsedFraction)
    readonly property real swapFraction: Math.min(1, swapUsed / swapTotal)
    readonly property real pressurePsi: 0
    readonly property int pressureLevel: 0
}
