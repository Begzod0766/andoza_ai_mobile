# Testerlar takliflari: «Yangi loyiha» oynasi (4, 5-bandlar) — dizayn

Sana: 2026-12-04 · Holati: **taklif, egasi tanlashi kutilmoqda** (kod yozilmagan).
Manba: `my_bot/docs/handoff/fourtinity-bugs/README.md`, B bo'limi, 4 va 5-bandlar;
skrinshotlar 366106 (hozirgi oyna), 366107 (testerning yozma taklifi).

## Mahsulot yo'nalishiga bog'liqligi

2026-12-04 dagi founder tahlili: **yangi uy («korobka») egasi uchun smeta yo'li birinchi**,
qolgan kengliklar muzlatiladi. Bu guruh shu yo'lning **kirish eshigi**: foydalanuvchi
xonani qanchalik tez kiritsa, smetaga shuncha tez yetadi. Shuning uchun bu guruh to'rt
guruh ichida eng ustuvor.

## Testerlar nima dedi

- **4-band:** xona qo'shilganda eni, bo'yi va balandligi so'ralsin.
- **5-band:** variantlar texnologiya («3D Master», «LiDAR skaner») emas, vazifa bo'yicha
  nomlansin: «Xonamni o'zim chizaman», «Xonamni kamera orqali o'lchayman», «Tayyor xona
  namunasi orqali boshlayman». Har biri ostida vaqt, qurilma va natija yozilsin.

## Hozirgi holat (kod bo'yicha)

| Karta | Fayl / yo'l | Nima so'raydi | Qayerga olib boradi |
|---|---|---|---|
| 3D Master | `room_wizard_screen.dart`, `/wizard` | 6 qadam: xona turi + shift balandligi (2.8 standart; 2.5/2.7/3.0/3.2), keyin **har devor alohida** (A–D) uzunligi + eshik/deraza, so'ng xulosa | Xulosada «Smeta ko'rish» (`/estimation/e1`) yoki «Bezashni boshlash» (Studio) |
| LiDAR skaner (Androidda «Kamera bilan o'lchash») | `/scanning/roomplan` → Androidda `/scanning/arcore` | Skaner; balandlik avtomatik/chip | Studio `?focus=1` — smeta taklif qilinmaydi |
| O'zingiz chizing | `draw_room_screen.dart`, `/setup/draw` | Ixtiyoriy shakl; balandlik 2.8, so'ralmaydi (chip bilan o'zgaradi) | Studio — smeta taklif qilinmaydi |

Topilmalar:
1. Eni/bo'yi/balandlik **3D Master'da allaqachon so'raladi**, lekin 5 qadamga tarqalgan
   (balandlik → A devor → B devor → C → D). Tester buni ko'rmagan yoki uzoq deb bilgan.
2. «Chizing» va «Skaner» balandlikni so'ramaydi, ikkalasi ham smetaga emas, Studio'ga olib
   boradi — smeta yo'li uchun teskari.
3. Skaner kartasi hech qachon yashirilmaydi; LiDAR'siz iPhone foydalanuvchisi cheklovni
   **bosgandan keyin** bilib oladi (`scanLidarUnavailableBody`).
4. Skaner kartasi `continueCurrentProject()` chaqiradi (xona eng oxirgi loyihaga tushadi),
   boshqa ikkitasi `startNewProject()` — «Yangi loyiha» oynasida nomuvofiqlik.
5. **Tayyor xona namunalari yo'q** — na mobil, na backend/web'da. Lekin backend kerak emas:
   namuna — bu tayyor `RoomCreate` (nom, `ceiling_h`, 4 devor), oddiy
   `POST /apartments/{id}/rooms` bilan yuboriladi.

## 5-band: kartalar — variantlar

### A — Faqat nomlarni almashtirish + meta-qator

Uchta mavjud karta qoladi, sarlavha va izoh vazifa bo'yicha yoziladi, tagiga bitta qator:
`⏱ vaqt · 📱 qurilma · ✅ natija`. Namuna kartasi qo'shilmaydi.

- ➕ Eng arzon: faqat `.arb` va karta matni.
- ➖ Testerning uchinchi taklifi (namuna) bajarilmaydi; «3D Master» va «Chizing» ikkalasi
  ham «o'zim kiritaman» — ikkita deyarli bir xil karta qoladi, tanlov savoli yo'qolmaydi.

### B — Uchta vazifa kartasi, «o'zim» ichida ikki usul (**tavsiya**)

Tester aytgan uchta karta, aynan shu nomlar bilan:

```
┌─────────────────────────────────────────┐
│ Yangi loyiha                            │
│ Xonangizni qanday kiritamiz?            │
│                                         │
│ ┌─────────────────────────────────────┐ │
│ │ [animatsiya: o'lcham yoziladi]      │ │
│ │ Xonamni o'zim chizaman            › │ │
│ │ Eni, bo'yi va balandligini yozasiz  │ │
│ │ ⏱ 1–2 daqiqa · 📱 Har qanday telefon│ │
│ │ ✅ 3D xona va taxminiy smeta        │ │
│ └─────────────────────────────────────┘ │
│ ┌─────────────────────────────────────┐ │
│ │ [animatsiya: telefon aylanadi]      │ │
│ │ Xonamni kamera orqali o'lchayman  › │ │
│ │ Telefonni xona bo'ylab aylantirasiz │ │
│ │ ⏱ 2–3 daqiqa · 📱 iPhone Pro (LiDAR)│ │
│ │ ✅ Aniq shakl, eshik va derazalar   │ │
│ └─────────────────────────────────────┘ │
│ ┌─────────────────────────────────────┐ │
│ │ [animatsiya: tayyor reja chiqadi]   │ │
│ │ Tayyor xona namunasi bilan        › │ │
│ │ boshlayman                          │ │
│ │ Odatiy o'lchamni tanlab, keyin      │ │
│ │ o'zgartirasiz                       │ │
│ │ ⏱ 30 soniya · 📱 Har qanday telefon │ │
│ │ ✅ Darhol taxminiy smeta            │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

- **«Xonamni o'zim chizaman»** → yangi bitta ekranli «Tez o'lcham» formasi (4-band, pastda).
  Formaning pastida havola: «Xona to'rtburchak emasmi? Shaklini chizing» → hozirgi
  `/setup/draw`. Shunda «3D Master» va «Chizing» bitta vazifaga birlashadi.
- **«Kamera orqali o'lchayman»** → hozirgi `/scanning/roomplan` (Androidda ARCore).
  Qurilma qatori oyna ochilganda aniqlanadi (`andoza/roomscan` kanali):
  - LiDAR'li iPhone: «📱 Sizning telefoningiz mos».
  - LiDAR'siz iPhone: karta xira, «📱 iPhone 12 Pro yoki yangirog'i kerak» — bosilganda
    hozirgi muqobil oyna (rasm yoki chizish).
  - Android: «📱 ARCore qo'llaydigan telefon» (`_isAndroid` mantiqi saqlanadi).
- **«Tayyor xona namunasi»** → namuna tanlash ekrani (pastda).
- Vaqtlar — **taxmin**, implementatsiyadan oldin simulyatorda o'lchab aniqlanadi; matnda
  «taxminan» so'zi qoladi (PR #88 dagi «aniq smeta» da'volaridan qochish qoidasi).
- Natija qatorida «taxminiy smeta» deyiladi, «aniq smeta» emas.

- ➕ Testerning uchala taklifi bajariladi; tanlov soni 3 qoladi; har yo'l smetaga olib keladi.
- ➕ Backend o'zgarmaydi.
- ➖ «Tez o'lcham» formasi va namuna ekrani — yangi ikki ekran (o'rtacha hajm).
- ➖ Mavjud animatsiyalardan biri (izometrik quti) «o'zim chizaman»ga, uchinchisi namunaga
  yangidan chiziladi.

### C — Ikki bosqichli savol

Avval bitta savol: «Xona o'lchamlarini bilasizmi?» → «Ha, bilaman» (forma) / «Yo'q,
o'lchab beraman» (kamera) / «Hali bilmayman» (namuna).

- ➕ Juda sodda, yangi foydalanuvchi uchun eng tushunarli.
- ➖ Har doim bitta qo'shimcha bosish; vaqt/qurilma/natija ma'lumoti ikkinchi bosqichga
  o'tib qoladi; tester aytgan nomlardan uzoqlashadi.

## 4-band: eni, bo'yi, balandligi — variantlar

### A — Bitta ekranli «Tez o'lcham» formasi (**tavsiya**, B-karta bilan birga)

```
┌─────────────────────────────────────────┐
│ ←  Xona o'lchamlari                     │
│                                         │
│ Xona turi                               │
│ [Yotoqxona] [Mehmonxona] [Oshxona] ...  │  ← turi tanlansa o'lchamlar
│                                         │     room_type_size.dart dan to'ladi
│ Eni (m)      [ 3.5 ]   − +              │
│ Bo'yi (m)    [ 4.0 ]   − +              │
│ Balandligi   [2.5] [2.7] [2.8] [3.0]    │  ← chip + qo'lda kiritish
│                                         │
│   ┌──────────────┐  14.0 m²             │  ← jonli izometrik quti
│   │   (3D quti)  │  pol maydoni         │     (IsometricRoomView)
│   └──────────────┘                      │
│                                         │
│ + Eshik va derazalarni qo'shish         │  ← ixtiyoriy, ochilsa hozirgi
│   (ixtiyoriy, smetani aniqlashtiradi)   │     devor qadamlari
│                                         │
│ Xona to'rtburchak emasmi? Shaklini      │
│ chizing ›                               │
│                                         │
│ [      Smetani ko'rish      ]           │  ← asosiy tugma
│ [   Bezashni boshlash (3D)  ]           │  ← ikkilamchi
└─────────────────────────────────────────┘
```

- Eni → A/C devorlar, bo'yi → B/D devorlar (hozirgi `roomToRoomCreate` o'zgarmaydi).
- Chegaralar hozirgidek: balandlik 1.8–6.0 m; eni/bo'yi uchun hozirgi wizard chegaralari.
- Eshik/deraza bosqichi **ixtiyoriy**: smeta ularsiz ham hisoblanadi; qo'shilsa hozirgi
  `door_window_modal.dart` ishlatiladi.
- Asosiy tugma — «Smetani ko'rish» (`/estimation/e1`), chunki smeta yo'li birinchi.

- ➕ Tester so'ragan uchta raqam bitta ekranda; smetagacha 1 ekran.
- ➕ Backend o'zgarmaydi (o'sha `RoomCreate`).
- ➖ Wizard ichidagi «har devorni alohida o'lchash» ixtiyoriy bo'lib qoladi; kim devorlarni
  aniq o'lchamoqchi bo'lsa, bitta qo'shimcha bosish.

### B — Mavjud wizardni qisqartirish

Balandlik qadamini va 4 devor qadamini 2 qadamga yig'ish: (1) tur + balandlik, (2) eni + bo'yi;
eshik/deraza alohida 3-qadam.

- ➕ Kod o'zgarishi kichikroq.
- ➖ Baribir 3 qadam; tester «bir joyda so'ralsin» degan istagiga to'liq javob bermaydi.

### C — Chizish va skanerda ham balandlikni so'rash (qo'shimcha)

Chizish va skaner tugagach, saqlashdan oldin kichik oyna: «Shift balandligi: [2.5] [2.7]
[2.8] [3.0] — taxminan qancha?» va natija sahifasida «Smetani ko'rish» tugmasi.

- ➕ Har uch yo'l bir xil ma'lumot bilan tugaydi; chizish/skanerdan ham smetaga yo'l ochiladi.
- ➖ Bitta qo'shimcha oyna; skanerda balandlik ko'pincha allaqachon aniq — u yerda faqat
  tasdiqlash ko'rinishida.

**Tavsiya: A + C** — «Tez o'lcham» formasi va chizish/skaner oxirida balandlikni tasdiqlash.

## Tayyor xona namunalari (5-band, uchinchi karta)

```
┌─────────────────────────────────────────┐
│ ←  Tayyor namuna                        │
│                                         │
│ Butun kvartira (korobka)                │
│ ┌───────────┐ ┌───────────┐ ┌─────────┐ │
│ │ 1 xonali  │ │ 2 xonali  │ │3 xonali │ │
│ │ ~40 m²    │ │ ~55 m²    │ │ ~75 m²  │ │
│ └───────────┘ └───────────┘ └─────────┘ │
│                                         │
│ Bitta xona                              │
│ Yotoqxona 3.5×4 · Mehmonxona 4×5 ·      │
│ Oshxona 3×3 · Hammom 2×1.8 · Koridor    │
│                                         │
│ Hammasi taxminiy — keyin o'zgartirasiz. │
└─────────────────────────────────────────┘
```

- **Bitta xona namunasi** = `room_type_size.dart` dagi standart o'lchamlar (web bilan bir
  xil jadval) + balandlik 2.7. Tanlansa «Tez o'lcham» formasi to'ldirilgan holda ochiladi.
- **Butun kvartira namunasi** — korobka egasi uchun eng kuchli taklif: bitta bosishda
  bir nechta xona (mehmonxona, yotoqxona(lar), oshxona, hammom, koridor) yaratiladi va
  darhol butun kvartira smetasi chiqadi. Klient tomonda bir necha `POST .../rooms`.
  O'lchamlar (masalan, Toshkentdagi yangi uylarning odatiy planirovkalari) egasi bilan
  kelishiladi; hozircha **taxminiy raqam** sifatida belgilanadi.
- Namuna loyihasi nomi: «2 xonali kvartira» kabi; foydalanuvchi keyin o'zgartiradi
  (PR #78 dagi `uniqueProjectName` qoidasi).

- ➕ Smetaga eng tez yo'l; o'lcham bilmagan (hali kalit olmagan) korobka egasiga ham ishlaydi.
- ➖ Raqamlar noaniq bo'lsa, smeta ham noaniq — ekranda «taxminiy» so'zi majburiy.
- ➖ Kvartira namunasi uchun xonalarni rejada joylashtirish (Studio'dagi o'rni) kerak bo'ladi:
  birinchi versiyada xonalar alohida qo'shiladi, rejada joylashuv Studio'da tuzatiladi
  (web tomoni — o'zgarmaydi).

## Backend o'zgarishi

**Kerak emas.** Hamma narsa mavjud `POST /apartments/{id}/rooms` (`RoomCreate`) orqali.
Kelajakda namunalarni admin paneldan boshqarish kerak bo'lsa — alohida `GET /room-templates`
qo'shish mumkin, lekin birinchi versiyada namunalar ilova ichida (`.dart` jadval).

## Qo'shimcha kuzatuv (shu PR doirasidan tashqari)

- Skaner kartasi `continueCurrentProject()` → «Yangi loyiha» oynasidan skaner qilingan xona
  eski loyihaga tushadi. Tavsiya B'da uchala karta `startNewProject()` chaqirishi kerak —
  implementatsiyada shu ham tuzatiladi (egasi tasdiqlasa).

## Tavsiya — bir qatorda

**5-band B + 4-band A+C:** uchta vazifa kartasi («O'zim chizaman» → bitta ekranli eni/bo'yi/
balandlik formasi, «Kamera orqali» → skaner, qurilma mosligi oldindan ko'rinadi, «Tayyor
namuna» → bitta xona yoki butun korobka kvartira), har yo'l «Smetani ko'rish» bilan tugaydi;
backend o'zgarmaydi.

## Chegaradan tashqari

Yangi paketlar, pullik AI/render, Studio (web) o'zgarishlari, versiya oshirish.
