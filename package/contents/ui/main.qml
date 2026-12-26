// Vitrine — a quiet glass monitor for discrete + integrated GPUs and memory, for KDE Plasma 6.
// On the desktop it is the full glass card; in a panel it collapses to a pill that
// opens the card in a popup.
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Planar ? fullRepresentation : null

    compactRepresentation: CompactRepresentation {}
    fullRepresentation: FullRepresentation {}
}
