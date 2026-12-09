package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class WallRayTest {

    // 4 × 3 m room on a floor at y = -1.2 (ARCore's origin is wherever the session began).
    private val floorY = -1.2f
    private val loop = listOf(Vec3(0f, floorY, 0f), Vec3(4f, floorY, 0f), Vec3(4f, floorY, 3f), Vec3(0f, floorY, 3f))
    private val eye = Vec3(2f, floorY + 1.5f, 1.5f)

    @Test fun `a level ray hits the wall in front at eye height`() {
        val hit = WallRay.onPlane(eye, Vec3(0f, 0f, -1f), loop[0], loop[1], floorY)!!
        assertEquals(0.5f, hit.t, 1e-5f)
        assertEquals(1.5f, hit.h, 1e-5f)
        assertEquals(1.5f, hit.distance, 1e-5f)
    }

    @Test fun `a slanted ray lands lower and to the side`() {
        // 45° down and 45° right: 1.5 m away the ray has dropped 1.5 m and moved 1.5 m.
        val hit = WallRay.onPlane(eye, Vec3(1f, -1f, -1f), loop[0], loop[1], floorY)!!
        assertEquals(3.5f / 4f, hit.t, 1e-5f)
        assertEquals(0f, hit.h, 1e-5f)
    }

    @Test fun `t is not clamped on the plane (the caller decides)`() {
        val hit = WallRay.onPlane(eye, Vec3(-2f, 0f, -1f), loop[0], loop[1], floorY)!!
        assertTrue(hit.t < 0f)
    }

    @Test fun `parallel or backwards rays miss`() {
        assertNull(WallRay.onPlane(eye, Vec3(1f, 0f, 0f), loop[0], loop[1], floorY))
        assertNull(WallRay.onPlane(eye, Vec3(0f, 0f, 1f), loop[0], loop[1], floorY))
    }

    @Test fun `the first wall is the nearest one in front within the wall`() {
        val hit = WallRay.firstWall(eye, Vec3(1f, 0.1f, 0f), loop, floorY, 2.7f)!!
        assertEquals(1, hit.edge)
        assertEquals(0.5f, hit.t, 1e-5f)
        assertEquals(1.7f, hit.h, 1e-5f)
    }

    @Test fun `a ray into the ceiling or the floor hits no wall`() {
        assertNull(WallRay.firstWall(eye, Vec3(0f, 1f, -0.3f), loop, floorY, 2.7f))
        assertNull(WallRay.firstWall(eye, Vec3(0f, -1f, -0.3f), loop, floorY, 2.7f))
    }

    @Test fun `the start of a wall is on the left of someone inside facing it`() {
        // Facing wall 0 ((0,0)→(4,0)) from inside, x grows to the right.
        assertTrue(WallRay.startIsLeft(eye, loop[0], loop[1]))
        // Wall 2 runs (4,3)→(0,3): facing it (+Z) from inside, the right hand points to −X, so x = 4 is on the left.
        assertTrue(WallRay.startIsLeft(eye, loop[2], loop[3]))
        // Walked the other way round the room, every start is on the right.
        assertFalse(WallRay.startIsLeft(eye, loop[1], loop[0]))
        assertFalse(WallRay.startIsLeft(eye, loop[3], loop[2]))
    }
}
