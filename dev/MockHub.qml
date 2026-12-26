// Plausible readings for the standalone preview (same API as SensorHub.qml),
// including coherent 60-sample histories, so the design sheet can be rendered
// without touching ksystemstats.
import QtQuick

Item {
    id: hub

    visible: false
    width: 0
    height: 0

    property int refreshMs: 1000
    property bool wantIgpu: true
    property int tick: 0

    readonly property bool discoveryTimedOut: true
    readonly property bool hasNvidia: true
    readonly property bool igReady: true
    readonly property string igLabel: "Intel iGPU"
    readonly property bool memReady: true

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: hub.tick++
    }

    function sample(k, base, amp, phase) {
        var v = base + amp * (0.6 * Math.sin(k * 0.33 + phase) + 0.4 * Math.sin(k * 0.11 + phase * 1.7)) + 0.025 * Math.sin(k * 1.3 + phase)
        return Math.max(0.01, Math.min(0.99, v))
    }
    function hist(endTick, base, amp, phase) {
        var a = []
        for (var i = 0; i < 60; ++i)
            a.push(sample(endTick - 59 + i, base, amp, phase))
        return a
    }

    // NVIDIA
    readonly property real nvFraction: sample(tick, 0.46, 0.30, 0.6)
    readonly property real nvUsagePct: nvFraction * 100
    readonly property var nvHistory: hist(tick, 0.46, 0.30, 0.6)
    readonly property bool nvHasClock: true
    readonly property real nvClockMhz: 1350 + 520 * sample(tick, 0.5, 0.45, 2.1)
    readonly property real nvClockMaxMhz: 2100
    readonly property real nvClockFraction: -1
    readonly property real nvVramUsed: (3.9 + 0.7 * sample(tick, 0.5, 0.5, 5.3)) * 1073741824
    readonly property real nvVramTotal: 8 * 1073741824
    readonly property bool nvHasTemp: true
    readonly property real nvTempC: 46 + 10 * sample(tick, 0.5, 0.5, 1.1)
    readonly property bool nvHasMemClock: true
    readonly property real nvMemClockMhz: 7001
    readonly property bool nvHasPower: true
    readonly property real nvPowerW: 26 + 38 * sample(tick, 0.5, 0.5, 1.1)

    // Intel iGPU
    readonly property real igFraction: sample(tick, 0.12, 0.11, 3.4)
    readonly property real igUsagePct: igFraction * 100
    readonly property var igHistory: hist(tick, 0.12, 0.11, 3.4)
    readonly property bool igHasClock: true
    readonly property real igClockMhz: 300 + 650 * sample(tick, 0.5, 0.5, 2.7)

    // Memory
    readonly property real memTotal: 67123253248
    readonly property real memFraction: sample(tick, 0.235, 0.03, 4.2)
    readonly property real memUsed: memFraction * memTotal
    readonly property var memHistory: hist(tick, 0.235, 0.03, 4.2)
    readonly property real memCache: 38.6 * 1073741824
    readonly property real memUsedFraction: memFraction
    readonly property real memCacheFraction: Math.min(memCache / memTotal, 1 - memFraction)
    readonly property real swapUsed: 0.02 * 1073741824
    readonly property real swapFraction: 0.0003
    readonly property int pressureLevel: 0
}
