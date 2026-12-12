# Scan result: room-type grid — short design (2026-12-12)

## Why
After a LiDAR scan the person must say what kind of room it is, because RoomPlan cannot name an office, a classroom or a hallway. Today the «Qanday xona?» card on the «Skan natijasi» page shows the 10 types as one sideways-scrolling row of chips. The chips spill outside the card, only 3–4 types are visible, nothing hints that the row scrolls, and the card still says «Skaner aniqlay olmadi» after a pick. The goal: the person sees every type at once, picks theirs with one tap, and clearly sees the pick was taken.

## Goals
- On the scan result page, show all 10 room types at once inside the card as an icon grid (3 columns, icon + name per tile).
- After a pick, fold the card into one confirmed line: «✓ <type>» plus an «O'zgartirish» action that opens the grid again.
- When RoomPlan already knew the type, show the folded line from the start, in the same place it sits today (below the doors/windows editor), with «O'zgartirish».
- Keep the type required: «Davom etish» with no pick turns the card red, shows `scanReviewRoomTypeRequired` and scrolls to it, as it does today.
- Tapping the picked tile does not clear the pick on this page, so a pick can't vanish by accident.

## Non-goals
- The room wizard and quick-room screens keep their current wrapped chips (`RoomTypePicker` without `compact`).
- No server change and no new room types.

## Anti-goals
- Any tile cut off or spilling outside the card, on any phone width from 320 pt up and at large text sizes.
- A taller first screen that pushes the plan out of sight once the type is picked.

## Decided
- Approach A, the icon grid (owner, 2026-12-12). Rejected: B, wrapped chips without icons (still a wall of text, no confirmation); C, a separate sheet before the page (an extra step, and it hides the plan).
- «Kabinet» and «Ofis» both stay (owner). Proposed and to be confirmed with this doc: rename the label «Kabinet» to «Uy kabineti» (ru «Домашний кабинет», en «Home study»). The `roomKabinet` label is shared, so the new name shows wherever the type is named.

## Left to the builder (my calls; the owner can correct them)
- Material icons, one per type, e.g. weekend, bed, child_care, kitchen, bathtub, balcony, door_front, business_center, school, menu_book.
- Tile order follows `kRoomTypes`.
- Tiles are at least 48 pt tall. The picked tile is filled blue with white text; the others get a hairline outline. Semantics mark the picked tile as selected.
- Names wrap to two lines rather than being cut off.
- The fold uses a short size animation.

## Where
- `lib/widgets/room/room_type_picker.dart`: a new grid widget next to the existing chips. `compact` is dropped if nothing else uses it.
- `lib/screens/scanning/room_scan_review_page.dart`: `_roomTypeSection`.
- `lib/l10n/app_{uz,ru,en}.arb`: new strings («O'zgartirish» if no key exists yet) and the renamed `roomKabinet`.

## Done when
Widget tests cover:
- all 10 tiles visible without scrolling at 320 pt width;
- a pick folds the card, and «O'zgartirish» unfolds it;
- a known type starts folded;
- «Davom etish» with no type shows the red state;
- a second tap on the picked tile keeps the pick.

Also needed: `flutter analyze` clean, all tests pass, before and after screenshots, and one PR to `main`.
