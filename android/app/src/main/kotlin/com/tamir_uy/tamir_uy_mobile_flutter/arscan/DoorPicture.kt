package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import kotlin.math.cos
import kotlin.math.sin

/** A point of the picture, in the unit square (x right, y down). */
data class Pt(val x: Float, val y: Float)

/**
 * A door as the user sees it standing in the room and looking at it: a front
 * view in light one-point perspective, as the door type and orientation cards
 * draw it.
 *
 * Plain geometry in a unit square so it is testable on the JVM;
 * [DoorPictureView] scales it onto a Canvas and paints the wall and floor
 * around it. A leaf swung toward the viewer (into the room) projects larger
 * and reaches below the floor line; one swung away (out of the room) projects
 * smaller, inside the doorway. "Left"/"right" are as the user inside the room
 * sees the door, the same as [DoorOrientation.left].
 */
sealed interface DoorShape {
    /** The doorway: the next room seen through it, framed by the casing. */
    data class Doorway(val x0: Float, val x1: Float, val top: Float, val floor: Float) : DoorShape

    /**
     * A door leaf or sliding panel: [corners] go hinge/left top, free/right
     * top, free/right bottom, hinge/left bottom. [handle] is where its handle
     * sits; [pull]: a sliding panel's upright pull instead of a lever.
     * [ghost]: the other way a two-way leaf swings, drawn as a dashed outline.
     */
    data class Leaf(
        val corners: List<Pt>, val handle: Pt?, val pull: Boolean = false, val ghost: Boolean = false,
        /** Swung out of the room: behind the wall, seen only through the doorway. */
        val beyond: Boolean = false,
    ) : DoorShape

    /** The path a hinged leaf's free edge sweeps on the floor, closed to fully open. */
    data class Swing(val points: List<Pt>, val beyond: Boolean = false) : DoorShape

    /** The track a sliding door hangs from, above the doorway. */
    data class Rail(val x0: Float, val x1: Float, val y: Float) : DoorShape

    /** Which way a sliding panel moves (on the floor in front of the door). */
    data class Arrow(val x0: Float, val x1: Float, val y: Float) : DoorShape
}

object DoorPicture {
    const val JAMB_L = 0.34f
    const val JAMB_R = 0.66f
    const val TOP = 0.12f
    const val FLOOR_Y = 0.82f
    private const val W = JAMB_R - JAMB_L
    private const val H = FLOOR_Y - TOP

    // Eye a little under the door's middle; focal length in door widths.
    private const val VP_X = 0.5f
    private const val VP_Y = 0.46f
    private const val FOCAL = 1.5f

    /** How far a leaf stands open: a little on the type card, more where the direction matters. */
    private const val AJAR_DEG = 40f
    private const val OPEN_DEG = 65f
    private const val ARROW_Y = 0.92f
    private const val RAIL_Y = TOP - 0.04f

    /** [x], [y] on a plane [z] in front of the wall (toward the viewer), as seen. */
    fun project(x: Float, y: Float, z: Float): Pt {
        val s = FOCAL / (FOCAL - z)
        return Pt(VP_X + (x - VP_X) * s, VP_Y + (y - VP_Y) * s)
    }

    private fun doorway() = DoorShape.Doorway(JAMB_L, JAMB_R, TOP, FLOOR_Y)

    /** The card for a door type: the door itself, no direction hints. */
    fun forKind(kind: DoorKind): List<DoorShape> = listOf(doorway()) + when (kind) {
        DoorKind.OPENING -> emptyList()
        DoorKind.HINGED -> leaf(JAMB_L, W, towardRight = true, inward = true, deg = AJAR_DEG)
        DoorKind.DOUBLE_HINGED ->
            leaf(JAMB_L, W / 2, towardRight = true, inward = true, deg = AJAR_DEG) +
                leaf(JAMB_R, W / 2, towardRight = false, inward = true, deg = AJAR_DEG)
        DoorKind.SLIDING -> sliding(left = true)
        DoorKind.DOUBLE_SLIDING -> doubleSliding()
    }

    /** The card for [kind] opened as [orientation]: open wider, with the swing path on the floor. */
    fun of(kind: DoorKind, orientation: DoorOrientation?): List<DoorShape> {
        if (orientation == null) return forKind(kind)
        return listOf(doorway()) + when (kind) {
            DoorKind.OPENING -> emptyList()
            DoorKind.HINGED -> hinged(orientation.left ?: true, orientation.swing ?: Swing.IN)
            DoorKind.DOUBLE_HINGED -> doubleHinged(orientation.swing ?: Swing.IN)
            DoorKind.SLIDING -> sliding(orientation.left ?: true)
            DoorKind.DOUBLE_SLIDING -> doubleSliding()
        }
    }

    /**
     * One leaf of width [w] hung at [hingeX], [deg] open. [towardRight]: it
     * closes toward +x. [inward]: it opens toward the viewer, into the room.
     * [swing]: add the path its free edge sweeps on the floor.
     */
    private fun leaf(
        hingeX: Float, w: Float, towardRight: Boolean, inward: Boolean, deg: Float,
        swing: Boolean = false, ghost: Boolean = false,
    ): List<DoorShape> {
        val dir = if (towardRight) 1f else -1f
        val side = if (inward) 1f else -1f
        fun at(a: Float, along: Float, y: Float): Pt {
            val r = Math.toRadians(a.toDouble())
            return project(hingeX + dir * w * along * cos(r).toFloat(), y, side * w * along * sin(r).toFloat())
        }
        val corners = listOf(at(deg, 0f, TOP), at(deg, 1f, TOP), at(deg, 1f, FLOOR_Y), at(deg, 0f, FLOOR_Y))
        // A lever near the free edge, a little under half the door's height.
        val handle = if (ghost) null else at(deg, 0.86f, FLOOR_Y - H * 0.47f)
        val out = mutableListOf<DoorShape>()
        if (swing) out += DoorShape.Swing((0..9).map { at(it * 10f, 1f, FLOOR_Y) }, beyond = !inward)
        out += DoorShape.Leaf(corners, handle, ghost = ghost, beyond = !inward)
        return out
    }

    private fun hinged(left: Boolean, swing: Swing): List<DoorShape> {
        val hingeX = if (left) JAMB_L else JAMB_R
        fun one(inward: Boolean, ghost: Boolean = false) =
            leaf(hingeX, W, towardRight = left, inward = inward, deg = OPEN_DEG, swing = true, ghost = ghost)
        return when (swing) {
            Swing.IN -> one(inward = true)
            Swing.OUT -> one(inward = false)
            // A pendulum door: the way out dashed behind, the way in solid.
            Swing.BOTH -> one(inward = false, ghost = true) + one(inward = true)
        }
    }

    private fun doubleHinged(swing: Swing): List<DoorShape> {
        fun pair(inward: Boolean, ghost: Boolean = false) =
            leaf(JAMB_L, W / 2, towardRight = true, inward = inward, deg = OPEN_DEG, swing = true, ghost = ghost) +
                leaf(JAMB_R, W / 2, towardRight = false, inward = inward, deg = OPEN_DEG, swing = true, ghost = ghost)
        return when (swing) {
            Swing.IN -> pair(inward = true)
            Swing.OUT -> pair(inward = false)
            Swing.BOTH -> pair(inward = false, ghost = true) + pair(inward = true)
        }
    }

    /** A flat panel [x0]..[x1] on the wall's face; its pull near the edge at [pullX]. */
    private fun panel(x0: Float, x1: Float, pullX: Float): DoorShape.Leaf {
        val corners = listOf(Pt(x0, TOP), Pt(x1, TOP), Pt(x1, FLOOR_Y), Pt(x0, FLOOR_Y))
        return DoorShape.Leaf(corners, Pt(pullX, FLOOR_Y - H * 0.5f), pull = true)
    }

    /** One panel, more than half open toward [left], its rail, and the arrow it slides along. */
    private fun sliding(left: Boolean): List<DoorShape> {
        val shift = W * 0.6f
        val x0 = if (left) JAMB_L - shift else JAMB_L + shift
        val x1 = x0 + W
        val edge = W * 0.12f
        val mid = (JAMB_L + JAMB_R) / 2
        val arrowLen = W * 0.6f
        return listOf(
            if (left) DoorShape.Rail(JAMB_L - W - 0.01f, JAMB_R + 0.02f, RAIL_Y)
            else DoorShape.Rail(JAMB_L - 0.02f, JAMB_R + W + 0.01f, RAIL_Y),
            panel(x0, x1, if (left) x1 - edge else x0 + edge),
            if (left) DoorShape.Arrow(mid + arrowLen / 2, mid - arrowLen / 2, ARROW_Y)
            else DoorShape.Arrow(mid - arrowLen / 2, mid + arrowLen / 2, ARROW_Y),
        )
    }

    /** Two panels parting to both sides, each sliding along the wall. */
    private fun doubleSliding(): List<DoorShape> {
        val half = W / 2
        val shift = half * 0.7f
        val mid = (JAMB_L + JAMB_R) / 2
        val edge = half * 0.2f
        val gap = 0.015f
        return listOf(
            DoorShape.Rail(JAMB_L - half - 0.02f, JAMB_R + half + 0.02f, RAIL_Y),
            panel(JAMB_L - shift, JAMB_L - shift + half, JAMB_L - shift + half - edge),
            panel(mid + shift, mid + shift + half, mid + shift + edge),
            DoorShape.Arrow(mid - gap, mid - gap - half * 0.85f, ARROW_Y),
            DoorShape.Arrow(mid + gap, mid + gap + half * 0.85f, ARROW_Y),
        )
    }
}
