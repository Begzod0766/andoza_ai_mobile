package com.tamir_uy.tamir_uy_mobile_flutter.arscan

/**
 * A door seen from above, as the door type and orientation cards draw it.
 *
 * Plain geometry in a unit square (x right, y down) so it is testable on the
 * JVM; [DoorPictureView] scales it onto a Canvas. The wall runs across at
 * [WALL_Y] with the opening between [JAMB_L] and [JAMB_R]; the room — where
 * the user stands — is the tinted lower half, so "into the room" is down and
 * "out" is up. "Left"/"right" are as the user inside the room sees the door,
 * the same as [DoorOrientation.left].
 */
sealed interface DoorStroke {
    /** The room's floor (tinted). */
    data class Room(val top: Float) : DoorStroke

    /** A thick wall piece. */
    data class Wall(val x0: Float, val x1: Float, val y: Float) : DoorStroke

    /** A door leaf or sliding panel edge-on: a bold line. */
    data class Leaf(val x0: Float, val y0: Float, val x1: Float, val y1: Float) : DoorStroke

    /** The path a hinged leaf's free edge sweeps (degrees, 0 = +x, clockwise as y is down). */
    data class Arc(val cx: Float, val cy: Float, val r: Float, val startDeg: Float, val sweepDeg: Float, val dashed: Boolean) : DoorStroke

    /** A thin dashed line: the threshold of an opening with no door. */
    data class Threshold(val x0: Float, val x1: Float, val y: Float) : DoorStroke

    /** Which way a sliding panel moves. */
    data class Arrow(val x0: Float, val x1: Float, val y: Float) : DoorStroke
}

object DoorPicture {
    const val WALL_Y = 0.5f
    const val JAMB_L = 0.28f
    const val JAMB_R = 0.72f
    private const val W = JAMB_R - JAMB_L
    // Sliding panels run just inside the room, alongside the wall.
    private const val PANEL_Y = WALL_Y + 0.07f
    private const val ARROW_Y = WALL_Y + 0.2f

    /** The card for a door type: its most common orientation. */
    fun forKind(kind: DoorKind): List<DoorStroke> = when (kind) {
        DoorKind.OPENING -> frame() + DoorStroke.Threshold(JAMB_L, JAMB_R, WALL_Y)
        DoorKind.HINGED -> of(kind, DoorOrientation.LEFT_IN)
        DoorKind.DOUBLE_HINGED -> of(kind, DoorOrientation.IN)
        DoorKind.SLIDING -> of(kind, DoorOrientation.SLIDE_LEFT)
        DoorKind.DOUBLE_SLIDING -> frame() + doubleSliding()
    }

    /** The card for [kind] opened as [orientation]. */
    fun of(kind: DoorKind, orientation: DoorOrientation?): List<DoorStroke> {
        if (orientation == null) return forKind(kind)
        return frame() + when (kind) {
            DoorKind.OPENING -> listOf(DoorStroke.Threshold(JAMB_L, JAMB_R, WALL_Y))
            DoorKind.HINGED -> hinged(orientation.left ?: true, orientation.swing ?: Swing.IN)
            DoorKind.DOUBLE_HINGED -> doubleHinged(orientation.swing ?: Swing.IN)
            DoorKind.SLIDING -> sliding(orientation.left ?: true)
            DoorKind.DOUBLE_SLIDING -> doubleSliding()
        }
    }

    private fun frame() = listOf(
        DoorStroke.Room(WALL_Y),
        DoorStroke.Wall(0.04f, JAMB_L, WALL_Y),
        DoorStroke.Wall(JAMB_R, 0.96f, WALL_Y),
    )

    /**
     * One leaf of width [r] hung at [hingeX]: drawn open at 90°, with the arc
     * its free edge sweeps from the closed position. [towardRight]: the leaf
     * closes toward +x. [down]: it opens into the room.
     */
    private fun leaf(hingeX: Float, r: Float, towardRight: Boolean, down: Boolean, dashed: Boolean = false): List<DoorStroke> {
        val tipY = if (down) WALL_Y + r else WALL_Y - r
        val closedDeg = if (towardRight) 0f else 180f
        val openDeg = if (down) 90f else 270f
        var sweep = openDeg - closedDeg
        if (sweep > 180f) sweep -= 360f
        if (sweep < -180f) sweep += 360f
        val arc = DoorStroke.Arc(hingeX, WALL_Y, r, closedDeg, sweep, dashed)
        return if (dashed) listOf(arc) else listOf(DoorStroke.Leaf(hingeX, WALL_Y, hingeX, tipY), arc)
    }

    private fun hinged(left: Boolean, swing: Swing): List<DoorStroke> {
        val hingeX = if (left) JAMB_L else JAMB_R
        return when (swing) {
            Swing.IN -> leaf(hingeX, W, towardRight = left, down = true)
            Swing.OUT -> leaf(hingeX, W, towardRight = left, down = false)
            // A pendulum door: open into the room, and the way it also swings out dashed.
            Swing.BOTH -> leaf(hingeX, W, towardRight = left, down = true) +
                leaf(hingeX, W, towardRight = left, down = false, dashed = true)
        }
    }

    private fun doubleHinged(swing: Swing): List<DoorStroke> {
        val r = W / 2
        fun pair(down: Boolean, dashed: Boolean = false) =
            leaf(JAMB_L, r, towardRight = true, down = down, dashed = dashed) +
                leaf(JAMB_R, r, towardRight = false, down = down, dashed = dashed)
        return when (swing) {
            Swing.IN -> pair(down = true)
            Swing.OUT -> pair(down = false)
            Swing.BOTH -> pair(down = true) + pair(down = false, dashed = true)
        }
    }

    /** One panel, half open toward [left], and the arrow it slides along. */
    private fun sliding(left: Boolean): List<DoorStroke> {
        val shift = W * 0.45f
        val x0 = (if (left) JAMB_L - shift else JAMB_L + shift)
        val mid = (JAMB_L + JAMB_R) / 2
        val arrowLen = W * 0.4f
        return listOf(
            DoorStroke.Leaf(x0, PANEL_Y, x0 + W, PANEL_Y),
            if (left) DoorStroke.Arrow(mid + arrowLen / 2, mid - arrowLen / 2, ARROW_Y)
            else DoorStroke.Arrow(mid - arrowLen / 2, mid + arrowLen / 2, ARROW_Y),
        )
    }

    /** Two panels parting to both sides. */
    private fun doubleSliding(): List<DoorStroke> {
        val half = W / 2
        val shift = half * 0.6f
        val mid = (JAMB_L + JAMB_R) / 2
        return listOf(
            DoorStroke.Leaf(JAMB_L - shift, PANEL_Y, JAMB_L - shift + half, PANEL_Y),
            DoorStroke.Leaf(mid + shift, PANEL_Y, mid + shift + half, PANEL_Y),
            DoorStroke.Arrow(mid - 0.02f, mid - 0.02f - half * 0.7f, ARROW_Y),
            DoorStroke.Arrow(mid + 0.02f, mid + 0.02f + half * 0.7f, ARROW_Y),
        )
    }
}
