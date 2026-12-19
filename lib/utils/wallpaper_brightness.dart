/// The seller's «Yorqinlik» slider for a wallpaper photo (backend: the
/// `brightness` field of POST/PATCH `/seller/wallpapers`, andoza_ai#604).
///
/// A phone in a shop photographs a white wallpaper as grey; the seller, who
/// holds the real roll, sets how bright it really is. The server applies the
/// exact curve to the picture; the preview here only approximates it.
library;

const double kBrightnessMin = 0.6;
const double kBrightnessMax = 1.8;
const double kBrightnessStep = 0.05;

/// Inside 0.6–1.8, on the 0.05 step the web form uses.
double snapBrightness(double v) {
  final clamped = v.clamp(kBrightnessMin, kBrightnessMax).toDouble();
  final steps = ((clamped - kBrightnessMin) / kBrightnessStep).round();
  return double.parse((kBrightnessMin + steps * kBrightnessStep).toStringAsFixed(2));
}

/// The multipart value the backend reads.
String brightnessField(double v) => snapBrightness(v).toStringAsFixed(2);

/// «160%» — what the slider shows.
String brightnessPercent(double v) => '${(snapBrightness(v) * 100).round()}%';

/// A [ColorFilter.matrix] that scales R, G and B by [v]. Exact for v ≤ 1; above
/// 1 the server rolls the highlights off softly while this clips them, so the
/// lightest parts of the preview look a little whiter than the saved picture.
List<double> brightnessPreviewMatrix(double v) => <double>[
      v, 0, 0, 0, 0, //
      0, v, 0, 0, 0, //
      0, 0, v, 0, 0, //
      0, 0, 0, 1, 0, //
    ];

/// Same value, within float noise.
bool sameBrightness(double a, double b) => (a - b).abs() < 0.001;
