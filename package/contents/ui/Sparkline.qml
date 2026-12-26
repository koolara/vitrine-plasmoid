// A quiet area chart for the last 60 readings (0..1). No axes, no grid:
// a 2px line in the resource colour, a faint fill under it and a dot on the
// newest reading. While fewer samples exist the line grows from the right.
import QtQuick

Item {
    id: root

    property color color: "#A78BFA"
    property var values: []
    property int maxSamples: 60
    property real lineWidth: 2

    onValuesChanged: canvas.requestPaint()
    onColorChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            var vals = root.values
            if (!vals || vals.length < 2 || w <= 2 || h <= 2)
                return

            var maxN = root.maxSamples
            var n = Math.min(maxN, vals.length)
            var start = vals.length - n
            var lw = root.lineWidth
            var padTop = lw + 1
            var padBottom = lw + 2
            var plotH = h - padTop - padBottom
            var step = w / (maxN - 1)

            function px(i) {
                // newest sample sits at the right edge
                return w - (n - 1 - i) * step
            }
            function py(v) {
                var c = Math.max(0, Math.min(1, v))
                return padTop + plotH * (1 - c)
            }

            // Fill under the line.
            var grad = ctx.createLinearGradient(0, padTop, 0, h)
            grad.addColorStop(0, Qt.rgba(root.color.r, root.color.g, root.color.b, 0.22))
            grad.addColorStop(1, Qt.rgba(root.color.r, root.color.g, root.color.b, 0.0))
            ctx.beginPath()
            ctx.moveTo(px(0), h)
            for (var i = 0; i < n; ++i)
                ctx.lineTo(px(i), py(vals[start + i]))
            ctx.lineTo(px(n - 1), h)
            ctx.closePath()
            ctx.fillStyle = grad
            ctx.fill()

            // The line.
            ctx.beginPath()
            ctx.moveTo(px(0), py(vals[start]))
            for (var j = 1; j < n; ++j)
                ctx.lineTo(px(j), py(vals[start + j]))
            ctx.strokeStyle = root.color
            ctx.lineWidth = lw
            ctx.lineJoin = "round"
            ctx.lineCap = "round"
            ctx.stroke()

            // The newest reading.
            ctx.beginPath()
            ctx.arc(px(n - 1), py(vals[start + n - 1]), lw * 1.15, 0, 2 * Math.PI, false)
            ctx.fillStyle = root.color
            ctx.fill()
        }
    }
}
