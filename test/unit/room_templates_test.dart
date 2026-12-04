import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/new_project/room_templates.dart';
import 'package:tamir_uy_mobile_flutter/utils/room_type_size.dart';

void main() {
  test('flat templates are 1, 2 and 3 rooms, each a known room type', () {
    expect(kApartmentTemplates.map((t) => t.bedrooms), [1, 2, 3]);
    for (final t in kApartmentTemplates) {
      for (final r in t.rooms) {
        expect(kRoomTypes, contains(r.type), reason: '${t.id}: ${r.type}');
        expect(r.length, greaterThan(0));
        expect(r.width, greaterThan(0));
      }
      // Every flat has a kitchen and a bathroom.
      expect(t.rooms.map((r) => r.type), containsAll(['oshxona', 'hammom']));
    }
  });

  test('a bigger flat has more rooms and more floor area', () {
    for (var i = 1; i < kApartmentTemplates.length; i++) {
      final a = kApartmentTemplates[i - 1], b = kApartmentTemplates[i];
      expect(b.rooms.length, greaterThan(a.rooms.length));
      expect(b.floorAreaM2, greaterThan(a.floorAreaM2));
    }
  });

  test('floor area is the sum of the rooms', () {
    final t = kApartmentTemplates.first;
    expect(
      t.floorAreaM2,
      closeTo(t.rooms.fold<double>(0, (s, r) => s + r.length * r.width), 1e-9),
    );
  });

  test('a template room becomes a typed 4-wall RoomCreate at 2.7 m', () {
    const room = TemplateRoom('yotoqxona', length: 4.0, width: 3.5);
    final body = templateRoomCreate(room, name: 'Yotoqxona');
    expect(body.name, 'Yotoqxona');
    expect(body.roomType, 'yotoqxona');
    expect(body.ceilingH, kTemplateCeilingM);
    expect(kTemplateCeilingM, 2.7);
    final walls = body.geometry.walls;
    expect(walls.map((w) => w.id), ['A', 'B', 'C', 'D']);
    expect(walls.map((w) => w.length), [4.0, 3.5, 4.0, 3.5]);
    expect(walls.every((w) => w.elements.isEmpty), isTrue);
  });
}
