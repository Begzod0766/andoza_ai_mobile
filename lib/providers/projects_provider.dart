import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/api/apartment.dart';
import '../models/design_selection_model.dart';
import '../models/project_item.dart';
import '../models/studio_stage.dart';
import 'apartment_provider.dart';

/// Riverpod provider for home screen state
final homeStateProvider = StateNotifierProvider<HomeStateNotifier, HomeState>(
  (ref) => HomeStateNotifier(),
);

/// The merged project list the UI renders: the user's real backend
/// apartments ([apartmentsProvider]) mapped to [ProjectItem]s, plus any
/// locally-added ([homeStateProvider]) projects not yet present on the
/// server. Dedup is by `id` with the server winning, so an optimistic add
/// disappears cleanly once the refetch returns it.
///
/// Loading/error state is passed straight through from [apartmentsProvider]
/// (via [AsyncValue.whenData]); invalidate [apartmentsProvider] to retry.
final projectsProvider = Provider<AsyncValue<List<ProjectItem>>>((ref) {
  final localProjects = ref.watch(homeStateProvider).projects;
  return ref.watch(apartmentsProvider).whenData((apartments) {
    final serverProjects = apartments.map(_apartmentToProject).toList();
    final serverIds = serverProjects.map((p) => p.id).toSet();
    final localOnly =
        localProjects.where((p) => !serverIds.contains(p.id)).toList();
    return [...serverProjects, ...localOnly];
  });
});

/// Maps a backend [Apartment] to the UI's [ProjectItem]. The backend's
/// `renovation_stage` is a 1-based int. The card reads it as a position in the
/// web Studio's stage list of the room «Davom etish» opens
/// ([ProjectItem.studioStages], QA K3); [renovationStage] keeps the old enum
/// mapping for the design/estimate/shop code. [roomCondition] stays
/// null ("not yet assessed") — the server has no room-condition concept yet.
ProjectItem _apartmentToProject(Apartment a) {
  // Pick the most-recently-edited room to resume in the 3D Studio.
  final rooms = [...a.rooms]
    ..sort((r1, r2) => r2.updatedAt.compareTo(r1.updatedAt));
  // The card describes the whole flat: area and models over every room
  // (prod QA 2026-12-03 — a two-room flat showed only one room's area).
  // A room not measured yet adds nothing; with none measured it stays unknown.
  final measured =
      rooms.map((r) => r.floorArea).whereType<double>().toList();
  return ProjectItem(
    id: a.id,
    name: a.name,
    location: a.address ?? '',
    roomCount: a.rooms.length,
    createdAt: a.createdAt,
    renovationStage: kRenovationStages[(a.renovationStage - 1).clamp(
      0,
      kRenovationStages.length - 1,
    )],
    studioRoomId: rooms.isNotEmpty ? rooms.first.id : null,
    thumbnailUrl: rooms.isNotEmpty ? rooms.first.thumbnailUrl : null,
    scanned: rooms.isNotEmpty && rooms.first.scanned,
    floorArea: measured.isEmpty ? null : measured.fold<double>(0, (s, v) => s + v),
    // A saved room with no layout yet has 0 models — known, not unknown.
    furnitureCount: rooms.isEmpty
        ? null
        : rooms.fold<int>(0, (s, r) => s + (r.furnitureLayout?.length ?? 0)),
    roomIds: [for (final r in rooms) r.id],
    roomVersions: {for (final r in rooms) r.id: r.updatedAt.microsecondsSinceEpoch},
    renovationStageNumber: a.renovationStage,
    // The card's stage list follows the room it resumes (rooms.first): a
    // bathroom or a kitchen has the Studio's 10 stages, any other room 8.
    studioRoomType: rooms.isEmpty
        ? null
        : effectiveRoomType(rooms.first.roomType, rooms.first.name),
  );
}

class HomeStateNotifier extends StateNotifier<HomeState> {
  HomeStateNotifier() : super(HomeState(projects: []));

  void addProject(ProjectItem project) {
    state = state.copyWith(projects: [...state.projects, project]);
  }

  void removeProject(String id) {
    state = state.copyWith(
      projects: state.projects.where((p) => p.id != id).toList(),
    );
  }
}
