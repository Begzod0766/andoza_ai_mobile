# Backend bilan aloqa

Ilova `andoza_ai` backend'iga (FastAPI) ulanadi. Productionda:
`https://andozaai.uz/api/v1`. Manzillar build vaqtida
`--dart-define` orqali beriladi, qarang: [BUILD_AND_RELEASE.md](BUILD_AND_RELEASE.md).
Backend tomonidagi hujjatlar: `andoza_ai/docs/` (ARCHITECTURE, DATA_MODEL, INTEGRATIONS).

Eski `andoza.jumaniyozov.uz` (1.0.0+24 gacha) API va media uchun hali ishlaydi, lekin
uning sahifalari 301 bilan `andozaai.uz` ga yo'naltiriladi. Studio WebView faqat
`STUDIO_BASE_URL` domeniga o'tishga ruxsat beradi, shuning uchun eski domenli build'larda
Studio "Frame load interrupted" bilan ochilmaydi (handoff §9.1).

## Klient (`lib/services/api_client.dart`)

- **Asos:** Dio. Ulanish timeout'i 10 s, javob kutish 30 s.
- **Sarlavhalar:**
  - har so'rovda `X-Client-Type: mobile` — backend tokenlarni cookie'da emas, javob tanasida qaytaradi;
  - har so'rovda `X-Client-Platform: ios|android` va `X-App-Version: <version>+<build>` (masalan `1.0.5+38`) — admin «So'rovlar jurnali» iOS va Android'ni ajratadi; backend ikkalasini ixtiyoriy deb qabul qiladi, eski build'lar header'siz ishlayveradi. Studio WebView so'rovlarida bu header'lar yo'q;
  - login qilingan bo'lsa, `Authorization: Bearer <access token>`.
- **Token yangilash:**
  - 401 kelsa (auth yo'llaridan boshqa joyda), klient `POST /auth/refresh` ni `Cookie: refresh_token=…` bilan chaqiradi.
  - Ikkala tokenni yangilab, so'rovni bir marta qaytaradi.
  - Multipart (`FormData`) so'rov qaytarilganda `FormData.clone()` bilan yangidan quriladi: dio birinchi yuborishda uni yakunlaydi va qayta yuborib bo'lmaydi (2026-12-15 gacha bu «Internet aloqasi yo'q» bo'lib chiqardi).
  - Bir vaqtda kelgan bir nechta 401 bitta yangilashga birlashadi.
  - Yangilash muvaffaqiyatsiz bo'lsa, tokenlar o'chiriladi va foydalanuvchi login sahifasiga qaytariladi (mehmon esa jimgina yangi mehmon bo'ladi).
  - Yangilash paytida kirish (mehmon ro'yxatdan o'tdi yoki kirdi) tokenlarni almashtirgan bo'lsa, eski javob saqlanmaydi ham, o'chirilmaydi ham: so'rov yangi token bilan qaytariladi. Backend mehmon tokenlarini upgrade/merge'dan keyin 401 bilan rad etadi.
  - Auth yo'llari (`/auth/login`, `/register`, `/otp/*`, `/google`, `/apple`, `/guest`, `/refresh`, `/logout`) 401 da yangilanmaydi.
- **Xatolar:** `ApiException` ga o'raladi. `detail` obyekt bo'lsa, `code`, `feature` va `message` olinadi (SSE oqimda ham: xato tanasi o'qib, JSON qilib ochiladi). Foydalanuvchiga ko'rinadigan matnni `utils/error_mapper.dart` beradi, ilova tilida (`error*` ARB kalitlari; tilni `MyApp` `setErrorMessagesLocale` bilan beradi). Serverning `detail` matni (`mapErrorWithServerDetail`) ham ilova tilida keladi: ilova har so'rovga `Accept-Language` qo'yadi, backend uni `app/i18n/messages.py` jadvali bo'yicha tarjima qiladi.
- **Til:** har bir so'rov `Accept-Language: uz|ru|en` (ilova tili) bilan ketadi, shuning uchun server xato matnlarini shu tilda qaytaradi. Tanlangan til akkauntga `PATCH /auth/me {language}` bilan yoziladi.
- **Log:** faqat debug rejimida, faqat metod, yo'l va status. So'rov va javob tanasi log qilinmaydi.
- **Tokenlar:** `flutter_secure_storage` da (`services/secure_storage.dart`), kalitlar `auth_token`, `refresh_token`, `user_id`.
  - Android'da EncryptedSharedPreferences.
  - iOS'da Keychain, `first_unlock_this_device` rejimida.
  - `user_is_guest` (oflayn sovuq startda mehmonligini bilish uchun) va `install_id` (tasodifiy UUID, `/auth/guest` uchun). `install_id` chiqishda o'chirilmaydi.

## Mehmon rejimi

- `POST /auth/guest` `{"install_id": "<uuid>", "language": "uz|ru|en"}` → 201 `LoginResponse`, `user.is_guest: true`. 503 — rejim o'chiq, 429 — limit (IP 30/soat, install 3/kun). Har qanday xato → login ekrani (`AuthNotifier.startGuestSession` false qaytaradi; so'rov ko'pi bilan 8 s kutiladi). 503 bo'lsa login ekrani shu ishga tushirish davomida "Ro'yxatdan o'tmasdan davom etish" tugmasini ko'rsatmaydi (`guestModeDisabled`); keyingi sovuq startda qayta so'raladi.
- Mehmon ro'yxatdan o'tishi yoki kirishidan (register, login, OTP, Google, Apple) oldin ilova mehmon tokenini majburan yangilaydi (`ApiClient.refreshNow`): backend mehmonni faqat amaldagi bearer orqali taniydi, 30 daqiqalik access token esa ko'pincha eskirgan bo'ladi. Yangilash rad etilsa (mehmon o'chgan), kirish mehmonsiz davom etadi.
- Pullik yoki aloqa talab qiladigan endpoint mehmonga **403** `{"detail": {"code": "registration_required", "feature": "<feature>", "message": "<matn>"}}` qaytaradi (401 emas). `ApiException.isRegistrationRequired`; ilova "ro'yxatdan o'ting" oynasini ochadi (`widgets/registration_required_sheet.dart`). Feature'lar: `ai_design`, `ai_build`, `smeta_ask`, `render`, `photo_model`, `mebel_ai`, `contact`, `order`, `workshop_link`, `business`, `market_prices`.
- Login javoblarida `guest_merged_rooms` (int yoki null) — mehmon mavjud akkauntga kirganda ko'chgan xonalar soni; ilova "N xona akkauntingizga qo'shildi" deydi.
- Smeta javobida `prices_approximate_for_guest` — mehmonga AI/bozor narxi o'tkazilgan; `/estimation/e1` izoh ko'rsatadi.
- Mehmon refresh tokeni 90 kun. O'chirilgan yoki merge qilingan foydalanuvchining refresh'i 401.

## Endpoint'lar

Hammasi `/api/v1` ga nisbatan. Har bir mavzu uchun bitta repository fayli (`lib/repositories/`).

| Mavzu | So'rovlar | Fayl |
|---|---|---|
| Kirish | `POST /auth/guest` (`install_id`, `language`), `/auth/login`, `/auth/register`, `/auth/otp/request`, `/auth/otp/verify`, `/auth/google` (`id_token`), `/auth/apple` (`identity_token`, `name` faqat birinchi kirishda; faqat iOS), `/auth/refresh`, `/auth/logout`, `/auth/delete-account`; `GET /auth/me`, `PATCH /auth/me` (`language`) | `auth_repository.dart`, `services/api_client.dart` |
| Kvartira va xonalar | `GET/POST /apartments`; `GET/PATCH/DELETE /apartments/{id}`; `GET/POST /apartments/{id}/rooms` (yaratishda `room_type` — `hammom`, `oshxona`, … — tanlangan bo'lsa yuboriladi); `GET/PATCH/DELETE /rooms/{id}` (loyiha/xona nomini o'zgartirish va o'chirish: kartochkadagi "⋮", `screens/projects/project_menu.dart`) | `apartment_repository.dart` |
| Xona holati | `GET/POST/PATCH /rooms/{id}/state`; `GET /rooms/{id}/delta` | `room_state_repository.dart` |
| Bezak va elektr | `GET/PUT /rooms/{id}/decoration`; `GET/PUT /rooms/{id}/electrical` | `decoration_repository.dart`, `electrical_repository.dart` |
| Smeta | `POST /rooms/{id}/estimate/preview`, `POST /rooms/{id}/estimate`; `GET /rooms/{id}/estimates`, `GET /estimates/{id}`; `GET /rooms/{id}/estimate/pdf`. Uy kartochkasidagi preview xona `updated_at` bo'yicha keshlanadi (`roomEstimateProvider`, 5 daqiqa): rejim almashtirish so'rov yubormaydi, faqat xona o'zgarsa, Studio'dan qaytilsa, kesh eskirsa yoki pastga tortilsa qayta so'raladi | `estimate_repository.dart`, `providers/estimate_api_provider.dart` |
| AI | `POST /rooms/{id}/ai-build` (SSE oqim; tanlangan uslub so'rov boshiga `"Hi-Tech uslubida. "` deb qo'shiladi, `styledPrompt`); `POST /rooms/{id}/smeta/ask` | `ai_repository.dart` |
| Skaner | `POST /rooms/{id}/room-scan` (multipart: `usdz`, `room_json` — iOS 17+ da ixtiyoriy `roomSections`, `floorPolygons` (pol konturi, dunyo `[x, z]` metr) va obyektlarda `attributeValues` bilan, ixtiyoriy `scan_group` — ko'p xonali sessiya, `scan_mode` — `simple` yoki `real`, standart `real`, 2026-12-12 dan); `POST /rooms/{id}/room-scan/frames` (`simple` skanga 409, ilova uni chaqirmaydi; multipart: `frames` × 1–24 JPEG ≤ 3 MB, `wall_indexes` — JSON massiv; ixtiyoriy `window_shares` — `wall_indexes` ga parallel JSON massiv, har kadrda devorning deraza ulushi 0–1 yoki `null`, 2026-12-12 dan, server hozircha e'tiborsiz qoldiradi; ixtiyoriy `surface_frames` × ≤ 4 JPEG + `surfaces` — `["floor","ceiling",…]`, har turdan ≤ 2, backend 2026-12-11 dan; devor, pol va shipning hozirgi rangi/qoplamasi tahlili, javobi kutilmaydi, 429/502 jim o'tadi); `POST /rooms/{id}/room-scan/objects`; `POST /rooms/{id}/thumbnail` | `features/room_scan/room_scan_service.dart` |
| Katalog | `GET /materials`, `/materials/{id}/offers`, `/furniture` (`?store=` bitta do'konniki), `/furniture/{id}`, `/stores`, `/stores/{id}`, `/ustalar`. Ro'yxatlar 100 talik sahifalar bo'yicha oxirigacha olinadi; do'kon qidiruvi serverda, `?q=` bilan (≤ 100 belgi) | `catalog_repository.dart` |
| Buyurtmalar | `GET/POST /orders` (`GET` sahifalab: `page`, `per_page=100`, qisqa sahifagacha, ko'pi bilan 20 sahifa; holatlar: `accepted`, `gathering`, `on_the_way`, `delivered`, `cancelled` + `cancel_reason`; `payment_status`. `POST`: do'kon buyurtmasiga bitta `idempotency_key` (`checkout_provider.dart` `OrderKeys`, qayta urinishda o'sha kalit; narxdan tashqari tarkib o'zgarsa yangi kalit), har qatorda `expected_unit_price_uzs`; 409 `detail` = `{code, message, …}`: `price_changed` → yangi narxni tasdiqlatib, o'sha kalit bilan qayta yuboriladi; `out_of_stock` → qator savatda qoladi; `idempotency_conflict` → kalit tashlanadi) | `orders_repository.dart` |
| Oboylar | `GET /wallpapers`; `POST /wallpapers` (multipart) | `wallpaper_repository.dart` |
| Biznes: rollar | `GET /account/roles` | `business_repository.dart` |
| Biznes: do'kon | `GET/POST/PATCH /seller/store`, `POST /seller/store/resubmit`; `GET/POST /seller/furniture`, `PATCH/DELETE /seller/furniture/{id}`; `GET/POST /seller/wallpapers`, `PATCH/DELETE /seller/wallpapers/{id}`, `POST /seller/wallpapers/clean`, `POST /seller/wallpapers/auto-brightness`; `GET/POST /seller/materials`, `PATCH/DELETE /seller/materials/{id}` (`seller_material_repository.dart`); `GET /seller/inquiries`, `PATCH /seller/inquiries/{id}`; `GET /seller/orders`, `PATCH /seller/orders/{id}/status`; `GET /seller/stats` | `business_repository.dart` |
| Biznes: rasmdan model | `POST /models/from-photo`; `GET /jobs/{id}`; `GET /models/from-photo/glb` | `business_repository.dart` |
| Biznes: usta | `GET/POST/PATCH /usta/profile`, `POST /usta/profile/resubmit`; `GET/POST /usta/portfolio`, `DELETE /usta/portfolio/{id}`; `GET /ustalar/{id}/portfolio`; `GET /usta/leads`, `PATCH /usta/leads/{id}`; `POST /leads` | `business_repository.dart` |
| Yangilanish | `GET /app/version` (ochiq) → `{ios|android: {min_version, latest_version}}`, qiymatlar server env'idan, bo'sh = `null`. Ilovadan tashqari: `https://itunes.apple.com/lookup?bundleId=uz.andozaai.app&country=uz` (iPhone'dagi App Store versiyasi). Xato yoki 6 s dan oshsa — hech narsa ko'rsatilmaydi | `features/app_update/app_update.dart` |
| Shikoyat | `POST /reports` (`target_type`: `usta` / `product` / `seller` / `portfolio_item` / `wallpaper`, `target_id`, `reason`: `spam` / `inappropriate` / `fraud` / `other`, `details?`). Ustani bloklash faqat qurilmada (`blocked_ustalar`, SharedPreferences) | `features/moderation/report_repository.dart` |

3D studiya WebView ichida veb-frontend orqali ishlaydi va o'z so'rovlarini
o'zi yuboradi. Ilova unga faqat tokenlarni beradi, qarang:
[ARCHITECTURE.md](ARCHITECTURE.md#3d-studiya-webview).

## Server rad etadigan qiymatlar

Server quyidagilarni **422** bilan qaytaradi. Ilova ularni yuborishdan oldin o'zi
tekshiradi, shunda forma nima noto'g'ri ekanini aytadi:

- **Usta joylashuvi** (`POST/PATCH /usta/profile`): `lat` va `lng` faqat birga
  yuboriladi (bittasi yolg'iz → 422); `null` juftligi nuqtani o'chiradi. Ilova uni
  `EditUstaScreen` xarita tanlovidan (`LocationField`, OSM) faqat o'zgarganda yuboradi.
- **Telefon** (`/orders`, `/leads` `contact_phone`, `/seller/store`, `/usta/profile`):
  bo'sh joy, `-`, `(`, `)` olib tashlangach `^\+?998\d{9}$` bo'lishi kerak. Server uni
  `+998XXXXXXXXX` ko'rinishida saqlaydi. Tekshiruv `lib/utils/phone.dart`da
  (`normalizeUzPhone`), web'dagi nusxasi `frontend/src/lib/phone.ts`.
  Checkout va usta chaqirishda telefon majburiy, do'kon formalarida ixtiyoriy.
- **Buyurtma miqdori:** 0 dan katta va 100 000 gacha. Savat bu chegaradan oshirmaydi
  (`maxLineQuantity`).
- **Ro'yxatdan o'tish:** username 3–50 belgi (bo'sh joylarsiz), parol kamida 6 belgi.
- **Bo'sh nom:** faqat bo'sh joydan iborat do'kon yoki usta nomi.
- **Do'kon joyi** (`/seller/store`): `address` ≤300, `landmark` ≤120 (backend
  migratsiya 1786000056), `lat`/`lng` faqat juft va O'zbekiston qutisi ichida
  (lat 37–45.8, lng 55.8–73.3). PATCH'da ikkalasi `null` — pinni olib tashlash.
  Arizada ilova manzilni majburiy qiladi; server uni ixtiyoriy qoldiradi.
- **Xona eshik/derazalari** (`POST /apartments/{id}/rooms`): `height + sill_height`
  shiftdan (`ceiling_h`) oshmasin, bitta devordagi teshiklar maydoni devor
  maydonidan (`length × ceiling_h`) katta bo'lmasin. Yaratishda (va
  `/room-scan`da) server endi xonani rad etmaydi, teshikni moslaydi
  (andoza_ai `fit_openings`); `PATCH` esa qat'iy qoladi. Ilova baribir o'zi
  moslab yuboradi: `RoomScanConverter.fitOpeningUnderCeiling` va
  `room_geometry_mapper.dart` (`_fitToWall`). Saqlash xatosi
  `scanSaveFailedMessage` bilan sababiga qarab ko'rsatiladi; skan
  `PendingScanStore`da qoladi.

422 javobidagi `detail` ikki xil bo'ladi. Pydantic ro'yxati (`[{loc, msg, type}]`)
inglizcha, shuning uchun foydalanuvchiga umumiy xabar ko'rsatiladi. Oddiy satr
(masalan, `"Noto'g'ri qiymat yuborildi."`) esa `mapErrorWithServerDetail` orqali
o'z holicha ko'rsatiladi.

`POST /leads`da `room_id` sifatida saqlangan xonaning server id'si yuboriladi
(`roomPersistenceProvider`). Server shu xonaning oxirgi saqlangan smetasini
biriktiradi.

**Mebel uslublari** (`styles`): `neoklassika`, `klassik`, `zamonaviy`, `hitech`,
`minimalist`, `skandinav`, `loft`, `milliy` (`furnitureStyles`). Hech biri
tanlanmasa, model hamma uslubga mos. `POST /seller/furniture` (multipart) ularni
vergul bilan bitta `styles` maydonida oladi; `PATCH /seller/furniture/{id}`
`styles: [...]` ro'yxatini oladi: `[]` tozalaydi, maydon yo'q bo'lsa o'zgarmaydi.

**Do'kon oboylari** (`/seller/wallpapers`): `POST` (multipart: `file`, `name` 1–120,
`price_uzs` > 0, `width_cm` 30–150, `total_length_m` 1–50) oboyni `pending` qilib
yaratadi; admin tasdiqlagach Studio'da ko'rinadi. `PATCH` (multipart) faqat
yuborilgan maydonlarni o'zgartiradi; rasm (`file`) faqat `pending`/`rejected`
oboyda almashadi (`approved`da 409). `rejected` oboy tahrirlansa `pending` bo'ladi.
`POST /seller/wallpapers/clean` (multipart `file`) rasmni bepul tozalaydi (yorug'lik,
yaltirash, ulanadigan chetlar; serverda numpy+Pillow, AI yo'q) va JPEG baytlarini
qaytaradi, hech narsa saqlamaydi. Sotuvchi tozalanganini tanlasa, `POST`/`PATCH` ga
asl rasm ham `original` bo'lib boradi (`original_url` sifatida qaytadi).
«Yorqinlik»: `brightness` (0.6–1.8) sotuvchining qiymati. Yangi rasm bilan `POST`/`PATCH` da
u yuborilmasa, server o'zi avto qiymat qo'yadi (`brightness_is_auto=true`, `brightness_auto`
1.0–1.8, faqat yoritadi). Fotosiz `PATCH` da `auto_brightness=true` avtoga qaytaradi (`brightness`
bilan birga 422). `POST /seller/wallpapers/auto-brightness` (multipart `image`, yuklanadigan rasmning
o'zi) → `{"brightness": float}`: forma slayderni saqlashdan oldin avto qiymatga qo'yadi, hech narsa
saqlanmaydi.
`DELETE`: `pending`/`rejected` haqiqatan o'chadi; `approved` esa qoladi va
`rejected` + `moderation_note="Do'kon olib tashladi"` bo'ladi (`ShopWallpaper.isRemovedByShop`);
ilova uni "Qaytarish" bilan `PATCH` (o'sha nom) orqali `approved`ga qaytaradi.
Xatolar: 409 (takror rasm), 429 (kutayotgan oboylar > 50), `detail` matni foydalanuvchiga
ko'rsatiladi (`mapErrorWithServerDetail`).

**Mebel turlari** (`category`, 2026-12-12): `oshxona`, `karavot` («Yotoqxona mebeli»),
`divan`, `stol`, `stul`, `shkaf`, `bolalar`, `ofis`, `hammom`, `lampa` («Lyustra va chiroqlar»),
`boshqa` (`furnitureTypes`). Forma xonani so'ramaydi: `POST /seller/furniture`ga
`room_type` turdan chiqariladi (`oshxona`→`oshxona`, `karavot`→`yotoqxona`,
`hammom`→`hammom`, qolganlari — yo'q = hamma xonaga). Tahrirda `room_type` yuborilmaydi.
`placement` (`pol` | `devor` | `shift`) «Joylashuv»dan; sotuvchi qo'lda tanlamaguncha u
tur va nomdan to'ladi (`placementFor`, saytdagi andoza_ai#555 bilan bir xil qoidalar):
`lampa` — `shift`, nomida torsher/stol chiroq → `pol`, bra/devor → `devor`; boshqa turda
lyustra/qandil/люстра → `shift`, ko'zgu va osma javon → `devor`, qolgani → `pol` (2026-12-13).

**Do'kon kafeli va parketi** (`/seller/materials`, 2026-12-12): do'konning o'z
`materials` qatorlari (`category` `plitka` | `parket` | `laminat`, narx so'm/m²).
`GET` — o'z do'koni qatorlari, har qanday holatda (`SellerMaterial`). `POST` (multipart:
`file`, `category`, `name` 1–120, `price_uzs` 1 000–20 000 000; kafel uchun `finish`
`glossy`|`matte`, `tile_w_mm`+`tile_h_mm` 50–2000, `surface` `pol`|`devor`|`both`;
parket/laminat uchun ixtiyoriy `thickness_mm` 2–30, bitta kasr xonasigacha yaxlitlanadi, va rasmdagi pol o'lchami `face_w_mm`+`face_h_mm` 50–5000, ikkalasi birga yoki hech biri) qatorni `pending` va `is_active=false` qilib yaratadi (tasdiqlash yoqadi);
admin tasdiqlagach katalogda, Studio pol ro'yxatida va smetada ko'rinadi. `PATCH`
(multipart) faqat yuborilganini o'zgartiradi: `approved` qatorda narx yoki xususiyat
o'zgarsa `pending`ga qaytadi (ilova oldin so'raydi), faqat nom — qolmaydi; rasm
`approved`da 409; `plitka`↔parket 422. `DELETE`: `pending`/`rejected` qator o'chadi; `approved` qator esa yashiriladi (`is_active=false`, `moderation_note="Do'kon olib tashladi"`) — uni tanlagan xonalar narxini yo'qotmaydi, ro'yxatdan esa chiqadi. 429 — kutayotganlar
> 50. Eski backendda 404 → ilova bo'sh ro'yxat ko'rsatadi (`shopMaterialsProvider`).
**Do'kon bo'yog'i** (`/seller/materials`, `category=boyoq`, 2026-12-14): banka bilan
sotiladi (`unit=dona`, `price_uzs` — bitta banka narxi). `POST` maydonlari: `color_hex`
`#RRGGBB` (majburiy, katta harfga o'tadi), `finish` `matte`|`satin`|`glossy`, `pack_qty`
0.1–100 va `pack_unit` `litr`|`kg`, ixtiyoriy `coverage_m2` 1–30 (1 litr/kg bir qatlamda
necha m²; **kg bankada majburiy**), ixtiyoriy `brand` ≤80; `file` ixtiyoriy (kafel va
parketda majburiy qoladi). Kafel/parket maydonlari bilan 422. `PATCH`da bo'sh `brand`
yoki bo'sh `coverage_m2` — o'chirish; rang, yuza, banka yoki sarf o'zgarsa `approved` →
`pending`. Bo'yoq kafel/parketga aylanmaydi (422). Tasdiqlangan bo'yoq Studio devor
ro'yxatida (do'kon nomi va banka narxi bilan) va smetada: devor butun bankalar bilan
hisoblanadi. Ilovada: `addPaint` / `updatePaint`, forma `/business/add-paint`.
**Do'kon eshigi va derazasi** (`/seller/materials`, `category=eshik|deraza`, 2026-12-14):
dona bilan sotiladi (`unit=dona`), `file` majburiy. Ikkalasi: `width_mm` × `height_mm`
(eshik 300–3000 × 1500–3000, deraza 300–3000 × 300–3000), ixtiyoriy `color_hex`, `brand`.
Eshik: `door_kind` `hinged`|`double_hinged`|`sliding`|`double_sliding`, `door_use`
`ichki`|`kirish`. Deraza: `window_opening` `fixed`|`casement`|`tilt_turn`|`sliding`,
`frame_material` `pvc`|`aluminum`|`wood`, `glazing` 1–3. Boshqa tur maydonlari bilan 422;
`PATCH`da bo'sh `brand`/`color_hex` — o'chirish; o'lcham yoki tur o'zgarsa `approved` →
`pending`; eshik derazaga aylanmaydi. Tasdiqlangani Studio'da eshik/deraza varag'ida
«Do'kondan tanlang» ro'yxatida (o'lchami ±100 mm mos kelsa) chiqadi; tanlangani
`WallElement.shop_material_id` / `shop_photo_url` ga yoziladi va smetada «Eshik: …» /
«Deraza: …» dona narxida hisoblanadi. Ilovada: `addOpening` / `updateOpening`, forma
`/business/add-door` va `/business/add-window` (`AddOpeningScreen`).
**Do'kon shift materiallari** (`/seller/materials`, 2026-12-14, katalog 3-qadam): har biri
o'z `category`si, u smeta kaliti ham (`smeta_key`); `file` ixtiyoriy, `brand` ixtiyoriy.
`natyajnoy` — m² bilan (`unit=m2`), `finish` `matte`|`glossy` va `color_hex` majburiy.
`gipsokarton` — list bilan (`unit=dona`), `width_mm` × `height_mm` (500–1500 × 1500–4000),
ixtiyoriy `thickness_mm` (6–25); server `pack_qty` = list maydoni m², `pack_unit=m2` qo'yadi.
`profil` (0.5–6 m), `led_lenta` (0.5–100 m), `galtel` (0.5–4 m) — dona bilan, `pack_qty` =
bitta dona uzunligi (`pack_unit=m`); `galtel`da ixtiyoriy `color_hex`. Narx yoki shu
maydonlar o'zgarsa `approved` → `pending`; tur boshqasiga aylanmaydi. Tasdiqlangani Studio
«Shift» panelidagi do'kon ro'yxatlarida (do'kon nomi, narxi, o'lchami/uzunligi, rangi bilan);
tanlangan plyonka shiftga o'z rangi va yuzasini beradi va smetada «Natyajnoy shift: …» o'z
m² narxida hisoblanadi. Ilovada: `addCeiling` / `updateCeiling`, kartochka «Shift» → tur
varag'i → `/business/add-ceiling/<category>` (`AddCeilingScreen`).
**Do'kon elektr mahsulotlari** (`/seller/materials`, 2026-12-14, katalog 4-qadam): `category`
`rozetka`, `vyklyuchatel`, `kabel`, `shchit`, `chiroq`; `file` va `brand` ixtiyoriy. Turini
sotuvchi tanlaydi — u qatorning smeta kaliti (`smeta_key` maydoni, javobda ham qaytadi):
rozetka `rozetka`|`rozetka_2`|`rozetka_media`|`rozetka_kuch`|`rozetka_ip44`, kalit
`vyklyuchatel`|`vyklyuchatel_2`, chiroq `light:<tur>` (Studiodagi 13 tur); bularda ixtiyoriy
`color_hex`, `unit=dona`. `kabel` — metr narxi (`unit=m`), `cable_mm2` 1.5|2.5|4|6 majburiy,
`smeta_key`ni server beradi (6 → `kabel_kuch`, qolgani `kabel`). `shchit` — dona,
`panel_modules` 2–72 majburiy. Narx, tur, kesim yoki modul o'zgarsa `approved` → `pending`.
Tasdiqlangani Studio «Montaj» ro'yxatida har qurilma turi ostida, kabel ro'yxatida va tanlangan
chiroq sozlamalarida «Do'kondan tanlang» bo'lib chiqadi; tanlangani smetada o'sha qator narxini
beradi. Ilovada: `addElectrical` / `updateElectrical`, kartochka «Elektr» → tur varag'i →
`/business/add-electrical/<category>` (`AddElectricalScreen`).
**Do'kon santexnika qismlari** (`/seller/materials`, 2026-12-14, katalog 5-qadam): `category`
`smesitel`, `sifon`, `sochiq_quritgich`, `boyler`, `installyatsiya`, `santex_qism`; hammasi dona
(`unit=dona`), `file` va `brand` ixtiyoriy. Turini sotuvchi tanlaydi (`smeta_key`): smesitel
`smesitel_rakovina`|`_oshxona`|`_vanna`|`_dush`|`_bide` (+ ixtiyoriy `color_hex`); sifon
`sifon_rakovina`|`sifon_oshxona`|`sifon_vanna`|`sifon_dush`|`trap_pol`|`gofra_unitaz`|`sifon_kir`|`sifon_idish`;
sochiq quritgich `sochiq_quritgich` (suvli)|`sochiq_quritgich_el` (elektr) + `width_mm`×`height_mm`
Studio o'lchamlaridan biri (500×500, 500×600, 500×800, 600×800, 600×1000) majburiy, `color_hex`
ixtiyoriy; santex_qism `kran_kir`|`kran_idish`|`podvodka`|`kollektor`|`hisoblagich_suv`|`filtr_suv`|`reduktor`|`klapan_teskari`.
`boyler` — `volume_l` 10–300 majburiy, kalitni server beradi; `installyatsiya` — faqat brend.
Narx, tur, o'lcham yoki hajm o'zgarsa `approved` → `pending`. Tasdiqlangani Studio santexnika
panelida xonaga kerakli qism ostida «Do'kondan: …» bo'lib chiqadi; tanlangani smetada o'sha qator
narxini beradi, tanlangan sochiq quritgich rangi 3D'da ko'rinadi. Ilovada: `addPlumbing` /
`updatePlumbing`, kartochka «Santexnika» → tur varag'i → `/business/add-plumbing/<category>`
(`AddPlumbingScreen`). Do'kon ro'yxatida narx har tur o'z birligida: m² (kafel, parket, plyonka),
list (gipsokarton), m (kabel), qolgani dona.
**Do'kon plintus va radiatorlari** (`/seller/materials`, 2026-12-14, katalog 6-qadam): `category`
`plintus` yoki `radiator`, ikkalasi dona, `file`, `brand`, `color_hex` ixtiyoriy, `body_material` majburiy.
Plintus: `body_material` `mdf`|`pvc`|`wood`|`aluminum`|`polyurethane`, `height_mm` 30–200 ×
`width_mm` (qalinlik) 10–40 (Studio slayderlari), `pack_qty` bir dona uzunligi 0.5–4 m + `pack_unit=m`;
kalit `plintus` — smetada plintus qatorini narxlaydi (tanlangani, bo'lmasa eng arzoni). Radiator:
`body_material` `aluminum`|`bimetal` + `sections` 1–40 (bir donadagi seksiya; seksiyalab sotsa 1) yoki
`steel` + `width_mm` 300–3000 × `height_mm` 200–1000; `heat_w` 50–10000 ixtiyoriy; yangi kalit
`radiator` — faqat Studio'da tanlansa narxlaydi (seksiyali: xonadagi seksiyalar × narx ÷ seksiya,
panel: radiatorlar soni × narx). Tahrirda `sections`/`width_mm`/`height_mm`/`heat_w` bo'sh yuborilsa
tozalanadi (bimetall ↔ panel). Material, o'lcham, uzunlik yoki seksiya o'zgarsa `approved` → `pending`.
Ilovada: `addPlinthRadiator` / `updatePlinthRadiator`, ikki kartochka «Plintus» va «Radiator» →
`/business/add-plinth-radiator/<category>` (`AddPlinthRadiatorScreen`).
**Do'kon qurilish materiallari** (`/seller/materials`, 2026-12-14, katalog 7-qadam): `category` =
smeta kaliti: `suvoq`, `shpatlyovka`, `plitka_yelimi` (qop), `grunt`, `zatirka`, `gidro_mastika`,
`styajka` (dona — kanistra, chelak, qadoq), `gidro_lenta` (rulon), `skinali` (m²), `silikon` (dona,
tyubik). Rasm va `brand` ixtiyoriy. Aralashmalar: `pack_qty` + `pack_unit=kg` majburiy (1–60 kg;
zatirka 0.5–60, styajka 5–60); `grunt` `pack_unit=litr` ham bo'lishi mumkin (1–30 l), unda
`consumption_m2` (l/m²) majburiy. `consumption_m2` — 1 m² ga qadoq birligidan qancha ketadi
(suvoq: 10 mm qatlam uchun), ixtiyoriy; bo'lmasa smeta o'z me'yorini oladi (styajkada yo'q — me'yor
sm bo'yicha). Lenta: `pack_qty` 1–100 + `pack_unit=m`. `color_hex` ixtiyoriy: zatirka, skinali,
silikon. Qadoq, birlik yoki sarf o'zgarsa `approved` → `pending`; tahrirda `consumption_m2` bo'sh
yuborilsa tozalanadi. Smeta: Studio'da tanlangani (`surfaces["smeta:<kalit>"]`), bo'lmasa eng arzoni,
bo'lmasa me'yor — butun qadoqlar do'kon narxida. Ilovada: `addBuilding` / `updateBuilding`,
kartochka «Qurilish materiallari» → tur varag'i → `/business/add-building/<category>`
(`AddBuildingMaterialScreen`). Bo'yoq formasida nomida «emal», «эмаль», «ПФ-115» (Studio'ning
`wallPaint.ts` regex'i) bo'lsa, Studio devor ro'yxatida ko'rsatmasligi haqida eslatma chiqadi.
`GET /materials` endi `surface=pol|devor` filtrini ham oladi (kafel; `both` va
belgilanmaganlar ikkalasida chiqadi) va `finish`, `tile_w_mm`, `tile_h_mm`, `surface`,
`thickness_mm` maydonlarini qaytaradi.

## Yangi endpoint qo'shish

1. Mos `lib/repositories/<mavzu>_repository.dart` ga metod qo'shing. `ApiClient` orqali chaqiring, to'g'ridan-to'g'ri Dio yaratmang.
2. Javob modeli `lib/models/` da (freezed bo'lsa, `dart run build_runner build --delete-conflicting-outputs`).
3. Ekranga provider orqali bering (`lib/providers/`).
4. Test: `test/` da repository yoki provider testi (`mocktail` bilan).
5. Shu jadvalga qator qo'shing.
