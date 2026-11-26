import QtQuick

// A small web tether placed in the transparent anchor gap above a popup.
// It is deliberately not a card decoration: popup content stays entirely clean.
Item {
    id: root

    width: 104
    height: 24
    property color strandColor: "#b2aab1"
    property color accentColor: "#7a314a"
    property real strandOpacity: 0.78
    property real reveal: 1.0
    property real lineWidth: 1.15

    visible: opacity > 0.01
    opacity: reveal

    Behavior on reveal {
        NumberAnimation { duration: 210; easing.type: Easing.OutCubic }
    }

    Canvas {
        id: tetherCanvas
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)

            const p = Math.max(0, Math.min(1, root.reveal))
            if (p <= 0 || width <= 0 || height <= 0) return

            const silver = Qt.rgba(root.strandColor.r, root.strandColor.g,
                                   root.strandColor.b, root.strandOpacity)
            const wine = Qt.rgba(root.accentColor.r, root.accentColor.g,
                                 root.accentColor.b, root.strandOpacity * 0.86)
            const cx = width / 2
            const tipY = 1
            const baseY = height - 1
            const halfBase = (width * 0.46) * p

            function stroke(color, strokeWidth) {
                ctx.strokeStyle = color
                ctx.lineWidth = strokeWidth
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
            }

            const spokes = [-1, -0.5, 0, 0.5, 1]
            for (let i = 0; i < spokes.length; ++i) {
                const x = cx + spokes[i] * halfBase
                ctx.beginPath()
                ctx.moveTo(cx, tipY)
                ctx.lineTo(x, baseY)
                stroke(i === 2 ? wine : silver, root.lineWidth)
                ctx.stroke()
            }

            for (let ring = 1; ring <= 3; ++ring) {
                const t = (ring / 4) * p
                const y = tipY + (baseY - tipY) * t
                const half = halfBase * t
                ctx.beginPath()
                ctx.moveTo(cx - half, y)
                ctx.quadraticCurveTo(cx, y + 3.5, cx + half, y)
                stroke(ring === 2 ? wine : silver, root.lineWidth)
                ctx.stroke()
            }
        }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    onRevealChanged: tetherCanvas.requestPaint()
    onStrandColorChanged: tetherCanvas.requestPaint()
    onAccentColorChanged: tetherCanvas.requestPaint()
    onStrandOpacityChanged: tetherCanvas.requestPaint()
    onLineWidthChanged: tetherCanvas.requestPaint()
}
