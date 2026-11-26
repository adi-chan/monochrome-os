import QtQuick

// A small web tether placed in the transparent anchor gap above a popup.
// It is deliberately not a card decoration: popup content stays entirely clean.
Item {
    id: root

    width: 280
    height: 54
    property color strandColor: "#b2aab1"
    property color accentColor: "#7a314a"
    property real strandOpacity: 0.68
    property real reveal: 1.0
    property real lineWidth: 1.55
    property real wavePhase: 0

    visible: opacity > 0.01
    opacity: reveal

    Behavior on reveal {
        NumberAnimation { duration: 210; easing.type: Easing.OutCubic }
    }

    NumberAnimation on wavePhase {
        from: 0
        to: Math.PI * 2
        duration: 2800
        loops: Animation.Infinite
        running: root.visible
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
            const halfBase = (width * 0.47) * p

            function stroke(color, strokeWidth) {
                ctx.strokeStyle = color
                ctx.lineWidth = strokeWidth
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
            }

            const spokes = [-1, -0.75, -0.5, -0.25, 0, 0.25, 0.5, 0.75, 1]
            for (let i = 0; i < spokes.length; ++i) {
                const x = cx + spokes[i] * halfBase
                const bend = Math.sin(root.wavePhase + i * 0.9) * (4 + Math.abs(spokes[i]) * 5)
                ctx.beginPath()
                ctx.moveTo(cx, tipY)
                ctx.quadraticCurveTo(cx + bend, baseY * 0.48, x, baseY)
                stroke(i === 2 ? wine : silver, root.lineWidth)
                ctx.stroke()
            }

            for (let ring = 1; ring <= 5; ++ring) {
                const t = (ring / 6) * p
                const y = tipY + (baseY - tipY) * t
                const half = halfBase * t
                const sag = 3.5 + Math.sin(root.wavePhase * 1.4 + ring) * 2.3
                ctx.beginPath()
                ctx.moveTo(cx - half, y)
                ctx.quadraticCurveTo(cx, y + sag, cx + half, y)
                stroke(ring === 3 ? wine : silver, root.lineWidth)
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
    onWavePhaseChanged: tetherCanvas.requestPaint()
}
