package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import android.content.Context
import android.content.res.Configuration
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.DashPathEffect
import android.graphics.Paint
import android.graphics.Path
import android.view.View
import kotlin.math.min

/** The door picker's colours: the app's indigo, light or dark with the phone's theme. */
data class DoorPalette(
    val sheet: Int, val card: Int, val cardStroke: Int, val handleBar: Int, val ripple: Int,
    val text: Int, val muted: Int,
    val wall: Int, val floor: Int, val floorLine: Int, val beyond: Int, val beyondFloor: Int,
    val casing: Int, val leaf: Int, val leafPanel: Int, val leafEdge: Int, val handle: Int, val mark: Int,
) {
    companion object {
        val LIGHT = DoorPalette(
            sheet = Color.WHITE, card = Color.rgb(246, 245, 252), cardStroke = Color.rgb(222, 220, 238),
            handleBar = Color.rgb(210, 208, 222), ripple = Color.argb(40, 64, 56, 160),
            text = Color.rgb(28, 27, 46), muted = Color.rgb(102, 100, 128),
            wall = Color.rgb(239, 237, 250), floor = Color.rgb(222, 219, 241), floorLine = Color.rgb(196, 191, 228),
            beyond = Color.rgb(201, 196, 234), beyondFloor = Color.rgb(182, 176, 222),
            casing = Color.rgb(42, 38, 96), leaf = Color.rgb(76, 67, 184), leafPanel = Color.rgb(96, 88, 202),
            leafEdge = Color.rgb(48, 40, 130), handle = Color.rgb(230, 172, 63), mark = Color.rgb(42, 38, 96),
        )
        val DARK = DoorPalette(
            sheet = Color.rgb(28, 27, 41), card = Color.rgb(38, 36, 56), cardStroke = Color.rgb(54, 51, 76),
            handleBar = Color.rgb(74, 71, 102), ripple = Color.argb(60, 160, 150, 255),
            text = Color.rgb(237, 235, 250), muted = Color.rgb(169, 166, 196),
            wall = Color.rgb(50, 47, 72), floor = Color.rgb(40, 38, 60), floorLine = Color.rgb(66, 62, 94),
            beyond = Color.rgb(22, 21, 40), beyondFloor = Color.rgb(32, 30, 56),
            casing = Color.rgb(201, 196, 244), leaf = Color.rgb(125, 116, 230), leafPanel = Color.rgb(143, 135, 238),
            leafEdge = Color.rgb(92, 84, 200), handle = Color.rgb(240, 184, 80), mark = Color.rgb(228, 225, 250),
        )

        fun of(context: Context): DoorPalette =
            if (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES) DARK else LIGHT
    }
}

/**
 * Draws a [DoorPicture] (a list of [DoorShape]): the wall and floor across the
 * whole view, the door scene scaled into its centred square.
 */
class DoorPictureView(context: Context, private val palette: DoorPalette = DoorPalette.of(context)) : View(context) {

    var shapes: List<DoorShape> = emptyList()
        set(value) { field = value; invalidate() }

    private val density = resources.displayMetrics.density
    private val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
    private val line = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE; strokeCap = Paint.Cap.ROUND; strokeJoin = Paint.Join.ROUND
    }
    private val dash = DashPathEffect(floatArrayOf(3.5f * density, 3f * density), 0f)

    private fun stroke(color: Int, widthDp: Float, dashed: Boolean = false): Paint = line.apply {
        this.color = color; strokeWidth = widthDp * density; pathEffect = if (dashed) dash else null
    }

    override fun onDraw(canvas: Canvas) {
        val side = min(width, height).toFloat()
        val ox = (width - side) / 2f
        val oy = (height - side) / 2f
        fun x(v: Float) = ox + v * side
        fun y(v: Float) = oy + v * side
        fun path(points: List<Pt>, close: Boolean) = Path().apply {
            points.forEachIndexed { i, p -> if (i == 0) moveTo(x(p.x), y(p.y)) else lineTo(x(p.x), y(p.y)) }
            if (close) close()
        }

        // The wall, and the floor of this room in front of it.
        canvas.drawColor(palette.wall)
        val floorY = y(DoorPicture.FLOOR_Y)
        canvas.drawRect(0f, floorY, width.toFloat(), height.toFloat(), fill.apply { color = palette.floor })
        canvas.drawLine(0f, floorY, width.toFloat(), floorY, stroke(palette.floorLine, 1.2f))

        val doorway = shapes.filterIsInstance<DoorShape.Doorway>().firstOrNull()
        for (s in shapes) if (s is DoorShape.Doorway) {
            // The next room through the doorway, its floor running away.
            canvas.drawRect(x(s.x0), y(s.top), x(s.x1), y(s.floor), fill.apply { color = palette.beyond })
            val far = y(s.floor - (s.floor - s.top) * 0.2f)
            canvas.drawRect(x(s.x0), far, x(s.x1), y(s.floor), fill.apply { color = palette.beyondFloor })
            // The casing: three sides, open at the floor.
            val casing = Path().apply {
                moveTo(x(s.x0), y(s.floor)); lineTo(x(s.x0), y(s.top)); lineTo(x(s.x1), y(s.top)); lineTo(x(s.x1), y(s.floor))
            }
            // Beyond the wall: what swings out of the room is seen only through the doorway.
            canvas.save()
            canvas.clipRect(x(s.x0), y(s.top), x(s.x1), y(s.floor))
            for (b in shapes) when {
                b is DoorShape.Swing && b.beyond -> canvas.drawPath(path(b.points, false), stroke(palette.leaf, 1.8f, dashed = true))
                b is DoorShape.Leaf && b.beyond && b.ghost -> canvas.drawPath(path(b.corners, true), stroke(palette.leaf, 1.6f, dashed = true))
                b is DoorShape.Leaf && b.beyond -> drawLeaf(canvas, b, ::x, ::y, ::path)
                else -> Unit
            }
            canvas.restore()
            canvas.drawPath(casing, stroke(palette.casing, 3.2f).apply { strokeCap = Paint.Cap.BUTT; strokeJoin = Paint.Join.MITER })
        }
        // In the room: what swings toward the viewer, over the casing and the floor.
        for (s in shapes) if (s is DoorShape.Swing && (!s.beyond || doorway == null)) canvas.drawPath(path(s.points, false), stroke(palette.leaf, 1.8f, dashed = true))
        for (s in shapes) if (s is DoorShape.Leaf && s.ghost && (!s.beyond || doorway == null)) canvas.drawPath(path(s.corners, true), stroke(palette.leaf, 1.6f, dashed = true))
        for (s in shapes) if (s is DoorShape.Rail) {
            canvas.drawLine(x(s.x0), y(s.y), x(s.x1), y(s.y), stroke(palette.casing, 3f))
        }
        for (s in shapes) if (s is DoorShape.Leaf && !s.ghost && (!s.beyond || doorway == null)) drawLeaf(canvas, s, ::x, ::y, ::path)
        for (s in shapes) if (s is DoorShape.Arrow) {
            val dir = if (s.x1 > s.x0) 1 else -1
            val head = 0.045f * side
            val p = Path().apply {
                moveTo(x(s.x0), y(s.y)); lineTo(x(s.x1), y(s.y))
                moveTo(x(s.x1) - dir * head, y(s.y) - head * 0.8f); lineTo(x(s.x1), y(s.y)); lineTo(x(s.x1) - dir * head, y(s.y) + head * 0.8f)
            }
            canvas.drawPath(p, stroke(palette.mark, 2.4f))
        }
    }

    private fun drawLeaf(
        canvas: Canvas, s: DoorShape.Leaf,
        x: (Float) -> Float, y: (Float) -> Float, path: (List<Pt>, Boolean) -> Path,
    ) {
        val c = s.corners
        canvas.drawPath(path(c, true), fill.apply { color = palette.leaf })
        // Two raised panels, placed bilinearly so they follow the leaf's perspective.
        fun at(u: Float, v: Float): Pt {
            val top = Pt(c[0].x + (c[1].x - c[0].x) * u, c[0].y + (c[1].y - c[0].y) * u)
            val bottom = Pt(c[3].x + (c[2].x - c[3].x) * u, c[3].y + (c[2].y - c[3].y) * u)
            return Pt(top.x + (bottom.x - top.x) * v, top.y + (bottom.y - top.y) * v)
        }
        val (u0, u1) = 0.2f to 0.8f
        for ((v0, v1) in listOf(0.08f to 0.44f, 0.56f to 0.92f)) {
            val panel = path(listOf(at(u0, v0), at(u1, v0), at(u1, v1), at(u0, v1)), true)
            canvas.drawPath(panel, fill.apply { color = palette.leafPanel })
        }
        canvas.drawPath(path(c, true), stroke(palette.leafEdge, 1.4f))
        val h = s.handle ?: return
        val hx = x(h.x)
        val hy = y(h.y)
        if (s.pull) {
            // An upright pull on a sliding panel.
            canvas.drawLine(hx, hy - 7f * density, hx, hy + 7f * density, stroke(palette.handle, 3f))
        } else {
            // A lever pointing back toward the hinge side.
            val towardHinge = if (c[0].x < c[1].x) -1f else 1f
            canvas.drawCircle(hx, hy, 2.6f * density, fill.apply { color = palette.handle })
            canvas.drawLine(hx, hy, hx + towardHinge * 6.5f * density, hy, stroke(palette.handle, 2.6f))
        }
    }
}
