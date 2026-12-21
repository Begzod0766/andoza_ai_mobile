import 'design_selection_model.dart';
import 'studio_stage.dart';
import 'studio_stage.dart' as studio_stage show studioResumePath;

class ProjectItem {
  final String id;
  final String name;
  final String location;
  final int roomCount;
  final DateTime createdAt;

  /// Null until Batch B's room-state selection (B1) has run for this
  /// project. Rendering must NOT fabricate a condition — see
  /// [ProjectItem.stageStates] for how the null case is handled.
  final RoomCondition? roomCondition;
  final RenovationStage renovationStage;

  /// The room to open in the 3D Studio when "Davom etish" is tapped — the
  /// apartment's most-recently-edited room. Null for a local/optimistic
  /// project that has no server room yet.
  final String? studioRoomId;

  /// Thumbnail of [studioRoomId]'s 3D Studio scene, captured client-side and
  /// uploaded by the Studio (web or app). Null when the room has never been
  /// opened in the Studio yet, or has no room at all — callers fall back to
  /// the stylized placeholder illustration.
  final String? thumbnailUrl;

  /// The flat's floor area in m²: the sum of every room's server-computed
  /// area. Rooms not measured yet add nothing; null when no room is measured.
  final double? floorArea;

  /// Count of items in all rooms' furniture layouts — an approximation
  /// of "how many 3D models are placed", not a verified 1:1 model count (the
  /// backend's `furniture_layout` is an opaque JSON blob). Null when there's
  /// no room yet.
  final int? furnitureCount;

  /// Every server room of the flat. The card's smeta is the sum of each
  /// room's server smeta (the Studio's figure); empty for a local project.
  final List<String> roomIds;

  /// Each server room's `updated_at` in microseconds, by room id: the version
  /// the card's cached smeta is keyed by (see `roomEstimateProvider`).
  final Map<String, int> roomVersions;

  /// The stored `apartment.renovation_stage` as the server sends it (1-based,
  /// unclamped). The card reads it against [studioStages] (QA K3).
  final int renovationStageNumber;

  /// The kind of [studioRoomId]'s room as the Studio decides it ([effectiveRoomType]):
  /// it picks the card's stage list. Null for an ordinary/unknown room.
  final String? studioRoomType;

  /// The room [studioRoomId] points at was scanned (LiDAR), so the card's
  /// picture may say «SKAN». False for drawn rooms and local placeholders.
  final bool scanned;

  ProjectItem({
    required this.id,
    required this.name,
    required this.location,
    required this.roomCount,
    required this.createdAt,
    this.roomCondition,
    this.renovationStage = RenovationStage.suvoq,
    this.studioRoomId,
    this.thumbnailUrl,
    this.floorArea,
    this.furnitureCount,
    this.roomIds = const [],
    this.roomVersions = const {},
    this.renovationStageNumber = 1,
    this.studioRoomType,
    this.scanned = false,
  });

  /// The web Studio's stages for the room «Davom etish» opens: 10 for a
  /// bathroom/kitchen, else 8 (QA K3, owner's decision 2026-12-04).
  List<StudioStage> get studioStages => studioStagesFor(studioRoomType);

  /// The card's «Bosqich N/…»: the stored stage clamped into [studioStages].
  int get studioStageNumber =>
      studioStagePosition(renovationStageNumber, studioStages.length);

  /// The card's stage in [studioStages].
  StudioStage get studioStage => studioStages[studioStageNumber - 1];

  /// The Studio route «Davom etish» pushes: the room at the card's stage
  /// (QA 2026-12-06). Null when the project has no server room yet.
  String? get studioResumePath {
    final roomId = studioRoomId;
    return roomId == null ? null : studio_stage.studioResumePath(roomId, studioStage);
  }

  /// At the Studio's last stage (Mebel) — the «Tugallangan» filter.
  bool get isStudioFinished => studioStageNumber == studioStages.length;

  /// Delta-mechanic display states for this project's progress bar. When
  /// [roomCondition] hasn't been set yet, falls back to a raw/korobka
  /// baseline — the correct semantic default for "not yet assessed" (raw
  /// means nothing is pre-excluded), not a fabricated value.
  List<StageDisplayState> get stageStates => deriveStageStates(
    condition: roomCondition ?? const RoomCondition(wall: SurfaceCondition.raw),
    currentStage: renovationStage,
  );
}

class HomeState {
  final List<ProjectItem> projects;
  final bool isLoading;

  HomeState({required this.projects, this.isLoading = false});

  HomeState copyWith({List<ProjectItem>? projects, bool? isLoading}) {
    return HomeState(
      projects: projects ?? this.projects,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
