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

**Kichik (mobil):** refresh so'rovi logga tushmaydi (`_refreshDio` da logger yo'q),
shuning uchun bunday holatni logdan aniqlab bo'lmaydi. Tana logga yozilmasligi
kerak (CLAUDE.md), lekin yo'l va status kodi yozilsa yetadi.

### Bloklovchi

### Jiddiy

### Kichik

---

## User qismi («QA sinov» loyihasi, «iPhone 17 Pro (Andoza)»)

### Mehmonxona

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|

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
