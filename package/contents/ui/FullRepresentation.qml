// Full representation: the glass card, on the desktop or inside the panel popup.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

Item {
    id: fullRoot

    // Standard format: 468 x 348 card + 18 px shadow margin on every side.
    width: 504
    height: 384
    Layout.minimumWidth: 180
    Layout.minimumHeight: 124
    Layout.preferredWidth: 504
    Layout.preferredHeight: 384
    Layout.maximumWidth: 2400
    Layout.maximumHeight: 1600
    implicitWidth: 504
    implicitHeight: 384

    VitrineTheme {
        id: fullTheme
        dark: plasmoid.configuration.appearance !== "light"
        motion: plasmoid.configuration.motion !== false
    }

    SensorHub {
        id: fullHub
        refreshMs: plasmoid.configuration.refreshMs || 1000
        wantIgpu: plasmoid.configuration.showIgpu !== false
    }

    VitrineCard {
        anchors.fill: parent
        theme: fullTheme
        hub: fullHub
        showIgpu: plasmoid.configuration.showIgpu !== false
    }
}
