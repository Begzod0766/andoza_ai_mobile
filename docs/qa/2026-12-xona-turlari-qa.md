# Xona turlari bo'yicha foydalanuvchi QA — 2026-12

Sana: 2026-12-03. Prod (andozaai.uz, Hetzner), iOS simulyatori, ilova `uz.andozaai.app`
debug build, prod sozlamalari bilan (origin/main 6afa7e6, #83 bilan).
Reja: `docs/superpowers/plans/2026-12-03-xona-turlari-qa.md`.

Baholash: ✅ = 1, ⚠️ = 0.5, ❌ = 0. Foiz = ballar ÷ amallar soni.
«Tuzatish joyi»: **mobil** (shu repo) yoki **web** (andoza_ai, Studio).

## Umumiy jadval

| Xona turi | Amallar | ✅ | ⚠️ | ❌ | Foiz |
|---|---|---|---|---|---|
| Mehmonxona | 38 | 20 | 16 | 2 | 74% |
| Yotoqxona | 21 | 11 | 8 | 2 | 71% |
| Bolalar | 16 | 11 | 3 | 2 | 78% |
| Kabinet | 10 | 7 | 1 | 2 | 75% |
| Balkon | 9 | 6 | 2 | 1 | 78% |
| Oshxona | 10 | 6 | 3 | 1 | 75% |
| Hammom | 12 | 9 | 2 | 1 | 83% |
| Mehmon: hammom | 12 | 10 | 2 | 0 | 92% |
| Mehmon: mehmonxona | 5 | 4 | 1 | 0 | 90% |

## Xatolar (og'irligi bo'yicha)

### Birinchi topilma: akkauntdan o'zi chiqib ketish — bir martalik hodisa (server)

**Nima bo'ldi.** Ilova ikki marta o'zi kirish ekraniga tushdi:
- **Holat 1:** sovuq startda `GET /auth/me` → 401.
- **Holat 2:** 17:44 UTC da Studio'da ishlab turganda `GET /apartments`, `/rooms/…` → 401.
  Server logi: 17:45:04–06 UTC da ilovadan 4 ta `POST /auth/refresh`, hammasi 401.

**Sabab (koordinator aniqladi).** Prod `SECRET_KEY` 17:42 UTC da almashtirilgan.
17:44 deploy'dan keyin eski kalit bilan imzolangan hamma tokenlar bekor bo'ldi.
Bu **bir martalik hodisa, kod xatosi emas**. Server sozlamasi to'g'ri: refresh 30 kun,
yangi berilgan tokenlar yaroqli. Holat 1 ham shu kalit almashinuvi bilan bog'liq deb
hisoblandi. Kalit almashtirilganda hamma foydalanuvchi bir marta qayta kirishi kerak
bo'ladi, mehmonlar esa sessiyasini yo'qotadi. Buni reliz/deploy eslatmasida aytish kerak.

**Og'irligi:** bir martalik hodisa (foizga qo'shilmaydi).

**Mobil tomonda yon topilma (faqat o'qildi):** `api_client.dart` 401 interceptor'i
refresh **har qanday** xato bilan tugasa (timeout, 5xx), shuningdek qayta yuborilgan
so'rov 2xx bo'lmasa ham sessiyani tozalaydi. Bu vaqtinchalik xatoda ham logout
qiladi. Tuzatish: **PR #84** (mobil). Refresh so'rovi logga yozilmaydi
(`_refreshDio` da logger yo'q) — kichik, mobil.

### Ikkinchi topilma: Studio WebView login sahifasiga tushdi, ilova esa kirgan holatda (andoza_ai web / mobil WebView sessiyasi)

**Vaqt:** 18:45 UTC. Egasi qayta kirgandan keyin taxminan bir soat ichida, oshxonadan
keyin hammomni boshlash paytida.

**Qadamlar.** Studio'dan ← bilan uy ekraniga qaytildi, karta yangilandi (6 xona,
92.3 m²). «Davom etish» birinchi bosilganda Studio ochilmadi. Ikkinchi bosishda Studio
WebView `/studio/:id?app=1` → `/studio/:id/ichkarida` ga, so'ng o'zi `/login` ga o'tdi.
Ekranda web «Kirish» formasi (username/parol/Google) va ← tugmasi chiqdi.

**Ilovaning holati.** Mobil ilova kirgan holatda qoldi: uy ekrani, karta, loyihalar
ishladi, Flutter logida yangi 401 yo'q. Demak Studio sessiyasi (WebView'ga
uzatiladigan token/cookie) ilova sessiyasidan alohida uzilgan va ilova uni
yangilamagan. Foydalanuvchi ko'zi bilan: ilovaga kirgan, lekin dizayn ochganda yana
parol so'raladi.

**Og'irligi:** jiddiy (sinovni to'xtatdi). **Tuzatish joyi:** andoza_ai web (Studio
token muddati/refresh) va mobil (WebView'ga yangi token uzatish). Parol kiritilmadi.

### Bloklovchi

Sinovni butunlay to'xtatgan xato yo'q. Eng yaqini — ikkinchi topilma (Studio sessiyasi);
sovuq start bilan aylanib o'tildi.

### Jiddiy

| # | Xato | Xonalar / bosqich | Tuzatish joyi | Skrinshot |
|---|---|---|---|---|
| J1 | **Kartadagi smeta noto'g'ri va loyiha o'sgan sari kamayadi:** 34.9 → 20.1 → 19.4 → 20.5 → 17.9 → 20.9 → 17.1 mln. Studio'da mehmonxonaning o'zi 64.1 mln, hammomning o'zi 17.4 mln | Hamma user xonalari, «Umumiy» | mobil yoki backend (karta summasi manbai) | mehmonxona-12-karta, yotoqxona-03-karta, hammom-02-karta |
| J2 | **Studio WebView login'ga tushadi, ilova esa kirgan holatda** (ikkinchi topilma) | Hammom boshida | web + mobil | — |
| J3 | **Yangi xonaga ulovchi eshik qo'yilmaydi** — «Ochiqliklar 0 ta», xonaga kirish yo'q, ogohlantirish yo'q | Bolalar, kabinet (va keyingi yangi xonalar) | web | bolalar-02-eshiksiz |
| J4 | **Qandil kamerani to'sib qo'yadi** — barcha teginishlar qandilga ketadi, faqat uzoq bosib o'chirish tiklaydi | Mehmonxona, Chiroq | web | mehmonxona-07 |
| J5 | **«Yangi xona» dialogida o'lchamni yozib bo'lmaydi** — har belgida qiymat 1200/12000 ga sakraydi; faqat +/− (100 mm qadam) | Yotoqxona va keyingi xonalar, Yangi xona | web | yotoqxona-01 |

### Qayta tekshiruv (2026-12-04): jiddiy xatolar tuzatilganmi

Prod (andozaai.uz) + mobil `origin/main` be61113 (#86, #87 bilan) debug build,
«iPhone 17 Pro (Andoza)», «QA sinov» loyihasi. Web tuzatishlar (andoza_ai #472–#474)
prod'ga deploy qilingan.

| # | Xato | Tuzatish | Natija | Izoh | Skrinshot |
|---|---|---|---|---|---|
| J1 | Kartadagi smeta | mobil #86 | ✅ | Karta 120.2 mln = Studio'dagi 7 xona smetasi yig'indisi (64.13 + 23.29 + 17.40 + 3.36 + 2.37 + 6.77 + 2.93 = 120.24). 8-xona qo'shilgach 121.4 mln — endi o'sadi, kamaymaydi | qayta-01-karta-smeta, qayta-05-karta-8-xona |
| J2 | Studio login'ga tushishi | mobil #87 | ⚠️ | Yangi o'rnatilgan ilovada «Davom etish» birinchi bosishda Studio parolsiz ochildi, butun sinov davomida login so'ralmadi. Lekin asl holat (soatlab ishlagandan keyin eski cookie) qisqa sinovda qayta yaratilmadi; prod'da `ENVIRONMENT=development` (cookie `Secure`siz) hamon ochiq | — |
| J3 | Yangi xonaga eshik | web #472 | ✅ | Balkon devoridan «Yangi xona» → yangi xona ulovchi eshik bilan yaratildi | qayta-03-yangi-xona-eshik |
| J4 | Qandil kamerani to'sadi | web #474 | ✅ | Mehmonxonada kamera xona ichida turib qandil qo'yildi: ekranni to'smadi, bir barmoq bilan aylantirish ishladi. Keyin undo bilan olib tashlandi | qayta-04-qandil |
| J5 | O'lchamni yozib bo'lmaydi | web #473 | ✅ | Eni maydoniga «2500» yozildi, sakramadi; preview 7.5 m² ga yangilandi | qayta-02-yangi-xona-yozish |

Yon kuzatuv: hammomda devor halqasi endi Kafel / Rang / Boshqalar / Santexnika bilan
boshlanadi (K6 yaxshilangan ko'rinadi). Birinchi bosish ba'zan o'tmaydi (⋮, maydonlar) —
hamon bor. Sinovda «QA sinov»ga 8-xona («Xona», 2.5×3.0 m) qo'shildi va qoldirildi.

Mobil tuzatishlar (#86, #87) do'konlarda hali yo'q — reliz to'xtatilgan (1.0.6+39 kutmoqda).

### Kichik

| # | Xato | Xonalar / bosqich | Tuzatish joyi | Skrinshot |
|---|---|---|---|---|
| K1 | Mebel katalogi xona turiga qarab saralanmagan, ko'p nomlar ruscha (Стеллаж, Стол, Шкаф); karavot ~5 aylantirishda; bolalar mebeli yo'q. Mehmonda guruhlar bor, lekin Hammom guruhi yo'q va ikkinchi xonada guruhlar yo'qoladi | Mehmonxona, yotoqxona, bolalar, mehmon | web (katalog) | mehmonxona-08 |
| K2 | Oshxona mebeli: faqat «duxovka» (narxsiz) — shkaf, muzlatgich, plita yo'q | Oshxona | web (katalog) | — |
| K3 | Mobil karta 8 bosqich, Studio 7 bosqich; karta doim «Bosqich 1/8», bo'sh yangi xona Studio'da «7/7 Tayyor xona» | Hamma xonalar | mobil + web | umumiy-01-bosqichlar |
| K4 | Mobil «Xonalar» ro'yxatida tur o'rniga «Xona» (Studio'da to'g'ri) | Yotoqxona, bolalar | mobil | yotoqxona-04-nomi-xona, bolalar-03-karta-royxat |
| K5 | Yashirin halqa elementlari: «Yangi xona», Santexnika, «Jihozlar paneli» faqat halqani aylantirgandan keyin; uy kartasidan xona qo'shib bo'lmaydi | Yotoqxona, oshxona, hammom | web (+ mobil) | — |
| K6 | User hammomida devor halqasi Mebel/Oyna'dan boshlanadi (mehmonda Santexnika birinchi, balkonda Kafel birinchi) | Hammom | web | — |
| K7 | Karavot «joy yo'q» ogohlantirishiga qaramay devorlardan chiqib qo'yiladi; karavot eshik oldiga tushadi | Bolalar, yotoqxona | web | bolalar-01-karavot-sigmaydi, yotoqxona-02-karavot-eshik |
| K8 | Panorama deraza oddiy deraza o'lchamida (0.9×1.2 m) | Balkon | web | balkon-01-panorama |
| K9 | Mebelni aylantirish faqat ikki barmoq bilan, tugma/ko'rsatma yo'q; rozetkani o'chirish faqat uzoq bosishda | Mehmonxona, kabinet | web | — |
| K10 | Wizard: shift balandligi tanlovi ekran pastida yashirin; devor uzunligi faqat slayderda; «Deraza» o'lchami eshikniki bo'lib qoladi; loyiha nomi so'ralmaydi | Mehmonxona, wizard | mobil | mehmonxona-01, -02, -03 |
| K11 | Smeta: parketning «o'rtacha» narxi premium (HARO 1 068 000 so'm/m², smetaning ~50–95%); suvoq tanlab bo'lmaydi, smetada yo'q; qo'yilmagan elektr nuqtalari uchun kabel hisoblanadi | Mehmonxona, yotoqxona | web/backend | mehmonxona-05 |
| K12 | Pol materiali «Suvoq» bosqichida tanlansa 3D'da ko'rinmaydi; naqsh/chiroq nomlari inglizcha; ba'zi gulqog'oz nomlari «(21).jpg» | Mehmonxona | web | mehmonxona-04, -06 |
| K13 | Mehmon Studio'dan chiqqanda ro'yxatdan o'tish taklif qilinmaydi (eslatma faqat Profil'da) | Mehmon | mobil | mehmon-01-profil |
| K14 | Refresh har qanday xatoda sessiyani tozalaydi (PR #84 da tuzatilgan); refresh so'rovi logga yozilmaydi | Birinchi topilma | mobil | — |

**Yaxshi ishlaganlar:** O'lcham paneli (+/−, ochiqliklar), «Butun kvartira», santexnika
jihozlarining avtomatik joylashuvi, dush oldidagi ergonomik ogohlantirish, «devorda joy yo'q»
ogohlantirishi, balkon/hammom pol halqasi Kafel'dan boshlanadi, mehmon kirishi va mehmon
Profil'idagi aniq ogohlantirish.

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
| — | Umumiy | (hisobga olinmaydi) Sessiya uzildi | — | 17:44 da kirish ekraniga tushdi — SECRET_KEY almashtirilgan, bir martalik hodisa, «Birinchi topilma» ga qarang | mehmonxona-09-logout |
| 35 | Umumiy | Ilova fonga o'tib qaytishi (HOME → qayta ochish) | ✅ | Smeta sahifasi o'sha joyida turdi | |
| 36 | Umumiy | ← bilan uyga qaytish: karta yangilanishi | ✅ | Rasm yangi dizayn bilan, «1 xona», 48.0 m² darhol | mehmonxona-12-karta |
| 37 | Umumiy | Kartadagi smeta | ❌ | Kartada **34.9 mln**, Studio smetasida **64.1 mln** («Mebel bilan»; mebelsiz ~62.5). Foydalanuvchi qaysi biri to'g'ri ekanini bilmaydi. **Mobil yoki backend** (karta summasi qayerdan olinishini tekshirish kerak) | mehmonxona-12-karta, mehmonxona-11-smeta |
| 38 | Umumiy | Kartadagi bosqich | ⚠️ | Kartada «Bosqich 1/8», Studio'da 7 bosqich (+ «Tayyor xona»), xona Chiroq (6/7) da. Progress yangilanmaydi. **Mobil/web** | mehmonxona-12-karta |
| 39 | Wizard | Loyiha nomi | ⚠️ | Wizard nom so'ramaydi, loyiha «Mening uyim 2» bo'lib yaratildi. ⋮ → «Nomini o'zgartirish» → «QA sinov» ishladi (iOS avtotuzatish «sonic» taklif qildi). **Mobil** | |
| — | Umumiy | (hisobga olinmaydi) Qayta kirgandan keyin saqlanganlik | — | Rang, gulqog'oz, parket, stol saqlangan. C devordagi derazani o'chirish saqlanmagan, chunki u sessiya uzilgan paytga to'g'ri keldi | |

**Mehmonxona: 38 amal — ✅ 20, ⚠️ 16, ❌ 2 → 28 / 38 = 74%.**
Smeta 9-qatorga qo'shimcha: devorlar pardozlangach smetada «Devorni tayyorlash»
(1 026 000 so'm) avtomatik paydo bo'ldi — suvoq/shpaklovka avtomatik hisoblanadi,
faqat tanlov yo'q.

### Yotoqxona

Qisqa o'tish (Ruling): umumiy Studio amallari mehmonxonada to'liq sinalgan;
bu yerda xona qo'shish, xona turi, yotoqxona mebeli va smeta. 3000×3000 mm,
mehmonxonaning janub devori orqasida.

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|
| 1 | Xona qo'shish | Mavjud loyihaga yangi xona qo'shish yo'lini topish | ⚠️ | Faqat Studio'da devorni bosib, halqani aylantirgandagina «Yangi xona» chiqadi. Uy kartasidagi ⋮ → «Xonalar» faqat ro'yxat, qo'shish tugmasi yo'q. **Web + mobil** | |
| 2 | Yangi xona | O'lchamni klaviaturada yozish | ❌ | Har bir belgi bosilganda qiymat chegaraga tortiladi (min 1200, max 12000): «4000» yozib bo'lmaydi, Bo'yi 12000 ga, o'chirsa 1200 ga sakraydi. **Web** | yotoqxona-01 |
| 3 | Yangi xona | O'lchamni +/− bilan o'rnatish | ✅ | 100 mm qadam; 3000×3000 ga ~35 bosish kerak bo'ldi (sekin, lekin ishlaydi) | |
| 4 | Yangi xona | «Yaratish» | ✅ | Xona eshik bilan ulanib yaratildi, kamera darhol yangi xonaga o'tdi | |
| 5 | Yangi xona | Dialogda xona turini tanlash | ⚠️ | Dialogda tur yo'q. Keyin ⋮ da «Xona turini tanlang» ko'k nuqta bilan eslatadi — yaxshi, lekin ikki qadam | |
| 6 | Xona turi | ⋮ → Xona turi → Yotoqxona | ✅ | 7 tur ro'yxati, tanlangach nuqta yo'qoldi | |
| 7 | Xona turi | Xona nomi turga moslashadi | ⚠️ | Studio ro'yxatida keyinroq «Yotoqxona» bo'ldi, lekin uy kartasidagi ⋮ → «Xonalar» ro'yxatida «Xona» bo'lib qoldi (bolalar xonasida ham shunday). **Mobil** | yotoqxona-04-nomi-xona |
| 8 | Bosqich | Yangi xonaning bosqichi | ⚠️ | Bo'sh yangi xona ⋮ da «Bosqich: 7/7 Tayyor xona» ko'rsatadi. **Web** | |
| 9 | Oboy | Devorga oboy qo'yish | ✅ | Devor → Oboy → AS Creation; «Saqlandi» | |
| 10 | Pol | Parket qo'yish | ✅ | Pol → Parket → Wood Strip; plintus avtomatik | |
| 11 | Mebel | Katalogda karavot va shkafni topish | ⚠️ | Pol halqasidagi mebel xona turiga qarab saralanmagan: yotoqxonada ham avval stol/stellajlar, karavot ~5 aylantirishdan keyin. Ko'p nomlar ruscha (Шкаф, Стол, Стеллаж). **Web** | |
| 12 | Mebel | Karavot qo'yish | ⚠️ | «Karavot 2» (2.03×2.45 m, 6.5 mln) eshik oldiga, eshik ochiladigan joyga tushdi | yotoqxona-02-karavot-eshik |
| 13 | Mebel | Karavotni surish | ✅ | Barmoq bilan surildi, eshikdan nariga o'tdi | |
| 14 | Mebel | Shkaf qo'yish | ✅ | «Шкаф Universal» 1.02×0.43 m, 2 995 000 so'm | |
| 15 | Umumiy | Undo | ✅ | Shkaf olib tashlandi | |
| 16 | Umumiy | Redo | ✅ | Shkaf qaytdi | |
| 17 | Smeta | Smeta ochiladi, qatorlar | ✅ | 23.29 mln: karavot, shkaf, oboy (630 000), elektr kabel (taxminiy) | |
| 18 | Smeta | Summalar mantiqli | ⚠️ | Mehmonxonadagidek: parket «o'rtacha» HARO 1 068 000 so'm/m² → 11.37 mln (smetaning 49%). Elektr nuqtalari qo'yilmagan, lekin 8 nuqta deb kabel hisoblandi | |
| 19 | Umumiy | Uyga qaytish: karta | ✅ | «2 xona», 57.0 m² (48 + 9) darhol | yotoqxona-03-karta |
| 20 | Umumiy | Kartadagi smeta | ❌ | Kartada **20.1 mln** — oldin 34.9 edi, xona qo'shilgach *kamaydi*. Studio: mehmonxona 64.1 + yotoqxona 23.3 mln. **Mobil yoki backend** | yotoqxona-03-karta |
| 21 | Umumiy | Bosqichlar ro'yxati mobil va Studio'da bir xil | ⚠️ | Mobil karta: 8 bosqich (suvoq … santexnika), Studio: 7 bosqich (… Chiroq, Mebel, Tayyor xona). Karta hamon «Bosqich 1/8». **Mobil + web** | umumiy-01-bosqichlar |
| — | Chiroq, fon | (hisobga olinmaydi) | — | Mehmonxonada sinalgan (19–21, 35-qatorlar), qisqa o'tishda takrorlanmadi | |

**Yotoqxona: 21 amal — ✅ 11, ⚠️ 8, ❌ 2 → 15 / 21 = 71%.**

### Bolalar

Reja eng kichik o'lchamni (1.2×1.0 m) so'ragan edi: xona 1.2×1.2 m da yaratildi,
kichik xona holatlari sinaldi, keyin «O'lcham» panelida 3.0×3.0 m ga kattalashtirildi.
Yotoqxonaning sharq devori orqasida.

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|
| 1 | Yangi xona | Devor → «Boshqalar» → «Yangi xona» | ✅ | Bu safar halqa aylantirmasdan «Boshqalar» ichida topildi | |
| 2 | Yangi xona | Eng kichik o'lcham | ✅ | Minimum 1200×1200 mm, chegarada «−» o'chadi. 1.0 m qilib bo'lmaydi — chegara aniq | |
| 3 | Yangi xona | 1.2×1.2 m xonani yaratish | ✅ | Yaratildi, 1.4 m² | |
| 4 | Yangi xona | Yangi xonaning ulovchi eshigi | ❌ | Eshik qo'yilmadi: «Ochiqliklar 0 ta», xonaga kirish yo'q, foydalanuvchiga hech narsa aytilmaydi. O'lchamga bog'liq emas — 3.5×3.0 kabinetda ham shunday (yotoqxonadagi eshik mehmonxonaning mavjud eshigi bo'lgan ko'rinadi). **Web** | bolalar-02-eshiksiz |
| 5 | Xona turi | ⋮ → Bolalar xonasi | ✅ | Studio ro'yxatida nom darhol «Bolalar xonasi» bo'ldi | |
| 6 | Mebel | Bolalar mebeli katalogi | ⚠️ | Yana o'sha saralanmagan ro'yxat (stol, stellaj, shkaf); bolalar karavoti/mebeli ko'rinmadi. **Web** | |
| 7 | Mebel | 1.11 m stolni 1.2 m xonaga qo'yish | ✅ | «Стол Double Tower» sig'di | |
| 8 | Mebel | 2.45 m karavotni 1.2 m xonaga qo'yish | ⚠️ | «Karavot 2 uchun devorda joy yo'q» ogohlantirishi chiqdi — yaxshi. Lekin karavot baribir devorlardan chiqib qo'yildi. **Web** | bolalar-01-karavot-sigmaydi |
| 9 | Umumiy | Undo (karavotni olib tashlash) | ✅ | | |
| 10 | O'lcham | ⋮ → O'lcham: 1.2 → 3.0 m | ✅ | 0.1 m qadam, maydon/perimetr jonli yangilanadi, mebel joyida qoldi | |
| 11 | O'lcham | Eshik va deraza qo'shish | ✅ | Deraza turi tanlovi, o'lchamlar, rom rangi; «Ochiqliklar 2 ta» | |
| 12 | Umumiy | ⋮ → «Butun kvartira» | ✅ | Uchala xona birga ko'rinadi, yorliqlari bilan; o'chirsa xonaga qaytadi | |
| 13 | Bo'yoq | Devor rangi | ✅ | Rang → Zaytun; «Saqlandi» | |
| 14 | Umumiy | Uyga qaytish: karta | ✅ | «3 xona», 66.0 m² (57 + 9) | bolalar-03-karta-royxat |
| 15 | Umumiy | Kartadagi smeta | ❌ | **19.4 mln** — xona va mebel qo'shilgan sari kamayib boryapti (34.9 → 20.1 → 19.4). **Mobil yoki backend** | bolalar-03-karta-royxat |
| 16 | Umumiy | Mobil xonalar ro'yxatida nomlar | ⚠️ | ⋮ → «Xonalar»: «Xona, Xona, Mehmonxona». Studio'da «Yotoqxona», «Bolalar xonasi». **Mobil** | bolalar-03-karta-royxat |
| — | Umumiy | (hisobga olinmaydi) Kattalashgan xona qo'shnilarga kirib ketmadimi | — | «Butun kvartira» da aniq ko'rib bo'lmadi (zoom juda keskin) | |

**Bolalar: 16 amal — ✅ 11, ⚠️ 3, ❌ 2 → 12.5 / 16 = 78%.**

### Kabinet

Standart o'lcham 3500×3000 mm, bolalar xonasining devori orqasida.

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|
| 1 | Yangi xona | Devor → Boshqalar → Yangi xona → Yaratish (standart o'lcham) | ✅ | Halqa elementlari tartibi har safar boshqacha joylashadi, lekin topiladi | |
| 2 | Yangi xona | Ulovchi eshik | ❌ | Yana «Ochiqliklar 0 ta» — bolalar xonasidagi bilan bir xil xato. **Web** | |
| 3 | Xona turi | ⋮ → Kabinet | ✅ | Studio ro'yxatida «Kabinet» | |
| 4 | Mebel | Katalogda ish stoli | ✅ | Kabinet uchun mos: halqa stol/stellajlardan boshlanadi | |
| 5 | Mebel | Stol qo'yish | ✅ | «Стол Double Tower», 1 635 000 so'm, «Saqlandi» | |
| 6 | Mebel | Mebelni aylantirish | ⚠️ | Ikki barmoq bilan burish ishladi, lekin uzoq bosish menyusida faqat «O'chirish» — aylantirish tugmasi ham, ko'rsatma ham yo'q. **Web** | |
| 7 | Elektr | Devorga rozetka | ✅ | Devor → Elektr → «Ikkita rozetka»; «Saqlandi» | |
| 8 | O'lcham | Eshikni qo'lda qo'shish | ✅ | ⋮ → O'lcham → A devor → «+ Eshik»; «Ochiqliklar 1 ta» | |
| 9 | Umumiy | Uyga qaytish: karta | ✅ | «4 xona», 76.5 m² (66 + 10.5) | |
| 10 | Umumiy | Kartadagi smeta | ❌ | 20.5 mln — Studio'dagi xona smetalari yig'indisidan (64 + 23 + …) ancha kam. Mehmonxona 37-qatordagi xato. **Mobil yoki backend** | |

**Kabinet: 10 amal — ✅ 7, ⚠️ 1, ❌ 2 → 7.5 / 10 = 75%.**

### Balkon

Tor xona 3500×1500 mm, kabinetning janub devori orqasida.

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|
| 1 | Yangi xona | Tor xona (Bo'yi 1500) yaratish | ✅ | 5.3 m², darhol ochildi | |
| 2 | Xona turi | ⋮ → Balkon | ✅ | Studio ro'yxatida «Balkon» | |
| 3 | Pol | Pol halqasi xona turiga mos | ✅ | Balkonda halqa «Parket» emas, «Kafel» bilan boshlanadi | |
| 4 | Pol | Polga kafel | ✅ | Kafel → 400×400 → Marmar kulrang; plintus, «Saqlandi» | |
| 5 | Devor | Devor halqasi xona turiga mos | ✅ | Devor halqasi ham «Kafel»dan boshlanadi | |
| 6 | O'lcham | ⋮ → O'lcham → «+ Deraza» → Panorama | ⚠️ | Panorama tanlansa ham o'lcham 0.9×1.2 m, poldan 0.8 m bo'lib qoladi — oddiy deraza. Ko'rinib turgan devorlarga tushmadi (qaysi devorga tushganini panel ko'rsatadi, 3D da topish qiyin). **Web** | |
| 7 | Devor | Devor → Oyna → Panorama | ⚠️ | Deraza qo'yildi, lekin oddiy deraza o'lchamida — poldan shiftgacha emas. **Web** | balkon-01-panorama |
| 8 | Umumiy | Uyga qaytish: karta | ✅ | «5 xona», 81.8 m² (76.5 + 5.25) | |
| 9 | Umumiy | Kartadagi smeta | ❌ | 17.9 mln — yana kamaydi (20.5 → 17.9), kafel va deraza qo'shilgan bo'lsa ham. **Mobil yoki backend** | |

**Balkon: 9 amal — ✅ 6, ⚠️ 2, ❌ 1 → 7 / 9 = 78%.**

### Oshxona

Standart o'lcham 3500×3000 mm, balkonning sharq devori orqasida.

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|
| 1 | Yangi xona | Yaratish va ⋮ → Oshxona | ✅ | | |
| 2 | Mebel | Devor → Mebel: oshxona mebeli | ⚠️ | Halqada faqat bitta element — «duxovka» (kichik harf bilan). Oshxona shkaflari, muzlatgich, plita yo'q. **Web (katalog)** | |
| 3 | Mebel | Duxovka qo'yish | ⚠️ | Qo'yildi (0.76×0.51 m), lekin yorliqda narx yo'q — boshqa mebellarda narx ko'rinadi | |
| 4 | Pol | Pol halqasi xona turiga mos | ✅ | «Kafel» o'rtada, Parket yonida | |
| 5 | Mebel | Ovqatlanish stoli | ✅ | Pol → Mebel (2 aylantirish) → «NARVI ovqatlanish stoli — oq», 1 060 000 so'm | |
| 6 | Santexnika | Santexnikani topish | ⚠️ | Devor halqasida bor, lekin yashirin — ikki marta aylantirgandan keyin chiqadi. Ichida: moyka, idish yuvish, kir yuvish mashinasi, boyler, sovuq suv. **Web** | |
| 7 | Santexnika | Moyka qo'yish | ✅ | 0.60×0.60 m, «Saqlandi» (yorliqda narx yo'q, smetada bor) | |
| 8 | Smeta | Santexnika va jihozlar smetada | ✅ | 6.77 mln: santexnika 2.47 mln, mebel va jihozlar 3.06 mln, elektr 0.70 mln | |
| 9 | Umumiy | Uyga qaytish: karta | ✅ | «6 xona», 92.3 m² (81.8 + 10.5) | |
| 10 | Umumiy | Kartadagi smeta | ❌ | 20.9 mln — xona smetalari yig'indisiga mos emas. **Mobil yoki backend** | |

**Oshxona: 10 amal — ✅ 6, ⚠️ 3, ❌ 1 → 7.5 / 10 = 75%.**

### Hammom

User sifatida sinaldi: Studio login'ga tushgandan keyin (ikkinchi topilma) ilova to'liq
yopilib qayta ochildi, parol kiritilmadi. 2000×2000 mm, oshxonaning devori orqasida.

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|
| 1 | Umumiy | Sovuq startdan keyin Studio | ✅ | Ilova kirgan holatda ochildi, «Davom etish» → Studio login so'ramadi, oshxona saqlangan | |
| 2 | Yangi xona | 2×2 m xona va ⋮ → Hammom | ✅ | | |
| 3 | Devor | Devor halqasi xona turiga mos | ⚠️ | Hammomda halqa Mebel/Oyna/Eshik'dan boshlanadi; Kafel va Santexnika aylantirgandan keyin chiqadi (balkonda Kafel birinchi edi). **Web** | |
| 4 | Santexnika | Unitaz, vanna, rakovinani topish | ⚠️ | Halqada faqat suv/kanalizatsiya nuqtalari, boyler, kir yuvish. Jihozlar «Santexnika» → (2 aylantirish) → «Jihozlar paneli» → «Jihoz qo'shish» ichida. Topish qiyin. **Web** | |
| 5 | Santexnika | Rakovina, dush, unitaz qo'shish | ✅ | Katalog narxlari bilan (Rakovina 3 — 1.8 mln, Dush 2 — 2.5 mln, Unitaz — 2.5 mln); hammasi avtomatik devorlarga to'g'ri joylashdi | hammom-01-santexnika |
| 6 | Santexnika | Ergonomik tekshiruv | ✅ | «Dush 2 oldida 50 sm bo'sh joy bor, kamida 70 sm kerak» — foydali ogohlantirish | |
| 7 | Pol | Pol halqasi xona turiga mos | ✅ | Kafel, Santexnika, Mebel | |
| 8 | Pol | Polga kafel | ✅ | 400×400 Oddiy, «Saqlandi» | |
| 9 | Devor | Devorga kafel | ✅ | 300×600 Marmar oq | |
| 10 | Smeta | Hammom smetasi | ✅ | 17.4 mln: devor pardozi, pol, plitka ishlari, santexnika; pol narxi taxminiy ekani ogohlantiriladi | |
| 11 | Umumiy | Uyga qaytish: karta | ✅ | «7 xona», 96.3 m² (92.3 + 4) | hammom-02-karta |
| 12 | Umumiy | Kartadagi smeta | ❌ | **17.1 mln** — faqat hammomning o'zi 17.4 mln, butun loyiha esa 17.1. **Mobil yoki backend** | hammom-02-karta |

**Hammom: 12 amal — ✅ 9, ⚠️ 2, ❌ 1 → 10 / 12 = 83%.**

---

## Mehmon qismi («iPhone 17 Pro (Web)»)

### Mehmon: hammom

Rejadagi mehmon qismi. Hammom user sifatida ham sinaldi (sovuq startdan keyin Studio login so'ramadi).

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|
| 1 | Kirish | «Ro'yxatdan o'tmasdan davom etish» | ✅ | Ro'yxatdan o'tish yakunlanmadi; til O'zbekchaga o'zgartirildi | |
| 2 | Uy | Bo'sh uy ekrani | ✅ | «Birinchi xonangizni qo'shing» | |
| 3 | Wizard | Xona turi Hammom, o'lchamlar | ✅ | Hammom tanlanganda standart o'lcham o'zgaradi (2.5×2.0 m), «O'lchamlar tayyor» 5.0 m² | |
| 4 | Studio | Birinchi kirishdagi 6 qadamli tur | ✅ | Pol → Mebel → buyum, ⋮, undo, kamera, qulf. Bir bosish birinchi marta ishlamadi | |
| 5 | Mebel | Mebel xona turi bo'yicha | ⚠️ | Mebel Mehmonxona / Oshxona / Yotoqxona guruhlariga bo'lingan, **Hammom guruhi yo'q**; Oshxona guruhi javonlardan boshlanadi. **Web** | |
| 6 | Studio | Turdan keyin «Mashqda qo'shilgan mebel qoldirilsinmi?» | ✅ | Dialog paytida ← tugmasi qisqa vaqt yo'qoldi | |
| 7 | Devor | Devor halqasi xona turiga mos | ✅ | Mehmonda hammom halqasi Santexnika'dan boshlanadi (user'da emas edi) | |
| 8 | Santexnika | Jihozlar paneli → Rakovina 4, Vanna 5 | ✅ | Avtomatik devorga joylashdi | |
| 9 | Pol | Polga kafel | ✅ | «Saqlandi» | |
| 10 | Uy | ← bilan uyga qaytish: karta | ✅ | «Mening uyim», 1 xona, 5.0 m², smeta 18.0 mln | |
| 11 | Uy | Studio'dan chiqqanda ro'yxatdan o'tish taklifi | ⚠️ | Taklif chiqmadi; mehmon ishini saqlash uchun eslatma faqat Profil'da. **Mobil** | |
| 12 | Profil | Mehmon holati va ro'yxatdan o'tish | ✅ | «Mehmon — Siz ro'yxatdan o'tmagansiz. Ilovani o'chirsangiz, xonalaringiz yo'qoladi.» + tugma → kirish/ro'yxatdan o'tish ekrani (✕ bilan yopildi) | mehmon-01-profil |

**Mehmon: hammom: 12 amal — ✅ 10, ⚠️ 2, ❌ 0 → 11 / 12 = 92%.**

### Mehmon: mehmonxona

Qisqartirilgan o'tish (reja bo'yicha mehmonda ikkinchi xona qisqa).

| # | Bosqich | Amal | Baho | Izoh | Skrinshot |
|---|---|---|---|---|---|
| 1 | Loyiha | Yangi loyiha → 3D Master → Mehmonxona, wizard | ✅ | 20.0 m², «Bezashni boshlash» | |
| 2 | Studio | Tur qayta ko'rsatilmadi | ✅ | | |
| 3 | Mebel | Mebel halqasi xona turiga mos | ⚠️ | Bu safar guruhsiz tekis ro'yxat (hammomda guruhlar bor edi): Стеллаж Aurora, Стол Double, Стеллаж Argo — ruscha nomlar, divan/kreslo birinchi emas. **Web** | |
| 4 | Mebel | Stol qo'yish | ✅ | «Стол Double Tower 1.11×0.59 m · 1 635 000 so'm», «Saqlandi» | |
| 5 | Uy | Uyga qaytish: ikkinchi loyiha kartasi | ✅ | «Mening uyim 2», 1 xona, 20.0 m², smeta 25.5 mln; karta «Bosqich 1/8» | mehmon-02-ikkinchi-loyiha |

**Mehmon: mehmonxona: 5 amal — ✅ 4, ⚠️ 1, ❌ 0 → 4.5 / 5 = 90%.**
