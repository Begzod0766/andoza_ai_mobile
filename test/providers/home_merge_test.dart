import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/design_selection_model.dart';
import 'package:tamir_uy_mobile_flutter/models/project_item.dart';
import 'package:tamir_uy_mobile_flutter/models/studio_stage.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/projects_provider.dart';

RoomOut _room(String id, DateTime updatedAt) => RoomOut(
      id: id,
      apartmentId: 'apt',
      name: 'Xona',
      updatedAt: updatedAt,
    );

Apartment _apartment({
  required String id,
  String name = 'Apartment',
  String? address,
  int renovationStage = 1,
  List<RoomOut> rooms = const [],
}) =>
    Apartment(
      id: id,
      userId: 'user-1',
      name: name,
      address: address,
      createdAt: DateTime(2026, 1, 1),
      renovationStage: renovationStage,
      rooms: rooms,
    );

ProjectItem _localProject(String id, {String name = 'Local'}) => ProjectItem(
      id: id,
      name: name,
      location: '',
      roomCount: 0,
      createdAt: DateTime(2026, 2, 2),
    );

/// Builds a container with [apartmentsProvider] overridden by a fixed server
/// list, resolves it, then optionally seeds local optimistic projects.
Future<ProviderContainer> _container(
  List<Apartment> serverApartments, {
  List<ProjectItem> localProjects = const [],
}) async {
  final container = ProviderContainer(
    overrides: [
      apartmentsProvider.overrideWith((ref) async => serverApartments),
    ],
  );
  addTearDown(container.dispose);
  await container.read(apartmentsProvider.future);
  for (final p in localProjects) {
    container.read(homeStateProvider.notifier).addProject(p);
  }
  return container;
}

void main() {
  group('projectsProvider — server/local merge', () {
    test('maps a server apartment to a ProjectItem', () async {
      final container = await _container([
        _apartment(
          id: 'srv-1',
          name: 'Yangi kvartira',
          address: 'Chilonzor 12',
          renovationStage: 3,
          rooms: [
            _room('room-old', DateTime(2026, 1, 1)),
            _room('room-new', DateTime(2026, 5, 1)),
          ],
        ),
      ]);
      final projects = container.read(projectsProvider).requireValue;
      final p = projects.single;
      expect(p.id, 'srv-1');
      expect(p.name, 'Yangi kvartira');
      expect(p.location, 'Chilonzor 12');
      expect(p.roomCount, 2);
      // 1-based server stage 3 → 0-based RenovationStage index 2.
      expect(p.renovationStage, RenovationStage.values[2]);
      // Resume the most-recently-edited room in the Studio.
      expect(p.studioRoomId, 'room-new');
    });

    test('K3: the card follows the Studio stages of the room it opens',
        () async {
      final container = await _container([
        _apartment(id: 'wet', renovationStage: 10, rooms: [
          RoomOut(id: 'r-old', apartmentId: 'wet', name: 'Yotoqxona', roomType: 'yotoqxona', updatedAt: DateTime(2026, 1, 1)),
          // Most recently edited → «Davom etish» opens it → 10 stages.
          RoomOut(id: 'r-new', apartmentId: 'wet', name: 'Hammom', roomType: 'hammom', updatedAt: DateTime(2026, 5, 1)),
        ]),
        _apartment(id: 'wet9', renovationStage: 9, rooms: [
          RoomOut(id: 'r9', apartmentId: 'wet9', name: 'Oshxona', roomType: 'oshxona', updatedAt: DateTime(2026)),
        ]),
        _apartment(id: 'dry', renovationStage: 9, rooms: [
          RoomOut(id: 'r1', apartmentId: 'dry', name: 'Mehmonxona', updatedAt: DateTime(2026)),
        ]),
        // No room yet: an ordinary 8-stage list.
        _apartment(id: 'empty', renovationStage: 2),
      ]);
      final byId = {
        for (final p in container.read(projectsProvider).requireValue) p.id: p,
      };
      expect(byId['wet']!.studioStages, hasLength(10));
      expect(byId['wet']!.studioStageNumber, 10);
      expect(byId['wet']!.isStudioFinished, isTrue);
      // 9 of 10 (Chiroq) is not finished any more.
      expect(byId['wet9']!.studioStageNumber, 9);
      expect(byId['wet9']!.isStudioFinished, isFalse);
      // A 9 on an 8-stage room clamps to the last stage, Mebel.
      expect(byId['dry']!.studioStages, hasLength(8));
      expect(byId['dry']!.studioStageNumber, 8);
      expect(byId['dry']!.isStudioFinished, isTrue);
      expect(byId['empty']!.studioStages, hasLength(8));
      expect(byId['empty']!.studioStageNumber, 2);
      expect(byId['empty']!.isStudioFinished, isFalse);
    });

    test('«Davom etish» opens the card\'s room at the card\'s stage', () async {
      final container = await _container([
        _apartment(id: 'a', renovationStage: 3, rooms: [
          RoomOut(id: 'r-a', apartmentId: 'a', name: 'Hammom', roomType: 'hammom', updatedAt: DateTime(2026)),
        ]),
        _apartment(id: 'b', renovationStage: 8, rooms: [
          RoomOut(id: 'r-b', apartmentId: 'b', name: 'Mehmonxona', updatedAt: DateTime(2026)),
        ]),
        _apartment(id: 'c', renovationStage: 1),
      ]);
      final byId = {
        for (final p in container.read(projectsProvider).requireValue) p.id: p,
      };
      // Bathroom stage 3 = Suvoq (Demontaj, Quvurlar, Suvoq).
      expect(byId['a']!.studioStage, StudioStage.suvoq);
      expect(byId['a']!.studioResumePath, '/studio/r-a?phase=suvoq');
      // The last stage opens the finished room, as the Studio does with no link.
      expect(byId['b']!.studioResumePath, '/studio/r-b');
      // No room yet: nothing to open.
      expect(byId['c']!.studioResumePath, isNull);
    });

    test('appends a local-only optimistic project after the server ones',
        () async {
      final container = await _container(
        [_apartment(id: 'srv-1', name: 'Server')],
        localProjects: [_localProject('local-1', name: 'Optimistik')],
      );
      final projects = container.read(projectsProvider).requireValue;
      expect(projects.map((p) => p.id), ['srv-1', 'local-1']);
      expect(projects.last.name, 'Optimistik');
    });

    test('dedups by id with the server winning', () async {
      final container = await _container(
        [_apartment(id: 'dup', name: 'Server copy')],
        // Same id as the server apartment → the optimistic entry drops out.
        localProjects: [_localProject('dup', name: 'Local copy')],
      );
      final projects = container.read(projectsProvider).requireValue;
      expect(projects, hasLength(1));
      expect(projects.single.name, 'Server copy');
    });

    test('an apartment with no rooms has a null studioRoomId', () async {
      final container = await _container([_apartment(id: 'srv-1')]);
      expect(container.read(projectsProvider).requireValue.single.studioRoomId,
          isNull);
    });

    test('a room with no furniture yet counts 0 models, and its area shows', () async {
      final container = await _container([
        _apartment(id: 'srv-1', rooms: [
          RoomOut(id: 'r1', apartmentId: 'srv-1', name: 'Yotoqxona', floorArea: 14.0, updatedAt: DateTime(2026)),
        ]),
      ]);
      final p = container.read(projectsProvider).requireValue.single;
      expect(p.floorArea, 14.0);
      expect(p.furnitureCount, 0);
    });

    // Prod QA 2026-12-03: a two-room flat (Hammom 7.75 m² + Oshxona 10.5 m²)
    // showed only the last-edited room's 10.5 m² on its Uy card.
    test('the card sums area and models over every room of the flat', () async {
      final container = await _container([
        _apartment(id: 'srv-1', rooms: [
          RoomOut(
            id: 'hammom', apartmentId: 'srv-1', name: 'Hammom',
            floorArea: 7.75, furnitureLayout: const [{}, {}],
            updatedAt: DateTime(2026, 1, 1),
          ),
          RoomOut(
            id: 'oshxona', apartmentId: 'srv-1', name: 'Oshxona',
            floorArea: 10.5, furnitureLayout: const [{}, {}, {}],
            updatedAt: DateTime(2026, 1, 2),
          ),
        ]),
      ]);
      final p = container.read(projectsProvider).requireValue.single;
      expect(p.floorArea, closeTo(18.25, 1e-9));
      expect(p.furnitureCount, 5);
      // Resuming still opens the most recently edited room.
      expect(p.studioRoomId, 'oshxona');
      // The smeta chip prices every room, not just the resumed one.
      expect(p.roomIds, unorderedEquals(['hammom', 'oshxona']));
    });

    test('a room not measured yet adds nothing; no measured room leaves the area unknown', () async {
      final container = await _container([
        _apartment(id: 'some', rooms: [
          RoomOut(id: 'a', apartmentId: 'some', name: 'A', floorArea: 12.0, updatedAt: DateTime(2026, 1, 1)),
          RoomOut(id: 'b', apartmentId: 'some', name: 'B', updatedAt: DateTime(2026, 1, 2)),
        ]),
        _apartment(id: 'none', rooms: [
          RoomOut(id: 'c', apartmentId: 'none', name: 'C', updatedAt: DateTime(2026, 1, 1)),
        ]),
      ]);
      final projects = container.read(projectsProvider).requireValue;
      expect(projects.firstWhere((p) => p.id == 'some').floorArea, 12.0);
      expect(projects.firstWhere((p) => p.id == 'none').floorArea, isNull);
    });
  });
}
