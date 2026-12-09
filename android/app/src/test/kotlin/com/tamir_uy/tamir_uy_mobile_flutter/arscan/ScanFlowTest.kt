package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ScanFlowTest {

    private fun walls(): ScanFlow = ScanFlow().apply {
        floorFound(); placeBase(Vec3(0f, 0f, 0f)); confirmHeight(2.5f, measured = true)
    }

    @Test fun `starts looking for the floor with no main button`() {
        val f = ScanFlow()
        assertEquals(ScanStep.FIND_FLOOR, f.step)
        val ui = f.ui(true, null, null)
        assertEquals("arScanFindFloor", ui.hintKey); assertNull(ui.mainKey); assertFalse(ui.undoVisible)
    }

    @Test fun `base step asks for the wall-floor corner`() {
        val f = ScanFlow().apply { floorFound() }
        val ui = f.ui(true, Vec3(1f, 0f, -1f), null)
        assertEquals("arScanBaseHint", ui.hintKey); assertEquals("arScanStart", ui.mainKey); assertTrue(ui.mainEnabled)
        assertEquals("arScanNoFloorHere", f.ui(true, null, null).hintKey)
    }

    @Test fun `happy path to DONE by snapping`() {
        val f = walls()
        f.addCorner(Vec3(4f, 0f, 0f)); f.addCorner(Vec3(4f, 0f, 3f)); f.addCorner(Vec3(0f, 0f, 3f))
        assertEquals(AddResult.CLOSED, f.addCorner(Vec3(0.1f, 0f, 0.1f)))
        assertEquals(ScanStep.DONE, f.step)
        assertEquals(2.5f, f.height!!, 1e-6f); assertTrue(f.heightMeasured)
        val ui = f.ui(true, null, null)
        assertEquals("arScanCreatePlan", ui.mainKey); assertTrue(ui.mainEnabled)
    }

    @Test fun `close room button needs three corners`() {
        val f = walls(); f.addCorner(Vec3(4f, 0f, 0f))
        assertFalse(f.ui(true, Vec3(4f, 0f, 3f), null).closeVisible)
        assertFalse(f.closeRoom())
        f.addCorner(Vec3(4f, 0f, 3f))
        assertTrue(f.ui(true, Vec3(0f, 0f, 3f), null).closeVisible)
        assertTrue(f.closeRoom()); assertEquals(ScanStep.DONE, f.step)
    }

    @Test fun `height outside 1_8 to 4_5 m is refused`() {
        val f = ScanFlow().apply { floorFound(); placeBase(Vec3(0f, 0f, 0f)) }
        assertFalse(f.confirmHeight(1.2f, true)); assertFalse(f.confirmHeight(5f, true))
        assertEquals(ScanStep.HEIGHT, f.step)
        assertFalse(f.ui(true, null, null).mainEnabled)
        assertTrue(f.ui(true, null, null).chipsVisible)
    }

    @Test fun `a chip height is not measured`() {
        val f = ScanFlow().apply { floorFound(); placeBase(Vec3(0f, 0f, 0f)) }
        assertTrue(f.confirmHeight(2.7f, measured = false))
        assertEquals(ScanStep.WALLS, f.step); assertFalse(f.heightMeasured)
    }

    @Test fun `corners outside WALLS are refused`() {
        val f = ScanFlow().apply { floorFound() }
        assertEquals(AddResult.REJECTED_CLOSED, f.addCorner(Vec3(1f, 0f, 1f)))
        assertTrue(f.capture.corners.isEmpty())
    }

    @Test fun `snapping hint near the first corner`() {
        val f = walls(); f.addCorner(Vec3(4f, 0f, 0f)); f.addCorner(Vec3(4f, 0f, 3f))
        assertEquals("arScanSnapToFirst", f.ui(true, Vec3(0.05f, 0f, 0.05f), null).hintKey)
        assertEquals("arScanCornersHint", f.ui(true, Vec3(2f, 0f, 2f), null).hintKey)
    }

    @Test fun `undo walks back one step at a time`() {
        val f = walls(); f.addCorner(Vec3(4f, 0f, 0f))
        assertEquals(1, f.undo()); assertEquals(ScanStep.WALLS, f.step)
        assertEquals(0, f.undo()); assertEquals(ScanStep.HEIGHT, f.step); assertNull(f.height)
        assertEquals(1, f.undo()); assertEquals(ScanStep.BASE, f.step); assertTrue(f.capture.corners.isEmpty())
        assertEquals(0, f.undo()); assertEquals(ScanStep.BASE, f.step)
    }

    @Test fun `undo in DONE reopens`() {
        val f = walls(); f.addCorner(Vec3(4f, 0f, 0f)); f.addCorner(Vec3(4f, 0f, 3f)); f.closeRoom()
        assertEquals(1, f.undo()); assertEquals(ScanStep.WALLS, f.step); assertFalse(f.capture.isClosed)
    }

    @Test fun `losing corners in DONE reopens`() {
        val f = walls(); f.addCorner(Vec3(4f, 0f, 0f)); f.addCorner(Vec3(4f, 0f, 3f)); f.closeRoom()
        f.capture.updatePositions(listOf(Vec3(0f, 0f, 0f), Vec3(4f, 0f, 0f), null, null))
        f.cornersLost(); assertEquals(ScanStep.WALLS, f.step)
    }

    @Test fun `losing the base returns to BASE`() {
        val f = walls(); f.addCorner(Vec3(4f, 0f, 0f))
        f.capture.updatePositions(listOf(null, null))
        f.cornersLost(); assertEquals(ScanStep.BASE, f.step); assertNull(f.height)
    }

    @Test fun `no reticle disables the main button`() {
        val f = walls()
        assertFalse(f.ui(true, null, null).mainEnabled)
        assertFalse(f.ui(false, Vec3(1f, 0f, 1f), null).mainEnabled)
        assertEquals("arScanTrackingLost", f.ui(false, Vec3(1f, 0f, 1f), null).hintKey)
    }

    @Test fun `close room is hidden while tracking is lost`() {
        val f = walls(); f.addCorner(Vec3(4f, 0f, 0f)); f.addCorner(Vec3(4f, 0f, 3f))
        assertFalse(f.ui(false, Vec3(0f, 0f, 3f), null).closeVisible)
    }

    @Test fun `a tap made in WALLS is stale once the room closed`() {
        val f = walls(); f.addCorner(Vec3(4f, 0f, 0f)); f.addCorner(Vec3(4f, 0f, 3f))
        assertTrue(f.isCurrent(ScanStep.WALLS))
        f.addCorner(Vec3(0.05f, 0f, 0.05f)) // snaps and closes
        assertFalse(f.isCurrent(ScanStep.WALLS))
        assertTrue(f.isCurrent(ScanStep.DONE))
    }

    // ── doors and windows ─────────────────────────────────────────────────
    // 4 × 3 m room; wall 0 = (0,0)→(4,0), wall 3 = (0,3)→(0,0).
    private fun done(): ScanFlow = walls().apply {
        addCorner(Vec3(4f, 0f, 0f)); addCorner(Vec3(4f, 0f, 3f)); addCorner(Vec3(0f, 0f, 3f)); closeRoom()
    }

    // Eye 1.5 m up in the middle of the room.
    private val eye = Vec3(2f, 1.5f, 1.5f)
    private val towardWall0 = Vec3(0f, 0f, -1f)

    /** A door on wall 0 from x = 1 m (t = 0.25) to x = 2 m, 2 m tall, aimed from [eye]. */
    private fun markDoor(f: ScanFlow): OpeningFixResult? {
        f.openingType = OpeningType.DOOR
        assertTrue(f.placeOpeningStart(Vec3(1f, 0f, 0.1f), eye, towardWall0))
        // Aim at (2, 2, 0): 1.5 m ahead, 0.5 m up, 0 m sideways.
        f.stretchOpening(eye, Vec3(0f, 0.5f, -1.5f))
        return f.fixOpening(eye)
    }

    @Test fun `the finished room offers doors and windows`() {
        val f = done()
        assertEquals("arScanAddOpenings", f.ui(true, null, null).secondaryKey)
        assertTrue(f.startOpenings())
        assertEquals(ScanStep.OPENINGS, f.step)
        val ui = f.ui(true, Vec3(2f, 0f, 0.2f), null)
        assertEquals("arScanDoorStartHint", ui.hintKey); assertEquals("arScanPlacePoint", ui.mainKey); assertTrue(ui.mainEnabled)
        assertTrue(ui.typeChipsVisible); assertEquals("arScanOpeningsDone", ui.secondaryKey)
    }

    @Test fun `a door's first point waits for the foot of a wall`() {
        val f = done().apply { startOpenings() }
        val ui = f.ui(true, Vec3(2f, 0f, 1.5f), null)
        assertEquals("arScanAimWallBase", ui.hintKey); assertFalse(ui.mainEnabled)
        assertFalse(f.placeOpeningStart(Vec3(2f, 0f, 1.5f), eye, towardWall0))
    }

    @Test fun `a window's first point waits for a wall`() {
        val f = done().apply { startOpenings(); openingType = OpeningType.WINDOW }
        val up = Vec3(0f, 1f, -0.2f)
        assertNull(f.wallAim(eye, up))
        assertEquals("arScanAimWall", f.ui(true, null, null, wallAim = null).hintKey)
        val aim = f.wallAim(eye, towardWall0)!!
        val ui = f.ui(true, null, null, wallAim = aim)
        assertEquals("arScanWindowStartHint", ui.hintKey); assertTrue(ui.mainEnabled)
        assertFalse(f.placeOpeningStart(null, eye, up))
    }

    @Test fun `a door stretches from the floor and asks for its type`() {
        val f = done().apply { startOpenings() }
        f.openingType = OpeningType.DOOR
        f.placeOpeningStart(Vec3(1f, 0f, 0.1f), eye, towardWall0)
        val stretching = f.ui(true, null, null)
        assertEquals("arScanStretchHint", stretching.hintKey); assertEquals("arScanConfirm", stretching.mainKey)
        assertFalse(stretching.typeChipsVisible)
        f.stretchOpening(eye, Vec3(0f, 0.5f, -1.5f))
        val d = f.openings.draft!!
        assertEquals(0.25f, d.t0, 1e-5f); assertEquals(0.5f, d.t1, 1e-5f)
        assertEquals(0f, d.bottom, 0f); assertEquals(2f, d.top, 1e-5f)
        assertEquals(OpeningFixResult.NEEDS_DOOR_DETAILS, f.fixOpening(eye))
        val choosing = f.ui(true, null, null)
        assertEquals("arScanChooseDoorType", choosing.hintKey); assertNull(choosing.mainKey)
        assertTrue(f.openings.commitDoor(DoorKind.HINGED, DoorOrientation.LEFT_IN))
        val o = f.openings.openings.single()
        // Seen from the middle of the room, wall 0's start (x = 0) is on the left.
        assertEquals(true, o.hingeAtStart)
    }

    @Test fun `a window starts at the wall height it was aimed at`() {
        val f = done().apply { startOpenings(); openingType = OpeningType.WINDOW }
        // Aim at (1.5, 0.9, 0): the sill.
        assertTrue(f.placeOpeningStart(null, eye, Vec3(-0.5f, -0.6f, -1.5f)))
        // Then at (2.5, 2.3, 0).
        f.stretchOpening(eye, Vec3(0.5f, 0.8f, -1.5f))
        assertEquals(OpeningFixResult.ADDED, f.fixOpening(eye))
        val o = f.openings.openings.single()
        assertEquals(0, o.edge)
        assertEquals(0.375f, o.t0, 1e-5f); assertEquals(0.625f, o.t1, 1e-5f)
        assertEquals(0.9f, o.bottom, 1e-5f); assertEquals(2.3f, o.top, 1e-5f)
    }

    @Test fun `a stretch that leaves the wall keeps the last good corner`() {
        val f = done().apply { startOpenings() }
        f.openingType = OpeningType.DOOR
        f.placeOpeningStart(Vec3(1f, 0f, 0.1f), eye, towardWall0)
        f.stretchOpening(eye, Vec3(0f, 0.5f, -1.5f))
        f.stretchOpening(eye, Vec3(0f, 0f, 1f)) // turned round: the ray misses wall 0
        assertEquals(2f, f.openings.draft!!.top, 1e-5f)
    }

    @Test fun `changing the type drops a half-stretched opening`() {
        val f = done().apply { startOpenings() }
        f.openingType = OpeningType.DOOR
        f.placeOpeningStart(Vec3(1f, 0f, 0.1f), eye, towardWall0)
        f.openingType = OpeningType.WINDOW
        assertNull(f.openings.draft)
    }

    @Test fun `undo walks back through openings before the room reopens`() {
        val f = done().apply { startOpenings() }
        markDoor(f); f.openings.commitDoor(DoorKind.OPENING, null)
        f.placeOpeningStart(Vec3(3f, 0f, 0.1f), eye, towardWall0)
        assertEquals(0, f.undo()); assertNull(f.openings.draft)               // the half-stretched one
        assertEquals(0, f.undo()); assertTrue(f.openings.openings.isEmpty())  // the opening
        assertEquals(0, f.undo()); assertEquals(ScanStep.DONE, f.step)        // back to the room
        assertEquals(1, f.undo()); assertEquals(ScanStep.WALLS, f.step)       // only now reopens
    }

    @Test fun `finishing drops a door still waiting for its type`() {
        val f = done().apply { startOpenings() }
        markDoor(f)
        assertTrue(f.finishOpenings()); assertEquals(ScanStep.DONE, f.step)
        assertNull(f.openings.awaiting); assertTrue(f.openings.openings.isEmpty())
    }

    @Test fun `in the finished room undo drops openings before reopening`() {
        val f = done().apply { startOpenings() }
        markDoor(f); f.openings.commitDoor(DoorKind.OPENING, null); finishOpenings(f)
        assertEquals(0, f.undo()); assertEquals(ScanStep.DONE, f.step); assertTrue(f.openings.openings.isEmpty())
        assertEquals(1, f.undo()); assertEquals(ScanStep.WALLS, f.step)
    }

    @Test fun `lost corners drop the openings that hung on them`() {
        val f = done().apply { startOpenings() }
        markDoor(f); f.openings.commitDoor(DoorKind.OPENING, null)
        f.cornersLost()
        assertEquals(ScanStep.WALLS, f.step); assertTrue(f.openings.openings.isEmpty())
    }

    private fun finishOpenings(f: ScanFlow) = assertTrue(f.finishOpenings())
}
