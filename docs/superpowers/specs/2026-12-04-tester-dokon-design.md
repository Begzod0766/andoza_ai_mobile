# Testerlar takliflari: do'kon (8, 9-bandlar) — dizayn

Sana: 2026-12-04 · Holati: **taklif, egasi tanlashi kutilmoqda** (kod yozilmagan).
Manba: `my_bot/docs/handoff/fourtinity-bugs/README.md`, B bo'limi, 8–9-bandlar
(skrinshot yo'q).

## Mahsulot yo'nalishiga bog'liqligi

- **8-band (miqdor)** — korobka egasi smetadan materialni savatga solayotganda miqdor eng
  muhim raqam (necha rulon, necha m²). Bu smeta yo'liga to'g'ridan-to'g'ri xizmat qiladi.
- **9-band (do'kon lokatsiyasi)** — sotuvchi tomoni (muzlatilgan kenglik). Lekin
  xaridorga «do'kon qayerda» degan ishonch beradi; ish kichik bo'lsa qilinadi.

## Hozirgi holat (kod bo'yicha)

### Miqdor
- **Mahsulot sahifasi** (`s3_product_detail_screen.dart`): `[−] 12 rulon [+]`, tugmalar
  36×36, ikonka 20, raqam 16 pt. Raqamni qo'lda yozib bo'lmaydi.
- **Savat** (`s5_shopping_cart_screen.dart`): `IconButton` doira ikonkalar 20, raqam 14 pt,
  yonida yopish 18 — barmoq bilan bosish qiyin.
- Birliklar xom ko'rsatiladi: `m2` (`m²` emas), `rulon`, `qop`, `dona`, `litr`, `komplekt`.
- E10 qidiruv qatorida faqat bitta «+» (1 dona qo'shadi).

### Do'konga ariza
- `business_apply_screen.dart` (`/business/apply/shop`): nom, tuman (erkin matn), telefon,
  telegram → `POST /seller/store`.
- **Backend `Store` modelida manzil va `lat/lng` yo'q** (model, sxema, ilova). `Usta`
  modelida `lat/lng` bor, lekin API qabul qilmaydi.
- Ilovada **qayta ishlatiladigan xaritadan joy tanlash vidjeti yo'q**; `flutter_map` +
  `latlong2` bor, `geolocator` yo'q.
- Bug 3 (usta lokatsiyasi) alohida sessiyada tuzatilmoqda — o'sha yerda xarita tanlagich
  paydo bo'lsa, 9-band uni qayta ishlatishi kerak.

## 8-band: miqdor ko'rsatkichi — variantlar

### A — Katta stepper + raqamni qo'lda kiritish (**tavsiya**)

```
Mahsulot sahifasi                      Savat qatori
┌───────────────────────────────┐      ┌───────────────────────────────┐
│ Miqdor                        │      │ [rasm] Laminat Kronospan    ✕ │
│ ┌────┐ ┌──────────────┐ ┌────┐│      │        85 000 so'm / m²       │
│ │ −  │ │  12 rulon    │ │ +  ││      │ ┌───┐ ┌──────────┐ ┌───┐      │
│ └────┘ └──────────────┘ └────┘│      │ │ − │ │ 24 m²    │ │ + │ 2.0mln│
│  48×48   20 pt, bosilsa       │      │ └───┘ └──────────┘ └───┘      │
│          raqam klaviaturasi   │      │  44×44  18 pt                 │
│ Jami: 1 800 000 so'm          │      └───────────────────────────────┘
└───────────────────────────────┘
```

- Tugmalar: mahsulot sahifasida 48×48, savatda 44×44 (iOS/Material minimal bosish
  maydoni); ikonka 24.
- Raqam 20 pt (savatda 18 pt), bosilsa raqamli klaviatura bilan kiritish
  (1–9999, savatda server chegarasi 100 000).
- Birlik chiroyli: `m2` → `m²`, l10n orqali (`rulon`/`рулон`/`roll`).
- Jami narx stepper ostida darhol yangilanadi.
- Savatdagi ✕ yuqori burchakka ko'chadi — stepper bilan yonma-yon bo'lmaydi.
- ➕ Backend o'zgarmaydi; kichik ish.

### B — Faqat o'lchamlarni kattalashtirish

- ➕ Eng kichik o'zgarish.
- ➖ Katta miqdorni (masalan 120 m²) hali ham + bilan bosib chiqish kerak.

### C — A + «Loyihangiz uchun kerak: N» (smeta bilan bog'lash)

Mahsulot loyiha smetasidagi kategoriyaga mos kelsa, stepper ustida:
«Loyihangiz uchun taxminan **14 rulon** kerak — [Shuncha qo'shish]».

- ➕ Korobka smeta yo'liga eng kuchli bog'lanish: smetadan to'g'ri miqdor savatga.
- ➖ Smeta qatori ↔ mahsulot birligini moslash kerak (`smeta_key`, `pack_size`); hajm
  kattaroq. Smeta raqamlari «taxminiy» deb yoziladi (PR #88 qoidasi).
- Tavsiya: A hozir, C — smeta yo'li bo'yicha keyingi qadam sifatida alohida dizayn.

## 9-band: do'kon lokatsiyasi — variantlar

### A — Manzil + xaritada belgilash (**tavsiya**)

```
┌─────────────────────────────────────────┐
│ ←  Do'kon arizasi                       │
│ Do'kon nomi      [               ]      │
│ Tuman            [Yunusobod     ▾]      │
│ Manzil           [Bozor ko'chasi 12]    │  ← yangi, majburiy
│ Mo'ljal          [Metro yonida   ]      │  ← yangi, ixtiyoriy
│ ┌─────────────────────────────────────┐ │
│ │        (xarita, markazda 📍)        │ │  ← yangi: xaritani surib
│ │    Xaritani surib joyni belgilang   │ │     pinni do'kon ustiga
│ └─────────────────────────────────────┘ │     keltiradi (ixtiyoriy)
│ Telefon / Telegram ...                  │
│ [          Ariza yuborish           ]   │
└─────────────────────────────────────────┘
```

- Xarita tanlagich — yangi umumiy vidjet `LocationPickerField` (`flutter_map`, markazda
  qotgan pin, xarita suriladi). Yangi paket kerak emas; GPS tugmasi yo'q (geolocator
  qo'shilmaydi). Bug 3 sessiyasida shunday vidjet yozilsa — o'sha qayta ishlatiladi.
- Biznes ekranida «Do'kon ma'lumotlari»da ham tahrirlanadi (`PATCH /seller/store`).
- **Backend o'zgarishi kerak** (andoza_ai):
  - `Store` modeliga `address` (str, ≤200), `landmark` (str, ≤120, nullable), `lat`,
    `lng` (float, nullable) + Alembic migratsiya.
  - `StoreApply`, `SellerStoreUpdate`, `SellerStoreOut` sxemalariga shu maydonlar;
    `lat` 37–46, `lng` 55–74 (O'zbekiston chegarasi) tekshiruvi.
  - Mavjud do'konlar uchun maydonlar bo'sh qoladi (eski ilova buzilmaydi).
- ➕ Admin arizani tekshirganda do'kon qayerdaligini ko'radi; keyin xaridorga
  «Do'kon manzili» va xaritada ko'rsatish mumkin.
- ➖ Backend + migratsiya + mobil — uch qism.

### B — Faqat matnli manzil va mo'ljal

- ➕ Xaritasiz, kichik ish; backendda faqat 2 ta matn maydoni.
- ➖ Koordinata yo'q — keyin xaritada ko'rsatib bo'lmaydi.

### C — «Hozir do'kondaman» GPS tugmasi

- ➕ Bir bosishda aniq joy.
- ➖ Yangi paket (`geolocator`) va joylashuv ruxsati (iOS/Android matnlari, App Store
  izohi); sotuvchi arizani do'kondan tashqarida to'ldirishi mumkin.

## Backend o'zgarishi

- 8-band: **kerak emas** (8-C ham mavjud smeta ma'lumotidan foydalanadi).
- 9-band: **kerak** (A yoki B tanlansa) — `Store` ga manzil/koordinata maydonlari va
  migratsiya, `andoza_ai` repoda alohida PR.

## Tavsiya — bir qatorda

**8-A + 9-A:** miqdor tugmalari 48/44 pt, raqam katta va bosib yoziladigan, birlik `m²`
ko'rinishida (backend yo'q); do'kon arizasida manzil, mo'ljal va xaritada pin
(backendda `Store`ga `address/landmark/lat/lng` + migratsiya kerak). 8-C (smetadan
miqdor) — keyingi alohida dizayn.

## Chegaradan tashqari

GPS/geolocator, xaridorga do'kon xaritasini ko'rsatish, pullik xizmatlar, versiya oshirish.
