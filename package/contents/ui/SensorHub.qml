// The data layer. All readings come from ksystemstats through libksysguard's
// `org.kde.ksysguard.sensors` QML module — the same source KDE's own System Monitor uses.
// No helper process, no root: ksystemstats is D-Bus activated on first use.
//
// Sensors are looked up by GPU name so the card shows the right GPU no matter
// which order ksystemstats discovered them in.
import QtQuick
import org.kde.ksysguard.sensors as Sensors

Item {
    id: hub

    visible: false
    width: 0
    height: 0

    property int refreshMs: 1000
    property bool wantIgpu: true

    // ------------------------------------------------------------------ GPU discovery
    property string gpu0Name: ""
    property string gpu1Name: ""
    property string gpu2Name: ""
    property string gpu3Name: ""
    property bool discoveryTimedOut: false

    function textOf(sensor) {
        return (sensor.value !== undefined && sensor.value !== null) ? String(sensor.value) : ""
    }

    Sensors.Sensor { id: name0; sensorId: "gpu/gpu0/name"; enabled: true; updateRateLimit: 2000; onValueChanged: hub.gpu0Name = hub.textOf(name0) }
    Sensors.Sensor { id: name1; sensorId: "gpu/gpu1/name"; enabled: true; updateRateLimit: 2000; onValueChanged: hub.gpu1Name = hub.textOf(name1) }
    Sensors.Sensor { id: name2; sensorId: "gpu/gpu2/name"; enabled: true; updateRateLimit: 2000; onValueChanged: hub.gpu2Name = hub.textOf(name2) }
    Sensors.Sensor { id: name3; sensorId: "gpu/gpu3/name"; enabled: true; updateRateLimit: 2000; onValueChanged: hub.gpu3Name = hub.textOf(name3) }

    Timer {
        interval: 1600
        running: true
        onTriggered: hub.discoveryTimedOut = true
    }

    readonly property var gpuIndex: {
        var names = [gpu0Name, gpu1Name, gpu2Name, gpu3Name]
        var nv = -1
        var ig = -1
        for (var i = 0; i < names.length; ++i) {
            var n = names[i].toLowerCase()
            if (!n)
                continue
            if (nv < 0 && /nvidia|geforce|rtx|gtx|quadro|tesla/.test(n))
                nv = i
            else if (ig < 0 && /intel|iris|\bxe\b|arc|uhd|alder|radeon|amd/.test(n))
                ig = i
        }
        if (nv < 0 && ig < 0) {
            // Names never arrived: ksystemstats lists the discrete GPU first on this class of machine.
            if (discoveryTimedOut) {
                nv = 0
                ig = 1
            }
        } else if (nv < 0) {
            for (var j = 0; j < names.length; ++j) {
                if (j !== ig && names[j]) {
                    nv = j
                    break
                }
            }
        } else if (ig < 0) {
            for (var k = 0; k < names.length; ++k) {
                if (k !== nv && names[k]) {
                    ig = k
                    break
                }
            }
        }
        return { nvidia: nv, igpu: ig }
    }
    readonly property int nvIndex: gpuIndex.nvidia
    readonly property int igIndex: gpuIndex.igpu
    readonly property string nvPrefix: "gpu/gpu" + Math.max(0, nvIndex) + "/"
    readonly property string igPrefix: "gpu/gpu" + Math.max(0, igIndex) + "/"

    // ------------------------------------------------------------------ NVIDIA
    Sensors.Sensor { id: nvUsage; sensorId: hub.nvPrefix + "usage"; enabled: hub.nvIndex >= 0; updateRateLimit: hub.refreshMs }
    Sensors.Sensor { id: nvUsedVram; sensorId: hub.nvPrefix + "usedVram"; enabled: hub.nvIndex >= 0; updateRateLimit: hub.refreshMs }
    Sensors.Sensor { id: nvTotalVram; sensorId: hub.nvPrefix + "totalVram"; enabled: hub.nvIndex >= 0; updateRateLimit: hub.refreshMs }
    Sensors.Sensor { id: nvTemp; sensorId: hub.nvPrefix + "temperature"; enabled: hub.nvIndex >= 0; updateRateLimit: hub.refreshMs }
    Sensors.Sensor { id: nvClock; sensorId: hub.nvPrefix + "coreFrequency"; enabled: hub.nvIndex >= 0; updateRateLimit: hub.refreshMs }
    Sensors.Sensor { id: nvMemClock; sensorId: hub.nvPrefix + "memoryFrequency"; enabled: hub.nvIndex >= 0; updateRateLimit: hub.refreshMs }
    Sensors.Sensor { id: nvPower; sensorId: hub.nvPrefix + "power"; enabled: hub.nvIndex >= 0; updateRateLimit: hub.refreshMs }

    // ------------------------------------------------------------------ Intel iGPU
    Sensors.Sensor { id: igUsage; sensorId: hub.igPrefix + "usage"; enabled: hub.igIndex >= 0; updateRateLimit: hub.refreshMs }
    Sensors.Sensor { id: igClock; sensorId: hub.igPrefix + "coreFrequency"; enabled: hub.igIndex >= 0; updateRateLimit: hub.refreshMs }

    // ------------------------------------------------------------------ Memory
    Sensors.Sensor { id: memUsedSensor; sensorId: "memory/physical/used"; enabled: true; updateRateLimit: hub.refreshMs }
    Sensors.Sensor { id: memTotalSensor; sensorId: "memory/physical/total"; enabled: true; updateRateLimit: 5000 }
    Sensors.Sensor { id: memCacheSensor; sensorId: "memory/physical/cache"; enabled: true; updateRateLimit: hub.refreshMs }
    Sensors.Sensor { id: swapUsedSensor; sensorId: "memory/swap/used"; enabled: true; updateRateLimit: hub.refreshMs }
    Sensors.Sensor { id: swapTotalSensor; sensorId: "memory/swap/total"; enabled: true; updateRateLimit: 5000 }
    Sensors.Sensor { id: pressureSensor; sensorId: "pressure/memory/some10Sec"; enabled: true; updateRateLimit: hub.refreshMs }

    readonly property int readyStatus: Sensors.Sensor.Ready

    function ready(sensor) {
        return sensor.status === hub.readyStatus && sensor.value !== undefined && sensor.value !== null && !isNaN(Number(sensor.value))
    }
    function num(sensor) {
        return hub.ready(sensor) ? Number(sensor.value) : 0
    }
    function positive(sensor) {
        return hub.ready(sensor) && Number(sensor.value) > 0
    }
    function clamp01(v) {
        return Math.max(0, Math.min(1, v))
    }

    // ------------------------------------------------------------------ NVIDIA readings
    readonly property bool hasNvidia: nvIndex >= 0 && nvUsage.status === readyStatus
    readonly property real nvUsagePct: Math.max(0, Math.min(100, num(nvUsage)))
    readonly property real nvVramUsed: num(nvUsedVram)
    readonly property real nvVramTotal: num(nvTotalVram)
    readonly property bool nvHasTemp: positive(nvTemp)
    readonly property real nvTempC: num(nvTemp)
    readonly property bool nvHasClock: positive(nvClock)
    readonly property real nvClockMhz: num(nvClock)
    readonly property real nvClockMaxMhz: ready(nvClock) ? Math.max(0, Number(nvClock.maximum)) : 0
    readonly property real nvClockFraction: (nvHasClock && nvClockMaxMhz > 0) ? clamp01(nvClockMhz / nvClockMaxMhz) : -1
    readonly property bool nvHasMemClock: positive(nvMemClock)
    readonly property real nvMemClockMhz: num(nvMemClock)
    readonly property bool nvHasPower: positive(nvPower)
    readonly property real nvPowerW: num(nvPower)

    // ------------------------------------------------------------------ Intel readings
    readonly property bool igReady: wantIgpu && igIndex >= 0 && igUsage.status === readyStatus
    // Short name for the supporting GPU row: whichever GPU did not take the NVIDIA hero slot.
    readonly property string igLabel: {
        var names = [gpu0Name, gpu1Name, gpu2Name, gpu3Name]
        var n = igIndex >= 0 ? names[igIndex].toLowerCase() : ""
        if (/amd|radeon/.test(n))
            return "AMD GPU"
        if (/intel|iris|\bxe\b|arc|uhd|alder/.test(n))
            return "Intel iGPU"
        return "iGPU"
    }
    readonly property real igUsagePct: Math.max(0, Math.min(100, num(igUsage)))
    readonly property bool igHasClock: positive(igClock)
    readonly property real igClockMhz: num(igClock)
    readonly property real igClockMaxMhz: ready(igClock) ? Math.max(0, Number(igClock.maximum)) : 0
    readonly property real igClockFraction: (igHasClock && igClockMaxMhz > 0) ? clamp01(igClockMhz / igClockMaxMhz) : -1

    // ------------------------------------------------------------------ Memory readings
    readonly property real memTotal: num(memTotalSensor)
    readonly property real memUsed: num(memUsedSensor)
    readonly property real memCache: num(memCacheSensor)
    readonly property real swapTotal: num(swapTotalSensor)
    readonly property real swapUsed: num(swapUsedSensor)
    readonly property bool memReady: memTotal > 0
    readonly property real memUsedFraction: memTotal > 0 ? clamp01(memUsed / memTotal) : 0
    // Cache is drawn after used on the same track, so it can never spill past the end.
    readonly property real memCacheFraction: memTotal > 0 ? clamp01(Math.min(memCache / memTotal, 1 - memUsedFraction)) : 0
    readonly property real swapFraction: swapTotal > 0 ? clamp01(swapUsed / swapTotal) : 0
    readonly property real pressurePsi: ready(pressureSensor) ? Number(pressureSensor.value) : -1
    // 0 normal, 1 elevated, 2 critical. PSI stall share first, used share as a fallback.
    readonly property int pressureLevel: {
        if (pressurePsi >= 0)
            return pressurePsi >= 40 ? 2 : pressurePsi >= 10 ? 1 : 0
        return memUsedFraction >= 0.92 ? 2 : memUsedFraction >= 0.78 ? 1 : 0
    }

    // ------------------------------------------------------------------ 60-sample history (0..1)
    // Used by the sparklines. Samples are taken once per refresh tick, whether or not
    // a value changed, so an idle GPU draws a flat line rather than an empty chart.
    readonly property int historyLength: 60
    property var nvHistory: []
    property var igHistory: []
    property var memHistory: []

    function pushSample(list, value) {
        var out = list.length >= historyLength ? list.slice(list.length - historyLength + 1) : list.slice(0)
        out.push(clamp01(value))
        return out
    }

    Timer {
        interval: Math.max(500, hub.refreshMs)
        repeat: true
        running: true
        onTriggered: {
            if (hub.hasNvidia)
                hub.nvHistory = hub.pushSample(hub.nvHistory, hub.nvUsagePct / 100)
            if (hub.igReady)
                hub.igHistory = hub.pushSample(hub.igHistory, hub.igUsagePct / 100)
            if (hub.memReady)
                hub.memHistory = hub.pushSample(hub.memHistory, hub.memUsedFraction)
        }
    }
}
