package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class OpeningCaptureTest {

    // 4 × 3 m room; edge 0 = (0,0)→(4,0), edge 3 = (0,3)→(0,0).
    private val square = listOf(Vec3(0f, 0f, 0f), Vec3(4f, 0f, 0f), Vec3(4f, 0f, 3f), Vec3(0f, 0f, 3f))
    private val c = OpeningCapture()
    private val loop = c.loop(square, closed = false)
    private val h = 2.7f

    @Test fun `snaps to the nearest edge within 30 cm`() {
        val hit = c.snap(Vec3(2f, 0f, 0.25f), loop)!!
        assertEquals(0, hit.edge)
        assertEquals(0.5f, hit.t, 1e-6f)
        assertEquals(2f, hit.x, 1e-6f)
        assertEquals(0f, hit.z, 1e-6f)
        assertNull(c.snap(Vec3(2f, 0f, 0.35f), loop))
    }

    @Test fun `clamps t at the corners`() {
        val hit = c.snap(Vec3(-0.1f, 0f, -0.1f), loop)!!
        assertTrue(hit.t == 0f || hit.t == 1f)
    }

    @Test fun `closed loop drops the closing tap`() {
        val closed = c.loop(square + Vec3(0.05f, 0f, 0.02f), closed = true)
        assertEquals(4, closed.size)
        assertEquals(3, c.snap(Vec3(0.1f, 0f, 1.5f), closed)!!.edge)
    }

    @Test fun `a door stands on the floor and stretches to the aim`() {
        assertTrue(c.start(OpeningType.DOOR, edge = 0, t = 0.25f, h = 0.4f))
        assertEquals(0f, c.draft!!.bottom, 0f) // a door's first point is on the floor whatever h says
        c.stretch(0.5f, 2.05f, h)
        val d = c.draft!!
        assertEquals(0.25f, d.t0, 1e-6f); assertEquals(0.5f, d.t1, 1e-6f)
        assertEquals(0f, d.bottom, 0f); assertEquals(2.05f, d.top, 1e-6f)
        assertEquals(1.0f, c.widthM(d, loop), 1e-5f)
    }

    @Test fun `stretching left of the first point sorts the edges`() {
        c.start(OpeningType.DOOR, 0, 0.5f, 0f)
        c.stretch(0.3f, 2f, h)
        assertEquals(0.3f, c.draft!!.t0, 1e-6f); assertEquals(0.5f, c.draft!!.t1, 1e-6f)
    }

    @Test fun `a window spans its two heights and the stretch is clamped to the wall`() {
        c.start(OpeningType.WINDOW, 1, 0.2f, 2.1f)
        c.stretch(1.4f, -0.5f, h) // past the corner, below the floor
        val d = c.draft!!
        assertEquals(0.2f, d.t0, 1e-6f); assertEquals(1f, d.t1, 1e-6f)
        assertEquals(0f, d.bottom, 1e-6f); assertEquals(2.1f, d.top, 1e-6f)
        c.stretch(0.6f, 0.9f, h)
        assertEquals(0.9f, c.draft!!.bottom, 1e-6f); assertEquals(2.1f, c.draft!!.top, 1e-6f)
        c.stretch(0.6f, 3.5f, h)
        assertEquals(h, c.draft!!.top, 1e-6f)
    }

    @Test fun `a window is added as soon as it is fixed`() {
        c.start(OpeningType.WINDOW, 0, 0.25f, 0.9f)
        c.stretch(0.625f, 2.3f, h)
        assertEquals(OpeningFixResult.ADDED, c.fix(loop))
        assertNull(c.draft)
        val o = c.openings.single()
        assertEquals(OpeningType.WINDOW, o.type)
        assertEquals(0.9f, o.bottom, 1e-6f); assertEquals(2.3f, o.top, 1e-6f)
        assertNull(o.doorKind)
    }

    @Test fun `a door waits for its kind and swing`() {
        c.start(OpeningType.DOOR, 0, 0.25f, 0f)
        c.stretch(0.475f, 2.0f, h)
        assertEquals(OpeningFixResult.NEEDS_DOOR_DETAILS, c.fix(loop, startIsLeft = true))
        assertTrue(c.openings.isEmpty())
        assertNotNull(c.awaiting)
        assertTrue(c.commitDoor(DoorKind.HINGED, DoorOrientation.RIGHT_OUT))
        val o = c.openings.single()
        assertEquals(DoorKind.HINGED, o.doorKind)
        assertEquals(Swing.OUT, o.swing)
        // Right as the user saw it, and the wall's start was on their left: the hinge is at the end.
        assertEquals(false, o.hingeAtStart)
        assertNull(c.awaiting)
        assertFalse(c.commitDoor(DoorKind.HINGED, DoorOrientation.LEFT_IN))
    }

    @Test fun `the hinge follows the user's left even when the wall runs the other way`() {
        c.start(OpeningType.DOOR, 0, 0.25f, 0f); c.stretch(0.5f, 2f, h)
        c.fix(loop, startIsLeft = false)
        c.commitDoor(DoorKind.HINGED, DoorOrientation.LEFT_IN)
        assertEquals(false, c.openings.single().hingeAtStart)
        assertEquals(Swing.IN, c.openings.single().swing)
    }

    @Test fun `a sliding door keeps the side it opens toward`() {
        c.start(OpeningType.DOOR, 0, 0.25f, 0f); c.stretch(0.5f, 2f, h)
        c.fix(loop, startIsLeft = true)
        c.commitDoor(DoorKind.SLIDING, DoorOrientation.SLIDE_LEFT)
        assertEquals(true, c.openings.single().hingeAtStart)
        assertNull(c.openings.single().swing)
    }

    @Test fun `an opening or a double sliding door has no side or swing`() {
        c.start(OpeningType.DOOR, 0, 0.1f, 0f); c.stretch(0.3f, 2f, h); c.fix(loop, true)
        c.commitDoor(DoorKind.OPENING, null)
        val o = c.openings.single()
        assertEquals(DoorKind.OPENING, o.doorKind); assertNull(o.hingeAtStart); assertNull(o.swing)
    }

    @Test fun `cancelling the door's details drops it`() {
        c.start(OpeningType.DOOR, 0, 0.25f, 0f); c.stretch(0.5f, 2f, h); c.fix(loop, true)
        c.cancelDoor()
        assertNull(c.awaiting); assertNull(c.draft); assertTrue(c.openings.isEmpty())
    }

    @Test fun `too narrow or too short is refused and the draft stays to adjust`() {
        c.start(OpeningType.WINDOW, 0, 0.50f, 1f)
        c.stretch(0.57f, 2f, h)
        assertEquals(OpeningFixResult.REJECTED_TOO_NARROW, c.fix(loop))
        c.stretch(0.8f, 1.1f, h)
        assertEquals(OpeningFixResult.REJECTED_TOO_SHORT, c.fix(loop))
        assertNotNull(c.draft)
        assertFalse(c.start(OpeningType.DOOR, 1, 0.1f, 0f)) // one draft at a time
    }

    @Test fun `a door lower than a metre is refused`() {
        c.start(OpeningType.DOOR, 0, 0.25f, 0f); c.stretch(0.5f, 0.8f, h)
        assertEquals(OpeningFixResult.REJECTED_TOO_SHORT, c.fix(loop, true))
    }

    @Test fun `fixing before any stretch is refused`() {
        c.start(OpeningType.WINDOW, 0, 0.25f, 1f)
        assertEquals(OpeningFixResult.REJECTED_TOO_NARROW, c.fix(loop))
    }

    @Test fun `overlap is refused but a window above a door is fine`() {
        addDoor(0.25f, 0.5f)
        c.start(OpeningType.WINDOW, 0, 0.4f, 1f); c.stretch(0.7f, 2f, h)
        assertEquals(OpeningFixResult.REJECTED_OVERLAP, c.fix(loop))
        c.undo()
        c.start(OpeningType.WINDOW, 0, 0.3f, 2.1f); c.stretch(0.45f, 2.6f, h)
        assertEquals(OpeningFixResult.ADDED, c.fix(loop))
        c.start(OpeningType.WINDOW, 0, 0.5f, 1f); c.stretch(0.7f, 2f, h)
        assertEquals(OpeningFixResult.ADDED, c.fix(loop)) // touching, not overlapping
        assertEquals(3, c.openings.size)
    }

    @Test fun `undo drops the door awaiting details, the draft, then the last opening`() {
        addDoor(0.1f, 0.4f)
        c.start(OpeningType.DOOR, 1, 0.1f, 0f); c.stretch(0.4f, 2f, h); c.fix(loop, true)
        assertTrue(c.undo()); assertNull(c.awaiting); assertEquals(1, c.openings.size)
        c.start(OpeningType.WINDOW, 1, 0.2f, 1f)
        assertTrue(c.undo()); assertNull(c.draft); assertEquals(1, c.openings.size)
        assertTrue(c.undo()); assertTrue(c.openings.isEmpty())
        assertFalse(c.undo())
    }

    @Test fun `clear drops everything`() {
        addDoor(0.1f, 0.4f)
        c.start(OpeningType.WINDOW, 1, 0.2f, 1f)
        c.clear()
        assertNull(c.draft); assertNull(c.awaiting); assertTrue(c.openings.isEmpty())
    }

    @Test fun `orientations offered per door kind`() {
        assertEquals(
            listOf(
                DoorOrientation.LEFT_IN, DoorOrientation.RIGHT_IN, DoorOrientation.LEFT_OUT,
                DoorOrientation.RIGHT_OUT, DoorOrientation.ROTATION_LEFT, DoorOrientation.ROTATION_RIGHT,
            ),
            DoorKind.HINGED.orientations,
        )
        assertEquals(listOf(DoorOrientation.IN, DoorOrientation.OUT, DoorOrientation.BOTH_WAYS), DoorKind.DOUBLE_HINGED.orientations)
        assertEquals(listOf(DoorOrientation.SLIDE_LEFT, DoorOrientation.SLIDE_RIGHT), DoorKind.SLIDING.orientations)
        assertTrue(DoorKind.OPENING.orientations.isEmpty())
        assertTrue(DoorKind.DOUBLE_SLIDING.orientations.isEmpty())
    }

    private fun addDoor(t0: Float, t1: Float) {
        c.start(OpeningType.DOOR, 0, t0, 0f); c.stretch(t1, 2f, h)
        assertEquals(OpeningFixResult.NEEDS_DOOR_DETAILS, c.fix(loop, true))
        assertTrue(c.commitDoor(DoorKind.HINGED, DoorOrientation.LEFT_IN))
    }
}
