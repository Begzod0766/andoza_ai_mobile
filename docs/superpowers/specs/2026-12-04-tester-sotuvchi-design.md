# Testerlar takliflari: sotuvchi ekranlari (10–14-bandlar) — dizayn

Sana: 2026-12-04 · Holati: **taklif, egasi tanlashi kutilmoqda** (kod yozilmagan).
Manba: `my_bot/docs/handoff/fourtinity-bugs/README.md`, B bo'limi, 10–14-bandlar;
skrinshotlar 367531, 367533 (Yangi mahsulot), 367536 (sotuvchining Uy sahifasi),
367539 (Profil), 367542 (Mahsulotlarim → Oboylar).

## Mahsulot yo'nalishiga bog'liqligi

Founder tahlili (2026-12-04): korobka egasi uchun smeta yo'li birinchi, **qolgan
kengliklar muzlatiladi**. Sotuvchi tomoni — shunday kengliklardan biri. Lekin smeta
ma'nosi do'kondagi haqiqiy narxlarda: sotuvchi oboy/mahsulotni oson qo'shib, narxini
yangilab tursa, korobka egasining smetasi to'g'riroq bo'ladi. Shu sababli tavsiya —
**arzon, xavfsiz o'zgarishlar** (10, 12–14), katta «sotuvchi rejimi» (11 to'liq) keyinga.

## Hozirgi holat (kod bo'yicha)

- **Rollar:** `GET /account/roles` → `user`, `shop_owner` (do'koni bor), `usta`, `admin`
  (`AccountRoles`, `lib/models/business_profile.dart`). Bazada rol ustuni yo'q.
  «Mebel ishlab chiqarish» — rol emas, hammaga ko'rinadigan `/mebel` WebView.
- **Uy (`/`)** rolga qaramaydi: hamma uchun `HomeWithProjectsScreen` (loyiha kartasi,
  «Davom etish»). Sotuvchida ham — bo'sh joy shu (367536).
- **Pastki menyu** rolga qaramaydi: Uy, Do'kon, «+», Ustalar, Profil.
- **Yangi mahsulot** (`add_product_screen.dart`): eng tepada «Oboy qo'shmoqchimisiz? —
  Oboy qo'shish» qatori → `/business/add-wallpaper`. Keyin mebel rasmi va 3D model shakli.
- **Mahsulotlarim** (`shop_products_screen.dart`): Mebel / Oboylar tablari.
  - Mebel: qatorni bosish → pastki oyna (nom, narx, uslub) + o'chirish; ko'rinish tugmasi.
  - **Oboylar: qatorni bosish allaqachon tahrirlash ekranini ochadi** (`AddWallpaperScreen`
    `wallpaper:` bilan). Lekin buni ko'rsatadigan belgi yo'q — faqat qizil savat
    ko'rinadi, shuning uchun tester «faqat o'chirish bor» deb o'yladi.
- **Backend** (`andoza_ai/backend/app/routers/seller.py`):
  - `PATCH /seller/wallpapers/{id}` bor: nom, narx, eni, rulon uzunligi, rasm (multipart).
    Tasdiqlangan oboyning **rasmini** almashtirish 409 qaytaradi; rad etilgan oboy
    tahrirlansa — qayta `pending` ga o'tadi.
  - `PATCH /seller/furniture/{id}` bor (GLB almashtirilmaydi).
  - `GET /seller/furniture` (sahifalangan, `thumbnail_url` bilan), `GET /seller/wallpapers`
    (bitta `url` rasm), `GET /seller/stats` — sotuvchi bosh sahifasi uchun yetarli.

## 10-band: «Oboy qo'shish» havolasi

### A — «Nima qo'shasiz?» tanlovi (**tavsiya**)

«Yangi mahsulot» ochilishidan oldin pastki oyna:

```
┌─────────────────────────────────────────┐
│ Nima qo'shasiz?                         │
│ ┌──────────────────┐ ┌────────────────┐ │
│ │ 🛋  Mebel         │ │ 🧻  Oboy        │ │
│ │ Rasmidan 3D model│ │ Rasm, narx,    │ │
│ │ yaratamiz        │ │ rulon o'lchami │ │
│ └──────────────────┘ └────────────────┘ │
└─────────────────────────────────────────┘
```

Mebel → hozirgi `add_product_screen` (tepadagi oboy qatori **olib tashlanadi**),
Oboy → `/business/add-wallpaper`. «Mahsulotlarim» dagi FAB hozir ham tabga qarab ishlaydi —
o'zgarmaydi.

- ➕ Ikki xil mahsulot boshidanoq ajraladi; mebel formasi tozalanadi.
- ➖ Biznes ekranidan qo'shishda bitta qo'shimcha bosish.

### B — Havolani pastga, alohida karta qilib tushirish

Mebel formasining oxirida (tugmadan keyin): «Oboy sotasizmi? Oboy alohida qo'shiladi ›».

- ➕ Eng kichik o'zgarish.
- ➖ Oboy sotuvchisi uni topish uchun butun mebel formasini aylantiradi.

### C — Tepada segment: «Mebel | Oboy»

- ➕ Bir ekranda almashadi.
- ➖ Ikki formani bitta ekranga sig'dirish; to'ldirilgan maydonlar almashganda yo'qolishi
  mumkin — chalkashlik.

## 11, 12, 13-bandlar: sotuvchi profili va bosh sahifasi

### A — To'liq «Sotuvchi rejimi»

`shop_owner` uchun Uy → sotuvchi paneli, «+» → «Mahsulot qo'shish», Studio va yangi loyiha
faqat Profil → «Xaridor rejimiga o'tish» orqali.

- ➕ 11-band to'liq: sotuvchi faqat modellarini ko'radi.
- ➖ Katta ish (menyu, router, rejim holati); sotuvchi ham uy egasi bo'lishi mumkin —
  o'z loyihasini yo'qotib qo'yadi; muzlatilgan kenglikka katta sarf.

### B — Uy sahifasida «Mening do'konim» bloki (**tavsiya**)

`isShopOwner` bo'lsa Uy sahifasida loyiha kartasidan **yuqorida** (loyiha yo'q bo'lsa —
yagona blok) sotuvchi bloki:

```
┌─────────────────────────────────────────┐
│ Mening do'konim · Tasdiqlangan          │
│ 12 mahsulot · 2 tekshiruvda · 1 rad     │  ← GET /seller/stats
│                                         │
│ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ →  │  ← gorizontal ro'yxat,
│ │ rasm │ │ rasm │ │ rasm │ │  +   │    │     GET /seller/furniture +
│ │Divan │ │Tulqin│ │Stol  │ │Qo'sh-│    │     /seller/wallpapers,
│ │1.2mln│ │150k  │ │⏳    │ │ ish  │    │     holat belgisi bilan
│ └──────┘ └──────┘ └──────┘ └──────┘    │
│ Hammasini ko'rish ›                     │  ← Mahsulotlarim
└─────────────────────────────────────────┘
│ Mening uyim (loyiha kartasi) ...        │  ← mavjud, o'zgarmaydi
```

- Kartani bosish → shu mahsulotni tahrirlash; «+» → 10-banddagi «Nima qo'shasiz?».
- 13-band (Biznesim faqat menyu ichida) shu blok bilan hal bo'ladi: do'kon bosh sahifada.
- 11-band qisman: Studio olib tashlanmaydi, lekin sotuvchi ilovani ochganda birinchi
  ko'radigani — o'z modellari.
- ➕ Kichik, xavfsiz; loyiha yo'li va korobka egasi ekranlariga tegmaydi.
- ➕ Backend o'zgarmaydi.
- ➖ 11-band so'zma-so'z bajarilmaydi (Studio kirishi qoladi).

### C — Faqat Profil ekranida do'kon kartasi

Profilda menyu qatori o'rniga rasmli do'kon kartasi.

- ➕ Eng arzon.
- ➖ 12-band (Uy sahifasidagi bo'sh joy) hal bo'lmaydi.

## 14-band: Oboylarni tahrirlash

Tahrirlash **allaqachon bor** (qatorni bosish). Muammo — ko'rinmasligi.

### A — Aniq «Tahrirlash» belgisi (**tavsiya**)

```
┌─────────────────────────────────────────┐
│ [rasm] Tulqin                    ✏️  🗑  │
│        150 000 so'm · 100 sm × 10 m     │
│        Tasdiqlangan                     │
└─────────────────────────────────────────┘
```

- Har qatorda qalam belgisi (savatdan oldin), Mebel tabida ham xuddi shunday.
- Tahrirlash ekranida tasdiqlangan oboy rasmi ustida izoh: «Tasdiqlangan oboy rasmini
  almashtirib bo'lmaydi — yangi oboy qo'shing» (backend 409 qaytaradi; hozir xato
  sifatida chiqadi).
- Rad etilgan oboy tahrirlansa: «Saqlangach qayta tekshiruvga yuboriladi» degan izoh.
- ➕ Backend o'zgarmaydi; ish kichik.

### B — Qatorni surish (swipe) bilan «Tahrirlash / O'chirish»

- ➖ Surish ham yashirin amal; tester muammosi qoladi.

### C — Tasdiqlangan oboy rasmini ham almashtirishga ruxsat (backend)

`PATCH /seller/wallpapers/{id}` da tasdiqlangan oboy rasmini qabul qilib, holatni
`pending` ga qaytarish.

- ➕ Sotuvchi uchun to'liq erkinlik.
- ➖ Backend o'zgarishi; o'zgarish paytida oboy do'kondan yo'qolib turadi (moderatsiya).
  Hozircha shart emas — kerak bo'lsa keyin.

## Backend o'zgarishi

**Tavsiya qilingan variantlar uchun kerak emas.** Hammasi mavjud endpointlar orqali.
Faqat 14-C tanlansa — backend (andoza_ai) o'zgarishi kerak.

## Tavsiya — bir qatorda

**10-A + 12/13-B + 14-A:** «Nima qo'shasiz? Mebel / Oboy» tanlovi (oboy havolasi mebel
formasidan olinadi), sotuvchining Uy sahifasida rasmli «Mening do'konim» bloki, oboy va
mebel qatorlarida ko'rinadigan ✏️ belgisi; Studio olib tashlanmaydi (11 to'liq — keyin),
backend o'zgarmaydi.

## Chegaradan tashqari

To'liq sotuvchi rejimi (11-A), backend o'zgarishlari, pullik AI/render, versiya oshirish.
