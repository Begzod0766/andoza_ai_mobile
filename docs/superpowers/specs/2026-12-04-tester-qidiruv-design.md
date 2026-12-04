# Testerlar takliflari: qidiruv (15, 16-bandlar) — dizayn

Sana: 2026-12-04 · Holati: **taklif, egasi tanlashi kutilmoqda** (kod yozilmagan).
Manba: `my_bot/docs/handoff/fourtinity-bugs/README.md`, B bo'limi, 15–16-bandlar;
skrinshotlar 367547 (Ustalar xaritasi), 367548 (Shop qidiruvi).

## Mahsulot yo'nalishiga bog'liqligi

Korobka egasining smeta yo'lida qidiruv **ikkinchi qadam**: smetadagi materialni
do'kondan topish (16) va ishni bajaradigan ustani topish (15). Tavsiya — mavjud kodni
qayta ishlatadigan, backend talab qilmaydigan kichik o'zgarishlar. 16-band ustuvorroq
(smeta → do'kon yo'li), 15-band ikkinchi.

## Hozirgi holat (kod bo'yicha)

### Ustalar (`/masters/u1`, `u1_masters_intro_screen.dart`)
- Qidiruv — **faqat lokal filtr, faqat ism bo'yicha** (`name.contains`). «Elektrik» deb
  yozilsa, kasb bo'yicha topmaydi.
- Kasb chiplari ham lokal. Natijalar faqat xaritadagi pinlarda; xarita natijalarga
  siljimaydi (367547: butun dunyo ko'rinib turibdi).
- Ro'yxat tugmasi alohida `/masters/u3` ekranini ochadi — u yerda qidiruv va chiplar yo'q.
- Ma'lumot: `GET /ustalar` bir marta to'liq yuklanadi. Backendda `q` (ism) va
  `sort=rating|price_asc|price_desc` bor, lekin ilova ularni yubormaydi.
- Haqiqiy maydonlar: `rating`, `jobs_count`, `price_min/max`, `verified`, `district`,
  `lat/lng` (bo'sh bo'lishi mumkin). **Yo'q:** sharhlar soni, masofa, «onlayn» —
  ilovada `isOnline: true` va `reviewCount = jobsCount` sun'iy to'ldirilgan; dizaynda
  bular ko'rsatilmasligi kerak.

### Do'kon (`/shop/s1`, `s1_shop_home_screen.dart`)
- Qidiruv maydoni joyida, server orqali (350 ms debounce) — grid shu yerda almashadi.
  Klaviatura ochilganda kategoriyalar va natijalar ko'rinmay qoladi (367548).
- **Alohida qidiruv sahifasi allaqachon bor:** `/shop/search`
  (`e10_search_results_screen.dart`) — faqat Enter bosilganda ochiladi. Chiplari: Hammasi /
  Loyiham uchun / Arzonroq / Reyting (reyting chipi hozir hech narsa qilmaydi).
- Backend: `GET /materials?q=` va `GET /furniture?q=`; taklif (suggest) endpointi yo'q.

## 16-band: Do'kon qidiruvi — variantlar

### A — Maydonni bosish mavjud `/shop/search` ni ochadi (**tavsiya**)

S1 dagi maydon faqat «tugma» bo'ladi (yozib bo'lmaydi); bosilganda `/shop/search`
avtomatik fokus bilan ochiladi. Bo'sh holatda takliflar:

```
┌─────────────────────────────────────────┐
│ ←  [🔍 Material qidirish...        ✕]   │
│                                         │
│ Oxirgi qidiruvlar                       │  ← qurilmada saqlanadi
│ 🕘 laminat   🕘 oboy oq   🕘 kafel 60    │     (shared_preferences)
│                                         │
│ Loyihangiz uchun                        │  ← loyiha bo'lsa: smetadagi
│ [Laminat] [Oboy] [Gips] [Bo'yoq]        │     kategoriyalar
│                                         │
│ Kategoriyalar                           │
│ Bo'yoq · Oboy · Laminat · Kafel ·       │  ← ShopCategory
│ Santexnika · Elektr · Eshik · Deraza    │
└─────────────────────────────────────────┘
```

Yozila boshlanganda — hozirgi natija ro'yxati (server qidiruvi).

- ➕ Sahifa bor, faqat kirish nuqtasi va bo'sh holat o'zgaradi; kichik ish.
- ➕ Backend o'zgarmaydi (takliflar — lokal tarix + kategoriyalar + smeta).
- ➖ S1 dagi joyida qidiruv kodi olib tashlanadi (yoki ishlatilmay qoladi).
- Qo'shimcha: ishlamaydigan «Reyting» chipini yashirish (ma'lumot yo'q).

### B — S1 da joyida qidiruv qoladi, fokusda to'liq ekran qatlam

- ➕ Navigatsiya o'zgarmaydi.
- ➖ Ikki joyda bir xil qidiruv (S1 qatlami va E10); kod takrorlanadi.

### C — Server tomonida takliflar (autocomplete)

Yozish paytida `GET /materials/suggest?q=` dan nomlar.

- ➕ Eng boy tajriba.
- ➖ Backend endpointi kerak; hozirgi katalog hajmida lokal tarix + kategoriyalar yetarli.

## 15-band: Ustalar qidiruvi — variantlar

### A — Qidiruv bosilganda ro'yxat ko'rinishi + takliflar (**tavsiya**)

Xarita asosiy ekran bo'lib qoladi. Qidiruv maydoni bosilganda to'liq ekran ro'yxat ochiladi:

```
┌─────────────────────────────────────────┐
│ ←  [🔍 Qanday usta kerak?          ✕]   │
│ [Hammasi] [⚡ Elektrik] [🔧 Santexnik] … │  ← chiplar shu yerda ham
│                                         │
│ (bo'sh holat) Ko'p qidiriladi:          │
│ ⚡ Elektrik · 🔧 Santexnik · 🧱 Kafelchi │  ← kasblar
│                                         │
│ Eng yuqori reytingli ustalar            │  ← tavsiyalar: rating bo'yicha
│ ┌─────────────────────────────────────┐ │     top 5 (verified oldin)
│ │ (avatar) Aziz · Elektrik  ✓         │ │
│ │ ★ 4.8 · 37 ta ish · Yunusobod       │ │
│ │ 150 000 – 400 000 so'm          ›   │ │
│ └─────────────────────────────────────┘ │
│ ...                                     │
│                         [🗺 Xaritada]    │  ← natijalarni xaritada ko'rish
└─────────────────────────────────────────┘
```

- Yozilganda moslik: **ism + kasb nomi (3 tilda) + tuman**. «elek» → «Elektrik» chipi
  taklif qilinadi va o'sha kasbdagi ustalar chiqadi.
- Saralash: tasdiqlangan (verified) → reyting → ishlar soni.
- «Xaritada» bosilsa — filtrlangan natijalar bilan xaritaga qaytadi va xarita
  natijalarni sig'diradi (`fitCamera`); `lat/lng` yo'q ustalar faqat ro'yxatda.
- Hozirgi `/masters/u3` ro'yxati shu ekranga birlashadi.
- Ko'rsatilmaydi: «onlayn», masofa, sharhlar soni (ma'lumot yo'q).
- ➕ Backend o'zgarmaydi: ma'lumot allaqachon to'liq yuklangan, filtr lokal.
- ➖ O'rtacha hajm (yangi ekran, eski u3 almashtiriladi).

### B — Ro'yxat standart ko'rinish, xarita ikkinchi

Ustalar tabi ro'yxat bilan ochiladi, tepada «Ro'yxat | Xarita» almashtirgich.

- ➕ Ko'pchilik ro'yxatni afzal ko'radi; tester talabiga to'g'ridan-to'g'ri javob.
- ➖ Xarita (do'kon/usta joylashuvi) ko'rinmay qoladi; ko'p ustada `lat/lng` hali yo'q
  (bug 3 — usta lokatsiyasi tuzatilmoqda), shuning uchun hozircha bu ham mantiqli.

### C — Server qidiruviga o'tish

`GET /ustalar?q=&sort=rating` dan foydalanish.

- ➕ Ustalar ko'payganda kengayadi.
- ➖ Backend `q` faqat ism bo'yicha — kasb bo'yicha qidirish uchun backend o'zgarishi kerak;
  hozirgi hajmda lokal filtr tezroq.

## Backend o'zgarishi

**Tavsiya qilingan variantlar uchun kerak emas.** 16-C yoki 15-C tanlansa — kerak.

## Tavsiya — bir qatorda

**16-A + 15-A:** Do'kon qidiruv maydonini bosganda mavjud alohida qidiruv sahifasi ochiladi
(oxirgi qidiruvlar, loyiha uchun kategoriyalar bilan); Ustalarda qidiruv bosilganda
ro'yxat ochiladi — ism/kasb/tuman bo'yicha moslik, eng yaxshi reytingli tavsiyalar va
«Xaritada» tugmasi; backend o'zgarmaydi.

## Chegaradan tashqari

Server autocomplete, masofa bo'yicha qidiruv (geolokatsiya paketi), versiya oshirish.
