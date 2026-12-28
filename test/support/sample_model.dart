import 'dart:typed_data';

Uint8List sampleModel({
  int? length,
  String json = '{"asset":{"version":"2.0"},"meshes":[{"primitives":[{"attributes":{"POSITION":0}}]}]}',
}) {
  final content = json.padRight((json.length + 3) ~/ 4 * 4);
  final end = 20 + content.length;
  final b = Uint8List(length ?? end);
  final h = ByteData.sublistView(b);
  final words = [0x46546c67, 2, b.length, content.length, 0x4e4f534a];
  for (final (i, n) in words.indexed) {
    h.setUint32(i * 4, n, Endian.little);
  }
  b.setAll(20, content.codeUnits);
  if (b.length >= end + 8) {
    h.setUint32(end, b.length - end - 8, Endian.little);
    h.setUint32(end + 4, 0x004e4942, Endian.little);
  }
  return b;
}
