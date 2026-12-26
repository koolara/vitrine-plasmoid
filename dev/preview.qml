// Standalone preview harness (no Plasma needed).
//
// Design sheet with simulated readings (window on the current display; screenshot it
// with spectacle or dev/shoot.sh):
//   qml6 dev/preview.qml -- mock
//
// Live readings from ksystemstats, rendered offscreen and saved to a PNG (no glass
// effects in the offscreen backend, but real data and layout):
//   QT_QPA_PLATFORM=offscreen qml6 dev/preview.qml -- /tmp/opencode/vitrine-live.png 6000
import QtQuick
import QtQuick.Layouts
import "../package/contents/ui"

Window {
    id: win
    visible: true
    width: 1320
    height: 880
    title: "Vitrine preview"
    color: "#14161D"
    flags: Qt.Window | Qt.FramelessWindowHint

    readonly property var extraArgs: {
        var a = Qt.application.arguments
        var i = a.indexOf("--")
        return i >= 0 ? a.slice(i + 1) : []
    }
    readonly property bool mockMode: extraArgs.indexOf("mock") >= 0
    readonly property string shotPath: extraArgs.length > 0 && extraArgs[0] !== "mock" ? extraArgs[0] : "/tmp/opencode/vitrine-preview.png"
    readonly property int settleMs: (extraArgs.length > 1 && extraArgs[1] !== "mock") ? parseInt(extraArgs[1]) : 6000

    VitrineTheme { id: darkTheme; dark: true }
    VitrineTheme { id: lightTheme; dark: false }

    SensorHub { id: realHub; refreshMs: 1000 }
    MockHub { id: mockHub }
    readonly property var hub: win.mockMode ? mockHub : realHub

    Rectangle {
        id: sheet
        anchors.fill: parent

        // Calm backdrop: quiet graphite with a soft cool glow, so the cards carry the colour.
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#1A1E2A" }
                GradientStop { position: 0.5; color: "#181A22" }
                GradientStop { position: 1.0; color: "#15161C" }
            }
        }
        Rectangle {
            x: -160; y: -220
            width: 820; height: 620
            radius: 310
            color: "#122B3D66"
        }
        Rectangle {
            x: 820; y: 620
            width: 780; height: 560
            radius: 280
            color: "#102E2A4A"
        }

        // ---------------------------------------------------------------- Extended (656 x 442)
        VitrineCard {
            x: 48; y: 38
            width: 656; height: 444
            theme: darkTheme
            hub: win.hub
        }

        // ---------------------------------------------------------------- Standard, dark (504 x 348)
        VitrineCard {
            x: 736; y: 38
            width: 504; height: 384
            theme: darkTheme
            hub: win.hub
        }

        // ---------------------------------------------------------------- Standard, light (504 x 348)
        VitrineCard {
            x: 736; y: 454
            width: 504; height: 384
            theme: lightTheme
            hub: win.hub
        }

        // ---------------------------------------------------------------- Compact, dark & light (280 x 190)
        VitrineCard {
            x: 48; y: 522
            width: 280; height: 190
            theme: darkTheme
            hub: win.hub
        }
        VitrineCard {
            x: 348; y: 522
            width: 280; height: 190
            theme: lightTheme
            hub: win.hub
        }

        // ---------------------------------------------------------------- Panel strips with the pill
        Rectangle {
            x: 48; y: 732
            width: 564; height: 52
            radius: 26
            color: "#E9EBEF"
            border.width: 1
            border.color: "#D6D9E0"

            VitrinePill {
                x: 20
                anchors.verticalCenter: parent.verticalCenter
                height: 28
                width: preferredWidth
                theme: darkTheme
                hub: win.hub
            }
        }
        Rectangle {
            x: 48; y: 792
            width: 564; height: 52
            radius: 26
            color: "#262933"
            border.width: 1
            border.color: "#343846"

            VitrinePill {
                x: 20
                anchors.verticalCenter: parent.verticalCenter
                height: 28
                width: preferredWidth
                theme: lightTheme
                hub: win.hub
            }
        }

        // Format captions, quiet, so the sheet reads as one family.
        Text { x: 50; y: 498; text: "Compact · 280 × 190"; color: "#7E8496"; font.family: darkTheme.fontFamily; font.pixelSize: 12 }
        Text { x: 738; y: 432; text: "Standard, light glass · 504 × 384"; color: "#7E8496"; font.family: darkTheme.fontFamily; font.pixelSize: 12 }
        Text { x: 50; y: 17; text: "Extended · 656 × 444"; color: "#7E8496"; font.family: darkTheme.fontFamily; font.pixelSize: 12 }
        Text { x: 738; y: 17; text: "Standard · 504 × 384"; color: "#7E8496"; font.family: darkTheme.fontFamily; font.pixelSize: 12 }
    }

    Timer {
        interval: win.settleMs
        running: !win.mockMode
        onTriggered: {
            sheet.grabToImage(function (result) {
                result.saveToFile(win.shotPath)
                console.log("saved " + win.shotPath)
                Qt.quit()
            })
        }
    }
}
