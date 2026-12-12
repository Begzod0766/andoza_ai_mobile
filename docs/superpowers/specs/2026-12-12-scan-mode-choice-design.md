# Skaner turi: Oddiy yoki Real (2026-12-12)

## Nima uchun
Egasi (2026-12-12): «skaner qilishdan oldin user dan sorasak scaner turini tanlashni
oddiy xona olchami deraza va eshik va real skaner». Real skan (devor/pol/ship kadrlari +
gpt-4o-mini tahlili) har skanga ~111k token (~$0.017) turadi. Keyinroq: birinchi real skan
bepul, keyingilari obuna bilan. Bu vazifada **to'lov, limit, hisoblagich yo'q**.

## Maqsad / maqsad emas
- Maqsad: LiDAR skanidan oldin ikki karta — **Oddiy** (o'lcham, deraza, eshik; kadr yo'q,
  AI yo'q) va **Real** (bugungi oqim). Standart — Real.
- Maqsad: server har skanning turini yozadi va real skan foydalanuvchiga bog'lanadi
  (keyingi obuna uchun).
- Maqsad emas: obuna, limit, hisoblagich UI, Android tanlovi (ARCore kadr yubormaydi, AI
  chaqirmaydi — tekshirildi).
- Anti-maqsad: oddiy skanda geometriya yomonlashsa (devor, eshik, deraza, shift, pol
  konturi, mebel, xona turi — hammasi RoomPlan'dan, kadrlarga bog'liq emas).

## Yondashuvlar
1. **Faqat Dart'da kadrlarni yubormaslik** — native baribir kadr oladi, «Devor rangi 3/7» va
   pol/ship qadamlari ko'rinadi; foydalanuvchi oddiy tanlab, rang so'rovini ko'radi. Rad.
2. **Native'ga `captureFrames` bayrog'i + Dart yubormaydi + server rad etadi** (tanlangan):
   oddiy rejimda `WallFrameRecorder` yaratilmaydi, `WallGuide` o'rnatilmaydi, «Devorlar rangini
   ham olyapmiz» yashiriladi; Dart `uploadWallFrames` so'rov yubormaydi; server
   `room_scan.mode == "simple"` xonaga `/room-scan/frames` ni 409 bilan rad etadi (eski yoki
   buzilgan mijoz ham AI'ni ishga tushira olmaydi).
3. Alohida skaner ekrani/route — ortiqcha; mavjud `/scanning/roomplan` oqimiga sig'adi.

## Dizayn
- Mobil: `/scanning/roomplan` da LiDAR bor bo'lsa «Skaner turi» varag'i: ikki tanlanadigan
  karta (Real tanlangan), pastda iOS 17+ da «Bitta xona» / «Butun kvartira», aks holda
  «Skanerni boshlash». Eski bitta/kvartira varag'i shu varaqqa qo'shildi (bir qadam kam emas,
  ortiq ham emas).
- `ScanMode {simple, real}` → `scanRoom`/`scanRooms` argumentiga `captureFrames`,
  `ScanResult.mode`, `PendingScanStore` saqlaydi, `POST /room-scan` ga `scan_mode`.
- Backend: `scan_mode` Form (`simple|real`, standart `real`) → `room_scan.mode`; har yuklash
  `room_scan_usage` jadvaliga yoziladi (user_id, room_id, mode, created_at) — xona o'chsa
  ham (qayta skan dedupe eski xonani o'chiradi) yozuv qoladi. Obuna keyin shu jadvaldan
  `count(mode='real')` sanaydi.
- `/room-scan/frames` oddiy skanga 409. `/room-scan/photos` (Studio'da foydalanuvchi o'zi
  3–6 rasm yuklashi) **o'zgarmaydi**: bu alohida, ixtiyoriy amal va mavjud kunlik limit bor;
  obuna kelganda to'siq shu yerga ham qo'yiladi. (Mening qarorim.)
- Studio: oddiy xona — tahlilsiz skanlangan xona, bugun ham shunday bo'ladi (kadr
  kelmasa); standart pardozlar.

## Quruvchiga qoldirilgan
Matnlar, karta ko'rinishi, testlar tartibi.
