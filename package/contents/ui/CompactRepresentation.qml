// Panel representation: the glass pill strip. Clicking it opens the full card in a popup.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

Item {
    id: rep

    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    FtopTheme {
        id: theme
        dark: plasmoid.configuration.appearance !== "light"
        palette: plasmoid.configuration.palette || "sea"
        motion: plasmoid.configuration.motion !== false
    }

    SensorHub {
        id: hub
        refreshMs: plasmoid.configuration.refreshMs || 1000
        wantIgpu: plasmoid.configuration.showIgpu !== false
    }

    FtopPill {
        id: pill
        visible: !rep.vertical
        anchors.fill: parent
        anchors.topMargin: 2
        anchors.bottomMargin: 2
        anchors.leftMargin: 2
        anchors.rightMargin: 2
        theme: theme
        hub: hub
        showIgpu: plasmoid.configuration.showIgpu !== false
    }

    // Vertical panels get the same strip turned on its side.
    FtopPill {
        id: vPill
        visible: rep.vertical
        anchors.fill: parent
        anchors.topMargin: 2
        anchors.bottomMargin: 2
        anchors.leftMargin: 2
        anchors.rightMargin: 2
        rotation: -90
        transformOrigin: Item.Center
        theme: theme
        hub: hub
        showIgpu: plasmoid.configuration.showIgpu !== false
    }

    Layout.fillHeight: !rep.vertical
    Layout.fillWidth: rep.vertical
    Layout.preferredWidth: rep.vertical ? 30 : pill.preferredWidth + 4
    Layout.preferredHeight: rep.vertical ? pill.preferredWidth + 4 : 30
    Layout.minimumWidth: Layout.preferredWidth
    Layout.maximumWidth: Layout.preferredWidth
    Layout.minimumHeight: rep.vertical ? 48 : 24
    implicitWidth: Layout.preferredWidth
    implicitHeight: 30

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onClicked: plasmoid.expanded = !plasmoid.expanded
    }
}
