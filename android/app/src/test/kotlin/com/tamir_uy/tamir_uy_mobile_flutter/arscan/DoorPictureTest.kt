package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class DoorPictureTest {

    private fun leaves(p: List<DoorShape>) = p.filterIsInstance<DoorShape.Leaf>().filter { !it.ghost }
    private fun ghosts(p: List<DoorShape>) = p.filterIsInstance<DoorShape.Leaf>().filter { it.ghost }
    private fun swings(p: List<DoorShape>) = p.filterIsInstance<DoorShape.Swing>()
    private fun arrows(p: List<DoorShape>) = p.filterIsInstance<DoorShape.Arrow>()
    private fun rails(p: List<DoorShape>) = p.filterIsInstance<DoorShape.Rail>()

    // corners: hinge top, free top, free bottom, hinge bottom
    private fun hingeX(l: DoorShape.Leaf) = l.corners[0].x
    private fun hingeHeight(l: DoorShape.Leaf) = l.corners[3].y - l.corners[0].y
    private fun freeHeight(l: DoorShape.Leaf) = l.corners[2].y - l.corners[1].y
    private fun freeBottom(l: DoorShape.Leaf) = l.corners[2].y
    private val eps = 1e-5f

    private val all = DoorKind.values().map { DoorPicture.forKind(it) } +
        DoorKind.values().flatMap { k -> k.orientations.map { DoorPicture.of(k, it) } }

    @Test fun everyPictureIsADoorwayInsideTheCard() {
        for (p in all) {
            assertEquals(1, p.count { it is DoorShape.Doorway })
            for (s in p) {
                val xs = when (s) {
                    is DoorShape.Doorway -> listOf(s.x0, s.x1, s.top, s.floor)
                    is DoorShape.Leaf -> s.corners.flatMap { listOf(it.x, it.y) } + listOfNotNull(s.handle?.x, s.handle?.y)
                    is DoorShape.Swing -> s.points.flatMap { listOf(it.x, it.y) }
                    is DoorShape.Rail -> listOf(s.x0, s.x1, s.y)
                    is DoorShape.Arrow -> listOf(s.x0, s.x1, s.y)
                }
                xs.forEach { assertTrue("$s out of the card", it in -eps..1f + eps) }
            }
        }
    }

    @Test fun anOpeningIsAnEmptyFrame() {
        val p = DoorPicture.forKind(DoorKind.OPENING)
        assertEquals(listOf(DoorShape.Doorway(DoorPicture.JAMB_L, DoorPicture.JAMB_R, DoorPicture.TOP, DoorPicture.FLOOR_Y)), p)
    }

    @Test fun theTypeCardsShowTheDoorWithoutDirectionHints() {
        for (kind in DoorKind.values()) assertTrue(swings(DoorPicture.forKind(kind)).isEmpty())
    }

    @Test fun aHingedDoorIsOneLeafAjarTowardTheViewerWithAHandle() {
        val leaf = leaves(DoorPicture.forKind(DoorKind.HINGED)).single()
        assertNotNull(leaf.handle)
        assertTrue(!leaf.pull)
        assertTrue("its free edge is nearer, so taller", freeHeight(leaf) > hingeHeight(leaf) + eps)
        // The handle sits near the free edge.
        assertTrue(leaf.handle!!.x > (leaf.corners[0].x + leaf.corners[1].x) / 2)
    }

    @Test fun hingedLeftInHangsOnTheLeftJambAndComesIntoTheRoom() {
        val p = DoorPicture.of(DoorKind.HINGED, DoorOrientation.LEFT_IN)
        val leaf = leaves(p).single()
        assertEquals(DoorPicture.JAMB_L, hingeX(leaf), eps)
        assertTrue("reaches below the floor line, toward the viewer", freeBottom(leaf) > DoorPicture.FLOOR_Y)
        val swing = swings(p).single().points
        assertEquals("starts closed at the other jamb", DoorPicture.JAMB_R, swing.first().x, eps)
        assertTrue(swing.last().y > DoorPicture.FLOOR_Y)
    }

    @Test fun hingedRightOutHangsOnTheRightJambAndGoesAway() {
        val p = DoorPicture.of(DoorKind.HINGED, DoorOrientation.RIGHT_OUT)
        val leaf = leaves(p).single()
        assertEquals(DoorPicture.JAMB_R, hingeX(leaf), eps)
        assertTrue("its free edge is farther, so shorter", freeHeight(leaf) < hingeHeight(leaf) - eps)
        assertTrue(freeBottom(leaf) < DoorPicture.FLOOR_Y)
        val swing = swings(p).single().points
        assertEquals(DoorPicture.JAMB_L, swing.first().x, eps)
        assertTrue(swing.last().y < DoorPicture.FLOOR_Y)
        // The handle is on the free (left) side.
        assertTrue(leaf.handle!!.x < hingeX(leaf))
    }

    @Test fun aPendulumDoorShowsTheWayOutAsADashedGhost() {
        val p = DoorPicture.of(DoorKind.HINGED, DoorOrientation.ROTATION_LEFT)
        val solid = leaves(p).single()
        val ghost = ghosts(p).single()
        assertTrue(freeBottom(solid) > DoorPicture.FLOOR_Y)
        assertTrue(freeBottom(ghost) < DoorPicture.FLOOR_Y)
        assertNull(ghost.handle)
        assertEquals(2, swings(p).size)
    }

    @Test fun doubleHingedHasTwoLeavesFromBothJambs() {
        val p = DoorPicture.of(DoorKind.DOUBLE_HINGED, DoorOrientation.OUT)
        val l = leaves(p)
        assertEquals(2, l.size)
        assertEquals(setOf(DoorPicture.JAMB_L, DoorPicture.JAMB_R), l.map { hingeX(it) }.toSet())
        assertTrue(l.all { freeBottom(it) < DoorPicture.FLOOR_Y })
        assertEquals(2, leaves(DoorPicture.forKind(DoorKind.DOUBLE_HINGED)).size)
    }

    @Test fun slidingDoorsHangFromARailAndPointTheWayTheyOpen() {
        for ((o, leftward) in listOf(DoorOrientation.SLIDE_LEFT to true, DoorOrientation.SLIDE_RIGHT to false)) {
            val p = DoorPicture.of(DoorKind.SLIDING, o)
            val a = arrows(p).single()
            assertEquals(leftward, a.x1 < a.x0)
            assertEquals(1, rails(p).size)
            assertTrue(swings(p).isEmpty())
            val panel = leaves(p).single()
            assertTrue(panel.pull)
            // Slid more than halfway past the jamb on its side.
            if (leftward) assertTrue(panel.corners[0].x < DoorPicture.JAMB_L) else assertTrue(panel.corners[1].x > DoorPicture.JAMB_R)
        }
    }

    @Test fun doubleSlidingPartsBothWays() {
        val p = DoorPicture.forKind(DoorKind.DOUBLE_SLIDING)
        assertEquals(2, leaves(p).size)
        assertTrue(leaves(p).all { it.pull })
        val a = arrows(p)
        assertEquals(1, a.count { it.x1 < it.x0 })
        assertEquals(1, a.count { it.x1 > it.x0 })
    }
}
