import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/new_project/room_templates.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/repositories/apartment_repository.dart';

class _FakeRepo implements ApartmentRepository {
  _FakeRepo(this.existing);
  final List<Apartment> existing;
  final created = <String>[];
  final rooms = <(String, RoomCreate)>[];

  @override
  Future<List<Apartment>> listApartments() async => existing;

  @override
  Future<Apartment> createApartment({
    required String name,
    String? address,
    String? developer,
  }) async {
    created.add(name);
    return Apartment(
      id: 'apt-new',
      userId: 'u',
      name: name,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<RoomOut> createRoom(String apartmentId, RoomCreate body) async {
    rooms.add((apartmentId, body));
    return RoomOut(
      id: 'room-${rooms.length}',
      apartmentId: apartmentId,
      name: body.name,
      updatedAt: DateTime(2026),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Apartment _apt(String name) =>
    Apartment(id: name, userId: 'u', name: name, createdAt: DateTime(2026));

void main() {
  test('makes one project and every room of the template in it', () async {
    final repo = _FakeRepo([_apt('2 xonali kvartira')]);
    final t = kApartmentTemplates[1];
    final result = await createApartmentFromTemplate(
      repo,
      t,
      name: '2 xonali kvartira',
      roomName: (type) => 'N:$type',
    );
    // Numbered like any project whose name is taken (PR #78).
    expect(repo.created, ['2 xonali kvartira 2']);
    expect(result.apartmentId, 'apt-new');
    expect(repo.rooms.length, t.rooms.length);
    expect(repo.rooms.every((r) => r.$1 == 'apt-new'), isTrue);
    expect(
      repo.rooms.map((r) => r.$2.roomType),
      t.rooms.map((r) => r.type),
    );
    expect(repo.rooms.first.$2.name, 'N:${t.rooms.first.type}');
    expect(result.roomIds, [
      for (var i = 1; i <= t.rooms.length; i++) 'room-$i',
    ]);
  });

  test('two rooms of one type get numbered names', () async {
    final repo = _FakeRepo(const []);
    const t = ApartmentTemplate(id: 't', bedrooms: 2, rooms: [
      TemplateRoom('yotoqxona', length: 4, width: 3),
      TemplateRoom('yotoqxona', length: 3, width: 3),
      TemplateRoom('oshxona', length: 3, width: 3),
    ]);
    await createApartmentFromTemplate(repo, t,
        name: 'X', roomName: (type) => type);
    expect(repo.rooms.map((r) => r.$2.name),
        ['yotoqxona', 'yotoqxona 2', 'oshxona']);
  });
}
