# «Yangi loyiha» — uchta vazifa kartasi (reja)

Dizayn: `docs/superpowers/specs/2026-12-04-tester-yangi-loyiha-design.md` (PR #89),
egasi 2026-12-04 da tavsiyani tasdiqladi: **5-band B + 4-band A+C**. Backend o'zgarmaydi.

## Qadamlar (har biri: avval yiqiladigan test, keyin kod)

1. **Namuna jadvali** — `lib/features/new_project/room_templates.dart`:
   1/2/3 xonali kvartira namunalari (xona turi + eni/bo'yi, balandlik 2.7),
   `templateRoomCreate()` → `RoomCreate` (`roomToRoomCreate` orqali, xona turi bilan).
   Test: `test/unit/room_templates_test.dart`.
2. **Kvartira yaratish** — `createApartmentFromTemplate()`: bitta loyiha
   (`uniqueProjectName`), keyin har xona uchun `POST /apartments/{id}/rooms`.
   Test: soxta repozitoriy bilan.
3. **«Tez o'lcham» formasi** — `/setup/quick` (`QuickRoomScreen`): xona turi, eni, bo'yi,
   balandlik (chip + qo'lda), jonli izometrik quti + m²; «Smetani ko'rish» (asosiy,
   `/estimation/e1`) va «Bezashni boshlash (3D)»; havolalar: «Eshik/deraza va har devor
   alohida» → `/wizard` (kiritilgan o'lcham bilan), «Shaklini chizing» → `/setup/draw`.
   Test: `test/widget/quick_room_test.dart`.
4. **Namuna ekrani** — `/setup/templates`: kvartira kartalari (yaratadi va
   `/setup/template-estimate` natijasiga o'tadi: har xona va jami smeta, server preview),
   bitta xona chiplari → `/setup/quick?type=…&h=2.7`.
5. **Yangi loyiha oynasi** — uchta karta, har birida ⏱ vaqt · 📱 qurilma · ✅ natija.
   Skaner kartasi qurilmani oldindan tekshiradi (`andoza/roomscan` `isSupported`):
   mos / «iPhone 12 Pro yoki yangirog'i kerak» (karta xira) / Android ARCore.
   **Xato tuzatish:** skaner kartasi ham `startNewProject()` chaqiradi (avval
   `continueCurrentProject()` — xona eski loyihaga tushardi).
6. **4C** — chizish va skaner natijasida balandlik allaqachon chip bilan tasdiqlanadi;
   ularga «Smetani ko'rish» tugmasi qo'shiladi (saqlab, `/estimation/e1`).
7. Matnlar uz/ru/en; `flutter gen-l10n`, `flutter analyze`, `flutter test`.
8. Simulyatorda uchala yo'l (bo'sh bo'lsa), skrinshotlar; PR, merge yo'q.

## Vaqtlar

Spec'dagi vaqtlar taxmin. Kartada «taxminan» bilan halol diapazon yoziladi; formani va
namunani simulyatorda o'lchab tekshiramiz, skaner simulyatorda ishlamaydi — diapazon
Apple RoomPlan tajribasi bo'yicha keng yoziladi.
