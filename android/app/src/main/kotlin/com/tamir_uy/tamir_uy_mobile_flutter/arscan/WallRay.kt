package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import kotlin.math.abs
import kotlin.math.sqrt

/** Where a ray meets a wall's vertical plane: fraction [t] along edge [edge] (a → b), [h] metres above the floor. */
data class WallHit(val edge: Int, val t: Float, val h: Float, val distance: Float)

/**
 * The camera's centre ray against the walls the user drew. ARCore seldom
 * detects plain walls as planes, but the outline already says where they
 * stand: each edge a → b is a vertical plane. Plain Kotlin for JVM tests.
 */
object WallRay {

    /** The ray `origin + s·dir` on the vertical plane through [a] → [b]; [WallHit.t] is not clamped. `edge` is -1. */
    fun onPlane(origin: Vec3, dir: Vec3, a: Vec3, b: Vec3, floorY: Float): WallHit? {
        val dx = b.x - a.x
        val dz = b.z - a.z
        val len2 = dx * dx + dz * dz
        if (len2 < 1e-9f) return null
        // Horizontal normal of the plane.
        val nx = -dz
        val nz = dx
        val denom = dir.x * nx + dir.z * nz
        if (abs(denom) < 1e-6f) return null
        val s = ((a.x - origin.x) * nx + (a.z - origin.z) * nz) / denom
        if (s <= 0f) return null
        val px = origin.x + dir.x * s
        val py = origin.y + dir.y * s
        val pz = origin.z + dir.z * s
        val t = ((px - a.x) * dx + (pz - a.z) * dz) / len2
        val dist = s * sqrt(dir.x * dir.x + dir.y * dir.y + dir.z * dir.z)
        return WallHit(-1, t, py - floorY, dist)
    }

    /** The nearest wall of [loop] the ray meets in front, between its corners and between floor and [height]. */
    fun firstWall(origin: Vec3, dir: Vec3, loop: List<Vec3>, floorY: Float, height: Float): WallHit? {
        if (loop.size < 3) return null
        var best: WallHit? = null
        for (i in loop.indices) {
            val hit = onPlane(origin, dir, loop[i], loop[(i + 1) % loop.size], floorY) ?: continue
            if (hit.t !in 0f..1f || hit.h !in 0f..height) continue
            if (best == null || hit.distance < best.distance) best = hit.copy(edge = i)
        }
        return best
    }

    /**
     * Is [a] (the wall's start) on the left of someone at [viewer] facing the
     * wall a → b? Facing direction f is from the viewer to the wall; their
     * right is f × up = (−f.z, f.x) in ARCore's right-handed, Y-up world.
     */
    fun startIsLeft(viewer: Vec3, a: Vec3, b: Vec3): Boolean {
        val dx = b.x - a.x
        val dz = b.z - a.z
        val len2 = dx * dx + dz * dz
        val t = if (len2 < 1e-9f) 0f else ((viewer.x - a.x) * dx + (viewer.z - a.z) * dz) / len2
        val fx = a.x + dx * t - viewer.x
        val fz = a.z + dz * t - viewer.z
        return dx * -fz + dz * fx > 0f
    }
}
