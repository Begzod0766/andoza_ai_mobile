# andoza.ai mobil ilovasi: arxitektura

andoza.ai'ning Android va iOS ilovasi (Flutter). Backend va veb-studiya alohida
repoda: [`andoza_ai`](https://github.com/Begzod0766/andoza_ai) (FastAPI + React).
Bu ilova o'sha backend'ning mobil klienti. 3D studiya esa ilova ichida
WebView orqali veb-studiyadan ochiladi.

Tegishli hujjatlar:
- [API.md](API.md) — ilova chaqiradigan backend endpoint'lari, tokenlar.
- [BUILD_AND_RELEASE.md](BUILD_AND_RELEASE.md) — sozlamalar, build, imzolash, CI, testlar.
- [mobile/IOS_BUILD.md](mobile/IOS_BUILD.md) — iOS build va TestFlight batafsil.
- [RELEASE_SIGNING.md](RELEASE_SIGNING.md) — Android imzolash kaliti.
- [room_sketch_geometry.md](room_sketch_geometry.md) — xona ko'pburchagi geometriyasi (skaner natijasini tozalash).
- [../LOCALIZATION.md](../LOCALIZATION.md) — tillar (uz, ru, en).

## Stek

| Qism | Paket | Nima uchun |
|---|---|---|
| Til va SDK | Dart `^3.13.0`, Flutter 3.47.5 (CI'da) | |
| Holat | `flutter_riverpod` 2.x | Provider, StateNotifier, Notifier |
| Navigatsiya | `go_router` 12.x | Yo'llar va autentifikatsiya yo'naltirishi |
| HTTP | `dio` 5.x | API klient. AI quruvchi uchun SSE: `services/sse_client.dart` |
| Saqlash | `flutter_secure_storage`, `shared_preferences` | Tokenlar (xavfsiz); til va tugallanmagan skaner |
| Modellar | `freezed`, `json_serializable` | Kod generatsiyasi (`build_runner`) |
| 3D studiya | `webview_flutter` | Veb-studiyani ilova ichida ochish |
| Xarita | `flutter_map`, `flutter_map_marker_cluster`, `latlong2` | Ustalar xaritasi |
| Boshqalar | `image_picker`, `share_plus`, `path_provider`, `url_launcher`, `cached_network_image`, `package_info_plus`, `intl` | Rasmlar, smeta PDF ulashish, havolalar, versiya |
| Yangilanish | `in_app_update` | Google Play in-app update (faqat Android) |

Ilovada 3D paket yo'q: 3D ish to'liq veb-studiyada bajariladi. Shrift — Inter (`assets/fonts`).

## Papkalar (`lib/`)

| Papka | Vazifasi |
|---|---|
| `main.dart` | `ProviderScope` → `MaterialApp.router`: tema (`AndozaTheme.lightTheme()`, faqat yorug'), til, router. |
| `config/` | `app_config.dart` (`--dart-define` sozlamalari), `design_tokens.dart` (ranglar, shrift, oraliqlar), `router.dart` (yo'llar). |
| `screens/` | Ekranlar, bo'limlar bo'yicha: auth, home, room_setup, scanning, studio, estimation, shop, masters, profile, settings, onboarding, business va boshqalar. `app_shell.dart` — pastki menyu. |
| `providers/` | Riverpod provayderlari (21 ta): auth, kvartiralar, xona saqlash, smeta, savat, buyurtmalar, ustalar, biznes, til va boshqalar. |
| `repositories/` | Backend bilan ishlash (12 ta): har bir mavzu uchun bitta fayl. Qarang: [API.md](API.md). |
| `services/` | `api_client.dart`, `secure_storage.dart`, `sse_client.dart`, `room_plan_handoff.dart`, `pdf_share_service.dart`, `lidar_service.dart` (eski, ishlatilmaydi). |
| `features/room_scan/` | LiDAR skaner: native ko'prik, ma'lumotni o'girish, tugallanmagan skanerni saqlash. |
| `features/tour/` | Uy ekrani va sotuvchi paneli turlari (qarang: pastda). |
| `screens/business/material_form/` | Sotuvchining 8 ta «mahsulot qo'shish» formasi uchun umumiy asos: holat, tekshiruv va yuborish (`MaterialFormState`), sahifa (`MaterialFormScaffold`), kichik vidjetlar. Formada faqat o'z maydonlari qoladi. |
| `geometry/` | Xona ko'pburchagi geometriyasi (skaner natijasini tozalash, `RoomPlan` tekshiruvi). |
| `models/` | Ma'lumot modellari (freezed/json). |
| `l10n/` | Tarjima fayllari (`app_uz.arb`, `app_ru.arb`, `app_en.arb`) va generatsiya qilingan `AppLocalizations`. |
| `utils/`, `widgets/` | Yordamchi funksiyalar va umumiy widget'lar. |

Native kod: `ios/Runner/RoomScan/` (RoomPlan skaner, Swift), `android/` (Kotlin).

**Uy ekrani turi** (`features/tour/`): tur birinchi ochilishda avtomatik ishga tushadi
(`shared_preferences`, bayroq `tour.home.v1.done`). Bayroq har qanday tugatish yoki
o'tkazib yuborishda (avtomatik yoki qayta boshlangan tur) o'rnatiladi. Uy sahifasidagi
"?" tugmasi va Profil → Yordam turni qayta boshlaydi. "?" yonidagi video tugmasi
(`screens/home/home_guide_buttons.dart`, loyiha bor-yo'qligidan qat'i nazar) qo'llanma
videolarini (`/onboarding/e8`) ochadi; bo'sh uydagi uchta "story" doirasi va E7 ekrani
olib tashlandi (egasi, 2026-12-15). Tur
`tutorial_coach_mark` paketida quriladi. Avtomatik boshlash ~1,5 soniya kechikadi, shu
vaqt ichida startup tekshiruvlari (push so'rovi, tugallanmagan skanerni davom ettirish,
biznesga yo'naltirish) tugaydi. Agar bu oynalardan biri shu ilova ishga tushishida
ko'rsatilgan bo'lsa (`startupDialogShownProvider`), tur shu safar avtomatik
boshlanmaydi va keyingi ochilishda taklif qilinadi. Tur ishlayotganda push va skaner
dialoglari ko'rsatilmaydi (`homeTourRunningProvider`). Fayllar: `home_tour_store.dart`,
`home_tour_steps.dart`, `home_tour_keys.dart`, `show_home_tour.dart`,
`home_tour_launcher.dart`, `home_tour_help_button.dart`, `startup_dialogs.dart`.
Umumiy qism: `coach_tour.dart` (karta, blur, "orqaga" = o'tkazib yuborish,
`isFullyOnScreen`) va `coach_tour_launcher.dart` (avtomatik boshlash va "?" bilan qayta
boshlash tekshiruvlari).

**Sotuvchi paneli turi** (`seller_tour.dart`, 2026-12-15): «Sotuvchi rejimi»dagi Uy
(`SellerPanelScreen`) birinchi ochilganda 4 qadam — «Mahsulot qo'shish» tugmasi (turlar
ro'yxati), statistika plitkalari (tekshiruv), «Mahsulotlarim» qatori (holat belgilari) va
do'kon nomi yonidagi "?" (turni qayta boshlaydi). Bayroq `tour.seller.v1.done`; tekshiruvlar
uy turi bilan bir xil.

**Onboarding «Demo qo'llanma»** (`screens/onboarding/e8_tutorial_tour_screen.dart`,
`onboardingDemoStep1..5`): xona qo'shishning uch yo'li (LiDAR «Oddiy»/«Real», o'lcham
formasi, chizish), xona turini tasdiqlash, Studio. 360° skaner va'da qilinmaydi
(`test/unit/guide_copy_test.dart`).

**Qo'llanma videolari** (`features/demo_videos/demo_videos.dart`): E8 tepasida uchta
vertikal karta (Foydalanuvchi, Do'kon egasi, Usta; joriy panel roli birinchi), har biri
`/demo-video/:role` ni ochadi — root navigatordagi to'liq ekran `video_player`
(`screens/onboarding/demo_video_player_screen.dart`: play/pauza, surish, yopish, xato va
qayta urinish). Videolar faqat prod media hajmida, shuning uchun manzil
`https://andozaai.uz/media/demo-videos/` ga qotirilgan (`ApiConfig` dan emas): har doim
`light/{role}-{uz|ru}-light.mp4`, en → ru. Kirish: Profil «Qo'llanma videolari» qatori
(E8), sotuvchi va usta paneli sarlavhasidagi ▶ tugma (o'z roli videosi).

**Yangilanish xabari** (`features/app_update/`, dizayn
`docs/superpowers/specs/2026-12-17-app-update-prompt-design.md`): sovuq startda
`GET /app/version` so'raladi. O'rnatilgan versiya `min_version` dan eski bo'lsa,
`MaterialApp.builder` dagi `ForcedUpdateGate` butun ilovani «Yangi versiyani
o'rnating» ekrani bilan yopadi (faqat «Yangilash»; Android'da avval Play'ning
immediate update'i). Uy ochilganda `SoftUpdatePrompt` (ishga tushishda bir marta):
iPhone'da App Store versiyasi (yoki server `latest_version`) yangiroq bo'lsa
«Yangi versiya bor» dialogi; Android'da Play flexible update, yuklangach SnackBar
«Qayta ishga tushirish». Taklif bir versiyaga bir marta (`app_update.prompted_version`,
`app_update.prompted_code`, `shared_preferences`). Uy turi yoki boshqa startup
dialogi bo'lsa keyingi ochilishga qoladi. Har qanday xato (oflayn, Play'dan
o'rnatilmagan build) — jim.

## Ekranlar va navigatsiya

`lib/config/router.dart` da 68 ta yo'l. Ilova `/splash` dan ochiladi.

**Sovuq start** (`resolveColdStart`, `providers/auth_provider.dart`): saqlangan sessiya
bo'lsa — bosh sahifa. Bo'lmasa: shu qurilmada avval ro'yxatdan o'tgan akkaunt bilan
kirilgan bo'lsa (`auth.hasSignedInBefore`, `shared_preferences`, `services/sign_in_history.dart`;
chiqish va akkauntni o'chirishda ham qoladi; 1.0.2 dan yangilanganda eski build faqat kirgan holda
yozadigan `tour.home.v1.done` / `push_prompt_answered` kalitlari ham bir marta hisobga olinadi) — `/login`, aks holda jimgina mehmon sessiyasi
(`POST /auth/guest`); u ham bo'lmasa (oflayn, 429, 503) — `/login`. Login ekranida
"Ro'yxatdan o'tmasdan davom etish" tugmasi mehmon sessiyasini ochadi.
**Mehmon** — `AuthAuthenticated` va `user.isGuest` (`AuthState.isGuest`). Pullik va aloqa
tugmalari (`ensureRegistered`) va 403 `registration_required` (`handleRegistrationRequired`)
"ro'yxatdan o'ting" oynasini ochadi; u `/signup` ni (root navigator'da `LoginScreen(fromGuest: true)`)
ochadi. `/signup` faqat mehmonga: muvaffaqiyatda sessiya almashadi, keyin ekran `true` bilan yopiladi
va ostidagi ekran (Studio ham) joyida qoladi. Router (`authRouterRefreshProvider`) faqat "kirgan /
kirmagan" o'zgarganda redirect'ni qayta ishlatadi: mehmon ro'yxatdan o'tganda refresh bo'lmaydi
(aks holda u oxirgi xabar qilingan, hali `/signup` bor joyni qayta o'qib, ekranni qaytarardi). Mehmon profilida "Chiqish" yo'q, o'rniga
"Mehmon ma'lumotlarini o'chirish". Mehmonga push yo'q; analitikada `account_type`.
**Login qilmagan foydalanuvchi** `/login` ga yo'naltiriladi. Login qilgan
foydalanuvchi `/login` ga kirsa, bosh sahifaga qaytariladi. `/splash` va
`/login` dan boshqa hamma yo'llar login talab qiladi.

**Pastki menyu** (`AppShell`, `widgets/nav/magic_nav_bar.dart`): 5 ta teng
element — Uy `/` · Do'kon `/shop/s1` · "+" (yangi loyiha oynasi) · Ustalar
`/masters/u1` · Profil `/profile`. Faol element ikonkasi ko'tarilgan ko'k doirada,
menyuda o'yiq bilan; boshqa element tanlansa doira 300 ms da siljiydi.
"+" oynasi (`room_setup/new_project_sheet_layer.dart`) body ichida, menyu ustida
to'liq balandlikda ochiladi; holati `newProjectSheetOpenProvider`
(`features/new_project/`), yagona kirish — `showNewProjectSheet(context)`
(shell tashqarisidan — masalan `/wizard` — chaqirilsa, o'sha mazmun
modal oyna bo'lib ochiladi va «Orqaga» o'sha ekranga qaytaradi). Tugallanmagan skaner
bo'lsa, menyu uni davom ettirishni taklif qiladi.

**Rol rejimlari** (`lib/features/app_mode/`, dizayn
`docs/superpowers/specs/2026-12-06-role-modes-nav-design.md`): `appModeProvider`
(`AppMode`: `buyer`, `seller`, `usta`) rollardan va qurilmadagi tanlovdan
(`shared_preferences`, `app_mode.preferred`; eski `app_mode.buyer_preferred` bir
marta ko'chiriladi) hisoblanadi. Rollar hali kelmagan yoki xato bo'lsa — `buyer`.
Standart: do'kon bo'lsa `seller`, faqat usta bo'lsa `usta`. Har rejimning 5 sloti
`mode_nav.dart` (`modeNavSlots`, `tabIndexFor`, `plusActionFor`) da:
- buyer: Uy · Do'kon · [+ yangi loyiha] · Ustalar · Profil (o'zgarmagan);
- seller: Uy (sotuvchi paneli) · Buyurtmalar · [+ mahsulot] · Murojaatlar · Profil;
- usta: Uy (`usta_panel_screen.dart`) · Do'kon · [+ portfolioga ish] · Murojaatlar
  (`/business/leads`) · Profil.
Buyurtmalar/Murojaatlar belgisidagi raqamlar — `nav_badges.dart` (faqat joriy
rejim manbalari o'qiladi). Tab bo'lgan `/business/...` ekranlarida orqaga strelka
yo'q (`isTabRoot`). Profil'da mavjud boshqa rejimlarga o'tish tugmalari; almashganda
`/` ga o'tiladi. `sellerModeProvider` endi `appModeProvider == seller` dan olinadi.
Bir nechta rejimli hisobda Uy (`home_route.dart`) tepasida rejim belgisi bor
(`screens/home/mode_switcher.dart`: «Sotuvchi ▾» → root navigator'dagi sheet, tanlansa
Profil tugmalari kabi `/` ga). Ikkala yo'l ham `switchAppMode`: rejim va `/` bitta
kadrda, sheet esa yopilish animatsiyasi tugagach (`route.completed`) almashtiradi —
butun Uy'ni animatsiya o'rtasida qayta qurish uni qotirardi. Biznes panel
ma'lumotlari (`business_provider.dart`, `businessCacheTime` = 5 daqiqa) rejim
almashganda o'chmaydi: qaytishda darhol ko'rinadi; `invalidate` (pull-to-refresh,
tahrir, ilova oldinga chiqishi) baribir yangilaydi. Xato bilan tugagan so'rov saqlanmaydi (qayta ko'ringanda yana so'raladi). Hisob almashsa yoki chiqilsa, ekranda ko'rinmayotgan panel ma'lumoti tashlanadi, yangi hisob uchun so'ralmaydi; pastki menyu belgilari (`nav_badges.dart`) ham autoDispose — aks holda eski rejim so'rovlari yangi hisobga 404 qaytarib, «Ma'lumotni yuklab bo'lmadi» chiqarardi (demo QA 2026-12-15). Sotuvchi/usta rejimida bir marta eslatma kartasi chiqadi
(`features/app_mode/mode_hint.dart`, bayroq `app_mode.hint_shown`); xaridor rejimida va
oddiy foydalanuvchida chiqmaydi. Dizayn: `docs/superpowers/specs/2026-12-08-mode-hint-switcher-design.md`.

Oynada uchta vazifa kartasi bor, har birida vaqt, qurilma va natija qatori:
«Xonamni o'zim chizaman» → `/setup/quick` (tur, eni, bo'yi, balandlik bitta
ekranda; eshik/deraza uchun `/wizard` shu o'lchamlar bilan, to'rtburchak bo'lmasa
`/setup/draw`), «Kamera orqali o'lchayman» → `/scanning/roomplan` (qurilma mosligi
`features/new_project/scan_device.dart` orqali oldindan ko'rinadi), «Tayyor namuna»
→ `/setup/templates` (butun kvartira: `features/new_project/room_templates.dart`
loyiha va xonalarni yaratadi, `/setup/template-estimate` jami smetani ko'rsatadi;
bitta xona → `/setup/quick?type=…`). Uchala karta `startNewProject()` chaqiradi —
xona yangi loyihaga tushadi. Har yo'l «Smetani ko'rish» bilan tugaydi.

| Bo'lim | Yo'llar | Izoh |
|---|---|---|
| Kirish | `/splash`, `/login`, `/signup` (mehmon uchun, root navigator) | Standart holatda login va parol bilan kirish va ro'yxatdan o'tish. SMS kod bilan kirish `SMS_LOGIN_ENABLED=true` bilan yoqiladi. |
| Uy va loyihalar | `/`, `/profile/e5`, `/profile/e11` | Loyihalar ro'yxati, saqlangan dizaynlar |
| Xonani kiritish | `/setup/quick`, `/setup/templates`, `/setup/template-estimate`, `/wizard`, `/setup/draw` | Native o'lchash ustasi (1-qadam: xona turi va shift balandligi; tur tanlansa, tegilmagan xona turning odatiy o'lchamini oladi — `utils/room_type_size.dart`, saytdagi jadval bilan bir xil), qo'lda o'lchamlar. `/setup/draw` — web chizgich (`/scan/draw`) WebView'da, pastda «Xonani chizish» bandi. Tur `room_type` bo'lib yaratishda yuboriladi; skaner natijasida ham tanlanadi, devorlar o'zgarmaydi |
| Skaner | `/scanning/roomplan`, `/scanning/roomplan/review`, `/scanning/roomplan/review-flat`, `/scanning/arcore` | LiDAR skaner (iPhone Pro), Android'da ARCore, natijani ko'rish. LiDAR yo'q iPhone'da varaq faqat «Xonamni o'zim chizaman» (`/setup/quick`) va «O'zingiz chizing» (`/setup/draw`) ni taklif qiladi — o'lcham o'ylab topilmaydi |
| 3D studiya | `/studio/:roomId` | WebView, pastda batafsil. Eski native `/design/*`, `/interior/*`, `/electrical/*` ekranlari o'chirilgan. |
| Smeta | `/estimation/e1`, `/e2`, `/e3` | Jami, bosqichlar bo'yicha, sifat darajalari |
| Do'kon | `/shop/s1`…`/shop/s7`, `/shop/search` (S1 qidiruv maydoni shu sahifani ochadi; oxirgi qidiruvlar faqat qurilmada), `/shop/store/:storeId`, `/shop/furniture/:id` | Katalog (materiallar va do'konlar mebeli), mahsulot, narxlarni solishtirish, savat, rasmiylashtirish (ilovada to'lov yo'q: Payme/Click ulanmaguncha yagona usul «Naqd / kelishuv», `payment_method: "cash"`, tugma «Buyurtma berish», manzil bo'sh boshlanadi; yetkazish narxi «Do'kon bilan kelishiladi», jami = buyurtma `total_uzs`, ya'ni faqat mahsulotlar), buyurtma holati; do'konning ochiq sahifasi va mebel sahifasi ("Xonamga qo'yish" xonani Studio'da `?place=<mebel id>` bilan ochadi, mebel xonaga o'zi qo'yiladi) |
| Buyurtmalar | `/profile/e6`, `/history` | Buyurtmalar tarixi |
| Ustalar | `/masters/u1`, `/u3`, `/u4`, `/u5` | Xarita, qidiruv ro'yxati (ism, kasb 3 tilda, tuman; «Xaritada» natijalarni xaritaga qaytaradi), profil (nuqtasi yo'q usta o'z tumani markazi yonida, `features/masters/district_point.dart`; tuman ham noma'lum bo'lsa xarita yo'q), ustaga smeta yuborish (U5 mijozning o'z xonalaridan birini tanlatadi, yo'q bo'lsa loyihasiz so'rov) |
| Profil | `/profile`, `/profile/settings`, `/onboarding/e8`, `/demo-video/:role` | Til, versiya, maxfiylik, hisobni o'chirish |
| Mebel ustaxonasi | `/mebel` | WebView, pastda batafsil |
| Biznes (do'kon yoki usta egasi) | `/business` va `/business/*` | Murojaatlar, buyurtmalar, statistika, portfolio, mahsulotlar (Mebel / Oboylar / Kafel, parket, bo'yoq tablari; `/business/products/new` — mebel, 11 turli to'r; `/business/add-wallpaper` — oboy qo'shish va tahrirlash, `ShopWallpaper` `extra` bilan; `/business/add-tile`, `/business/add-board`, `/business/add-paint` — kafel, parket/laminat va bo'yoq, `SellerMaterial` `extra` bilan), ariza |

## 3D studiya (WebView)

`screens/studio/studio_webview_screen.dart` veb-studiyani
`${STUDIO_BASE_URL}/studio/<roomId>` manzilida, `app=1` parametri bilan ochadi.
Frontend shu parametrga qarab o'zining "orqaga" tugmasini yashiradi.
`lang=` parametri ilovada tanlangan tilni uzatadi (`localeProvider`). Studio shu
tilda ochiladi va uni akkauntga saqlaydi.

**Autentifikatsiya ko'prigi:**
1. `WebViewCookieManager` avval WebView'dagi barcha cookie'larni o'chiradi, so'ng
   `token` cookie'siga secure storage'dagi access token'ni yozadi (`auth.token`
   kirishdagi token, refresh'dan keyin eskiradi). `refresh_token` cookie'si
   `.../auth/refresh` yo'liga yoziladi. O'chirish shart: sahifa o'zi refresh
   qilganda server HttpOnly cookie qo'yadi (prod `ENVIRONMENT=development` —
   `Secure`siz), WebKit esa ilovaning cookie'si bilan uni almashtirmaydi; eski
   refresh token o'lsa Studio `/login` ga tushardi (QA 2026-12-03, J2).
2. `localStorage['uy-tamir-auth']` (frontend login holatini shu yerdan o'qiydi)
   document-start skript bilan yoziladi: `andoza/studio_webview` kanali
   (iOS `AppDelegate.swift` → `WKUserScript`, Android
   `StudioWebViewScriptChannel.kt` → `WebViewCompat.addDocumentStartJavaScript`)
   skriptni WebView'ga sahifa skriptlaridan oldin qo'yadi. Skript faqat studiya
   host'ida va bitta WebView tab'ida bir marta yozadi (`sessionStorage` belgisi),
   token'siz. Cookie'lar bilan bir vaqtda qo'yiladi
   (`screens/studio/studio_direct_load.dart`).
3. Studiya sahifasi to'g'ridan-to'g'ri ochiladi — bitta navigatsiya. Skript
   qo'yilmasa (eski Android WebView, kanal yo'q), avvalgidek statik
   `/favicon.svg` ochiladi, uning `onPageFinished`ida flag JS bilan yoziladi,
   keyin studiya sahifasiga o'tiladi.
4. Uy ekrani ilova ishga tushgach bir marta yashirin WebView'da `/favicon.svg`
   ni yuklab, darhol tashlaydi (`studio_prewarm.dart`): WebKit jarayonlari,
   cookie store, DNS va TLS birinchi xona ochilishidan oldin tayyor bo'ladi.

**Qoidalar:**
- Boshqa domenlarga o'tish bloklanadi.
- Studiya `/studio/*` dan chiqsa (masalan `/projects` yoki `/login` ga), ekran yopiladi va ilovaga qaytiladi.
- "Orqaga" bosilganda ilova `window.__captureRoomThumbnail?.()` ni chaqiradi (xona rasmini saqlash) va 150 ms dan keyin yopiladi.
- **Mehmon va `AndozaAuthGate`.** Web mehmonga pullik tugmani bosganda (`frontend/src/lib/guestGate.ts`) `AndozaAuthGate` kanaliga `{"feature": "<feature>"}` yuboradi; ilova oynani ochadi (`screens/studio/studio_auth_gate.dart`). Ro'yxatdan o'tilsa, cookie'lar va `uy-tamir-auth` (endi `is_guest` bilan) qayta yoziladi va sahifa qayta yuklanadi — eski mehmon tokeni 401. Mebel ekrani ham shu kanalni tinglaydi.
- **Fayl yuklash (`<input type="file">`).** Studiyadagi rasm yuklashlar (rasmdan AI dizayn, pol teksturasi, mebel fotosi) iOS'da WKWebView'ning o'z oynasi orqali ishlaydi. Android WebView esa ilova javob bermaguncha bu tugmalarni e'tiborsiz qoldiradi. Shuning uchun Android'da `AndroidWebViewController.setOnShowFileSelector` ulangan (`screens/studio/webview_file_chooser.dart`): foydalanuvchi kamera yoki galereyani tanlaydi, `image_picker` rasmni 2048 px gacha kichraytirib, JPEG qilib beradi. Faqat rasm qabul qiladigan input'larga javob beriladi.
- **Fayl yuklab olish (smeta "Download PDF").** Web fayl saqlash uchun `blob:` havolali `<a download>` ni bosadi; WKWebView ham, Android WebView ham buni o'zi bajarmaydi, tugma hech narsa qilmasdi. Studiya sahifasi yuklanganda `screens/studio/webview_download.dart` dagi JS `URL.createObjectURL` blob'larini eslab qoladi, shunday havola bosilganda faylni base64 qilib `AndozaDownload` kanaliga beradi; ilova uni vaqtinchalik faylga yozib, ulashish oynasini ochadi (`services/pdf_share_service.dart` → `shareFileBytes`). Fayl nomidan yo'l olib tashlanadi. Ikkilik fayllar uchun; mebel ekranidagi CSV ko'prigi (`mebel_bridge.dart`) alohida.
- **Deploydan keyin yangi versiya.** `index.html` serverda `no-cache`, shuning uchun yangi ochilgan Studio doim joriy versiyada. Fonda ochiq qolgan sahifa esa eski build'da qolardi: ilova fondan qaytganda ekran sahifadagi entry script'ni server `index.html`idagisi bilan solishtiradi va farq qilsa sahifani qayta yuklaydi (`screens/studio/studio_freshness.dart`).
- **Xonani chizish (`/setup/draw`).** Bitta web chizgich (egasi, 2026-12-12; andoza_ai#553): `/setup/draw` `StudioWebViewScreen.draw()` ni ochadi — o'sha WebView, cookie, mehmon va yuklanish ekrani bilan `/scan/draw?app=1&lang=…`. Xona yopilgach web `/wizard?from=draw` ga o'tadi (faqat shift balandligi), xonani saqlaydi va `/studio/{id}` ni ochadi — hammasi shu bitta WebView'da, keyin u oddiy Studio. Ruxsat ro'yxati: `studioHasLeft(url, drawFlow: true)` — `/scan/draw` va `from=draw` li `/wizard` faqat shu oqimda ichkarida; boshqa sahifaga o'tilsa ekran yopiladi. Ekran ochiq sahifadagi xona id'sini kuzatadi, shuning uchun chiqishda Uy ekrani yangi xona/loyihani ko'rsatadi (`ProjectsRefreshOnLeave`). Chizgich o'z ✕ tugmasini chizadi (ilovaning ← tugmasi faqat `/studio` sahifasida). U `navigate(-1)` bilan chiqadi, WebView'ning birinchi sahifasida esa orqada hech narsa yo'q edi (iOS'da tizim "orqaga"si ham yo'q) — shuning uchun sahifa yuklangach ilova tarixga uning ostiga `/app-exit` yozadi (`drawExitArmJs`), ✕ o'sha yerga qaytganda ekran yopiladi; yozish paytidagi o'tish 300 ms dan keyin URL hali `/app-exit` bo'lsagina chiqish hisoblanadi. Xona saqlangach (oqim `/studio/{id}` ga yetgach) chiqish chaqirgan formaga emas, Uy ekraniga (`go('/')`) boradi. Eski native `DrawRoomScreen` («Smetani ko'rish», Vizual/izometrik rejim, qo'lda chizish quvuri) o'chirildi.
- **Tebranish (`AndozaHaptic`).** iOS WebView'da `navigator.vibrate` yo'q, shuning uchun chizgich (`frontend/src/features/roomDraw/haptics.ts`) `AndozaHaptic` kanaliga `snap` / `wall` / `close` / `reject` yuboradi; ilova `HapticFeedback.selectionClick` / `lightImpact` / `mediumImpact` / `heavyImpact` qiladi, boshqa xabarni e'tiborsiz qoldiradi (`screens/studio/haptic_bridge.dart`).
- **Studiya turi va "orqaga" tugmasi.** Studiya turi web sahifada ishlaydi, "orqaga" tugmasi esa ilovaniki va blur ustida ochiq qolardi. Tur ochilganda/yopilganda sahifa `AndozaStudioTour` kanaliga `open`/`closed` yuboradi (frontend `notifyAppTour`); ilova tur ochiq paytda tugmani yashiradi, tizim "orqaga"si esa `andoza:tour-skip` hodisasini yuborib turni "O'tkazib yuborish" kabi yopadi (`screens/studio/studio_tour_bridge.dart`). Kanal yo'q eski ilovada web o'zgarishsiz ishlaydi.
- **Smeta oynasi va "orqaga".** Studio ichida «Hisoblash»/Smeta smetani shu URL'ga `?smeta=1` qo'shib 3D ustida ochadi, web tarixidagi "orqaga" uni yopadi (andoza_ai#579). Tizim "orqaga"si (Android, predictive back) ham, sahifa ustidagi ilova ← tugmasi ham avval shuni tekshiradi: `/studio` sahifasida `smeta=1` bo'lsa va WebView'da orqaga yozuv bo'lsa, `goBack()` qilinadi va Studio ochiq qoladi; aks holda avvalgidek chiqiladi (`screens/studio/studio_overlay_back.dart`). Umumiy `canGoBack()` ishlatilmaydi: u 3D'dan bootstrap sahifaga yoki oldingi xonaga qaytarib yuborardi.
- **Teginishlar WebView'ga darhol boradi (`EagerWebView`).** Butun ilova `widgets/common/dismiss_keyboard_on_tap.dart` bilan o'ralgan: bo'sh joyga tegish klaviaturani yopadi (iOS raqam klaviaturasida return yo'q). Uning tap recognizer'i har bir teginishning gesture arenasiga kiradi, native view esa voqealarni faqat arenani yutgandan keyin oladi. Shuning uchun qimirlamay turgan barmoq WebView'ga qo'yib yuborilgandagina yetib borardi (pointerdown+pointerup birga — Studiyaning uzoq bosib «O'chirish»i chiqmasdi), drag esa touch slop'dan keyin boshlanardi. Studiya va mebel ekranlari `screens/studio/eager_web_view.dart` dagi `EagerWebView`'dan foydalanadi: `EagerGestureRecognizer` teginishni darhol oladi. Yangi WebView ekrani ham shundan foydalansin.
- **iOS: tez ikkinchi tap ham sahifaga yetadi (`ios/Runner/WebViewGesturePolicy.swift`).** webview_flutter_wkwebview o'z factory'sini engine'ning standart (eager) policy'si bilan ro'yxatdan o'tkazadi. Bu policy'da engine platform view'ga «delaying» gesture recognizer qo'yadi va WKWebView'ning barcha recognizer'lari uni kutadi. Birinchisidan ~0.3 s ichida kelgan ikkinchi tap bu recognizer'ga yetmasdi, WebKit kutib qolardi va sahifa `pointerdown` olmasdi (kartani ✕ bilan yopib darhol boshqa quvur bosilsa, karta ochilmasdi; #75 dan oldin ham shunday edi). `AppDelegate` `GeneratedPluginRegistrant`'ga `WebViewGesturePolicyRegistry` beradi: u faqat `plugins.flutter.io/webview` factory'sini `doNotBlockGesture` policy bilan qayd etadi, qolganini o'zgarishsiz uzatadi. WebView ustidagi Flutter widget'lari teginishni hit test orqali olishda davom etadi. Test: `ios/RunnerTests/WebViewGesturePolicyTests.swift`. Plugin factory id'sini yoki kalitini o'zgartirsa, shu yerni yangilang.

## Mebel ustaxonasi (WebView)

`screens/mebel/mebel_webview_screen.dart` web'dagi `/mebel` bo'limini
`?app=1&lang=<ilova tili>` bilan ochadi. Kirish nuqtasi Profil ekranidagi
"Mebel ishlab chiqarish" qatori. Detallar, raskroy va chizmalarni web sahifa
hisoblaydi, ilova ularni qayta yozmaydi.

- **Sessiya:** Studio'dagidek uzatiladi (`screens/studio/studio_session.dart`:
  token cookie'lari va `uy-tamir-auth`). Studiya origin'idan tashqariga o'tish
  bloklanadi, `/mebel` dan chiqish (masalan sessiya tugab `/login`) ekranni yopadi.
- **Orqaga:** WebView'da orqaga yo'l bo'lsa sahifa orqaga qaytadi (loyiha →
  ro'yxat), bo'lmasa ekran yopiladi. Sahifa o'zi saqlaydi, so'ralmaydi.
- **PDF va CSV** (`mebel_bridge.dart`): WebView `window.print()` va
  `<a download href="blob:…">` ni bajarmaydi. Har sahifa yuklanganda JS ularni
  ushlaydi. Chop etish HTML'i `printing` paketi orqali tizimning chop etish
  oynasiga ("PDF sifatida saqlash" bor) A4 albom formatida beriladi. CSV
  vaqtinchalik faylga yozilib, "Ulashish" oynasiga beriladi. Blob'ni o'qishda
  BOM tushib qoladi, shuning uchun u qayta qo'shiladi (Excel kirillni shu bilan
  o'qiydi). iOS 26 ulashish oynasini `sharePositionOrigin` siz ochmaydi.

## "Share → Andoza AI" (Pinterest pin)

Pinterest ilovasida pin ulashilganda (masalan `"Check out this Pin! https://pin.it/AbCd12"`), matn ilovaga ikki yo'l bilan keladi va keyingi qadamlar ikkala platformada bir xil:

1. Matn `andoza/share` kanali orqali Dart'ga beriladi. Ilova ishga tushganda kelgan share Dart `take` chaqirguncha kutib turadi. Ilova ochiq paytda kelgani esa darhol `shared` bilan yuboriladi.
   - **Android:** `MainActivity` `ACTION_SEND` / `text/plain` intent'ni qabul qiladi va `ShareChannel.kt` orqali uzatadi.
   - **iOS:** `ios/ShareExtension` (`ShareViewController`) ulashilgan havola yoki matnni o'qiydi va ilovani `andozaai-share://pin?text=…` bilan ochadi. Extension `UIApplication.shared`ni chaqira olmaydi, shuning uchun ilova obyekti responder zanjiri orqali topiladi. `SceneDelegate` URL'ni `ShareChannel.swift`ga beradi. `Info.plist`da `FlutterDeepLinkingEnabled = false`: URL bilan ochilgan ilova splash'ni o'tkazib yubormasligi kerak, aks holda sessiya tiklanmay login ekrani chiqadi.
2. `services/share_intent.dart` share'ni `/share/pin?text=…` sahifasiga yo'naltiradi. Foydalanuvchi login qilmagan bo'lsa, sahifa kirgandan keyin ochiladi. Bunda push bilan bir xil mexanizm ishlatiladi: `pendingPushRouteProvider`.
3. `screens/share/share_pin_screen.dart` matndan pin havolasini ajratadi (web'dagi `findPinUrl` bilan bir xil qoida) va qaysi xonaga qo'llashni so'raydi.
4. Tanlangan xona Studio'da `/studio/<id>?ai_pin=<havola>` bilan ochiladi. Web Studio AI dizaynerni shu pin bilan ochadi, reja web'dagidek tuziladi va qo'llanadi.

## LiDAR skaner (iOS RoomPlan)

**Kanal:** `andoza/roomscan` (`ios/Runner/RoomScan/RoomScanPlugin.swift`).
Metodlar:
- `isSupported` → `{supported, reason, multiRoom}`, `reason` qiymati `no_lidar` yoki `ios_too_old`; `multiRoom` faqat LiDAR va iOS 17+ da `true`;
- `scanRoom` → `{json, usdzPath, version: "roomplan-1", frames}`, bekor qilinsa `null`;
- `scanRooms` (iOS 17+, argument `{labels}`) → `{rooms: [{json, usdzPath, frames}], version, partial}`, bekor qilinsa `null` (`MultiRoomScanViewController.swift`);
- `frames` — devor, pol va ship rasmlari: `[{path, camera, surface?, windowShare?}]`, `camera` — kamera holati (16 son, column-major);
  `surface` faqat pol (`"floor"`) va ship (`"ceiling"`) rasmlarida bor; `windowShare` (0–1) — devor rasmida
  ko'ringan devorning qancha qismi deraza.
- `scanObject` → `{usdzPath}` (iOS 17 Object Capture, hozircha hech qaysi ekran chaqirmaydi).

**Oqim:**
1. `/scanning/roomplan` qurilmani tekshiradi. LiDAR bo'lmasa, tez xona formasi yoki xonani chizishni taklif qiladi.
   LiDAR bo'lsa, «Skaner turi» varag'i (`screens/scanning/scan_mode_sheet.dart`, 2026-12-12) ikki karta
   ko'rsatadi: **Oddiy** (o'lcham, deraza, eshik) va **Real** (haqiqiy ranglar va jihozlar; tanlangan).
   iOS 17+ da pastida «Bitta xona» / «Bir nechta xona». `ScanMode.simple` da native'ga `captureFrames: false`
   ketadi: `WallFrameRecorder` yaratilmaydi, `WallGuide` (devor/pol/ship qadamlari va «Devor rangi N/M»)
   o'rnatilmaydi, «Devorlar rangini ham olyapmiz» yashiriladi; `uploadWallFrames` hech narsa yubormaydi;
   `/room-scan` ga `scan_mode=simple` ketadi (server `room_scan.mode` va `room_scan_usage` ga yozadi,
   kadr tahlilini rad etadi). Geometriya ikkala rejimda bir xil — RoomPlan'dan. Tur `PendingScanStore` da saqlanadi.
   Android ARCore skaneri kadr yubormaydi, AI chaqirmaydi — u yerda tanlov yo'q.
2. Skaner tugagach, natija `PendingScanStore` ga saqlanadi: USDZ fayl Documents'ga, JSON `SharedPreferences` ga. Ilova yopilib qolsa ham skaner yo'qolmaydi.
3. Ko'rish sahifasida `handoffRoomPlan` (`services/room_plan_handoff.dart`) ishlaydi:
   - kvartira yo'q bo'lsa, ilova tilidagi standart nom bilan loyiha yaratiladi ("Mening uyim"; band bo'lsa "Mening uyim 2");
   - `POST /apartments/{id}/rooms` bilan xona yaratiladi.
4. Tugallanmagan skaner o'chiriladi.
5. `POST /rooms/{id}/room-scan` (`usdz` va `room_json`) va `POST /rooms/{id}/thumbnail` yuboriladi. Bu qadam xato bersa ham oqim to'xtamaydi.
   Skan saqlangach devor rasmlari `POST /rooms/{id}/room-scan/frames` ga yuboriladi (javobi kutilmaydi, xatosi ko'rsatilmaydi), keyin fayllar o'chiriladi.
   Server `room_json` ni qayta o'girib xona geometriyasi va shiftini **ustidan yozadi**, shuning uchun
   ko'rish sahifasida eshik/deraza yoki shift o'zgartirilgan bo'lsa (`scanReviewEdited`), yuklashdan keyin
   tahrirlangan reja `PATCH /rooms/{id}` (`geometry` + `ceiling_h`) bilan qaytarib yoziladi
   (`features/room_scan/scan_review_edits.dart`); xato bo'lsa studiya baribir ochiladi va «saqlanmadi» xabari chiqadi.
6. Xona 3D studiyada ochiladi: `/studio/{id}?focus=1`.

Server skanerni o'zi qayta o'giradi va xona geometriyasini yangilaydi.
Xuddi shu xona 30 daqiqa ichida qayta skanerlansa, server oldingi tegilmagan
nusxani olib tashlaydi (`andoza_ai` backend, `room_scan_dedupe`).

**Qolib ketgan eshik/deraza:** RoomPlan devor bilan bir tekis (flush) eshikni ko'pincha ko'rmaydi. Ko'rish sahifasi
rejaning tepasida «Eshik yoki deraza qolib ketdimi?» deb so'raydi; rejada devorni bosish (`ScanPlanFrame.wallAt`,
≤ 24 px) eshik/deraza varag'ini (`DoorWindowModal`, `initialOffset`) barmoq turgan joyda ochadi. Rejada devor
raqamlari ro'yxatdagi «Devor N» bilan bir xil.

**Mebel soni:** ilova va backend RoomPlan obyektlarini birlashtirmaydi va tashlamaydi (backend `room_scan.objects` ga
hammasini yozadi, `television` ham). Yonma-yon turgan stollarni RoomPlan o'zi bitta `table` qilib beradi; devordagi
televizor, monitor va konditsioner uchun uning turi yo'q yoki ishonchsiz. Soxta obyekt qo'shilmaydi.

**Xona turi va mebel turi (iOS 17+, 2026-12-11):** `RoomScanExtras.swift` RoomPlan JSON'iga ikki narsa qo'shadi
(Apple'ning o'z kalitlari o'zgarmaydi; iOS 15–16 da hech narsa qo'shilmaydi): yuqorida `roomSections`
(`[{label, center, story}]`, `label` — `livingRoom`, `bedroom`, `kitchen`, `bathroom`, `diningRoom`, `unidentified`)
va har obyektda `attributeValues` (`["TableShapeType.circularElliptic", "SofaType.lShaped", …]`, obyekt
`identifier` bo'yicha). Dart'da `room_sections.dart` belgini xona turiga o'giradi (oshxona, yotoqxona, hammom,
mehmonxona; `diningRoom` → mehmonxona, `unidentified` → tur yo'q): markazi xona devorlari ichida bo'lgan bo'lim
olinadi, ichida hech biri bo'lmasa — yagona bo'lim. Bitta xonali ko'rish sahifasida tur chipi oldindan tanlangan
bo'ladi; ko'p xonalida nom maydoni turdan boshlanadi («Oshxona», takrorlansa «Yotoqxona 1/2»), foydalanuvchi nomni
o'zgartirsa tur yuborilmaydi. Mebel atributlarini backend o'qiydi (`room_scan.objects[i].subtype`) va Studio
«Skanerda topildi» varag'ida katalogdan shu turdagi modelni birinchi taklif qiladi («Dumaloq stol», «Burchakli divan»).

**Pol konturi (iOS 17+, 2026-12-11):** `RoomScanExtras.swift` RoomPlan JSON'iga `floorPolygons` qo'shadi —
har `CapturedRoom.floors` ning `polygonCorners` i dunyo `[x, z]` metrda (transform × burchak, devorlar kabi).
`RoomScanConverter` eng kattasini devorlar bilan bir xil boshlang'ich nuqtaga suradi, devorlar kabi tekislaydi
(±3°, 5 sm) va `RoomPlan.floorPolygon` ga qo'yadi — faqat oddiy (kesishmaydigan), 3–64 burchakli, 1–400 m²
va chegaralari devorlarnikidan ≤ 0,5 m farq qilsa (`floor_polygon.dart`). Bo'lsa: `areaM2` (smeta) undan
hisoblanadi, ko'pburchak xona `geometry.floor_polygon` bilan yaratiladi, #124 PATCH ham uni yuboradi. Server
skanerni qayta o'girganda o'zi ham xuddi shunday hisoblaydi (`floor_area` — shift maydoni ham shu), Studio pol
va shiftni shu konturdan chizadi (devorlar `vertices` dan). iOS 15–16 da va `floors` siz skanerda hech narsa
o'zgarmaydi. Devorlar egri (`polygonCorners` devorlarda) va qavatlar (`story`) hali ishlatilmaydi.

**Devor rasmlari (hozirgi qoplama):** skaner paytida `WallFrameRecorder` ARSession'ning
`currentFrame` ini sekundiga ~3 marta oladi; `WallFrameSelector` (sof geometriya,
`RunnerTests/WallFrameSelectorTests.swift`) har devorga 1–2 ta yaxshi kadrni qoldiradi:
markaziy nur devorning o'rta 80 % iga tushadi, kamera devorga ≤ 45° qiyshiq, 0.7–5 m,
nur bo'ylab 0.25 m ichida boshqa devor yo'q (matcher burchak kadri deb tashlaydigan holat),
telefon tez qimirlamaydi (≤ 0.6 rad/s, ≤ 0.5 m/s). (2026-12-10 gacha 35° va 1–4 m edi;
haqiqiy skanda faqat 3 devorga rang chiqqani uchun yumshatildi.) Qaysi 2 tasi qoladi
(2026-12-12, sinfxona skanida ikkala kadr devorning bir qismini ko'rsatib, konditsioner,
proyektor va devor rasmi tushib qolgani uchun): 4 m dan uzun devorga — har yarmiga (devor
markazining chap/o'ng tomoni, nur tekkan nuqta bo'yicha) bittadan eng yaxshisi; ≤ 4 m devorga —
kamida 0.6 m oraliqdagi eng yaxshi juftlik (uzoqroq juftlikka kichik ustunlik). Ballda devorni
poldan shiftgacha, avvalo ship chizig'ini ko'rsatgan kadr ustun (`WallFrameGeometry.heightFit`,
vertikal FOV kamera intrinsics'idan); bunday kadr bo'lmasa ham eng yaxshisi qoladi.
Deraza tomonga qaragan kadr ball yo'qotadi (2026-12-12, sinfxona 28b77c10: devorning 46 % i
deraza, ikkala kadr ham orqadan yoritilgan, sariq devor qora o'qildi): RoomPlan derazalari
devor koordinatasiga qo'yiladi (`attachWindows`, iOS 17+ da `parentIdentifier` bo'yicha),
kadrda ko'ringan devorning deraza ulushi (`windowShare`, 9 × 7 nur) to'liq, markaziy nur
oynaga tushsa yana 0.3 ayriladi. Kuygan (oq bo'lib ketgan) kadr ham ball yo'qotadi: luma
tekisligining har 16-pikselidan Y ≥ 250 ulushi (`FrameExposure`) 5 % dan oshsa ball kamayadi,
25 % dan oshsa o'sha devorda (uzun devorda — o'sha yarmida) boshqa kadr bo'lsa tashlanadi.
Yarmida boshqa kadr bo'lmasa, eng yaxshi deraza yoki kuygan kadr baribir qoladi. 0.5 m dan
tor devorga kadr olinmaydi (backend ularni tashlaydi, andoza_ai#546; Dart matcher ham). Kadr darhol ≤ 1280 px JPEG qilib
`tmp/roomscan-frames/` ga yoziladi. Dart'da `wall_frame_matcher.dart` kamera nurini
yuklangan `CapturedRoom` devorlariga (`dimensions` borlari, backend kabi) tushiradi va
devor indeksini topadi; burchakka tushgan yoki ishonchsiz kadr tashlanadi. Ko'p xonali
skanerda har xona o'z kadrlari va o'z `CapturedRoom` i bilan. Skaner ekranida
«Devorlar rangini ham olyapmiz» qatori (`scanFinishHint`) va jonli hisoblagich
«Devor rangi: 3/7» (`scanWallCoverage`; ≥ 0.8 m devorlar sanaladi, `WallCoverage`).
«Tugatish»/«Tayyor»/«Keyingi xona» bosilganda rasmsiz devor qolsa, `WallGuide` (`WallGuide.swift`)
xonani darhol tugatmaydi: skan davom etadi va karta «Bu devorlarga 2 soniya qarating»
(`scanGuideTitle`) eng yaqin rasmsiz devor tomonga yo'l ko'rsatadi (chapga/o'ngga/orqaga/
to'g'ri qarang). Hamma devor rasmli bo'lsa, «O'tkazib yuborish» yoki tugma qayta bosilsa —
xona tugaydi; foydalanuvchi hech qachon to'xtab qolmaydi. Dart log'i yuborilgan rasmlar
qoplamasini `walls=N/M` deb yozadi (`photoCoverage`).

**Pol va ship rasmlari (2026-12-11):** xuddi shu tikda `SurfaceFrameSelector` (sof geometriya,
`SurfaceFrameSelectorTests`) kamera ≥ 40° pastga (pol) yoki yuqoriga (ship) qaraganda nurni
RoomPlan devorlarining eng past/eng baland chetidagi tekislikka tushiradi: pol 0.7–5 m, ship 0.7–6.5 m,
xona qutisi ichida, devorlardan ≥ 0.3 m, yo'lda devor yo'q (L shaklli xonaning burchagi), telefon tez
qimirlamaydi; har turdan 2 ta, bir-biridan ≥ 1 m. Nur avval devorga tegsa — bu devor rasmi, polga
tushmaydi, shuning uchun bitta kadr ikkalasiga tushmaydi. «Devor rangi» hisoblagichi faqat devor
rasmlarini sanaydi. Devorlarni aylanib skanerlayotgan odam telefonni deyarli egmaydi, shuning uchun
`WallGuide` devorlardan keyin «Polga 2 soniya qarating» (`scanGuideFloorTitle`), so'ng «Shipga 2 soniya
qarating» (`scanGuideCeilingTitle`) deb so'raydi — tartib `ScanGuideStep` da; «O'tkazib yuborish»
hammasini o'tkazadi. Kartada halqa to'ladi: telefon kerakli tomonga ≥ 30° qarab, qimirlamay turgan
vaqt (`SurfaceHold`, kuzatuv sifati tekshirilmaydi). 2 soniyada kadr tekshiruvlarsiz olinadi
(`forceKeep`, ball 0 — keyin yaxshirog'i uni almashtiradi) va karta keyingi qadamga o'tadi, ya'ni qadam
doim tugaydi. Chegara 50° edi: tik turib 1.5 m oldidagi polga qarash ~43°, ofis qayta skanida
(2026-12-11) pol qadami hech tugamadi va bitta ham pol/ship kadri yuborilmadi. Dart'da ular devorga
moslanmaydi (`pickSurfaceFrames`) va `surface_frames` + `surfaces` (`["floor","ceiling"]`) bo'lib
yuboriladi.

**Skaner matnlari tili:** tugmalar, maslahat qatori va yo'l ko'rsatuvchi karta ilova tilida keladi
(`RoomScanLabels`, Dart `labels`). RoomPlan'ning o'z `RoomCaptureView` i esa maslahatlarini («Move closer
to the wall»…) iPhone tizim tilida chizadi va buni o'zgartirish yoki o'chirish API'si yo'q; ruscha iPhone
va o'zbekcha ilovada ikkala til aralashib chiqdi (2026-12-11). Shuning uchun skanerlar Apple matnini
yashiradi (`AppleCoachingText`: capture view ichidagi har `UILabel` va nomida coaching/instruction bor
ko'rinishlar, har 0.5 s va har yangi ko'rsatmada) — o'sha ko'rsatmani bizning pastki qatorimiz ilova
tilida aytadi. Bu Apple'ning yopiq ko'rinishlariga tayanadi (best effort).

**Televizorga o'xshash deraza (2026-12-11):** RoomPlan televizorlarni ham deraza deb beradi.
LiDAR derazasi ekranga o'xshasa (`mayBeScreen`: eni bo'yidan 1.5–2.3 marta katta, bo'yi ≤ 1.4 m,
tagi poldan 0.6–2.2 m) ko'rish sahifasi uni boshidanoq rejadan chiqarib qo'yadi (`setAsideScreens`,
bitta xona va kvartira ko'rishida): ro'yxatda kulrang, ustidan chizilgan, «Bu deraza» tugmasi bilan
(`keepScreenAsWindow`). Chiqarilgani reja o'zgarishi hisoblanadi va yuklashdan keyin PATCH bilan
yoziladi (server RoomPlan JSON'idan uni yana deraza qilib oladi). Faqat belgilash yetmadi: ofis qayta
skanida ikkala TV ham deraza bo'lib saqlandi.

**«Skan natijasi» sahifasi (qayta dizayn, 2026-12-11):** tepada reja kartasi (maydon m², devor/eshik/
deraza soni, reja, «devorni bosing» maslahati), keyin eshik va derazalar («+ Qo'shish» sarlavha
yonida), xona turi va shift balandligi — bir qatorli kichik chiplar (`RoomTypePicker(compact: true)`,
`ScanCeilingPicker`: skan o'lchagan balandlik birinchi va tanlangan), devorlar 4 ustunli to'r
(`ScanWallLengths`, 0.8 m dan qisqalari xira). Pastda doim ko'rinadigan «Qayta skanerlash» va
«Davom etish». «Smetani ko'rish» olib tashlandi: smeta 3D Studiyada.

**Xona turi majburiy (2026-12-12):** RoomPlan faqat yotoqxona, oshxona, mehmonxona, hammom va ovqat xonasini
taniydi; kompyuter sinfi `unidentified` bo'lib, xona turisiz saqlangan edi. Endi skan turi aniqlanmasa (yoki
ARCore o'lchovida), «Qanday xona?» kartasi rejadan ham tepada chiqadi («Skaner xona turini aniqlay olmadi…»),
tur tanlanmaguncha «Davom etish» saqlamaydi — karta qizaradi va ko'rinadigan joyga suriladi. RoomPlan bilgan tur
oldindan tanlanadi va pastdagi oddiy chip qatorida turadi. Turlar (`kRoomTypes`, backend `ROOM_TYPES` bilan bir
tartibda): eski yettitasi + `dahliz` (Dahliz/Прихожая/Hallway), `ofis` (Ofis/Офис/Office), `sinf` (O'quv
xonasi/Учебный класс/Classroom). Yangilarida santexnika bosqichlari yo'q (8 bosqich).

**Ko'p xonali skaner** (`multiRoom == true` bo'lsa, skaner ekrani "Bitta xona" / "Bir nechta xona" tanlovini ko'rsatadi, aks holda tanlov yo'q):
1. Bitta ARSession ichida xonalar ketma-ket skanerlanadi ("Keyingi xona", "Tugatish"), shuning uchun hammasi bitta dunyo koordinatasida. Oxirida `StructureBuilder` ularni birga tozalaydi; xato bersa, olingan xonalar o'zi ishlatiladi. Ilova fonga o'tsa, tugagan xonalar saqlanadi (`partial`).
2. Har bir xona odatdagidek o'giriladi; `RoomScanDraft.worldOrigin` xonaning dunyodagi o'rnini saqlaydi, `flatLayoutPositions` (`features/room_scan/flat_layout.dart`) undan `state.layoutPos` ni (xona markazi, metr) hisoblaydi — web studiya xonalarni shu bo'yicha joylaydi.
3. Natija `PendingScanStore.saveFlat` ga saqlanadi va `/scanning/roomplan/review-flat` (`FlatScanReviewPage`) ochiladi: xonalar rejada, har biriga nom. Har xona ostida «Eshik va derazalar: N» — xona rejasi va eshik/derazalari pastdan chiqadigan varaqda tahrirlanadi; tahrir yuklashdan keyin xuddi bitta xonadagidek qaytarib yoziladi.
4. `handoffScannedFlat` (`services/flat_scan_handoff.dart`) hamma xonani bitta kvartirada yaratadi va `layoutPos` ni yozadi; skanerlar bitta `scan_group` bilan yuklanadi (backend ularni bir-birining nusxasi deb o'chirmaydi); studiya butun kvartira bilan ochiladi (`/studio/{birinchi id}`, `focus` siz).

**Android (ARCore):** `andoza/roomscan` u yerda yo'q, uning o'rnida `andoza/arscan`
kanali (`arscan/ArScanChannel.kt` → `ArScanActivity`) ishlaydi. Qadamlar: pol topiladi →
devor bilan pol tutashgan joyga bazaviy nuqta → balandlik yuqoriga tortiladi (yoki
2.5–3.0 m chiplaridan biri) → burchaklar qo'shiladi, har birida yarim shaffof 3D devor
o'sadi → "Xonani yopish" yoki birinchi burchakka yaqinlashish → perimetr, maydon, hajm →
ixtiyoriy "Eshik/deraza qo'shish" (nuqta qo'yib cho'zish, `OpeningCapture`): eshikning
birinchi nuqtasi polda, devor tagida (nishon ≤ 30 sm ichida devorga yopishadi), derazaniki
devorda (kamera nuri devor tekisligiga, `WallRay`); so'ng qarama-qarshi burchak telefon
ortidan devor tekisligida cho'ziladi, eni/bo'yi sm'da ko'rinadi, "Tasdiqlash" o'lchamni
qotiradi. Eshikdan keyin tur (o'tish joyi / bir tabaqali / ikki tabaqali / surma / ikki
tabaqali surma) va ochilish tomoni so'raladi — pastdan chiqadigan rasmli kartochkalar
(`DoorPickerSheet`; rasm — xona ichidan eshikka qaragandagi old ko'rinish, yengil
perspektivada: xonaga ochiladigan tabaqa ko'ruvchiga chiqadi, tashqariga ochiladigani
eshik o'rni ichida ko'rinadi, ochilish yo'li polda punktir; `DoorPicture` geometriyasi
`DoorPictureView`da Canvas bilan chiziladi, ranglar `DoorPalette` — telefonning yorug'/tungi
mavzusiga qarab; matnlar Flutter'dan `arScan*` kalitlari bilan keladi); ilgak tomoni kamera joyidan devorning boshi/oxiriga aylantiriladi.
Kotlin testlari (`android/app/src/test`, Robolectric) CI'da ishlamaydi:
`cd android && ./gradlew :app:testDebugUnitTest`; picker skrinshotlari
`build/door-picker-screenshots/` ga tushadi. ↶ avval eshik/derazalarni, keyin xonani qaytaradi.
Nishon cheksiz pol tekisligiga tushadi (`FloorRay`), shuning uchun devor yonida va
mebel ortida ham ishlaydi. Mantiq ARCore'siz bo'laklarda va JVM testlari bilan:
`ScanFlow` (qadamlar), `FloorPlanCapture` (burchaklar, balandlik, yakun), `FloorRay`,
`WallGeometry` (proyeksiya va near-plane kesish), `WallRay`; `ArOverlayView` faqat chizadi.
Natija (`corners`, `height`, `openings: [{type, edge, t0, t1, bottom, top, doorKind?,
hinge?, swing?}]`, …)
`features/ar_scan/arcore_plan.dart` da tozalanadi (eshik/derazalar to'g'rilangan devorga
joylanadi, o'lchangan tokcha va balandlik saqlanadi) va odatdagi review sahifasiga
boradi, u yerda ularni tahrirlash mumkin (`ScanOpeningsEditor`). ARCore xonasi
to'rtburchak bo'lsa ham polygon sifatida saqlanadi (`persistsAsPolygon`), eshik tafsilotlari
`door_kind`/`hinge`/`swing` bo'lib ketadi (backend hozircha e'tiborsiz qoldiradi; spec:
`docs/superpowers/specs/2026-12-09-android-opening-stretch-design.md`). ARCore yo'q qurilmada foto rejimi yoki xonani
chizish taklif qilinadi.

**Eski kod:** `com.tamir_uy/lidar` kanali (`LidarMethodChannel.swift`, Android
ARCore `DepthScanActivity.kt`) va uning Dart qismi (`services/lidar_service.dart`,
`providers/lidar_provider.dart`) hech qaysi ekrandan chaqirilmaydi.

## Tillar va tema

- **Tillar:** o'zbek (standart), rus va ingliz, har birida 870 ta kalit.
  - Tanlov `SharedPreferences` dagi `app_locale` kalitida saqlanadi.
  - Til sozlamalar ekranida o'zgartiriladi.
  - Batafsil: [../LOCALIZATION.md](../LOCALIZATION.md).
- **Tema:** `config/design_tokens.dart`.
  - Asosiy ko'k `#2850D0`, urg'u to'q sariq `#F97316`.
  - Inter shrifti, 4–48 px oraliqlar.
  - Faqat yorug' tema.
