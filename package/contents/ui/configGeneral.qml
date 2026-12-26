import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page

    property string cfg_palette: "sea"
    property string cfg_appearance: "dark"
    property int cfg_refreshMs: 1000
    property alias cfg_showIgpu: igpuSwitch.checked
    property alias cfg_showStats: statsSwitch.checked
    property alias cfg_motion: motionSwitch.checked

    readonly property var paletteValues: ["sea", "graphite", "warm"]
    readonly property var appearanceValues: ["dark", "light"]
    readonly property var refreshValues: [1000, 2000, 5000]

    QQC2.ComboBox {
        id: paletteBox
        Kirigami.FormData.label: i18n("Palette:")
        model: [i18n("Sea"), i18n("Graphite"), i18n("Warm")]
        currentIndex: Math.max(0, page.paletteValues.indexOf(page.cfg_palette))
        onActivated: {
            page.cfg_palette = page.paletteValues[currentIndex]
            currentIndex = Qt.binding(function () { return Math.max(0, page.paletteValues.indexOf(page.cfg_palette)) })
        }
    }

    QQC2.ComboBox {
        id: appearanceBox
        Kirigami.FormData.label: i18n("Glass:")
        model: [i18n("Dark"), i18n("Light")]
        currentIndex: Math.max(0, page.appearanceValues.indexOf(page.cfg_appearance))
        onActivated: {
            page.cfg_appearance = page.appearanceValues[currentIndex]
            currentIndex = Qt.binding(function () { return Math.max(0, page.appearanceValues.indexOf(page.cfg_appearance)) })
        }
    }

    QQC2.ComboBox {
        id: refreshBox
        Kirigami.FormData.label: i18n("Refresh:")
        model: [i18n("Every second"), i18n("Every 2 seconds"), i18n("Every 5 seconds")]
        currentIndex: Math.max(0, page.refreshValues.indexOf(page.cfg_refreshMs))
        onActivated: {
            page.cfg_refreshMs = page.refreshValues[currentIndex]
            currentIndex = Qt.binding(function () { return Math.max(0, page.refreshValues.indexOf(page.cfg_refreshMs)) })
        }
    }

    QQC2.CheckBox {
        id: igpuSwitch
        Kirigami.FormData.label: i18n("Modules:")
        text: i18n("Show the Intel iGPU column")
    }

    QQC2.CheckBox {
        id: statsSwitch
        text: i18n("Show VRAM, temperature, power and clock")
    }

    QQC2.CheckBox {
        id: motionSwitch
        text: i18n("Animate readings")
    }
}
