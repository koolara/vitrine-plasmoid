// The card surface: one calm graphite (or white) glass sheet with a thin edge,
// a faint top sheen and a soft shadow. No inner panels, no extra layers.
import QtQuick
import QtQuick.Effects

Item {
    id: root

    property VitrineTheme theme
    property real radius: 26
    property bool shadow: true

    Rectangle {
        id: card
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.theme.glassTop }
            GradientStop { position: 1.0; color: root.theme.glassBottom }
        }
        border.width: 1
        border.color: root.theme.glassBorder

        layer.enabled: root.shadow
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: root.theme.shadow
            shadowBlur: 0.9
            shadowVerticalOffset: 8
            shadowHorizontalOffset: 0
            blurMax: 48
            autoPaddingEnabled: true
        }

        // Top sheen.
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: Math.max(0, root.radius - 1)
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.theme.glassSheen }
                GradientStop { position: 0.38; color: Qt.rgba(1, 1, 1, 0) }
            }
        }
    }
}
