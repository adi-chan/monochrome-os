import QtQuick

// A lightweight, canvas-drawn frame for popup surfaces.  It deliberately
// reserves the centre of a card for content and only paints in corner zones.
Item {
    id: root

    property color strandColor: "#b2aab1"
    property color accentColor: "#7a314a"
    property real strandOpacity: 0.72
    property real reveal: 1.0
    property int inset: 8
    property int reach: 160
    property real lineWidth: 1.2

    visible: opacity > 0.01
    opacity: reveal

    Behavior on reveal {
        NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
    }

    Canvas {
        id: webCanvas
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)

            const progress = Math.max(0, Math.min(1, root.reveal))
            if (progress <= 0 || width <= 0 || height <= 0)
                return

            const maxReach = Math.min(root.reach, Math.min(width, height) * 0.48)
            const silver = Qt.rgba(root.strandColor.r, root.strandColor.g,
                                   root.strandColor.b, root.strandOpacity)
            const accent = Qt.rgba(root.accentColor.r, root.accentColor.g,
                                   root.accentColor.b, root.strandOpacity * 0.72)

            function stroke(color, width) {
                ctx.strokeStyle = color
                ctx.lineWidth = width
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
            }

            // sx/sy point from the physical corner into the popup interior.
            function drawCorner(ox, oy, sx, sy, accentAt) {
                const lengths = [24, 48, 78, 112, maxReach]
                const angles = [0.06, 0.20, 0.38, 0.58, 0.80, 1.03]

                for (let i = 0; i < angles.length; ++i) {
                    const rayProgress = Math.max(0, Math.min(1, progress * 1.6 - i * 0.10))
                    if (rayProgress <= 0) continue
                    const length = maxReach * rayProgress
                    const angle = angles[i]
                    ctx.beginPath()
                    ctx.moveTo(ox, oy)
                    ctx.lineTo(ox + sx * Math.cos(angle) * length,
                               oy + sy * Math.sin(angle) * length)
                    stroke(i === accentAt ? accent : silver, root.lineWidth)
                    ctx.stroke()
                }

                for (let ring = 0; ring < lengths.length; ++ring) {
                    const ringProgress = Math.max(0, Math.min(1, progress * 1.75 - ring * 0.16))
                    if (ringProgress <= 0) continue
                    const radius = lengths[ring] * ringProgress
                    ctx.beginPath()
                    for (let point = 0; point < angles.length; ++point) {
                        const a = angles[point]
                        const x = ox + sx * Math.cos(a) * radius
                        const y = oy + sy * Math.sin(a) * radius
                        if (point === 0) ctx.moveTo(x, y)
                        else ctx.lineTo(x, y)
                    }
                    stroke(ring === 2 || ring === 4 ? accent : silver, root.lineWidth)
                    ctx.stroke()
                }
            }

            // A shallow crown at the top suggests that the popup is suspended
            // from its trigger pill while leaving the main content area clear.
            const crownHalfWidth = Math.min(width * 0.20, 170) * progress
            const crownDepth = Math.min(42, height * 0.15) * progress
            const crownX = width / 2
            for (let strand = 0; strand < 3; ++strand) {
                const depth = crownDepth * (0.42 + strand * 0.25)
                ctx.beginPath()
                ctx.moveTo(crownX, root.inset)
                ctx.quadraticCurveTo(crownX - crownHalfWidth * 0.32, depth,
                                     crownX - crownHalfWidth, root.inset)
                stroke(strand === 1 ? accent : silver, root.lineWidth)
                ctx.stroke()

                ctx.beginPath()
                ctx.moveTo(crownX, root.inset)
                ctx.quadraticCurveTo(crownX + crownHalfWidth * 0.32, depth,
                                     crownX + crownHalfWidth, root.inset)
                stroke(strand === 1 ? accent : silver, root.lineWidth)
                ctx.stroke()
            }

            drawCorner(root.inset, root.inset, 1, 1, 2)
            drawCorner(width - root.inset, root.inset, -1, 1, 1)
            drawCorner(root.inset, height - root.inset, 1, -1, 1)
            drawCorner(width - root.inset, height - root.inset, -1, -1, 2)
        }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    onRevealChanged: webCanvas.requestPaint()
    onStrandColorChanged: webCanvas.requestPaint()
    onAccentColorChanged: webCanvas.requestPaint()
    onStrandOpacityChanged: webCanvas.requestPaint()
    onLineWidthChanged: webCanvas.requestPaint()
}
