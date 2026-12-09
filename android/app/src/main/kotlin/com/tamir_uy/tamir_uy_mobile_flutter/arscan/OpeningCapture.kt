package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import kotlin.math.hypot

enum class OpeningType(val wire: String) { DOOR("door"), WINDOW("window") }

/** Where the target lands on the outline: edge [edge] (corner i → i+1) at fraction [t]; [x],[z] is that point. */
data class EdgeHit(val edge: Int, val t: Float, val distance: Float, val x: Float, val z: Float)

enum class Swing(val wire: String) { IN("in"), OUT("out"), BOTH("both") }

/**
 * The door orientation list, as the user standing inside the room sees the door.
 * [left]: the hinge (or, sliding, the side the leaf opens toward) is on their left;
 * null when there is no side to tell. [key] is the copy key passed in from Flutter.
 */
enum class DoorOrientation(val key: String, val left: Boolean?, val swing: Swing?) {
    LEFT_IN("arScanDoorLeftIn", true, Swing.IN),
    RIGHT_IN("arScanDoorRightIn", false, Swing.IN),
    LEFT_OUT("arScanDoorLeftOut", true, Swing.OUT),
    RIGHT_OUT("arScanDoorRightOut", false, Swing.OUT),
    ROTATION_LEFT("arScanDoorRotationLeft", true, Swing.BOTH),
    ROTATION_RIGHT("arScanDoorRotationRight", false, Swing.BOTH),
    IN("arScanDoorInside", null, Swing.IN),
    OUT("arScanDoorOutside", null, Swing.OUT),
    BOTH_WAYS("arScanDoorBothWays", null, Swing.BOTH),
    SLIDE_LEFT("arScanDoorSlideLeft", true, null),
    SLIDE_RIGHT("arScanDoorSlideRight", false, null),
}

/** The door type list; [orientations] is what the next list offers (empty: nothing to ask). */
enum class DoorKind(val wire: String, val key: String, val orientations: List<DoorOrientation>) {
    OPENING("opening", "arScanDoorKindOpening", emptyList()),
    HINGED(
        "hinged", "arScanDoorKindHinged",
        listOf(
            DoorOrientation.LEFT_IN, DoorOrientation.RIGHT_IN, DoorOrientation.LEFT_OUT,
            DoorOrientation.RIGHT_OUT, DoorOrientation.ROTATION_LEFT, DoorOrientation.ROTATION_RIGHT,
        ),
    ),
    DOUBLE_HINGED(
        "double_hinged", "arScanDoorKindDoubleHinged",
        listOf(DoorOrientation.IN, DoorOrientation.OUT, DoorOrientation.BOTH_WAYS),
    ),
    SLIDING("sliding", "arScanDoorKindSliding", listOf(DoorOrientation.SLIDE_LEFT, DoorOrientation.SLIDE_RIGHT)),
    DOUBLE_SLIDING("double_sliding", "arScanDoorKindDoubleSliding", emptyList()),
}

/**
 * A door/window as a stretch [t0, t1] of outline edge [edge] (fractions survive
 * anchor drift), from [bottom] to [top] metres above the floor. Doors also carry
 * their kind, [hingeAtStart] (the hinge — or the side a sliding leaf opens
 * toward — is at the edge's start corner) and [swing].
 */
data class CapturedOpening(
    val type: OpeningType,
    val edge: Int,
    val t0: Float,
    val t1: Float,
    val bottom: Float,
    val top: Float,
    val doorKind: DoorKind? = null,
    val hingeAtStart: Boolean? = null,
    val swing: Swing? = null,
)

/** The rectangle being stretched: the first point ([tA], [hA]) and the live corner ([tB], [hB]). */
data class OpeningDraft(val type: OpeningType, val edge: Int, val tA: Float, val hA: Float, val tB: Float, val hB: Float) {
    val t0 get() = minOf(tA, tB)
    val t1 get() = maxOf(tA, tB)
    val bottom get() = minOf(hA, hB)
    val top get() = maxOf(hA, hB)
}

enum class OpeningFixResult { ADDED, NEEDS_DOOR_DETAILS, REJECTED_TOO_NARROW, REJECTED_TOO_SHORT, REJECTED_OVERLAP }

/**
 * Doors and windows marked after the outline is done, point-and-stretch: the
 * first point (a door's on the floor at the wall's foot, a window's on the
 * wall), then the opposite corner follows the aim on that wall until fixed.
 * Free of ARCore types so it runs on the JVM; Dart maps each edge fraction
 * onto the squared walls.
 */
class OpeningCapture(
    val snapM: Float = 0.30f,
    val minWidthM: Float = 0.30f,
    val minHeightM: Float = 0.20f,
    val minDoorHeightM: Float = 1.0f,
) {
    // Swapped whole: the GL thread writes, the UI thread may read.
    @Volatile var draft: OpeningDraft? = null
        private set

    /** A fixed door waiting for its kind and orientation, with whether its wall's start was on the user's left. */
    @Volatile var awaiting: Pair<OpeningDraft, Boolean>? = null
        private set

    @Volatile var openings: List<CapturedOpening> = emptyList()
        private set

    /** The outline's corners; a closed one drops its closing tap (≈ the first corner). */
    fun loop(corners: List<Vec3>, closed: Boolean): List<Vec3> =
        if (closed && corners.size > 3) corners.dropLast(1) else corners

    fun snap(p: Vec3, loop: List<Vec3>): EdgeHit? {
        if (loop.size < 3) return null
        var best: EdgeHit? = null
        for (i in loop.indices) {
            val a = loop[i]
            val b = loop[(i + 1) % loop.size]
            val dx = b.x - a.x
            val dz = b.z - a.z
            val len2 = dx * dx + dz * dz
            val t = if (len2 < 1e-9f) 0f else (((p.x - a.x) * dx + (p.z - a.z) * dz) / len2).coerceIn(0f, 1f)
            val x = a.x + dx * t
            val z = a.z + dz * t
            val d = hypot(p.x - x, p.z - z)
            if (best == null || d < best.distance) best = EdgeHit(i, t, d, x, z)
        }
        return best?.takeIf { it.distance <= snapM }
    }

    /** The first point; a door's is on the floor whatever [h] says. False while another is in hand. */
    fun start(type: OpeningType, edge: Int, t: Float, h: Float): Boolean {
        if (draft != null || awaiting != null) return false
        val first = if (type == OpeningType.DOOR) 0f else h
        draft = OpeningDraft(type, edge, t, first, t, first)
        return true
    }

    /** Move the live corner to where the aim meets the wall, kept on the wall. */
    fun stretch(t: Float, h: Float, wallHeight: Float) {
        val d = draft ?: return
        draft = d.copy(tB = t.coerceIn(0f, 1f), hB = h.coerceIn(0f, wallHeight))
    }

    /**
     * Fix the rectangle. A window is added at once; a door waits in [awaiting]
     * for [commitDoor]. [startIsLeft]: the edge's start corner was on the
     * user's left (see [WallRay.startIsLeft]). Refused, the draft stays to adjust.
     */
    fun fix(loop: List<Vec3>, startIsLeft: Boolean = true): OpeningFixResult {
        val d = draft ?: return OpeningFixResult.REJECTED_TOO_NARROW
        if (widthM(d, loop) < minWidthM) return OpeningFixResult.REJECTED_TOO_NARROW
        val minH = if (d.type == OpeningType.DOOR) minDoorHeightM else minHeightM
        if (d.top - d.bottom < minH) return OpeningFixResult.REJECTED_TOO_SHORT
        if (openings.any { it.edge == d.edge && d.t0 < it.t1 && it.t0 < d.t1 && d.bottom < it.top && it.bottom < d.top }) {
            return OpeningFixResult.REJECTED_OVERLAP
        }
        draft = null
        if (d.type == OpeningType.DOOR) {
            awaiting = d to startIsLeft
            return OpeningFixResult.NEEDS_DOOR_DETAILS
        }
        openings = openings + CapturedOpening(d.type, d.edge, d.t0, d.t1, d.bottom, d.top)
        return OpeningFixResult.ADDED
    }

    /** The waiting door's kind and orientation; false when no door is waiting. */
    fun commitDoor(kind: DoorKind, orientation: DoorOrientation?): Boolean {
        val (d, startIsLeft) = awaiting ?: return false
        awaiting = null
        val hingeAtStart = orientation?.left?.let { left -> left == startIsLeft }
        openings = openings + CapturedOpening(
            d.type, d.edge, d.t0, d.t1, d.bottom, d.top,
            doorKind = kind, hingeAtStart = hingeAtStart, swing = orientation?.swing,
        )
        return true
    }

    /** Back out of the door's lists: the door is dropped (marking it again is two taps). */
    fun cancelDoor() {
        awaiting = null
    }

    /** The waiting door, then the draft, then the last opening; false when there is nothing to undo. */
    fun undo(): Boolean {
        when {
            awaiting != null -> awaiting = null
            draft != null -> draft = null
            openings.isNotEmpty() -> openings = openings.dropLast(1)
            else -> return false
        }
        return true
    }

    /** The outline changed under them (corners lost): start over. */
    fun clear() {
        draft = null
        awaiting = null
        openings = emptyList()
    }

    fun widthM(o: CapturedOpening, loop: List<Vec3>): Float = widthM(o.edge, o.t0, o.t1, loop)

    fun widthM(d: OpeningDraft, loop: List<Vec3>): Float = widthM(d.edge, d.t0, d.t1, loop)

    private fun widthM(edge: Int, t0: Float, t1: Float, loop: List<Vec3>): Float {
        val a = loop[edge]
        val b = loop[(edge + 1) % loop.size]
        return (t1 - t0) * hypot(b.x - a.x, b.z - a.z)
    }
}
