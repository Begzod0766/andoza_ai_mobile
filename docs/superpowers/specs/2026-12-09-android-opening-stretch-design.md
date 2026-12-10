# Android scanner: doors and windows by point-and-stretch

Date: 2026-12-09 · Scope: `android/.../arscan/`, `lib/features/ar_scan/`, the
plan → `RoomCreate` mapping. The Studio change it needs is described at the end
(separate andoza_ai work).

## Why

The owner tested the 1.0.7 Android scanner on a phone. Marking a door meant
putting the reticle at the foot of the wall under each jamb and pressing
«Chet qo'shish» twice; the height was never measured (doors got 2.0 m, windows
1.5 m at a 0.9 m sill whatever they really were), there was no door type or
swing, and the hint «Nishonni devor tagiga olib boring» stayed up all the time.
They want what a reference app does: put one point, then move the phone and
watch a rectangle stretch on the wall with live sizes; then say what kind of
door it is and which way it opens.

## Goals

- **Door**: first point on the floor at the wall's foot (reticle snaps to the
  nearest wall within 30 cm, as now). Moving the phone, the opposite corner
  follows the camera's centre ray on that wall's vertical plane; the rectangle
  stands on the floor. A second press fixes width and height.
- **Window**: first point on a wall (camera ray against the room's wall planes);
  its height above the floor is one horizontal edge, the stretched corner the
  other. Sill = the lower of the two, height = the difference.
- Live labels on the stretching rectangle: width and height in cm, plus the
  room's `H = … cm` already drawn.
- After a door is fixed: a **door type** list (opening / hinged / double hinged
  / sliding / double sliding) and, where it applies, an **orientation** list:
  hinged → left/right × inside/outside + rotation (both ways) left/right;
  double hinged → inside/outside/both ways; sliding → left/right; opening and
  double sliding → nothing to ask. Back on either list drops that door.
- Every string comes from Flutter's `AppLocalizations` (uz/ru/en) over the
  channel, as the existing hints do.
- The measured sizes, door kind, hinge and swing reach the plan and the
  `RoomCreate` body.

## Non-goals / anti-goals

- No copying of the reference app's look, icons or branding; native Android
  dialogs and our existing chrome only.
- No change to the floor/corner/height steps.
- Nothing in `lib/screens/home`, `lib/features/app_mode` (another session).
- No andoza_ai edits from this repo.

## Approaches considered

1. **Stretch on the wall plane (chosen).** Keep the existing edge model
   (opening = edge + `t0..t1` fractions, which survive anchor drift) and add
   `bottom`/`top` heights. Pure-Kotlin geometry: camera ray ∩ vertical plane
   through edge `a→b` gives `(t, h)`. Testable on the JVM, no new ARCore
   features.
2. ARCore vertical-plane hit tests. Rejected: walls are often plain, so ARCore
   rarely detects them; the room outline the user already drew is a better wall.
3. Depth API per-pixel points. Rejected: not on every device, noisy at walls.

## Design

### Kotlin

- `WallRay.kt` (new, pure): `hitWall(origin, dir, a, b, height)` → `(t, h, s)`
  or null; `firstWall(origin, dir, loop, height)` → nearest wall in front.
- `OpeningCapture`: replaces two-edge marking with a draft.
  `start(edge, t, bottom)` (door: bottom 0 from the floor reticle; window: the
  wall hit's `h`); `stretch(t, h)` updates the live corner; `fix()` validates
  (≥ 30 cm wide, ≥ 20 cm tall, door ≥ 1.0 m tall, no overlap along the wall)
  and keeps a door in `awaiting`; `commitDoor(kind, orientation)` adds it.
  `CapturedOpening` gains `bottom`, `top`, `doorKind`, `hingeAtStart` (wire `start`/`end`
  of the edge) and `swing` (`in`/`out`/`both`).
- Hinge from the user's left/right: the user stands inside facing the door, so
  with camera `c` and edge `a→b`, the edge start is on their left when
  `dot(b − a, right(c → wall)) > 0` with `right(f) = (−f.z, f.x)`. Pure
  function, unit-tested. Sliding: the side it opens toward is stored the same
  way.
- `ScanFlow`: OPENINGS gets a sub-state (aiming / stretching / choosing) that
  drives hints and the main button (`arScanPlacePoint` → `arScanConfirm`).
- `WallGeometry.wallDisc` draws the window reticle on the wall plane.
- JSON per opening: `type, edge, t0, t1, bottom, top, doorKind?, hinge?, swing?`.

### Dart

- `ArRawOpening` reads the new fields (absent → old defaults).
- `_placeOpenings` uses the measured `bottom`/`top`, keeps hinge as `start`/`end`
  through squaring (corner order is kept, so a wall's start stays its start)
  and sends it as `start`/`end` along the wall's position axis
  (`vertices[i]` → `vertices[i+1]`). That is unambiguous whichever way the
  outline winds; the Studio maps it to its own `hinge: 'left'|'right'` in its
  wall frame (`DoorLeaves.tsx` puts `'left'` at `hingeX = −w/2`).
- `RoomOpening` gains `doorKind`, `hinge`, `swing`; `WallElementCreate` gains
  nullable `door_kind`, `hinge`, `swing`, sent only when set. The backend's
  Pydantic `WallElement` ignores unknown keys today, so this is safe now and
  ready for the Studio change.

- An ARCore plan is persisted through `roomPlanToPolygonRoomCreate` even when
  it squared to a rectangle (`persistsAsPolygon`): the legacy A–D body
  (`roomToRoomCreate` via `toLegacyRoom`) has no sill field (every window
  becomes 0.9 m), no door details, and gives walls 0–3 fixed lengths whatever
  the scan's wall order. `flat_scan_handoff` already sends rectangles this way.
- The review sheet (`ScanOpeningsEditor`) edits sizes only, so editing a
  scanned door keeps its kind, hinge and swing (`keepDoorDetails`).

## Studio gap (separate andoza_ai session)

Checked on `origin/master` 2026-12-09:

| What | Studio today | Needed |
|---|---|---|
| `WallElement` (backend/app/schemas/room.py) | `type` eshik/deraza/balkon, `width`, `height`, `sill_height`, `position` (centre), `style_id`, `sashes`; unknown keys silently dropped | add `door_kind` (`opening`/`hinged`/`double_hinged`/`sliding`/`double_sliding`), `hinge` (`start`/`end`: the jamb at `vertices[i]` or `vertices[i+1]`; for sliding, the side it opens toward), `swing` (`in`/`out`/`both`), all optional; the app already sends them |
| `apiGeometryToStoreGeometry` / `storeGeometryToApiGeometry` (frontend/src/lib/apiRoomGeometry.ts) | store's `hinge`, `openAngle` never reach or leave the API (only `style_id`, `sashes`) | round-trip `hinge` (start/end ↔ its left/right per wall frame, both windings), `door_kind`, `swing` |
| `DoorLeaves.tsx` | one leaf, swings into the room only, default hinge left | draw no leaf for `opening`; two leaves for `double_hinged`; sliding panels for `sliding`/`double_sliding`; swing out of the room for `out` |
| 2D plan | — | swing arc per kind (optional) |

Until then the Studio shows every scanned door as a single left-hung leaf,
but at the scanned position, width, height and sill.

## Left to the builder / not verifiable here

- How it feels on a real phone (ray jitter, label placement, dialog timing):
  needs the owner's device. Unit tests cover the maths and the plan mapping.
