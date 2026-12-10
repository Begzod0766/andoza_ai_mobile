package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.DashPathEffect
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.view.View
import kotlin.math.min

/** Draws a [DoorPicture] (a list of [DoorStroke]) scaled into the view's square. */
class DoorPictureView(context: Context) : View(context) {

    var strokes: List<DoorStroke> = emptyList()
        set(value) { field = value; invalidate() }

    private val density = resources.displayMetrics.density
    private val ink = Color.rgb(40, 36, 92)
    private val accent = Color.rgb(64, 56, 160)

    private val roomPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.rgb(228, 226, 246); style = Paint.Style.FILL }
    private val wallPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = ink; style = Paint.Style.STROKE; strokeWidth = 6f * density; strokeCap = Paint.Cap.SQUARE
    }
    private val leafPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = accent; style = Paint.Style.STROKE; strokeWidth = 4f * density; strokeCap = Paint.Cap.ROUND
    }
    private val arcPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = accent; style = Paint.Style.STROKE; strokeWidth = 1.6f * density
    }
    private val dashedArcPaint = Paint(arcPaint).apply { pathEffect = DashPathEffect(floatArrayOf(4f * density, 4f * density), 0f) }
    private val thresholdPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = ink; style = Paint.Style.STROKE; strokeWidth = 1.6f * density
        pathEffect = DashPathEffect(floatArrayOf(5f * density, 4f * density), 0f)
    }
    private val arrowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = accent; style = Paint.Style.STROKE; strokeWidth = 2.4f * density
        strokeCap = Paint.Cap.ROUND; strokeJoin = Paint.Join.ROUND
    }

    override fun onDraw(canvas: Canvas) {
        // A little inset so a full arc (the pendulum door's) clears the edges.
        val side = min(width, height) * 0.9f
        val ox = (width - side) / 2f
        val oy = (height - side) / 2f
        fun x(v: Float) = ox + v * side
        fun y(v: Float) = oy + v * side
        // The tinted room fills the card's width below the wall.
        for (s in strokes) when (s) {
            is DoorStroke.Room -> canvas.drawRect(0f, y(s.top), width.toFloat(), height.toFloat(), roomPaint)
            else -> Unit
        }
        for (s in strokes) when (s) {
            is DoorStroke.Room -> Unit
            is DoorStroke.Wall -> canvas.drawLine(x(s.x0), y(s.y), x(s.x1), y(s.y), wallPaint)
            is DoorStroke.Threshold -> canvas.drawLine(x(s.x0), y(s.y), x(s.x1), y(s.y), thresholdPaint)
            is DoorStroke.Leaf -> canvas.drawLine(x(s.x0), y(s.y0), x(s.x1), y(s.y1), leafPaint)
            is DoorStroke.Arc -> {
                val r = s.r * side
                val box = RectF(x(s.cx) - r, y(s.cy) - r, x(s.cx) + r, y(s.cy) + r)
                canvas.drawArc(box, s.startDeg, s.sweepDeg, false, if (s.dashed) dashedArcPaint else arcPaint)
            }
            is DoorStroke.Arrow -> {
                val head = 0.05f * side * (if (s.x1 > s.x0) 1 else -1)
                val path = Path().apply {
                    moveTo(x(s.x0), y(s.y)); lineTo(x(s.x1), y(s.y))
                    moveTo(x(s.x1) - head, y(s.y) - 0.04f * side); lineTo(x(s.x1), y(s.y)); lineTo(x(s.x1) - head, y(s.y) + 0.04f * side)
                }
                canvas.drawPath(path, arrowPaint)
            }
        }
    }
}
