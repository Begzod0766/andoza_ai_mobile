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
/** The same sheet with the phone in dark theme. */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(sdk = [34], qualifiers = "w411dp-h891dp-night-xxhdpi")
class DoorPickerSheetNightTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get()
    private val uz: (String) -> String = run {
        val json = JSONObject(File("../../lib/l10n/app_uz.arb").readText())
        val f: (String) -> String = { key -> json.optString(key, key) }
        f
    }

    @Test fun darkThemeUsesTheDarkPalette() {
        assertEquals(DoorPalette.DARK, DoorPalette.of(activity))
        val width = activity.resources.displayMetrics.widthPixels
        fun render(view: View, name: String) {
            view.measure(View.MeasureSpec.makeMeasureSpec(width, View.MeasureSpec.EXACTLY), View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED))
            view.layout(0, 0, view.measuredWidth, view.measuredHeight)
            val bmp = Bitmap.createBitmap(view.width, view.height, Bitmap.Config.ARGB_8888)
            Canvas(bmp).apply { drawColor(Color.rgb(20, 20, 20)) }.also { view.draw(it) }
            // The sheet is dark, not the light one's white.
            assertTrue(bmp.getPixel(view.width / 2, view.height - 4) != Color.WHITE)
            val dir = File("../../build/door-picker-screenshots").apply { mkdirs() }
            File(dir, "$name.png").outputStream().use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) }
        }
        render(DoorPickerSheet.content(activity, uz("arScanDoorTypeTitle"), "", DoorPickerSheet.kindCards(uz)) {}, "1-eshik-turi-uz-tungi")
        render(DoorPickerSheet.content(activity, uz("arScanDoorOrientationTitle"), uz("arScanDoorPictureHint"), DoorPickerSheet.orientationCards(DoorKind.HINGED, uz)) {}, "2-hinged-qayerga-ochiladi-uz-tungi")
    }
}
