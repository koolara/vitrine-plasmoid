// Standalone preview harness (no Plasma needed).
//
// Design sheet with simulated readings (window on the current display; screenshot it
// with spectacle or dev/shoot.sh):
//   qml6 dev/preview.qml -- mock
//
// Live readings from ksystemstats, rendered offscreen and saved to a PNG (no glass
// effects in the offscreen backend, but real data and layout):
//   QT_QPA_PLATFORM=offscreen qml6 dev/preview.qml -- /tmp/opencode/ftop-live.png 6000
import QtQuick
import QtQuick.Layouts
import "../package/contents/ui"

Window {
    id: win
    visible: true
    width: 1240
    height: 800
    title: "ftop preview"
    color: "#101223"
    flags: Qt.Window | Qt.FramelessWindowHint

    readonly property var extraArgs: {
        var a = Qt.application.arguments
        var i = a.indexOf("--")
        return i >= 0 ? a.slice(i + 1) : []
    }
    readonly property bool mockMode: extraArgs.indexOf("mock") >= 0
    readonly property string shotPath: extraArgs.length > 0 && extraArgs[0] !== "mock" ? extraArgs[0] : "/tmp/opencode/ftop-preview.png"
    readonly property int settleMs: (extraArgs.length > 1 && extraArgs[1] !== "mock") ? parseInt(extraArgs[1]) : 6000

    FtopTheme { id: sea; dark: true; palette: "sea" }
    FtopTheme { id: seaLight; dark: false; palette: "sea" }
    FtopTheme { id: warm; dark: true; palette: "warm" }
    FtopTheme { id: graphiteLight; dark: false; palette: "graphite" }

    SensorHub { id: realHub; refreshMs: 1000 }
    MockHub { id: mockHub }
    readonly property var hub: win.mockMode ? mockHub : realHub

    Rectangle {
        id: sheet
        anchors.fill: parent

        // Wallpaper stand-in: the indigo → purple → rose flow of ftop's shots.
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#243468" }
                GradientStop { position: 0.45; color: "#3A347C" }
                GradientStop { position: 0.75; color: "#5E3A82" }
                GradientStop { position: 1.0; color: "#8A4272" }
            }
        }
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            width: parent.width * 0.55
            height: parent.height * 0.6
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#802A5FB8" }
                GradientStop { position: 1.0; color: "#002A5FB8" }
            }
        }
        Rectangle {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            width: parent.width * 0.55
            height: parent.height * 0.65
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#00B0457A" }
                GradientStop { position: 1.0; color: "#99B0457A" }
            }
        }

        // ---------------------------------------------------------------- Full (default)
        FtopCard {
            x: 56; y: 44
            width: 496; height: 226
            theme: sea
            hub: win.hub
        }

        // ---------------------------------------------------------------- Full, light glass
        FtopCard {
            x: 588; y: 44
            width: 496; height: 226
            theme: seaLight
            hub: win.hub
        }

        // ---------------------------------------------------------------- Medium
        FtopCard {
            x: 56; y: 318
            width: 391; height: 172
            theme: sea
            hub: win.hub
        }

        // ---------------------------------------------------------------- Small
        FtopCard {
            x: 500; y: 318
            width: 232; height: 84
            theme: sea
            hub: win.hub
        }
        FtopCard {
            x: 770; y: 318
            width: 290; height: 105
            theme: warm
            hub: win.hub
        }

        // ---------------------------------------------------------------- Taller card
        FtopCard {
            x: 56; y: 540
            width: 560; height: 214
            theme: warm
            hub: win.hub
        }

        // ---------------------------------------------------------------- Panel pills
        FtopPill {
            x: 664; y: 548
            height: 30
            width: preferredWidth
            theme: sea
            hub: win.hub
        }
        FtopPill {
            x: 664; y: 594
            height: 24
            width: preferredWidth
            theme: seaLight
            hub: win.hub
        }
        FtopPill {
            x: 664; y: 636
            height: 34
            width: preferredWidth
            theme: warm
            hub: win.hub
        }
        FtopPill {
            x: 664; y: 684
            height: 30
            width: preferredWidth
            theme: graphiteLight
            hub: win.hub
        }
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
