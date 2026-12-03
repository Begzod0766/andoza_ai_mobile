# Xona turlari bo'yicha foydalanuvchi QA — 2026-12

Sana: 2026-12-03. Prod (andozaai.uz, Hetzner), iOS simulyatori, ilova `uz.andozaai.app`
debug build, prod sozlamalari bilan (origin/main 6afa7e6, #83 bilan).
Reja: `docs/superpowers/plans/2026-12-03-xona-turlari-qa.md`.

Baholash: ✅ = 1, ⚠️ = 0.5, ❌ = 0. Foiz = ballar ÷ amallar soni.
«Tuzatish joyi»: **mobil** (shu repo) yoki **web** (andoza_ai, Studio).

## Umumiy jadval

| Xona turi | Amallar | ✅ | ⚠️ | ❌ | Foiz |
|---|---|---|---|---|---|
| Mehmonxona | | | | | |
| Yotoqxona | | | | | |
| Bolalar | | | | | |
| Kabinet | | | | | |
| Balkon | | | | | |
| Oshxona | | | | | |
| Hammom | | | | | |
| Mehmon: hammom | | | | | |
| Mehmon: mehmonxona | | | | | |

## Xatolar (og'irligi bo'yicha)

### Birinchi topilma: server ko'chishidan keyin akkauntdan chiqib qolish

**Nima bo'ldi.** «iPhone 17 Pro (Andoza)» da egasi 2026-12-03 ertalab kirgan edi
(oldingi QA yozuvi: o'sha kuni ~04:00 UTC da qayta kirgan). Prod build ustidan
o'rnatildi (ilova o'chirilmadi, secure storage saqlanib qoldi). Sovuq startda
`GET /auth/me` → **401**, ilova kirish ekraniga tushdi. Logda `/auth/refresh` yo'q.

**Kod nima deydi (faqat o'qildi):**
- `lib/services/api_client.dart:203` — 401 kelganda `QueuedInterceptorsWrapper`
  refresh tokenni `Cookie: refresh_token=…` bilan `/auth/refresh` ga yuboradi.
  Bu so'rov **`_refreshDio`** orqali ketadi (`:82`, interceptor'siz). Logger faqat
  asosiy `_dio` da, shuning uchun refresh **har doim logda ko'rinmaydi**.
  «Logda yo'q» = «chaqirilmadi» degani emas.
- `lib/repositories/auth_repository.dart:306` — sovuq startda refresh token
  storage'dan tiklanadi. Refresh javobida `access_token` bo'lmasa →
  `_handleRefreshFailure` → `storage.clear()` (`auth_provider.dart:43`) →
  `getCurrentUser` null → `checkAuth` sessiyani tozalaydi → `SignInHistory`
  bor bo'lgani uchun `/login` (`auth_provider.dart:270`).
- Demak mobil kod refresh qilishga urinadi; refresh **server tomonidan rad
  etilgan** (yoki refresh token yo'q bo'lgan).

**Server nima deydi** (andoza_ai `backend/app/core/security.py`, `config.py`):
tokenlar holatsiz JWT, `SECRET_KEY` bilan imzolangan, ichida `tv`
(`token_version`). Refresh 30 kun amal qiladi (`REFRESH_TOKEN_EXPIRE_DAYS=30`).
Rad etilishining mumkin bo'lgan sabablari:
1. **Yangi serverda `SECRET_KEY` boshqa** — eski serverda berilgan hamma tokenlar
   yaroqsiz. Bunda **hamma** mobil foydalanuvchilar bir marta chiqib ketadi.
2. Egasining `token_version` oshirilgan (parol almashtirish, «hamma qurilmadan chiqish»).
3. Refresh 30 kundan eski — bu holatga to'g'ri kelmaydi (kirish <1 kun oldin).

**Og'irligi:** sabab 1 bo'lsa — **jiddiy** (bir martalik). Hamma foydalanuvchi
ilovani ochganda qayta kirishga majbur bo'ladi, mehmonlar esa (ularning refresh
tokeni ham rad etiladi) xonalarini yo'qotadi. Sabab 2 bo'lsa — faqat shu
akkaunt, xato emas. **Tekshirish kerak (server kirish huquqi bilan):** eski
(189.74.96.11) va yangi (88.198.10.236) serverdagi `SECRET_KEY` bir xilmi.
Mobil kod to'g'ri ishlagan. **Tuzatish joyi:** server sozlamasi (andoza_ai deploy),
mobil emas.

**Yangilanish (17:44 UTC) — sabab SECRET_KEY emas, og'irligi BLOKLOVCHI.**
Egasi ~17:05 UTC da qayta kirdi (`POST /auth/login`). ~40 daqiqadan keyin, hech
qanday deploy bo'lmagan holda (oxirgi deploy 16:31 UTC), ilova yana kirish ekraniga
tushdi: `GET /apartments`, `/rooms/…` → 401, refresh oqimi sessiyani tozaladi.
Access token 30 daqiqa yashaydi (`ACCESS_TOKEN_EXPIRE_MINUTES=30`), demak **yangi
berilgan refresh token bilan ham yangilanish ishlamadi**. Bu har bir foydalanuvchini
~30 daqiqada chiqarib yuborishi mumkin. Prod'ga zararsiz tekshiruv: soxta cookie bilan
`POST /auth/refresh` → 401 «Invalid or expired refresh token», cookie'siz → «Refresh
token missing». Demak nginx cookie'ni o'tkazadi.

Mobil kodda topilgan ikki zaif joy (faqat o'qildi):
- `api_client.dart:236-262` — 401 interceptor'da refresh **har qanday** xato bilan
  tugasa (timeout, 5xx, tarmoq) `_handleRefreshFailure` → `storage.clear()` → logout.
  `refreshNow()` (`:157`) esa faqat 401/403 da tozalaydi, interceptor esa farqlamaydi.
- `api_client.dart:271-277` — refresh **muvaffaqiyatli** bo'lsa ham, qayta yuborilgan
  so'rov 2xx bo'lmasa (masalan 404 yoki 500) yana `_handleRefreshFailure` → logout.

Aniq sabab (server refresh'ni rad etdimi yoki qayta yuborilgan so'rov yiqildimi)
logdan ko'rinmaydi. Server logida 17:35–17:45 UTC dagi `POST /api/v1/auth/refresh`
status kodini ko'rish kerak. **Tuzatish joyi:** mobil (refresh xatosini 401/403 va
boshqalarga ajratish; qayta yuborilgan so'rov xatosida logout qilmaslik) +
server tekshiruvi.

**Kichik (mobil):** refresh so'rovi logga tushmaydi (`_refreshDio` da logger yo'q),
shuning uchun bunday holatni logdan aniqlab bo'lmaydi. Tana logga yozilmasligi
kerak (CLAUDE.md), lekin yo'l va status kodi yozilsa yetadi.

### Bloklovchi

### Jiddiy

### Kichik

---

## User qismi («QA sinov» loyihasi, «iPhone 17 Pro (Andoza)»)

### Mehmonxona

Katta o'lcham: 8.0 × 6.0 m, shift 2.7 m, eshik 90×205 (A), deraza 120×140 (B).
Studio bosqichlari: Suvoq → Shpaklovka → Bo'yoq/Oboi → Pol → Montaj (elektr) →
Chiroq → Mebel → Tayyor xona (⋮ → Bosqich). Devor/eshik/deraza tahriri ⋮ →
«O'lcham, eshik va derazalar» da.

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|
| 1 | Wizard | «Yangi loyiha» → 3D Master → xona turi | ✅ | 7 tur chip bilan, tanlangan belgilanadi | |
| 2 | Wizard | Shift balandligi | ⚠️ | Chiplar (2.5/2.7/3.0/3.2) va «Aniq qiymat» maydoni ekranning pastida yashirin, yuqori yarmini 3D rasm egallaydi; scroll qilmasa default 2.80 bilan o'tib ketadi. **Mobil** | mehmonxona-01 |
| 3 | Wizard | Devor uzunligi (8.0 va 6.0 m) | ⚠️ | Faqat slayder (1–10 m, 0.1 qadam ≈ 3 pt). Aniq sonni tushirish uchun bir necha urinish kerak, raqam yozib bo'lmaydi. **Mobil** | |
| 4 | Wizard | Eshik qo'shish (A) | ✅ | 90×205, joylashuv slayderi bilan | |
| 5 | Wizard | Deraza qo'shish (B) | ⚠️ | «Deraza» tanlanganda o'lcham eshikniki (90×205) bo'lib qoladi; eshik ro'yxatida deraza o'lchamlari (165×180, 120×140) aralash. Preview'da deraza poldan shiftgacha chiziladi (Studio'da poldan 0.9 m — to'g'ri). **Mobil** | mehmonxona-02, -03 |
| 6 | Wizard | Xulosa (pol/devor/perimetr) | ✅ | 48.0 m², devor netto 72.1 m² (28×2.7 − 1.85 − 1.68), P 28 m — hammasi to'g'ri | |
| 7 | Wizard | Studio'ga o'tish | ✅ | «Bezashni boshlash» → ~8 s da 3D | |
| 8 | Pol | Parket «Chevron» (Suvoq bosqichida turib) | ⚠️ | 3D'da hech narsa o'zgarmadi, faqat undo yoqildi; pol faqat «Pol» bosqichida ko'rinadi, foydalanuvchiga aytilmaydi. Naqsh nomlari inglizcha (Chevron, Double Herringbone, Wood Strip, Brick Bond). **Web** | mehmonxona-04 |
| 9 | Suvoq | Suvoq qatlami / material | ⚠️ | Bosqich ko'rinishi bor (devor kulrang), lekin devorni bossa faqat Rang/Oboy/Kafel/Elektr; suvoq materiali tanlab bo'lmaydi va smetada suvoq qatori yo'q. **Web** | |
| 10 | Shpaklovka | Bosqichga o'tish | ✅ | Devorlar oq bo'ladi | |
| 11 | Bo'yoq | Devorga rang («Oltin») | ✅ | Darhol, «Saqlandi» | |
| 12 | Bo'yoq | Boshqa devorga gulqog'oz | ⚠️ | Ishladi, lekin ba'zi gulqog'oz nomlari fayl nomi: «(21).jpg». **Web (katalog ma'lumoti)** | mehmonxona-06 |
| 13 | Umumiy | Undo / redo | ✅ | Gulqog'oz olib tashlandi va qaytdi | |
| 14 | Pol | Pol bosqichida parket ko'rinishi + plintus | ✅ | Chevron + oq plintus | |
| 15 | Pol | Naqsh yo'nalishi (Pol paneli → Burilish 90°) | ✅ | Laminat/Kafel/Beton ham panelda; sozlamalar boy | |
| 16 | Montaj | Rozetka qo'yish | ✅ | Devor → Elektr → «Ikkita rozetka» | |
| 17 | Montaj | Rozetkani surish | ⚠️ | Standart kamerada rozetka 3–4 pt, bosib bo'lmaydi; zoom qilgandan keyin surildi | |
| 18 | Montaj | Rozetkani o'chirish | ⚠️ | Oddiy bosish hech narsa qilmaydi; faqat uzoq bosishda «O'chirish» chiqadi, foydalanuvchi buni topmaydi. **Web** | |
| 19 | Chiroq | Qandil qo'yish | ⚠️ | Shift faqat kamera xona ichida bo'lsa bosiladi. Halqa yuqori tugmalar ostiga tushadi. «Downlight» inglizcha. **Web** | |
| 20 | Chiroq | Qandil qo'yilgandan keyin kamera | ❌ | Qandil kameraga juda yaqin tushdi va butun ekranni to'sdi. Barcha teginishlar qandilga ketdi: aylantirish, zoom, devorni bosish ishlamadi. Kamera menyusi (1-kamera) ham qaytarmadi. Faqat qandilni uzoq bosib o'chirgandan keyin tiklandi. **Web** | mehmonxona-07 |
| 21 | Chiroq | Qandilni o'chirish | ✅ | Uzoq bosish → O'chirish | |
| 22 | Render/AI | Kamera → 1-kamera → Render | ✅ | «1-kamera kadri», Saqlash (bepul skrinshot); yubormadim | |
| 23 | Render/AI | AI tugmasi | ✅ | Uslublar varag'i ochildi (Neoklassika…Minimalist, «O'z so'zim bilan», «Rasmdan»); hech narsa tanlanmadi | |
| 24 | Mebel | Katalog | ⚠️ | Mehmonxona uchun birinchi chiqqanlar: «Стеллаж Aurora», «Стол Double», «Стеллаж Argo», «Журнальный…». Nomlar ruscha, divan/kreslo birinchi qatorda yo'q. **Web/katalog** | mehmonxona-08 |
| 25 | Mebel | Stol qo'yish | ⚠️ | Qo'yildi (kartochka: 1.11×0.59 m, 1 635 000 so'm), lekin bosilgan joyga emas, xona chetiga | |
| 26 | Mebel | Surish | ✅ | Barmoq bilan sudrab | |
| 27 | Mebel | Aylantirish | ⚠️ | Ko'rinadigan tugma yo'q. Ikki barmoq bilan aylantirgandan keyin burilgandek bo'ldi, lekin kamera ham zoom bo'ldi. Ishonchli emas. **Web** | |
| 28 | Mebel | O'chirish + undo | ✅ | Uzoq bosish → O'chirish; undo qaytardi. Menyu kartochka ustiga tushadi (kichik) | |
| 29 | Montaj | Kenglik 6.0→5.9→6.0 (Xona sozlamalari) | ✅ | Maydon/perimetr darhol qayta hisoblandi | |
| 30 | Montaj | Studio'da deraza qo'shish / o'chirish (C) | ✅ | Tur, o'lcham, poldan balandlik, rom rangi | |
| 31 | Montaj | Eshik/derazani devor bo'ylab surish | ⚠️ | «Xona sozlamalari»da joylashuv yo'q, faqat o'lcham; Studio'da surish yo'li topilmadi | |
| 32 | Smeta | Smeta ochiladi | ✅ | 60.28 mln so'm, oraliq, UZS/USD, do'kon va bo'lim bo'yicha | mehmonxona-05 |
| 33 | Smeta | Summalar mantiqli | ⚠️ | Parket «o'rtacha narx» HARO 1 068 000 so'm/m² → 56.9 mln (95%). Premium narx o'rtacha deb olingan; devor (bo'yoq/oboy) qatorlari bu paytda yo'q edi. Plintus 11 dona — to'g'ri | mehmonxona-05 |
| 34 | Umumiy | Sessiya davomida ishlash | ❌ | ~40 daqiqadan keyin, «Xona sozlamalari»ni yopganda ilova **kirish ekraniga** tushdi (access token muddati tugagach). Yuqoridagi «Birinchi topilma» ga qarang. **Mobil + server** | mehmonxona-09-logout |

### Yotoqxona

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|

### Bolalar

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|

### Kabinet

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|

### Balkon

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|

### Oshxona

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|

### Hammom

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|

---

## Mehmon qismi («iPhone 17 Pro (Web)»)

### Mehmon: hammom

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|

### Mehmon: mehmonxona

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|
