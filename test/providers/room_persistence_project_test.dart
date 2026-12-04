import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/project_item.dart';
import 'package:tamir_uy_mobile_flutter/models/room_model.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/locale_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/projects_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_persistence_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/apartment_repository.dart';

/// Which project does a newly saved room land in?
/// - started from "Yangi loyiha" (wizard / drawing) → a project of its own;
/// - anything else (e.g. a LiDAR rescan) → the newest existing project, so
///   several scans of the same room stay together and none is overwritten.
class _FakeApartments implements ApartmentRepository {
  final created = <String>[];
  final names = <String>[];
  List<String> existing = const ['Eski'];
  final roomsIn = <String>[];
  final bodies = <RoomCreate>[];
  bool failNextRoom = false;

  @override
  Future<List<Apartment>> listApartments() async => [
    for (final (i, name) in existing.indexed)
      Apartment(
        id: i == 0 ? 'newest' : 'apt-old-$i',
        userId: 'u',
        name: name,
        createdAt: DateTime(2026),
      ),
  ];

  @override
  Future<Apartment> createApartment({
    required String name,
    String? address,
    String? developer,
  }) async {
    final id = 'apt-${created.length + 1}';
    created.add(id);
    names.add(name);
    return Apartment(
      id: id,
      userId: 'u',
      name: name,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<RoomOut> createRoom(String apartmentId, RoomCreate body) async {
    if (failNextRoom) {
      failNextRoom = false;
      throw Exception('offline');
    }
    roomsIn.add(apartmentId);
    bodies.add(body);
    return RoomOut(
      id: 'room-${roomsIn.length}',
      apartmentId: apartmentId,
      name: body.name,
      updatedAt: DateTime(2026),
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnimplementedError('${i.memberName}');
}

class _FixedLocale extends LocaleNotifier {
  _FixedLocale(this.locale);
  final Locale locale;
  @override
  Locale build() => locale;
}

const _body = RoomCreate(
  name: 'Xona',
  ceilingH: 2.8,
  geometry: RoomGeometryCreate(walls: []),
);

void main() {
  late _FakeApartments repo;
  late ProviderContainer c;
  var n = 0;

  void newLocalRoom() => c
      .read(activeRoomProvider.notifier)
      .setLocal(
        Room(
          id: 'local-${++n}',
          name: 'Xona',
          dimensions: const RoomDimensions(width: 3, height: 2.8, length: 4),
          createdAt: DateTime(2026),
        ),
      );

  setUp(() {
    repo = _FakeApartments();
    c = ProviderContainer(
      overrides: [apartmentRepositoryProvider.overrideWithValue(repo)],
    );
  });
  tearDown(() => c.dispose());

  test('a room started from "Yangi loyiha" gets its own new project', () async {
    c.read(roomPersistenceProvider.notifier).startNewProject();
    newLocalRoom();
    await c
        .read(roomPersistenceProvider.notifier)
        .ensurePersisted(override: _body);
    expect(repo.created, ['apt-1']);
    expect(repo.roomsIn, ['apt-1']);
  });

  test('rescans join the newest project, each as its own room', () async {
    final p = c.read(roomPersistenceProvider.notifier)
      ..continueCurrentProject();
    newLocalRoom();
    await p.ensurePersisted(override: _body);
    newLocalRoom();
    await p.ensurePersisted(override: _body);
    expect(repo.created, isEmpty);
    expect(repo.roomsIn, ['newest', 'newest']);
  });

  test(
    'a retry after a failed save reuses the project it already made',
    () async {
      final p = c.read(roomPersistenceProvider.notifier)..startNewProject();
      newLocalRoom();
      repo.failNextRoom = true;
      await p.ensurePersisted(override: _body);
      expect(c.read(roomPersistenceProvider).hasError, isTrue);
      await p.ensurePersisted(override: _body);
      expect(repo.created, ['apt-1']);
      expect(repo.roomsIn, ['apt-1']);
    },
  );

  test('the "new project" wish is used once, then rooms join that newest project again', () async {
    final p = c.read(roomPersistenceProvider.notifier)..startNewProject();
    newLocalRoom();
    await p.ensurePersisted(override: _body);
    newLocalRoom();
    await p.ensurePersisted(override: _body);
    expect(repo.created, ['apt-1']);
    expect(repo.roomsIn, ['apt-1', 'newest']);
  });

  test('the picked room type of the plan is sent with the room', () async {
    final p = c.read(roomPersistenceProvider.notifier)..startNewProject();
    c
        .read(activeRoomPlanProvider.notifier)
        .setPlan(
          RoomPlan.rectangle(
            width: 2.0,
            length: 2.5,
            ceilingHeightM: 2.7,
            source: RoomSource.wizard,
            roomType: 'hammom',
          ),
          legacyRoomId: 'local-typed',
        );
    await p.ensurePersisted();
    expect(repo.bodies.single.roomType, 'hammom');
    expect(repo.bodies.single.toJson()['room_type'], 'hammom');
  });

  test('no type picked: room_type is not sent', () async {
    final p = c.read(roomPersistenceProvider.notifier)..startNewProject();
    c
        .read(activeRoomPlanProvider.notifier)
        .setPlan(
          RoomPlan.rectangle(
            width: 3.2,
            length: 4.5,
            ceilingHeightM: 2.8,
            source: RoomSource.wizard,
          ),
          legacyRoomId: 'local-untyped',
        );
    await p.ensurePersisted();
    expect(repo.bodies.single.toJson().containsKey('room_type'), isFalse);
  });

  // QA 2026-11-23: after the wizard, Home's card read «—» for area, models and
  // estimate — it was the wizard's local placeholder (no room id, no area),
  // because the project list was never fetched again once the room was saved.
  test(
    'a saved room replaces its Home placeholder with the server project',
    () async {
      var fetches = 0;
      c.dispose();
      c = ProviderContainer(
        overrides: [
          apartmentRepositoryProvider.overrideWithValue(repo),
          apartmentsProvider.overrideWith((ref) async {
            fetches++;
            return const <Apartment>[];
          }),
        ],
      );
      final p = c.read(roomPersistenceProvider.notifier)..startNewProject();
      newLocalRoom();
      final clientId = c.read(activeRoomProvider)!.id;
      c
          .read(homeStateProvider.notifier)
          .addProject(
            ProjectItem(
              id: clientId,
              name: 'Yotoqxona',
              location: '',
              roomCount: 1,
              createdAt: DateTime(2026),
            ),
          );
      await c.read(apartmentsProvider.future);
      expect(fetches, 1);

      await p.ensurePersisted(override: _body);

      expect(
        c.read(homeStateProvider).projects.map((e) => e.id),
        isNot(contains(clientId)),
      );
      await c.read(apartmentsProvider.future);
      expect(fetches, 2);
    },
  );

  // QA andoza_ai#430 «C»: the new project was also called «Mening uyim», next
  // to the user's own «Mening uyim»; and the name was Uzbek in every language.
  group('the new project name', () {
    Future<void> saveNewProject(Locale locale) async {
      c.dispose();
      c = ProviderContainer(
        overrides: [
          apartmentRepositoryProvider.overrideWithValue(repo),
          localeProvider.overrideWith(() => _FixedLocale(locale)),
        ],
      );
      final p = c.read(roomPersistenceProvider.notifier)..startNewProject();
      newLocalRoom();
      await p.ensurePersisted(override: _body);
    }

    test('is the default name in the app language', () async {
      await saveNewProject(const Locale('uz'));
      await saveNewProject(const Locale('ru'));
      await saveNewProject(const Locale('en'));
      expect(repo.names, ['Mening uyim', 'Мой дом', 'My home']);
    });

    test(
      'gets a number when the user already has a project by that name',
      () async {
        repo.existing = const ['Mening uyim', 'Mening uyim 2'];
        await saveNewProject(const Locale('uz'));
        expect(repo.names, ['Mening uyim 3']);
      },
    );

    test(
      'the first project of a user with none is the plain default name',
      () async {
        repo.existing = const [];
        c.dispose();
        c = ProviderContainer(
          overrides: [
            apartmentRepositoryProvider.overrideWithValue(repo),
            localeProvider.overrideWith(() => _FixedLocale(const Locale('ru'))),
          ],
        );
        final p = c.read(roomPersistenceProvider.notifier)
          ..continueCurrentProject();
        newLocalRoom();
        await p.ensurePersisted(override: _body);
        expect(repo.names, ['Мой дом']);
      },
    );
    // Room-types QA 2026-12-03 (K10): a new project was always «Mening uyim N».
  group('a name the user typed for the new project', () {
    test('names the project', () async {
      final p = c.read(roomPersistenceProvider.notifier)
        ..startNewProject()
        ..setNewProjectName('  Dachadagi uy ');
      newLocalRoom();
      await p.ensurePersisted(override: _body);
      expect(repo.names, ['Dachadagi uy']);
    });

    test('gets a number when taken, and a blank name keeps the default', () async {
      repo.existing = const ['Dacha'];
      final p = c.read(roomPersistenceProvider.notifier)
        ..startNewProject()
        ..setNewProjectName('Dacha');
      newLocalRoom();
      await p.ensurePersisted(override: _body);
      p
        ..startNewProject()
        ..setNewProjectName('   ');
      newLocalRoom();
      await p.ensurePersisted(override: _body);
      expect(repo.names, ['Dacha 2', 'My home']); // the container's default locale
    });

    test('is forgotten when another new project starts', () async {
      final p = c.read(roomPersistenceProvider.notifier)
        ..startNewProject()
        ..setNewProjectName('Eski nom')
        ..startNewProject();
      newLocalRoom();
      await p.ensurePersisted(override: _body);
      expect(repo.names, ['My home']);
    });
  });
});
}
