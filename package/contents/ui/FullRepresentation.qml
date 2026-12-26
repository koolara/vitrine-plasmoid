// Full representation: the glass card, on the desktop or inside the panel popup.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

Item {
    id: fullRoot

    // Default size of the card; the Layout hints also drive the initial placement
    // and the size ladder (Full / Medium / Small) inside FtopCard.
    width: 496
    height: 226
    Layout.minimumWidth: 236
    Layout.minimumHeight: 100
    Layout.preferredWidth: 496
    Layout.preferredHeight: 226
    Layout.maximumWidth: 2400
    Layout.maximumHeight: 1600
    implicitWidth: 496
    implicitHeight: 226

    FtopTheme {
        id: fullTheme
        dark: plasmoid.configuration.appearance !== "light"
        palette: plasmoid.configuration.palette || "sea"
        motion: plasmoid.configuration.motion !== false
    }

    SensorHub {
        id: fullHub
        refreshMs: plasmoid.configuration.refreshMs || 1000
        wantIgpu: plasmoid.configuration.showIgpu !== false
    }

    FtopCard {
        anchors.fill: parent
        theme: fullTheme
        hub: fullHub
        showStats: plasmoid.configuration.showStats !== false
        showIgpu: plasmoid.configuration.showIgpu !== false
    }
}
