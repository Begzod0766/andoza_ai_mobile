/// The web Studio's renovation stages — the canonical list since the owner's
/// decision of 2026-12-04 (QA K3). Mirrors `RENO_STAGES` / `visibleStages` in
/// the andoza_ai frontend (`frontend/src/lib/phases.ts`).
///
/// Only the Home/E5 project card and its stage picker use this list. The
/// app's own 8-stage [RenovationStage] enum stays for the design, estimate and
/// shop providers (K3 option A).
library;

/// In Studio order. [quvurlar] and [jihozlar] (the two plumbing stages) show
/// only in a bathroom or a kitchen.
enum StudioStage {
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
  ('mehmonxona', ['mehmon', 'zal', 'гостин']),
];

/// The room's kind as the Studio decides it (web `effectiveRoomType`): its own
/// `room_type` when that is one of the seven, else a guess from its name.
String? effectiveRoomType(String? roomType, String? roomName) {
  if (roomType != null && _kRoomTypes.contains(roomType)) return roomType;
  final low = (roomName ?? '').toLowerCase();
  for (final (type, needles) in _kGuessRules) {
    if (needles.any(low.contains)) return type;
  }
  return null;
}

/// The stages the Studio shows for a room of [roomType] (already resolved by
/// [effectiveRoomType]): 9 for a bathroom/kitchen, 7 for anything else.
List<StudioStage> studioStagesFor(String? roomType) =>
    kPlumbingRoomTypes.contains(roomType)
        ? StudioStage.values
        : const [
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
/// Mapping of the old 8-stage values (1 suvoq, 2 shpaklovka, 3 bo'yoq/oboi,
/// 4 pol, 5 mebel, 6 elektr, 7 yorug'lik, 8 santexnika = finished):
/// - on a 7-stage room: 1–4 keep their exact meaning (Suvoq, Shpaklovka,
///   Bo'yoq, Pol); 5–7 become Montaj, Chiroq, Mebel; 8 «finished» clamps to
///   7 = Mebel, still the finished room;
/// - on a 9-stage room 1–8 are read as the position as they are (1 = Quvurlar).
///
/// The value is read as-is (identity + clamp) on purpose: a value written
/// after this change cannot be told from an old one, so any other mapping
/// would shift every newly saved stage on each read. The old values were
/// nearly all the default 1 anyway (QA K3: the card was always «1/8»).
/// The same clamp covers a card whose room changes between a 9- and a
/// 7-stage room (8 or 9 → 7).
int studioStagePosition(int stored, int count) => stored.clamp(1, count);
