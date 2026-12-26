// The small picture inside a badge, drawn on ftop's 16-unit grid
// (Sources/FtopUI/Glyphs.swift) with a 1.5-unit round stroke.
import QtQuick

Item {
    id: root

    property string glyph: "layers"
    property color color: "#ffffff"
    property real size: 14

    implicitWidth: size
    implicitHeight: size

    onGlyphChanged: canvas.requestPaint()
    onColorChanged: canvas.requestPaint()
    onSizeChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true

        function rrect(ctx, x, y, w, h, r) {
            ctx.beginPath()
            ctx.moveTo(x + r, y)
            ctx.lineTo(x + w - r, y)
            ctx.quadraticCurveTo(x + w, y, x + w, y + r)
            ctx.lineTo(x + w, y + h - r)
            ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h)
            ctx.lineTo(x + r, y + h)
            ctx.quadraticCurveTo(x, y + h, x, y + h - r)
            ctx.lineTo(x, y + r)
            ctx.quadraticCurveTo(x, y, x + r, y)
            ctx.closePath()
        }

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var side = Math.min(width, height)
            if (side <= 0)
                return
            var u = side / 16
            ctx.save()
            ctx.translate((width - side) / 2, (height - side) / 2)
            ctx.scale(u, u)
            ctx.strokeStyle = root.color
            ctx.fillStyle = root.color
            ctx.lineWidth = 1.5
            ctx.lineCap = "round"
            ctx.lineJoin = "round"

            switch (root.glyph) {
            case "chip":
                rrect(ctx, 4, 4, 8, 8, 1.5)
                ctx.stroke()
                for (var c = 0; c < 2; ++c) {
                    var o = c === 0 ? 6.5 : 9.5
                    ctx.beginPath(); ctx.moveTo(o, 4); ctx.lineTo(o, 2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(o, 12); ctx.lineTo(o, 14); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(4, o); ctx.lineTo(2, o); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(12, o); ctx.lineTo(14, o); ctx.stroke()
                }
                break
            case "layers":
                // Three stacked layers, the GPU mark.
                ctx.beginPath()
                ctx.moveTo(8, 2.6); ctx.lineTo(13.4, 5.5); ctx.lineTo(8, 8.4); ctx.lineTo(2.6, 5.5)
                ctx.closePath(); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(2.6, 8.2); ctx.lineTo(8, 11.1); ctx.lineTo(13.4, 8.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(2.6, 10.9); ctx.lineTo(8, 13.8); ctx.lineTo(13.4, 10.9); ctx.stroke()
                break
            case "memory":
                rrect(ctx, 2.5, 5, 11, 6, 1)
                ctx.stroke()
                for (var p = 0; p < 3; ++p) {
                    var px = 5 + p * 3
                    ctx.beginPath(); ctx.moveTo(px, 5); ctx.lineTo(px, 3); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(px, 11); ctx.lineTo(px, 13); ctx.stroke()
                }
                break
            case "swap":
                ctx.beginPath(); ctx.moveTo(2.5, 5.5); ctx.lineTo(13.5, 5.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(13.5, 5.5); ctx.lineTo(10.8, 2.8); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(2.5, 10.5); ctx.lineTo(13.5, 10.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(2.5, 10.5); ctx.lineTo(5.2, 13.2); ctx.stroke()
                break
            case "thermometer": {
                var stem = 1.6, bulb = 3.1
                var cy = 11.4, cx = 8
                var join = cy - Math.sqrt(bulb * bulb - stem * stem)
                ctx.beginPath()
                ctx.moveTo(cx - stem, join)
                ctx.lineTo(cx - stem, 3.6)
                ctx.arc(cx, 3.6, stem, Math.PI, 2 * Math.PI, false)
                ctx.lineTo(cx + stem, join)
                var start = Math.atan2(join - cy, stem)
                var sweep = 2 * Math.PI - 2 * (Math.PI / 2 + start)
                ctx.arc(cx, cy, bulb, start, start + sweep, false)
                ctx.closePath()
                ctx.stroke()
                break
            }
            case "bolt": {
                // A filled lightning bolt.
                ctx.beginPath()
                ctx.moveTo(9.4, 1.5); ctx.lineTo(3.6, 8.9); ctx.lineTo(7.4, 8.9)
                ctx.lineTo(6.5, 14.5); ctx.lineTo(12.4, 7.1); ctx.lineTo(8.6, 7.1)
                ctx.closePath()
                ctx.lineWidth = 0.9
                ctx.fill()
                ctx.stroke()
                break
            }
            case "clock":
                ctx.beginPath(); ctx.arc(8, 8, 5.4, 0, 2 * Math.PI, false); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(8, 8); ctx.lineTo(8, 4.7); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(8, 8); ctx.lineTo(10.7, 9.5); ctx.stroke()
                break
            case "download":
                ctx.beginPath(); ctx.moveTo(8, 2.6); ctx.lineTo(8, 12.6); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.3, 9.1); ctx.lineTo(8, 12.8); ctx.lineTo(11.7, 9.1); ctx.stroke()
                break
            case "upload":
                ctx.beginPath(); ctx.moveTo(8, 13.4); ctx.lineTo(8, 3.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.3, 6.9); ctx.lineTo(8, 3.2); ctx.lineTo(11.7, 6.9); ctx.stroke()
                break
            case "fan":
                ctx.beginPath(); ctx.arc(8, 8, 1.4, 0, 2 * Math.PI, false); ctx.stroke()
                for (var i = 0; i < 4; ++i) {
                    var a = i * Math.PI / 2 + 0.5
                    ctx.beginPath()
                    ctx.moveTo(8 + 4.4 * Math.cos(a), 8 + 4.4 * Math.sin(a))
                    ctx.quadraticCurveTo(8 + 6.2 * Math.cos(a + 0.75), 8 + 6.2 * Math.sin(a + 0.75), 8 + 3.2 * Math.cos(a + 1.1), 8 + 3.2 * Math.sin(a + 1.1))
                    ctx.stroke()
                }
                break
            }
            ctx.restore()
        }
    }
}
