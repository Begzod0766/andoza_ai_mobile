/// The web Studio's renovation stages — the canonical list since the owner's
/// decision of 2026-12-04 (QA K3). Mirrors `RENO_STAGES` / `visibleStages` in
/// the andoza_ai frontend (`frontend/src/lib/phases.ts`); Demontaj came first
/// with andoza_ai#497 (QA 2026-12-06: the card said 1/7, the Studio 8/8).
///
/// Only the Home/E5 project card and its stage picker use this list. The
/// app's own 8-stage [RenovationStage] enum stays for the design, estimate and
/// shop providers (K3 option A).
library;

/// In Studio order. [quvurlar] and [jihozlar] (the two plumbing stages) show
/// only in a bathroom or a kitchen. [name] is the web `PhaseKey`, the value
/// the Studio takes as `?phase=` ([phaseKey]).
enum StudioStage {
  demontaj,
  quvurlar,
  suvoq,
  shpaklovka,
  boyoq,
  pol,
  montaj,
  jihozlar,
  chiroq,
  mebel,
}

extension StudioStagePhase on StudioStage {
  /// The web `PhaseKey`: what the Studio's `?phase=` takes.
  String get phaseKey => name;
}

/// Room types that get the plumbing stages (web `PLUMBING_ROOMS`).
const Set<String> kPlumbingRoomTypes = {'hammom', 'oshxona'};

const List<String> _kRoomTypes = [
  'mehmonxona',
  'yotoqxona',
  'bolalar',
  'oshxona',
  'kabinet',
  'hammom',
  'balkon',
  'dahliz',
  'ofis',
  'sinf',
];

/// Web `GUESS_RULES` (backend `app/services/room_type.py`): first match wins,
/// so "Bolalar yotoqxonasi" is `bolalar`.
const List<(String, List<String>)> _kGuessRules = [
  ('bolalar', ['bolalar', 'детск']),
  ('yotoqxona', ['yotoq', 'спальн']),
  ('oshxona', ['oshxona', 'кухн']),
  ('kabinet', ['kabinet', 'ish xona', 'кабинет']),
  ('hammom', ['hammom', 'vanna', 'ванн', 'санузел']),
  ('balkon', ['balkon', 'балкон']),
  ('dahliz', ['dahliz', 'koridor', 'коридор', 'прихож', 'hallway']),
  ('ofis', ['ofis', 'офис', 'office']),
  ('sinf', ['sinf', 'класс', 'classroom', "o'quv", 'oʻquv', 'o‘quv']),
  ('mehmonxona', ['mehmon', 'zal', 'гостин']),
];

/// The room's kind as the Studio decides it (web `effectiveRoomType`): its own
/// `room_type` when that is one of [kRoomTypes]' ids, else a guess from its name.
String? effectiveRoomType(String? roomType, String? roomName) {
  if (roomType != null && _kRoomTypes.contains(roomType)) return roomType;
  final low = (roomName ?? '').toLowerCase();
  for (final (type, needles) in _kGuessRules) {
    if (needles.any(low.contains)) return type;
  }
  return null;
}

/// The stages the Studio shows for a room of [roomType] (already resolved by
/// [effectiveRoomType]): 10 for a bathroom/kitchen, 8 for anything else.
List<StudioStage> studioStagesFor(String? roomType) =>
    kPlumbingRoomTypes.contains(roomType)
        ? StudioStage.values
        : const [
            StudioStage.demontaj,
            StudioStage.suvoq,
            StudioStage.shpaklovka,
            StudioStage.boyoq,
            StudioStage.pol,
            StudioStage.montaj,
            StudioStage.chiroq,
            StudioStage.mebel,
          ];

/// Reads the stored `apartment.renovation_stage` as a 1-based position in the
/// card room's Studio list of [count] stages, clamped into `1..count`.
///
/// Read as-is (identity + clamp): a value written now cannot be told from an
/// older one. Values saved before Demontaj joined the list (2026-12-06) read
/// one stage earlier than meant; nearly all were the default 1, which is now
/// Demontaj — «not started», as before. The same clamp covers a card whose
/// room changes between a 10- and an 8-stage room (9 or 10 → 8).
int studioStagePosition(int stored, int count) => stored.clamp(1, count);

/// Where «Davom etish» opens [roomId] in the Studio: at [stage] through
/// `?phase=`, so the Studio shows the card's stage. The last stage, Mebel,
/// opens with no link, which the Studio already shows as the finished room
/// (web `initialPhaseFor` / `initialViewStage`).
String studioResumePath(String roomId, StudioStage stage) =>
    stage == StudioStage.mebel
        ? '/studio/$roomId'
        : Uri(
            path: '/studio/$roomId',
            queryParameters: {'phase': stage.phaseKey},
          ).toString();
