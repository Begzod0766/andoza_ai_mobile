package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import kotlin.math.cos
import kotlin.math.sin

class DoorPictureTest {

    private fun arcs(p: List<DoorStroke>) = p.filterIsInstance<DoorStroke.Arc>()
    private fun leaves(p: List<DoorStroke>) = p.filterIsInstance<DoorStroke.Leaf>()
    private fun arrows(p: List<DoorStroke>) = p.filterIsInstance<DoorStroke.Arrow>()

    /** Where an arc ends (its free edge when open), y down. */
    private fun arcEndY(a: DoorStroke.Arc) = a.cy + a.r * sin(Math.toRadians((a.startDeg + a.sweepDeg).toDouble())).toFloat()
    private fun arcStartX(a: DoorStroke.Arc) = a.cx + a.r * cos(Math.toRadians(a.startDeg.toDouble())).toFloat()

    @Test fun everyKindAndOrientationHasAPictureInsideTheCard() {
        val all = DoorKind.values().map { DoorPicture.forKind(it) } +
            DoorKind.values().flatMap { k -> k.orientations.map { DoorPicture.of(k, it) } }
        for (p in all) {
            assertTrue(p.any { it is DoorStroke.Room })
            assertEquals(2, p.count { it is DoorStroke.Wall })
            for (s in p) {
                val xs = when (s) {
                    is DoorStroke.Wall -> listOf(s.x0, s.x1)
                    is DoorStroke.Leaf -> listOf(s.x0, s.x1, s.y0, s.y1)
                    // Points along the drawn part of the arc.
                    is DoorStroke.Arc -> (0..8).flatMap { i ->
                        val a = Math.toRadians((s.startDeg + s.sweepDeg * i / 8).toDouble())
                        listOf(s.cx + s.r * cos(a).toFloat(), s.cy + s.r * sin(a).toFloat())
                    }
                    is DoorStroke.Arrow -> listOf(s.x0, s.x1, s.y)
                    is DoorStroke.Threshold -> listOf(s.x0, s.x1, s.y)
                    is DoorStroke.Room -> listOf(s.top)
                }
                xs.forEach { assertTrue("$s out of the card", it in -1e-5f..1.00001f) }
            }
        }
    }

    @Test fun anOpeningHasNoLeafOnlyAThreshold() {
        val p = DoorPicture.forKind(DoorKind.OPENING)
        assertTrue(leaves(p).isEmpty())
        assertTrue(arcs(p).isEmpty())
        assertEquals(1, p.count { it is DoorStroke.Threshold })
    }

    @Test fun hingedLeftInSwingsIntoTheRoomFromTheLeftJamb() {
        val p = DoorPicture.of(DoorKind.HINGED, DoorOrientation.LEFT_IN)
        val arc = arcs(p).single()
        assertEquals(DoorPicture.JAMB_L, arc.cx, 1e-6f)
        assertTrue("opens down, into the room", arcEndY(arc) > DoorPicture.WALL_Y)
        assertEquals("starts closed at the other jamb", DoorPicture.JAMB_R, arcStartX(arc), 1e-5f)
        assertEquals(1, leaves(p).size)
    }

    @Test fun hingedRightOutSwingsOutFromTheRightJamb() {
        val p = DoorPicture.of(DoorKind.HINGED, DoorOrientation.RIGHT_OUT)
        val arc = arcs(p).single()
        assertEquals(DoorPicture.JAMB_R, arc.cx, 1e-6f)
        assertTrue("opens up, out of the room", arcEndY(arc) < DoorPicture.WALL_Y)
        assertEquals(DoorPicture.JAMB_L, arcStartX(arc), 1e-5f)
    }

    @Test fun aPendulumDoorShowsBothWaysTheOutOneDashed() {
        val p = DoorPicture.of(DoorKind.HINGED, DoorOrientation.ROTATION_LEFT)
        val (solid, dashed) = arcs(p).partition { !it.dashed }
        assertTrue(arcEndY(solid.single()) > DoorPicture.WALL_Y)
        assertTrue(arcEndY(dashed.single()) < DoorPicture.WALL_Y)
    }

    @Test fun doubleHingedHasTwoLeavesFromBothJambs() {
        val p = DoorPicture.of(DoorKind.DOUBLE_HINGED, DoorOrientation.OUT)
        val a = arcs(p)
        assertEquals(setOf(DoorPicture.JAMB_L, DoorPicture.JAMB_R), a.map { it.cx }.toSet())
        assertTrue(a.all { arcEndY(it) < DoorPicture.WALL_Y })
        assertEquals(2, leaves(p).size)
    }

    @Test fun slidingDoorsPointTheWayTheyOpen() {
        val left = arrows(DoorPicture.of(DoorKind.SLIDING, DoorOrientation.SLIDE_LEFT)).single()
        val right = arrows(DoorPicture.of(DoorKind.SLIDING, DoorOrientation.SLIDE_RIGHT)).single()
        assertTrue(left.x1 < left.x0)
        assertTrue(right.x1 > right.x0)
        assertTrue(arcs(DoorPicture.of(DoorKind.SLIDING, DoorOrientation.SLIDE_LEFT)).isEmpty())
    }

    @Test fun doubleSlidingPartsBothWays() {
        val p = DoorPicture.forKind(DoorKind.DOUBLE_SLIDING)
        assertEquals(2, leaves(p).size)
        val a = arrows(p)
        assertEquals(1, a.count { it.x1 < it.x0 })
        assertEquals(1, a.count { it.x1 > it.x0 })
    }
}
