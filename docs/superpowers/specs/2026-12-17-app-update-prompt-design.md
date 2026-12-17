# Ilova yangilanishi haqida xabar (2026-12-17)

Egasi tasdiqladi 2026-12-17 («Ha, och»). Qisqa dizayn.

## Nima uchun

Hozir foydalanuvchi yangi versiyani faqat o'zi App Store / Google Play'ga kirib
oladi. Ilova yangi versiya chiqqanini o'zi aytsin va yangilashga olib borsin;
eski versiya ishlamay qolsa (masalan API o'zgarsa), egasi minimal versiyani
serverdan belgilab, yangilashni majburiy qila olsin.

## Maqsadlar / maqsad emas

- Maqsad: Android'da Google Play in-app update (flexible, majburiyda immediate);
  iPhone'da App Store versiyasi bilan solishtirib dialog; serverdan majburiy
  minimal versiya; yumshoq taklif bir versiyaga bir marta.
- Maqsad emas: o'zimiz APK tarqatish, changelog ko'rsatish, admin panelda
  sozlash (env yetadi).
- Anti-maqsad: oflayn yoki server xatosida foydalanuvchini to'sish. Tekshiruv
  xato bo'lsa — jim davom etadi.

## Yondashuvlar

1. **Backend `GET /app/version` + Play API + iTunes lookup** (tanlandi).
   Majburiy chegara serverda, yumshoq taklif do'kon ma'lumotidan — har relizda
   serverni o'zgartirish shart emas.
2. Faqat do'kon ma'lumoti (`upgrader` kabi paket). Majburiy yangilashni
   boshqarib bo'lmaydi.
3. Faqat backend `latest_version`. Har relizda egasi env'ni qo'lda yangilashi
   kerak bo'lardi, unutilsa taklif chiqmaydi.

## Dizayn

**Backend** (`andoza_ai`): `GET /api/v1/app/version` — ochiq, auth yo'q.
Javob: `{"ios": {"min_version": null, "latest_version": null},
"android": {...}}`. Qiymatlar env'dan: `APP_MIN_VERSION_IOS`,
`APP_MIN_VERSION_ANDROID`, `APP_LATEST_VERSION_IOS`, `APP_LATEST_VERSION_ANDROID`
(bo'sh = `null` = majburlash yo'q). Noto'g'ri format (`1.0` / `1.0.10` dan
boshqa) server ishga tushganda xato beradi. Migratsiya yo'q.

**Ilova** — versiya `X.Y.Z` raqam bo'yicha solishtiriladi (`1.0.10 > 1.0.9`),
build raqami hisobga olinmaydi.

- *Majburiy* (ikkala platforma): o'rnatilgan < `min_version` → butun ilova
  ustida to'siq ekran: «Yangi versiyani o'rnating», faqat «Yangilash».
  `MaterialApp.builder` ichida, shuning uchun login/splash ham to'siladi.
  Android'da avval Play immediate update ochiladi; bekor qilinsa yoki Play
  ishlamasa — to'siq ekran, tugma Play sahifasini ochadi (yoki immediate'ni
  qayta urinadi). iPhone'da tugma App Store sahifasini ochadi (id 6833439406).
- *Yumshoq, iPhone*: Uy ekrani ochilganda; oxirgi versiya = backend
  `latest_version` bo'lsa o'sha, aks holda iTunes lookup
  (`bundleId=uz.andozaai.app&country=uz`). Yangiroq bo'lsa dialog «Yangi versiya
  bor» — «Yangilash» (App Store) / «Keyinroq». Har ikki javob shu versiyani
  `shared_preferences` (`app_update.prompted_version`) ga yozadi — keyingi
  versiyagacha qayta chiqmaydi.
- *Yumshoq, Android*: Uy ekrani ochilganda Play `checkForUpdate`; yangilanish
  bo'lsa va shu `availableVersionCode` uchun hali taklif qilinmagan bo'lsa —
  `startFlexibleUpdate` (Play o'z oynasini ko'rsatadi). Yuklab bo'lingach
  SnackBar «Yangilanish yuklandi» + «Qayta ishga tushirish»
  (`completeFlexibleUpdate`). Oldingi ishga tushishda yuklangan bo'lsa ham
  SnackBar chiqadi.
- Uy turi yoki boshqa startup dialog shu ishga tushishda ko'rsatilgan bo'lsa,
  yumshoq taklif keyingi ochilishga qoladi (eslab qolinmaydi); ko'rsatilsa
  `startupDialogShownProvider` ni yoqadi.
- Matnlar uz/ru/en ARB'da.

## Quruvchiga qoldirilgan (mening qarorlarim)

- Tekshiruv faqat sovuq startda (resume'da emas).
- Timeout'lar qisqa (≈5 s); har qanday xato → hech narsa ko'rsatilmaydi.
- Play in-app update faqat Play'dan o'rnatilgan build'da ishlaydi; debug/
  sideload'da `checkForUpdate` xato beradi → jim.
