// The floating glass panel: a dark translucent rounded card with a thin light edge,
// a soft top sheen and a wide drop shadow.
import QtQuick
import QtQuick.Effects

Item {
    id: root

    property FtopTheme theme
    property real radius: 24
    property bool shadow: true

    Rectangle {
        id: card
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.theme.glassTop }
            GradientStop { position: 0.55; color: root.theme.glassMid }
            GradientStop { position: 1.0; color: root.theme.glassBottom }
        }
        border.width: 1
        border.color: root.theme.glassBorder

        layer.enabled: root.shadow
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: root.theme.shadow
            shadowBlur: 0.9
            shadowVerticalOffset: 9
            shadowHorizontalOffset: 0
            blurMax: 44
            autoPaddingEnabled: true
        }

        // Top sheen.
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: Math.max(0, root.radius - 1)
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.theme.glassSheen }
                GradientStop { position: 0.45; color: Qt.rgba(1, 1, 1, 0) }
            }
        }

        // Hairline highlight along the top edge.
        Rectangle {
            x: root.radius
            y: 1
            width: Math.max(0, parent.width - 2 * root.radius)
            height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0) }
                GradientStop { position: 0.5; color: root.theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(1, 1, 1, 0.9) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0) }
            }
        }
    }
}
