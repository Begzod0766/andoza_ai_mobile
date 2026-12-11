package com.tamir_uy.tamir_uy_mobile_flutter.arscan

import android.app.Activity
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.view.View
import android.view.ViewGroup
import android.widget.GridLayout
import android.widget.TextView
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import java.io.File

/**
 * The AR door picker's views, rendered on the JVM: taps, card sizes, copy from
 * the real `app_uz.arb`, and PNG screenshots in the repo's ignored `build/door-picker-screenshots/`.
 */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(sdk = [34], qualifiers = "w411dp-h891dp-xxhdpi")
class DoorPickerSheetTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get()

    /** The Flutter copy, as `ar_scan_screen.dart` passes it in [lang]. */
    private fun arb(lang: String): (String) -> String {
        val json = JSONObject(File("../../lib/l10n/app_$lang.arb").readText())
        return { key -> json.optString(key, key) }
    }
    private val uz = arb("uz")

    private fun texts(v: View): List<String> = when (v) {
        is TextView -> listOf(v.text.toString())
        is ViewGroup -> (0 until v.childCount).flatMap { texts(v.getChildAt(it)) }
        else -> emptyList()
    }

    private fun cardsOf(root: View): List<View> {
        fun find(v: View): GridLayout? = when (v) {
            is GridLayout -> v
            is ViewGroup -> (0 until v.childCount).firstNotNullOfOrNull { find(v.getChildAt(it)) }
            else -> null
        }
        val grid = find(root)!!
        return (0 until grid.childCount).map { grid.getChildAt(it) }
    }

    private fun laidOut(view: View): View {
        val width = activity.resources.displayMetrics.widthPixels
        view.measure(View.MeasureSpec.makeMeasureSpec(width, View.MeasureSpec.EXACTLY), View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED))
        view.layout(0, 0, view.measuredWidth, view.measuredHeight)
        return view
    }

    private fun screenshot(view: View, name: String) {
        val bmp = Bitmap.createBitmap(view.width, view.height, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        c.drawColor(Color.rgb(60, 60, 60)) // the dimmed camera behind the sheet
        view.draw(c)
        val dir = File("../../build/door-picker-screenshots").apply { mkdirs() }
        File(dir, "$name.png").outputStream().use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) }
    }

    @Test fun doorTypeCardsShowUzbekCopyAndTapReturnsTheKind() {
        var picked = -1
        // As ArScanActivity shows it: no caption, the pictures are enough.
        val view = laidOut(DoorPickerSheet.content(activity, uz("arScanDoorTypeTitle"), "", DoorPickerSheet.kindCards(uz)) { picked = it })
        assertEquals("title, then the card labels", listOf(uz("arScanDoorTypeTitle")) + DoorKind.values().map { uz(it.key) }, texts(view))
        val cards = cardsOf(view)
        assertEquals(DoorKind.values().size, cards.size)
        assertEquals(listOf("Eshiksiz o'tish joyi", "Bir tabaqali", "Ikki tabaqali", "Surma", "Ikki tabaqali surma"), cards.map { it.contentDescription })
        val minPx = 48 * activity.resources.displayMetrics.density
        cards.forEach { assertTrue("card ${it.contentDescription} is ${it.height}px", it.height >= minPx && it.width >= minPx) }
        cards[DoorKind.SLIDING.ordinal].performClick()
        assertEquals(DoorKind.SLIDING.ordinal, picked)
        screenshot(view, "1-eshik-turi-uz")
    }

    @Test fun orientationCardsForEachKindWithChoices() {
        for (kind in DoorKind.values().filter { it.orientations.isNotEmpty() }) {
            var picked = -1
            val view = laidOut(DoorPickerSheet.content(activity, uz("arScanDoorOrientationTitle"), uz("arScanDoorPictureHint"), DoorPickerSheet.orientationCards(kind, uz)) { picked = it })
            val cards = cardsOf(view)
            assertEquals(kind.orientations.map { uz(it.key) }, cards.map { it.contentDescription })
            cards.last().performClick()
            assertEquals(kind.orientations.size - 1, picked)
            assertTrue(uz("arScanDoorPictureHint") in texts(view))
            screenshot(view, "2-${kind.wire}-qayerga-ochiladi-uz")
        }
    }

    @Test fun doorTypeSheetInRussianAndEnglish() {
        for (lang in listOf("ru", "en")) {
            val s = arb(lang)
            val view = laidOut(DoorPickerSheet.content(activity, s("arScanDoorTypeTitle"), "", DoorPickerSheet.kindCards(s)) {})
            assertEquals(DoorKind.values().map { s(it.key) }, cardsOf(view).map { it.contentDescription })
            screenshot(view, "1-eshik-turi-$lang")
        }
    }

    @Test fun everyCopyKeyTheSheetUsesIsInTheArb() {
        val keys = DoorKind.values().map { it.key } + DoorOrientation.values().map { it.key } +
            listOf("arScanDoorTypeTitle", "arScanDoorOrientationTitle", "arScanDoorPictureHint")
        keys.forEach { assertTrue("$it missing from app_uz.arb", uz(it) != it) }
    }
}
