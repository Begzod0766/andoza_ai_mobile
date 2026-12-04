import '../../models/api/api.dart';
import '../../models/room_plan.dart';
import '../../repositories/apartment_repository.dart';
import '../../utils/project_name.dart';
import '../../utils/room_geometry_mapper.dart';

/// The ceiling every template room starts at: a usual new-build height. The
/// user changes it afterwards; screens say the template is approximate.
const double kTemplateCeilingM = 2.7;

/// One room of a template: its backend type and walls A/C ([length]) by B/D
/// ([width]), in metres.
class TemplateRoom {
  const TemplateRoom(this.type, {required this.length, required this.width});

  final String type;
  final double length;
  final double width;

  double get floorAreaM2 => length * width;
}

/// A whole bare flat («korobka») made in one tap: its living rooms plus a
/// kitchen and a bathroom. The sizes are approximate, not any developer's
/// real layout — the hallway is not a backend room type and is left out.
class ApartmentTemplate {
  const ApartmentTemplate({
    required this.id,
    required this.bedrooms,
    required this.rooms,
  });

  final String id;

  /// «N xonali»: the number of living rooms (kitchen and bathroom not counted).
  final int bedrooms;
  final List<TemplateRoom> rooms;

  double get floorAreaM2 =>
      rooms.fold<double>(0, (sum, r) => sum + r.floorAreaM2);
}

const kApartmentTemplates = <ApartmentTemplate>[
  ApartmentTemplate(id: 'flat1', bedrooms: 1, rooms: [
    TemplateRoom('mehmonxona', length: 5.0, width: 4.0),
    TemplateRoom('oshxona', length: 3.5, width: 3.0),
    TemplateRoom('hammom', length: 2.5, width: 2.0),
  ]),
  ApartmentTemplate(id: 'flat2', bedrooms: 2, rooms: [
    TemplateRoom('mehmonxona', length: 5.0, width: 4.0),
    TemplateRoom('yotoqxona', length: 4.0, width: 3.5),
    TemplateRoom('oshxona', length: 3.5, width: 3.0),
    TemplateRoom('hammom', length: 2.5, width: 2.0),
  ]),
  ApartmentTemplate(id: 'flat3', bedrooms: 3, rooms: [
    TemplateRoom('mehmonxona', length: 5.5, width: 4.0),
    TemplateRoom('yotoqxona', length: 4.0, width: 3.5),
    TemplateRoom('bolalar', length: 3.5, width: 3.0),
    TemplateRoom('oshxona', length: 3.5, width: 3.0),
    TemplateRoom('hammom', length: 2.5, width: 2.0),
  ]),
];

/// The body that creates [room]: the same plain 4-wall A–D box the wizard
/// sends ([roomToRoomCreate]), with the room's type.
RoomCreate templateRoomCreate(TemplateRoom room, {required String name}) {
  final plan = RoomPlan.rectangle(
    width: room.width,
    length: room.length,
    ceilingHeightM: kTemplateCeilingM,
    source: RoomSource.wizard,
    name: name,
    roomType: room.type,
  );
  return roomToRoomCreate(plan.toLegacyRoom())
      .copyWith(name: name, roomType: room.type);
}

/// Creates a project named [name] (numbered when the user already has one,
/// like every new project) and every room of [template] in it, one
/// `POST /apartments/{id}/rooms` each. [roomName] names a room by its type;
/// a second room of one type is numbered («Yotoqxona 2»).
Future<({String apartmentId, List<String> roomIds})>
    createApartmentFromTemplate(
  ApartmentRepository repo,
  ApartmentTemplate template, {
  required String name,
  required String Function(String type) roomName,
}) async {
  final existing = await repo.listApartments();
  final apartment = await repo.createApartment(
    name: uniqueProjectName(name, existing.map((a) => a.name)),
  );
  final names = <String>[];
  final roomIds = <String>[];
  for (final room in template.rooms) {
    final n = uniqueProjectName(roomName(room.type), names);
    names.add(n);
    final created = await repo.createRoom(
      apartment.id,
      templateRoomCreate(room, name: n),
    );
    roomIds.add(created.id);
  }
  return (apartmentId: apartment.id, roomIds: roomIds);
}
