# Build, imzolash va reliz

Ilovani lokal ishga tushirish, sozlash, Android va iOS build'larini olish va
do'konlarga chiqarish. Batafsil: [mobile/IOS_BUILD.md](mobile/IOS_BUILD.md) (iOS, TestFlight)
va [RELEASE_SIGNING.md](RELEASE_SIGNING.md) (Android kalit).

## Talablar

- Flutter **3.47.5** stable (CI shu versiyani ishlatadi), Dart `^3.13.0`.
- Android: Java 17, Android SDK (minSdk 24).
- iOS: macOS va Xcode, minimal iOS **15.0**. Ilova faqat iPhone uchun (iPad yo'q). LiDAR skaner iOS 16+ va LiDAR'li iPhone'da ishlaydi.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # freezed/json modellar
flutter gen-l10n                                            # tarjimalar (pub get ham qiladi)
```

## Sozlamalar (`--dart-define`)

Hammasi `lib/config/app_config.dart` da. Flavor'lar yo'q: muhit faqat shu qiymatlar bilan almashadi.

| Nom | Standart | Vazifasi |
|---|---|---|
| `API_URL` | `http://10.0.2.2:8000/api/v1` | Backend API |
| `API_BASE_URL` | `http://10.0.2.2:8000` | Backend origin (media fayllar) |
| `STUDIO_BASE_URL` | `http://10.0.2.2:5173` | WebView'da ochiladigan veb-studiya |
| `SMS_LOGIN_ENABLED` | `false` | SMS kod bilan kirish. O'chiq bo'lsa, login va parol |
| `SUPPORT_URL` | `https://t.me/begzod_jumaniyozov` | «Parolni unutdingizmi?» varag'idagi «Yordamga yozish» manzili (`https://t.me/...` yoki `mailto:`), egasi bergan yordam Telegram'i. `--dart-define=SUPPORT_URL=` (bo'sh) berilsa, tugma ko'rinmaydi |
| `LIDAR_ENABLED` | `true` | LiDAR skaner |
| `DEBUG_LOGGING` | `true` | Debug log (so'rov tanalari baribir yozilmaydi) |

`10.0.2.2` — Android emulyatoridan kompyuterning `localhost` iga murojaat.
Haqiqiy qurilma yoki production uchun:

```bash
flutter run \
  --dart-define=API_URL=https://andozaai.uz/api/v1 \
  --dart-define=API_BASE_URL=https://andozaai.uz \
  --dart-define=STUDIO_BASE_URL=https://andozaai.uz
```

Android HTTP (shifrlanmagan) ulanishni faqat `10.0.2.2`, `localhost`, `127.0.0.1`
va ikkita lokal tarmoq manzili uchun ruxsat beradi
(`android/app/src/main/res/xml/network_security_config.xml`). iOS'da ATS istisnolari
yo'q. Shuning uchun haqiqiy qurilmada server manzili **HTTPS** bo'lishi kerak.

## Identifikatorlar

| | Android | iOS |
|---|---|---|
| Ilova ID | `andozaai.com` (`applicationId`) | `uz.andozaai.app` (bundle id) |
| Kod paketi | `com.tamir_uy.tamir_uy_mobile_flutter` (namespace) | — |
| Nomi | Andoza AI | Andoza AI |
| Minimal versiya | Android 7.0 (SDK 24) | iOS 15.0 |
| Imzolash | `android/key.properties` (yo'q bo'lsa debug kalit) | Apple team `L797T8GBY4`; lokal IPA `scripts/build_ios_ipa.sh`, CI'da qo'lda imzolash (`ios/ExportOptions.plist`) |

Android'da `andozaai://` deep link'lari yoqilgan. Impeller o'chirilgan:
emulyatorlarda u ilovani yiqitardi.

**Android Google Sign-In va imzo kalitlari.** Credential Manager ilova imzosining
SHA-1'ini Google Cloud (`andoza-ai`) dagi Android OAuth client'lar bilan solishtiradi;
mos client bo'lmasa `DEVELOPER_ERROR` (10) bo'ladi. Play App Signing yoqilgan, shuning
uchun har bir kalitga alohida Android client (paket `andozaai.com`) kerak:

| Client | SHA-1 | Qachon ishlatiladi |
|---|---|---|
| Android Play signing | `63:74:88:87:…:EF:CB` | Play'dan o'rnatilgan ilova (joriy kalit) |
| Android Play signing (old) | `2E:78:CD:7E:…:63:5A` | Play, kalit almashtirilishidan oldingi kalit |
| Android upload | `FF:82:19:77:…:84:72` | lokal yasalgan release APK/AAB |

Play'da kalit yana almashtirilsa, yangi SHA-1 uchun client qo'shing (Play Console →
App integrity → App signing) va Firebase'dagi barmoq izlarini yangilang.

**iOS Share Extension** (`ios/ShareExtension`, "Share → Andoza AI"):
- Ilova ichidagi ikkinchi target. Bundle id: `uz.andozaai.app.ShareExtension`, team va avtomatik imzolash Runner bilan bir xil.
- Versiyani `Generated.xcconfig` dan oladi, shuning uchun u har doim ilova versiyasiga teng bo'ladi.
- App Group kerak emas: ulashilgan matn ilovaga `andozaai-share://pin?text=…` URL'i orqali beriladi.
- Xcode'dan archive qilinganda (Automatic signing) extension'ning App ID va profili avtomatik yaratiladi.
- CI'da (`ios.yml`) qo'lda imzolanadi: extension'ning alohida App Store profili (`IOS_SHARE_PROFILE_BASE64`, `IOS_SHARE_PROFILE_NAME`) o'rnatiladi, `ExportOptions.plist`'da ikkinchi qator bor, `ios/ci/set_release_signing.py` esa faqat runner'dagi nusxada Release'ni `Apple Distribution` + profillarga o'tkazadi (lokal avtomatik imzolash o'zgarmaydi).

## iOS: IPA va App Store Connect'ga yuklash

`UPLOAD=1 ./scripts/build_ios_ipa.sh` uchta ishni bajaradi:
- IPA'ni yig'adi;
- uni Xcode'ning bulutdagi Distribution sertifikati bilan imzolaydi;
- App Store Connect'ga yuklaydi.

Imzolash va yuklash uchun **App Store Connect API kaliti** ishlatiladi. Xcode hisobi sessiyasi relizlar orasida yo'qolib qolardi (2026-11-19/21), shuning uchun kalit ma'qulroq. Kalitni bir marta, repo'dan tashqarida sozlaysiz:

1. App Store Connect → Users and Access → Integrations → Keys'da «App Manager» huquqli kalit yarating. `.p8` faylni yuklab oling. Uni faqat bir marta yuklab olish mumkin.
2. Faylni joylang: `mkdir -p ~/.appstoreconnect && mv AuthKey_<KEY_ID>.p8 ~/.appstoreconnect/ && chmod 600 ~/.appstoreconnect/AuthKey_<KEY_ID>.p8`.
3. `~/.appstoreconnect/andoza.env` fayliga yozing:
   ```
   ASC_KEY_ID=<Key ID>
   ASC_ISSUER_ID=<Issuer ID>
   ```

Skript kalitni topsa, «Signing and upload with the App Store Connect API key …» deb yozadi. Kalit topilmasa, avvalgidek Xcode hisobidan foydalanadi.

`.p8` imzolash materiali hisoblanadi:
- repo'ga commit qilinmaydi (`.gitignore` da `*.p8` bor);
- skript uni hech qayerga chiqarmaydi.

## Versiya

`pubspec.yaml` dagi `version: 1.0.0+N` qo'lda oshiriladi (`+N` — build raqami,
har reliz uchun oshadi). Commit odati: `chore: 1.0.0+N (<qisqa izoh>)`.
`AppConfig.appVersion` ishlatilmaydi. Sozlamalar ekrani versiyani `package_info_plus` dan oladi.

## CI (`.github/workflows/`)

| Workflow | Qachon | Nima qiladi |
|---|---|---|
| `ci.yml` | `main` ga push, har bir PR | `analyze-and-test` (`flutter analyze --no-fatal-infos`: xato va ogohlantirish CI ni yiqitadi; `flutter test`) va `build-android` (debug kalit bilan release APK; Gradle kesh) — parallel |
| `ios-check.yml` | Har bir PR; `main` ga push (iOS fayllari o'zgarsa, faqat keshni to'ldirish uchun) | `build-ios-nosign`: imzosiz simulator build. PR'da `lib/`, `ios/`, `pubspec.*`, workflow fayllari o'zgarmasa job **skipped** bo'ladi (bu muvaffaqiyat hisoblanadi). CocoaPods, DerivedData + Swift paketlari keshlanadi; kesh `main`dan barcha PR'larga o'tadi |
| `ios.yml` | `main` ga push (`lib/`, `ios/`, `pubspec.*` o'zgarsa), qo'lda | Imzolangan IPA va TestFlight'ga yuklash. Server manzillari `API_URL_PROD`, `API_BASE_URL_PROD`, `STUDIO_BASE_URL_PROD` secret'laridan |
| `release.yml` | `v*` tag, qo'lda | Imzolangan Android AAB (production manzillari bilan). Play'ga avtomatik yuklash hozircha o'chiq |

**Reliz yo'li (to'liq tekshiruv).** Kundalik PR'lar tez yo'ldan (kesh, iOS fayllari
o'zgarmasa iOS build skip) o'tadi. Reliz paytida hamma narsa eski usulda — path skip'siz va
keshsiz — ishlaydi: `v*` tag (`release.yml` ham shu tag'dan imzolangan AAB yasaydi) yoki
`full: true` bilan qo'lda ishga tushirish:

```bash
git checkout main && git pull
git tag v1.0.8 && git push origin v1.0.8          # ci.yml + ios-check.yml (to'liq) + release.yml
# yoki tag'siz:
gh workflow run ci.yml --ref main -f full=true
gh workflow run ios-check.yml --ref main -f full=true
```

Branch protection uchun majburiy (required) check nomlari: `analyze-and-test`,
`build-android`, `build-ios-nosign`. `ios-check.yml`'ga workflow darajasida PR uchun
`paths:` qo'shmang — ishga tushmagan workflow check'i hech qachon hisobot bermaydi va
merge'ni to'sib qo'yadi.

Kerakli secret'lar ro'yxati: iOS — [mobile/IOS_BUILD.md](mobile/IOS_BUILD.md), Android — [RELEASE_SIGNING.md](RELEASE_SIGNING.md).

## Testlar

```bash
flutter test
```

`test/` da 53 ta test fayli: `unit/`, `widget/`, `providers/`, `features/room_scan/`,
`geometry/`, `models/`. Yordamchilar: `test/support/localized_pump.dart` (tarjimalar bilan
widget chizish), `test/fixtures/`. Integratsiya testlari yo'q.
Modellar o'zgargan bo'lsa, avval `build_runner` ni ishga tushiring.
