// ftop — a quiet glass monitor for discrete + integrated GPUs and memory, for KDE Plasma 6.
// On the desktop it is the full glass card; in a panel it collapses to a pill that
// opens the card in a popup.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Planar ? fullRepresentation : null
    switchWidth: 1e9
    switchHeight: 1e9

    compactRepresentation: CompactRepresentation {}

    fullRepresentation: Item {
        id: fullRoot
        Layout.preferredWidth: 496
        Layout.preferredHeight: 226
        Layout.minimumWidth: 236
        Layout.minimumHeight: 100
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
}
