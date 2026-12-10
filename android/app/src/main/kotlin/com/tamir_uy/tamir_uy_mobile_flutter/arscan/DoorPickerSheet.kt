package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import android.app.Dialog
import android.content.Context
import android.content.res.ColorStateList
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.view.Window
import android.view.WindowManager
import android.widget.GridLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/** One card of the picker: a picture and its label. */
data class PickerCard(val label: String, val strokes: List<DoorStroke>)

/**
 * The door type and door orientation pickers: a sheet at the bottom of the AR
 * screen with a grid of picture cards (each well over 48dp), replacing the old
 * text-only AlertDialog lists. The views are built by [content] so a test can
 * render and tap them without a Dialog.
 */
object DoorPickerSheet {

    private val ink = Color.rgb(28, 27, 46)
    private val muted = Color.rgb(102, 100, 128)

    /** The door type cards, in [DoorKind] order. */
    fun kindCards(s: (String) -> String): List<PickerCard> =
        DoorKind.values().map { PickerCard(s(it.key), DoorPicture.forKind(it)) }

    /** The orientation cards for [kind], in [DoorKind.orientations] order. */
    fun orientationCards(kind: DoorKind, s: (String) -> String): List<PickerCard> =
        kind.orientations.map { PickerCard(s(it.key), DoorPicture.of(kind, it)) }

    /** Shows the sheet; [onPick] gets the tapped card's index, [onCancel] runs on back or a tap outside. */
    fun show(context: Context, title: String, hint: String, cards: List<PickerCard>, onPick: (Int) -> Unit, onCancel: () -> Unit): Dialog {
        val dialog = Dialog(context)
        dialog.requestWindowFeature(Window.FEATURE_NO_TITLE)
        dialog.setContentView(content(context, title, hint, cards) { i ->
            dialog.setOnCancelListener(null)
            dialog.dismiss()
            onPick(i)
        })
        dialog.setOnCancelListener { onCancel() }
        dialog.window?.apply {
            setBackgroundDrawable(ColorDrawable(Color.TRANSPARENT))
            setGravity(Gravity.BOTTOM)
            setLayout(WindowManager.LayoutParams.MATCH_PARENT, WindowManager.LayoutParams.WRAP_CONTENT)
            setDimAmount(0.45f)
        }
        dialog.show()
        return dialog
    }

    /** The sheet's views: a handle, [title], [hint] and a two-column grid of [cards]. */
    fun content(context: Context, title: String, hint: String, cards: List<PickerCard>, onPick: (Int) -> Unit): View {
        val d = context.resources.displayMetrics.density
        fun dp(v: Int) = (v * d).toInt()

        val column = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(16), dp(10), dp(16), dp(20))
            background = GradientDrawable().apply {
                setColor(Color.WHITE)
                val r = dp(24).toFloat()
                cornerRadii = floatArrayOf(r, r, r, r, 0f, 0f, 0f, 0f)
            }
        }
        column.addView(View(context).apply {
            background = GradientDrawable().apply { setColor(Color.rgb(210, 208, 222)); cornerRadius = dp(2).toFloat() }
        }, LinearLayout.LayoutParams(dp(40), dp(4)).apply { gravity = Gravity.CENTER_HORIZONTAL; bottomMargin = dp(14) })
        column.addView(TextView(context).apply {
            text = title; textSize = 20f; setTextColor(ink); typeface = Typeface.DEFAULT_BOLD
        })
        column.addView(TextView(context).apply {
            text = hint; textSize = 13f; setTextColor(muted)
        }, LinearLayout.LayoutParams(-1, -2).apply { topMargin = dp(2); bottomMargin = dp(12) })

        val grid = GridLayout(context).apply { columnCount = 2 }
        cards.forEachIndexed { i, card ->
            grid.addView(card(context, card) { onPick(i) }, GridLayout.LayoutParams(
                GridLayout.spec(GridLayout.UNDEFINED), GridLayout.spec(GridLayout.UNDEFINED, 1f),
            ).apply {
                width = 0
                setMargins(dp(5), dp(5), dp(5), dp(5))
            })
        }
        column.addView(grid, LinearLayout.LayoutParams(-1, -2))

        return ScrollView(context).apply {
            isFillViewport = true
            addView(column, ViewGroup.LayoutParams(-1, -2))
        }
    }

    private fun card(context: Context, card: PickerCard, onTap: () -> Unit): View {
        val d = context.resources.displayMetrics.density
        fun dp(v: Int) = (v * d).toInt()
        val shape = GradientDrawable().apply {
            setColor(Color.rgb(246, 245, 252)); cornerRadius = dp(16).toFloat(); setStroke(dp(1), Color.rgb(222, 220, 238))
        }
        return LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            minimumHeight = dp(132)
            setPadding(dp(8), dp(8), dp(8), dp(10))
            background = RippleDrawable(ColorStateList.valueOf(Color.argb(40, 64, 56, 160)), shape, null)
            isClickable = true
            isFocusable = true
            contentDescription = card.label
            setOnClickListener { onTap() }
            addView(DoorPictureView(context).apply {
                strokes = card.strokes
                importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
                background = GradientDrawable().apply { setColor(Color.WHITE); cornerRadius = dp(10).toFloat() }
                clipToOutline = true
            }, LinearLayout.LayoutParams(-1, dp(84)))
            addView(TextView(context).apply {
                text = card.label; textSize = 15f; setTextColor(ink); gravity = Gravity.CENTER
                minLines = 2; maxLines = 3
                importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
            }, LinearLayout.LayoutParams(-1, -2).apply { topMargin = dp(6) })
        }
    }
}
