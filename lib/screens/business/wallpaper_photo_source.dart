import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:image_picker/image_picker.dart';

/// Opens the document scanner; a seam so tests need no platform channel.
typedef WallpaperScanner = Future<ScanResult?> Function(ScannerSource source);

/// The plain picker used when the scanner cannot run.
typedef WallpaperFallbackPicker = Future<XFile?> Function(ImageSource source);

Future<ScanResult?> _scan(ScannerSource source) => CunningDocumentScanner.scanDocuments(
      noOfPages: 1,
      scannerSource: source,
      // Crop only: no grayscale/enhance filters and no ML "clean" brush, which
      // could recolour or paint over the pattern of a product for sale.
      androidScannerMode: AndroidScannerMode.base,
      iosScannerOptions: IosScannerOptions(
        imageFormat: IosImageFormat.jpg,
        jpgCompressionQuality: 0.9,
        defaultFilter: IosDocumentFilter.original,
        showFilterBar: false,
      ),
    );

Future<XFile?> _pick(ImageSource source) =>
    ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 88);

/// A wallpaper photo that is already flat and front-on: the document scanner
/// finds the sheet's edges (camera) or lets the seller drag its four corners
/// (gallery) and straightens it. Null when the seller cancels. If the scanner
/// cannot run at all (no camera, simulator, a plugin error) the plain picker
/// is used, so adding a wallpaper never gets stuck.
Future<XFile?> scanOrPickWallpaper(
  ImageSource source, {
  WallpaperScanner scan = _scan,
  WallpaperFallbackPicker pick = _pick,
}) async {
  final ScanResult? result;
  try {
    result = await scan(source == ImageSource.camera ? ScannerSource.camera : ScannerSource.gallery);
  } catch (_) {
    return pick(source);
  }
  if (result == null || result.images.isEmpty) return null;
  return XFile(result.images.first);
}
