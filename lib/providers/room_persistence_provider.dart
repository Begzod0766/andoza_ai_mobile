import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/api/api.dart';
import '../models/design_selection_model.dart';
import '../models/room_model.dart';
import '../services/analytics_service.dart';
import '../utils/project_name.dart';
import '../utils/room_geometry_mapper.dart';
import 'apartment_provider.dart';
import 'design_provider.dart';
import 'estimate_api_provider.dart';
import 'locale_provider.dart';
import 'projects_provider.dart';
import 'room_provider.dart';

/// A room that has been persisted to the backend, tying the local client-room
/// id to the returned server [RoomOut] (whose `id` is the backend room id used
/// for state/delta/estimate calls).
class PersistedRoom {
  const PersistedRoom({required this.clientRoomId, required this.room});

  final String clientRoomId;
  final RoomOut room;

  String get roomId => room.id;
}

/// Persists the active captured room to the backend (creating an apartment if
/// the user has none) and records its construction state from the captured room
/// condition. Idempotent per client room: calling [ensurePersisted] again for
/// the same local room is a no-op.
///
/// State is an [AsyncValue]: `AsyncData(null)` = nothing persisted yet,
/// `AsyncData(PersistedRoom)` = done, `AsyncError` = the backend was
/// unreachable/unauthenticated (callers fall back to local computation).
class RoomPersistenceNotifier
    extends StateNotifier<AsyncValue<PersistedRoom?>> {
  RoomPersistenceNotifier(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  /// Set when the user starts from "Yangi loyiha": the next room saved gets a
  /// project of its own instead of being filed into their newest one.
  bool _newProjectPending = false;
  // The project made for it, kept until the room is saved so a retry after a
  // failed save reuses it instead of leaving an empty project behind.
  String? _newProjectId;
  // The name the user typed for that project; blank = the default name.
  String? _newProjectName;
  // Bumped whenever the "new project" wish changes, so a save that started
  // under an older wish does not clear or fill in a newer one.
  int _projectGeneration = 0;

  // One save per client room at a time: a second call while one is running
  // waits for it instead of creating a second room (review #02).
  final Map<String, Future<void>> _inFlight = {};
  // A room the server created whose save did not finish (the state call
  // failed). A retry for the same client room finishes it instead of
  // creating another room.
  PersistedRoom? _unfinished;

  /// Called from the "Yangi loyiha" sheet before the wizard / drawing opens.
  void startNewProject() {
    _newProjectPending = true;
    _newProjectId = null;
    _newProjectName = null;
    _projectGeneration++;
  }

  /// Whether the next saved room starts a project of its own (the size form
  /// then asks for its name).
  bool get newProjectPending => _newProjectPending;

  /// The name for the project [startNewProject] asked for (room-types QA
  /// 2026-12-03, K10: it was always «Mening uyim N»). Blank keeps the default;
  /// a name the user already has is numbered, like the default.
  void setNewProjectName(String? name) => _newProjectName = name?.trim();

  /// For flows that add to the current project (a LiDAR scan — rescans of the
  /// same room belong together): drop a "new project" left over from a wizard
  /// that was opened and abandoned.
  void continueCurrentProject() {
    _newProjectPending = false;
    _newProjectId = null;
    _projectGeneration++;
  }

  /// Persists the active room. When [override] is provided it is sent to the
  /// backend verbatim instead of mapping the (bounding-rectangle) active room —
  /// used by the sketch handoff to persist a real polygon's true vertices + N
  /// walls while the local display providers keep the bounding room for Home /
  /// Studio-open. Idempotency is still keyed on the active client room id.
  ///
  /// A call while a save of the same client room is running joins that save
  /// (and its [override]). A retry after a failed state call reuses the room
  /// already created and only sets its state.
  Future<void> ensurePersisted({RoomCreate? override}) {
    final clientRoom = _ref.read(activeRoomProvider);
    if (clientRoom == null) {
      state = const AsyncValue.data(null);
      return Future.value();
    }

    // Already persisted this exact captured room — nothing to do.
    final current = state.valueOrNull;
    if (current != null && current.clientRoomId == clientRoom.id) {
      return Future.value();
    }

    final running = _inFlight[clientRoom.id];
    if (running != null) return running;
    final save = _persist(clientRoom, override);
    _inFlight[clientRoom.id] = save;
    return save.whenComplete(() => _inFlight.remove(clientRoom.id));
  }

  Future<void> _persist(Room clientRoom, RoomCreate? override) async {
    // Everything this room is saved with is read now, before the first
    // await: by the time the server answers the user may be on another room
    // (review #03).
    final plan = _ref.read(activeRoomPlanProvider);
    final condition = _ref.read(activeDesignProvider)?.roomCondition?.wall;
    final newProject = _newProjectPending;
    final projectName = _newProjectName;
    final generation = _projectGeneration;
    // The legacy client room carries no type; the plan it was made from does.
    var body = override ?? roomToRoomCreate(clientRoom);
    if (body.roomType == null && plan?.roomType != null) {
      body = body.copyWith(roomType: plan!.roomType);
    }

    state = const AsyncValue.loading();
    try {
      final aptRepo = _ref.read(apartmentRepositoryProvider);
      final stateRepo = _ref.read(roomStateRepositoryProvider);

      var room = _unfinished?.clientRoomId == clientRoom.id
          ? _unfinished!.room
          : null;
      if (room == null) {
        // A room started from "Yangi loyiha" gets a new project; otherwise it
        // joins the newest one (or a default one when the user has none).
        final String apartmentId;
        if (newProject) {
          var id = generation == _projectGeneration ? _newProjectId : null;
          id ??= (await _createProject(
            await aptRepo.listApartments(),
            projectName,
          )).id;
          if (generation == _projectGeneration) _newProjectId = id;
          apartmentId = id;
        } else {
          final apartments = await aptRepo.listApartments();
          apartmentId = apartments.isNotEmpty
              ? apartments.first.id
              : (await _createProject(apartments, null)).id;
        }

        room = await aptRepo.createRoom(apartmentId, body);
        // Remembered at once, so a failure below is retried without a
        // second room; and the "new project" wish is spent on this room.
        _unfinished = PersistedRoom(clientRoomId: clientRoom.id, room: room);
        if (newProject && generation == _projectGeneration) {
          _newProjectPending = false;
          _newProjectId = null;
        }
      }

      // Record the captured starting condition so the delta excludes stages
      // the room already has (the "tejaldingiz" mechanic).
      final stateValue = _conditionToState(condition);
      if (stateValue != null && stateValue != RoomStateValue.xom) {
        await stateRepo.setState(room.id, currentState: stateValue);
      }

      _unfinished = null;
      state = AsyncValue.data(
        PersistedRoom(clientRoomId: clientRoom.id, room: room),
      );
      // The flow put a local placeholder on Home under the client room id (no
      // room id, area or estimate, so its stats read «—»). Now the room is on
      // the server: drop the placeholder and fetch the real project instead.
      _ref.read(homeStateProvider.notifier).removeProject(clientRoom.id);
      _ref.invalidate(apartmentsProvider);
      // Every flow that saves a room (wizard, drawing, LiDAR/ARCore scan
      // handoff, photo, …) lands here exactly once per room, so this is the
      // single place room_created is logged — only after the save succeeded.
      final source = plan?.source;
      if (source != null) {
        _ref.read(analyticsProvider).roomCreated(source);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Creates a project named in the app language, numbered when the user
  /// already has one by that name («Mening uyim 2»), so cards stay apart.
  /// [typed] is the name the user gave a "Yangi loyiha"; blank = default.
  Future<Apartment> _createProject(List<Apartment> existing, String? typed) {
    final base = typed != null && typed.isNotEmpty
        ? typed
        : lookupAppLocalizations(_ref.read(localeProvider)).projectDefaultName;
    return _ref
        .read(apartmentRepositoryProvider)
        .createApartment(
          name: uniqueProjectName(base, existing.map((a) => a.name)),
        );
  }

  /// Assigns [materialId] to the given [surfaces] (e.g. `['A','B','C','D']` or
  /// `['floor']`) on the persisted backend room, merging with any existing
  /// surface map. This is what makes the smeta and delta reflect the user's
  /// real material choices (the engine prices from `room.surfaces`).
  ///
  /// No-op if nothing is persisted yet. Refreshes the estimate/delta providers
  /// so dependent screens recompute. Returns silently on failure — surface
  /// persistence is best-effort and must never block the design UI.
  Future<void> setSurfaceMaterials({
    required List<String> surfaces,
    required String materialId,
  }) async {
    final persisted = state.valueOrNull;
    if (persisted == null) return;
    try {
      final aptRepo = _ref.read(apartmentRepositoryProvider);
      final merged = <String, dynamic>{
        ...?persisted.room.surfaces,
        for (final s in surfaces) s: materialId,
      };
      final updated = await aptRepo.updateRoom(
        persisted.roomId,
        surfaces: merged,
      );
      state = AsyncValue.data(
        PersistedRoom(clientRoomId: persisted.clientRoomId, room: updated),
      );
      // Let the smeta/delta refetch with the new surfaces.
      _ref.invalidate(roomDeltaProvider(persisted.roomId));
      _ref.invalidate(estimatePreviewProvider(persisted.roomId));
    } catch (_) {
      // Best-effort: keep the current state on failure.
    }
  }

  /// Maps the captured wall condition to the backend construction stage.
  RoomStateValue? _conditionToState(SurfaceCondition? condition) {
    return switch (condition) {
      SurfaceCondition.raw => RoomStateValue.xom,
      SurfaceCondition.plastered => RoomStateValue.suvoq,
      SurfaceCondition.puttied => RoomStateValue.shpaklovka,
      SurfaceCondition.unknown => RoomStateValue.xom,
      null => null,
    };
  }
}

final roomPersistenceProvider =
    StateNotifierProvider<RoomPersistenceNotifier, AsyncValue<PersistedRoom?>>(
      (ref) => RoomPersistenceNotifier(ref),
    );
