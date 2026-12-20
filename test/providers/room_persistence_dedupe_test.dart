import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/design_selection_model.dart';
import 'package:tamir_uy_mobile_flutter/models/room_model.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/design_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_persistence_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/apartment_repository.dart';
import 'package:tamir_uy_mobile_flutter/repositories/room_state_repository.dart';

/// Review #02 (2026-12-20): a save whose room was created but whose state
/// call failed, retried, made a second room; so did two saves at once.
class _Apartments implements ApartmentRepository {
  final rooms = <RoomCreate>[];
  final created = <String>[];

  /// When set, createRoom waits for it (to hold a save mid-flight).
  Completer<void>? gate;

  @override
  Future<List<Apartment>> listApartments() async => [
        Apartment(id: 'apt', userId: 'u', name: 'Uy', createdAt: DateTime(2026)),
      ];

  @override
  Future<Apartment> createApartment({
    required String name,
    String? address,
    String? developer,
  }) async {
    created.add(name);
    return Apartment(
        id: 'apt-new', userId: 'u', name: name, createdAt: DateTime(2026));
  }

  @override
  Future<RoomOut> createRoom(String apartmentId, RoomCreate body) async {
    rooms.add(body);
    final n = rooms.length;
    await gate?.future;
    return RoomOut(
      id: 'room-$n',
      apartmentId: apartmentId,
      name: body.name,
      updatedAt: DateTime(2026),
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnimplementedError('${i.memberName}');
}

class _States implements RoomStateRepository {
  final calls = <(String, RoomStateValue)>[];
  int failuresLeft = 0;

  @override
  Future<RoomState> setState(
    String roomId, {
    required RoomStateValue currentState,
    RoomStateValue? floorState,
    RoomStateValue? ceilingState,
    RoomStateValue? wallsState,
  }) async {
    calls.add((roomId, currentState));
    if (failuresLeft > 0) {
      failuresLeft--;
      throw Exception('offline');
    }
    return RoomState(
      roomId: roomId,
      currentState: currentState,
      updatedAt: DateTime(2026),
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnimplementedError('${i.memberName}');
}

const _body = RoomCreate(
  name: 'Xona',
  ceilingH: 2.8,
  geometry: RoomGeometryCreate(walls: []),
);

void main() {
  late _Apartments apts;
  late _States states;
  late ProviderContainer c;

  void localRoom(String id, {SurfaceCondition wall = SurfaceCondition.plastered}) {
    c.read(activeRoomProvider.notifier).setLocal(
          Room(
            id: id,
            name: 'Xona',
            dimensions: const RoomDimensions(width: 3, height: 2.8, length: 4),
            createdAt: DateTime(2026),
          ),
        );
    c.read(activeDesignProvider.notifier).setLocal(
          DesignSelection(
            id: 'd-$id',
            roomId: id,
            stage: DesignStage.floor,
            roomCondition: RoomCondition(wall: wall),
          ),
        );
  }

  setUp(() {
    apts = _Apartments();
    states = _States();
    c = ProviderContainer(overrides: [
      apartmentRepositoryProvider.overrideWithValue(apts),
      roomStateRepositoryProvider.overrideWithValue(states),
    ]);
  });
  tearDown(() => c.dispose());

  test('state call fails once, retry: one room, the state set on it', () async {
    final p = c.read(roomPersistenceProvider.notifier);
    localRoom('local-1');
    states.failuresLeft = 1;
    await p.ensurePersisted(override: _body);
    expect(c.read(roomPersistenceProvider).hasError, isTrue);

    await p.ensurePersisted(override: _body);

    expect(apts.rooms, hasLength(1));
    expect(states.calls, [
      ('room-1', RoomStateValue.suvoq),
      ('room-1', RoomStateValue.suvoq),
    ]);
    final saved = c.read(roomPersistenceProvider).valueOrNull;
    expect(saved?.roomId, 'room-1');
    expect(saved?.clientRoomId, 'local-1');
  });

  test('two saves at once create one room', () async {
    final p = c.read(roomPersistenceProvider.notifier);
    localRoom('local-1');
    apts.gate = Completer<void>();
    final a = p.ensurePersisted(override: _body);
    final b = p.ensurePersisted(override: _body);
    apts.gate!.complete();
    await Future.wait([a, b]);
    expect(apts.rooms, hasLength(1));
    expect(c.read(roomPersistenceProvider).valueOrNull?.roomId, 'room-1');
  });

  test('a new project is used once even when two saves race', () async {
    final p = c.read(roomPersistenceProvider.notifier)..startNewProject();
    localRoom('local-1');
    apts.gate = Completer<void>();
    final a = p.ensurePersisted(override: _body);
    final b = p.ensurePersisted(override: _body);
    apts.gate!.complete();
    await Future.wait([a, b]);
    expect(apts.created, hasLength(1));
    expect(apts.rooms, hasLength(1));
  });

  // Review #03: a slow save read the type and condition after its awaits, so
  // it could pick up the next room's selections.
  test('a slow save keeps the type and condition it started with', () async {
    final p = c.read(roomPersistenceProvider.notifier);
    c.read(activeRoomPlanProvider.notifier).setPlan(
          RoomPlan.rectangle(
            width: 3,
            length: 4,
            ceilingHeightM: 2.8,
            source: RoomSource.wizard,
            roomType: 'oshxona',
          ),
          legacyRoomId: 'local-1',
        );
    c.read(activeDesignProvider.notifier).setLocal(
          const DesignSelection(
            id: 'd1',
            roomId: 'local-1',
            stage: DesignStage.floor,
            roomCondition: RoomCondition(wall: SurfaceCondition.puttied),
          ),
        );
    apts.gate = Completer<void>();
    final save = p.ensurePersisted();
    // While it waits, the user moves on to another room.
    await Future<void>.delayed(Duration.zero);
    c.read(activeRoomPlanProvider.notifier).setPlan(
          RoomPlan.rectangle(
            width: 2,
            length: 2,
            ceilingHeightM: 2.7,
            source: RoomSource.wizard,
            roomType: 'hammom',
          ),
          legacyRoomId: 'local-2',
        );
    c.read(activeDesignProvider.notifier).setRoomCondition(
          const RoomCondition(wall: SurfaceCondition.plastered),
        );
    apts.gate!.complete();
    await save;
    expect(apts.rooms.single.roomType, 'oshxona');
    expect(states.calls.single.$2, RoomStateValue.shpaklovka);
    expect(c.read(roomPersistenceProvider).valueOrNull?.clientRoomId, 'local-1');
  });
}
