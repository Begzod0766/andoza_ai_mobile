import 'dart:convert';
import 'dart:typed_data';

const maxModelBytes = 50 * 1024 * 1024;

typedef ModelSize = ({double width, double depth, double height});

String formatModelCm(double cm) => cm.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0{1,2}$'), '');

double? parseModelCm(String input, {bool height = false}) {
  final s = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^(?:\d+|\d*\.\d{1,2})$').hasMatch(s)) return null;
  final value = double.tryParse(s);
  return value != null && value >= 0.01 && value <= (height ? 1000 : 2000) ? value : null;
}

ModelSize? modelSize(String width, String depth, String height) {
  final w = parseModelCm(width);
  final d = parseModelCm(depth);
  final h = parseModelCm(height, height: true);
  return w == null || d == null || h == null ? null : (width: w, depth: d, height: h);
}

// Match the server's GLB 2.0 header, JSON and mesh checks before uploading.
bool validSellerGlb(Uint8List bytes) {
  if (bytes.length < 24 || bytes.length > maxModelBytes || bytes.length % 4 != 0) return false;
  final header = ByteData.sublistView(bytes);
  final size = header.getUint32(12, Endian.little);
  if (header.getUint32(0, Endian.little) != 0x46546c67 ||
      header.getUint32(4, Endian.little) != 2 ||
      header.getUint32(8, Endian.little) != bytes.length ||
      size % 4 != 0 ||
      size > bytes.length - 20 ||
      header.getUint32(16, Endian.little) != 0x4e4f534a) {
    return false;
  }
  try {
    final doc = jsonDecode(utf8.decode(Uint8List.sublistView(bytes, 20, 20 + size)));
    if (doc is! Map || doc['asset'] is! Map || doc['asset']['version'] != '2.0') return false;
    final meshes = doc['meshes'];
    return meshes is List &&
        meshes.any((m) => m is Map && m['primitives'] is List && (m['primitives'] as List).isNotEmpty);
  } on FormatException {
    return false;
  }
}

class ModelTooLarge implements Exception {
  const ModelTooLarge();
}

class UnsupportedModelCategory implements Exception {
  const UnsupportedModelCategory();
}

const extraFurnitureTypes = ['gilam', 'parda', 'maishiy_texnika', 'dekor'];

const furnitureTypes = [
  'oshxona',
  'karavot',
  'divan',
  'stol',
  'stul',
  'shkaf',
  'bolalar',
  'ofis',
  'hammom',
  'lampa',
  'eshik',
  ...extraFurnitureTypes,
  'boshqa',
];
