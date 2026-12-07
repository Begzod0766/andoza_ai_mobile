# Rol rejimlari: sotuvchi va usta uchun o'z menyusi — dizayn

Sana: 2026-12-06. Egasi bilan suhbatda kelishildi (asosiy sessiya).

## Nima uchun

Pastki menyu hozir hamma uchun bir xil: Uy · Do'kon · [+] · Ustalar · Profil.

- **Sotuvchi:** sotuvchi rejimida faqat Uy (sotuvchi paneli) va «+» (mahsulot qo'shish) o'zgaradi. «Do'kon» (boshqa do'konlar katalogi) va «Ustalar» unga keraksiz. Egasining so'zi: «keraksiz, o'rniga buyurtma va murojaatlar qo'y». Buyurtma va murojaatlar ekranlari hozir Profil → Biznes ichida yashirin.
- **Usta:** o'z rejimi umuman yo'q. Usta oddiy xaridor ilovasini ko'radi, so'rovlari va portfoliosi Profil → Biznes ichida.

Maqsad: har bir rol ilovani ochganda o'z kundalik ishini (buyurtma, murojaat, so'rov) bir bosishda ko'rsin.

## Maqsadlar

1. Sotuvchi rejimidagi menyu: **Uy · Buyurtmalar · [+] · Murojaatlar · Profil**.
2. Yangi usta rejimidagi menyu: **Uy · Do'kon · [+] · Murojaatlar · Profil**.
   - Do'kon qoladi: usta mijozga material tanlab beradi (egasi tasdiqlagan).
3. Usta rejimidagi Uy — yangi **usta paneli**.
4. «+» rejimga qarab ishlaydi:
   - xaridor: yangi loyiha (o'zgarmaydi);
   - sotuvchi: mahsulot qo'shish (o'zgarmaydi);
   - usta: portfolioga ish qo'shish.
5. Buyurtmalar va Murojaatlar belgilarida yangilari soni (qizil raqam).
6. Profil'dagi rejim almashtirgich hamma rollarda ishlaydi.

## Maqsad emas

- Oddiy foydalanuvchining (xaridor) menyusi va ekranlari o'zgarmaydi.
- Backend o'zgarmaydi: kerakli hamma endpoint bor.
- Sotuvchi paneli ichini qayta chizish bu ishga kirmaydi. Uni alohida sessiya qilyapti: `local_c0390c5d`, «Mening do'konim» UI tozalash.
- Push-bildirishnomalar va real vaqtdagi hisoblagichlar yo'q.

## Bo'lmasligi kerak (anti-goal)

- Rejim almashganda foydalanuvchi bo'sh yoki xato ekranga tushib qolishi.
- Ikki rolli odam (do'koni ham, usta profili ham bor) o'z ishining biriga yeta olmay qolishi.
- Rollar hali yuklanmagan paytda menyuning sakrab o'zgarishi. Hozirgidek: rollar kelguncha xaridor menyusi turadi.
- Mavjud yo'naltirishlarning (`/business/...` deep link'lari, ekskursiya — home tour) buzilishi.

## Hozirgi holat (kod)

- Rejim: `lib/features/seller_mode/seller_mode.dart`.
  - `sellerModeProvider` (bool) = `roles.isShopOwner && !buyerModePreferred`.
  - Xaridor rejimini tanlash qurilmada saqlanadi: `shared_preferences`, kalit `app_mode.buyer_preferred`.
- Menyu: `lib/screens/app_shell.dart`.
  - `_ShellNavBar._routes = ['/', '/shop/s1', null, '/masters/u1', '/profile']`.
  - `AppShell.tabIndexFor(location)` joriy route'dan slot raqamini topadi.
  - «+» `sellerMode`ga qarab `showAddProductTypeSheet` yoki `showNewProjectSheet` ochadi.
- Uy: `lib/screens/home/home_route.dart` — `SellerPanelScreen` yoki `HomeWithProjectsScreen`.
- Profil almashtirgichi: `lib/screens/profile/e4_profile_settings_screen.dart`.
- Ekranlar `ShellRoute` ichida (`lib/config/router.dart`):
  - `/business/orders` → `ShopOrdersScreen`;
  - `/business/inquiries` → `ShopInquiriesScreen`;
  - `/business/leads` → `UstaLeadsScreen`;
  - `/business/portfolio` → `UstaPortfolioScreen`.
- Rollar: `AccountRoles`, `lib/models/business_profile.dart`.
  - `isShopOwner`, `isUsta`, `storeStatus`, `ustaStatus`.
- Usta API: `/usta/profile`, `/usta/leads`, `/usta/portfolio` (`BusinessRepository`).
- Holatlar:
  - `LeadStatus.fresh` (`'new'`) — usta so'rovlari va do'kon murojaatlari uchun umumiy;
  - `SellerOrderStage.accepted` — buyurtmaning birinchi bosqichi.
- Testlar: `test/widget/seller_mode_test.dart`.

## Ko'rib chiqilgan yondashuvlar

**A — bitta rejim tushunchasi (TANLANDI).**
- `sellerModeProvider` (bool) o'rniga `appModeProvider` keladi, qiymati `AppMode` enum: `buyer`, `seller`, `usta`.
- Har bir rejimning menyusi (slotlar, route'lar, «+» harakati, Uy ekrani) bitta konfiguratsiyada yoziladi.
- Afzalligi: ikki rolli odam toza hal bo'ladi, menyu kodi bitta joyda, yangi rol qo'shish oson.
- Kamchiligi: hozirgi sotuvchi rejimi kodini qayta yozish kerak.

**B — usta uchun alohida bool bayroq.**
- Rad etildi: ikki rolli odamda chalkash holatlar paydo bo'ladi, menyuda `if`lar ko'payadi.

**Menyu varianti (sotuvchi uchun).**
- Egasi **A** ni tanladi: Buyurtmalar va Murojaatlar — alohida slotlar.
- **B** rad etildi: unda bitta «Kiruvchi» ichida ikki tab va alohida «Mahsulotlar» sloti bo'lardi; buyurtma yoki murojaatga yetish ikki bosish bo'lib qolardi.

## Dizayn

### Rejim

```dart
enum AppMode { buyer, seller, usta }
```

`appModeProvider` qoidalari:

| Rollar | Standart rejim | Profil'da tanlash mumkin |
|---|---|---|
| Rol yo'q / rollar hali kelmagan | buyer | — (almashtirgich ko'rinmaydi) |
| Faqat do'kon | seller | seller, buyer |
| Faqat usta | usta (mavjud ustalar ham avtomatik o'tadi, bir martalik eslatma bilan) | usta, buyer |
| Do'kon + usta | seller (*bizning tanlov*) | seller, usta, buyer |

- Tanlangan rejim qurilmada saqlanadi (`shared_preferences`).
- Yangi kalit: `app_mode.preferred`, qiymati `buyer`, `seller` yoki `usta`.
- Eski `app_mode.buyer_preferred = true` bir marta `buyer` deb o'qiladi va o'chiriladi (migratsiya).
- Saqlangan rejim foydalanuvchining rollariga mos kelmasa (masalan, usta roli olib tashlangan), standart rejim ishlatiladi.
- Moderatsiya holati (tekshiruvda, rad etilgan) rejimga ta'sir qilmaydi. Hozirgi sotuvchi rejimi ham shunday ishlaydi.
  - Sabab: tekshiruvdagi usta ham o'z panelini ko'rib, holatini kuzatishi kerak.

### Menyu konfiguratsiyasi

| Slot | buyer | seller | usta |
|---|---|---|---|
| 0 | Uy `/` | Uy `/` | Uy `/` |
| 1 | Do'kon `/shop/s1` | Buyurtmalar `/business/orders` | Do'kon `/shop/s1` |
| 2 | [+] yangi loyiha | [+] mahsulot qo'shish | [+] portfolioga ish |
| 3 | Ustalar `/masters/u1` | Murojaatlar `/business/inquiries` | Murojaatlar `/business/leads` |
| 4 | Profil `/profile` | Profil | Profil |

- `tabIndexFor` rejimni hisobga oladi.
  - Masalan, seller rejimida `/business/orders` → 1, `/business/inquiries` → 3.
  - Boshqa rejimda bu route'lar menyu sloti emas (`null`).
- Bu route'lar `ShellRoute` ichida qoladi. `parentNavigatorKey` qo'shilmaydi: menyu ko'rinib turishi kerak.
- Profil → Biznes ichidagi mavjud havolalar ishlayveradi.
  - Seller rejimida ular ochganda menyuda tegishli slot belgilangan bo'ladi.
- Ikonkalar: Buyurtmalar `receipt_long`; Murojaatlar `chat_bubble_outline` / `chat_bubble`.
- Ekskursiya (home tour) kalitlari faqat buyer rejimida beriladi (`shop`, `newProject`, `masters`). Boshqa rejimlarda ekskursiya bu slotlarga ishora qilmaydi.

### «+» harakati

- **buyer:** `showNewProjectSheet` — o'zgarmaydi.
- **seller:** `showAddProductTypeSheet` — o'zgarmaydi.
- **usta:** portfolioga yangi ish qo'shish oqimi. `UstaPortfolioScreen`dagi mavjud «qo'shish» harakati qayta ishlatiladi.
  - Agar u ekran ichidagi dialog yoki bottom sheet bo'lsa, uni alohida funksiyaga chiqarib, shell'dan chaqiriladi.

### Usta paneli (usta rejimidagi Uy)

Yangi `UstaPanelScreen` (`lib/screens/home/usta_panel_screen.dart`). Tepadan pastga:

1. **Sarlavha:** usta nomi va moderatsiya holati belgisi (Tasdiqlangan / Tekshiruvda / Rad etilgan). Rad etilganda «Tuzatib qayta yuborish» → `/business/usta/edit`.
2. **Statistika (bir qator, 3 ta karta, bo'yi bir xil, har biri bosiladi):**
   - «Yangi» — `LeadStatus.fresh` so'rovlar soni → `/business/leads`;
   - «Jami so'rov» — barcha so'rovlar → `/business/leads`;
   - «Portfolio» — ishlar soni → `/business/portfolio`.
3. **Oxirgi so'rovlar:** 3 tagacha; har birida mijoz va qisqa matn. Bosilganda `/business/leads` ochiladi — alohida tafsilot ekrani yo'q va yaratilmaydi (*bizning tanlov*). Bo'lmasa: «Hali so'rov yo'q» va qisqa maslahat.
4. **Portfolio:** gorizontal ro'yxat (3–5 ta rasm) va «Ish qo'shish» tugmasi. Bo'sh bo'lsa, katta bo'sh holat: «Ishlaringiz rasmini qo'shing — mijozlar shunga qarab tanlaydi».
5. **Mening loyihalarim** (egasi tanladi): ustaning Studio loyihalari ixcham ro'yxatda (oxirgi 3 tasi + «Hammasini ko'rish») va «Yangi loyiha» tugmasi (`showNewProjectSheet`). Loyiha bosilganda odatdagidek Studio ochiladi. Usta mijozga xonani Studio'da loyihalab berishi uchun; «+» baribir portfolioga ish qo'shishda qoladi.
   - «Hammasini ko'rish» uchun mavjud loyihalar ro'yxati ekrani/widget'i qayta ishlatiladi (quruvchi tanlaydi).
6. **Bir martalik eslatma** (egasi tanladi): usta rejimiga birinchi marta tushganda panel tepasida yopiladigan karta: «Endi bu sizning usta panelingiz. Loyihalaringiz pastda, to'liq xaridor ilovasi — Profil → Xaridor rejimi». Yopilgani qurilmada saqlanadi (`shared_preferences`, masalan `app_mode.usta_intro_seen`).

- Ma'lumot `myUstaProvider` va lead'lar hamda portfolio provider'laridan keladi. Mavjudlari bo'lsa qayta ishlatiladi, bo'lmasa yangisi `BusinessRepository` ustiga quriladi.
- Pastki qismdagi bo'sh joy nav bar ostida qolmaydi: CLAUDE.md qoidasi, `extendBody` yo'q.
- Sarlavha yoki karta takrorlanmaydi: sotuvchi panelidagi xatolarni takrorlamaslik.

### Belgilardagi raqamlar

- **Buyurtmalar:** `SellerOrderStage.accepted` holatidagi buyurtmalar soni.
- **Murojaatlar (seller):** `LeadStatus.fresh` holatidagi do'kon murojaatlari.
- **Murojaatlar (usta):** `LeadStatus.fresh` holatidagi usta so'rovlari.

Qoidalar:
- 0 bo'lsa belgi ko'rinmaydi; 9 dan ko'p bo'lsa «9+».
- Raqamlar shell ochilganda va ilova oldingi planga qaytganda yangilanadi.
  - Tegishli ekran ochilib yopilganda ham yangilanadi (provider invalidate).
- `MagicNavItem`ga ixtiyoriy `badgeCount` qo'shiladi. Semantik yorliqda ham aytiladi, masalan «Murojaatlar, 3 ta yangi».

### Profil almashtirgichi

- `e4_profile_settings_screen.dart`dagi bitta tugma o'rniga: rollar bo'yicha mavjud rejimlar ro'yxati, joriysi belgilangan.
  - Faqat bitta biznes roli bo'lsa, hozirgidek bitta tugma: «Xaridor rejimiga o'tish» / «… rejimiga qaytish».
- Rejim almashganda ilova `/` (Uy) ga o'tadi. Shunda yangi menyuda yo'q slotda qolib ketilmaydi.

### Matnlar

Yangi kalitlar uchala `.arb`da (`uz` — `@key` tavsifi bilan, `ru`, `en`):
- menyu yorliqlari: Buyurtmalar, Murojaatlar, Ish qo'shish;
- rejim nomlari: usta rejimi, «Usta rejimiga o'tish/qaytish»;
- usta paneli matnlari va bo'sh holatlar;
- belgi semantikasi.

## Testlar (TDD)

- `appModeProvider`:
  - har bir rol kombinatsiyasi va saqlangan qiymat;
  - noto'g'ri saqlangan qiymat;
  - eski kalit migratsiyasi.
  - `seller_mode_test.dart` shunga moslashtiriladi.
- `tabIndexFor` har bir rejim uchun.
- Shell widget testi: har bir rejimda 5 ta yorliq to'g'ri; «+» to'g'ri oqimni ochadi; belgi raqami ko'rinadi yoki yashirin.
- `UstaPanelScreen`: holat belgisi, statistika navigatsiyasi, bo'sh holatlar.
- Profil almashtirgichi: ikki rolli foydalanuvchida uchta rejim.
- `flutter analyze` va `flutter test` toza.
- Simulator'da sotuvchi rejimi skrinshotlari (egasining akkaunti; chiqmang, oxirida sotuvchi rejimida qoldiring).
  - Usta rejimi faqat widget testlarda tekshiriladi, agar sinov usta akkaunti bo'lmasa.

## Cheklovlar

- CLAUDE.md qoidalari: matnlar faqat `AppLocalizations` orqali; root navigator qoidasi; `AppShell`da `extendBody` yo'q.
- `pubspec` versiyasini o'zgartirmang: reliz to'xtatilgan, versiya alohida ko'tariladi.
- Sotuvchi paneli fayllari (`seller_panel_screen.dart`, `seller_home_block.dart`) `local_c0390c5d` sessiyasida o'zgaryapti.
  - Bu ish ularga tegmasligi kerak, yoki o'sha PR merge bo'lgandan keyin boshlanadi.

### Tabga aylangan ekranlar (*bizning tanlov*)

- `ShopOrdersScreen`, `ShopInquiriesScreen`, `UstaLeadsScreen` joriy rejimda menyu sloti bo'lsa (`tabIndexFor` != null), AppBar'da orqaga strelka ko'rsatilmaydi. Boshqa holatda (masalan, Profil → Biznes'dan ochilganda) strelka qoladi.
- Seller panelidagi `context.push('/business/orders' | '/business/inquiries')` chaqiruvlari `context.go(...)` ga almashtiriladi, toki tab ichida stek hosil bo'lmasin.

### Ish tartibi

- Bu ish `local_c0390c5d` sessiyasining PR'i («Mening do'konim» UI) merge bo'lgandan keyin, yangi `main` ustidan boshlanadi. Shunda seller paneli fayllaridagi `push`→`go` o'zgarishi to'qnashmaydi.

### Kichik qarorlar (*bizning tanlov*)

- Seller Murojaatlar belgisi uchun mavjud `myStatsProvider` → `SellerStats.inquiriesNew` ishlatiladi.
- Rejim tanlovi qurilma bo'yicha saqlanadi (akkaunt bo'yicha emas) va har gal rollar bilan tekshiriladi.
- Portfolio qo'shish oqimi (kamera/galereya → izoh → yuklash) `UstaPortfolioScreen`dan umumiy funksiyaga chiqariladi va shell «+»dan ham chaqiriladi.

## Quruvchiga qoldirilgan

- Provider va konfiguratsiya qaysi faylda turishi. Taklif: `lib/features/app_mode/`, eski `seller_mode` o'rniga.
- Portfolio «qo'shish» oqimini qanday ajratib olish.
- Belgilardagi raqamlarni qaysi provider'lardan olish (mavjud ro'yxat provider'lari yoki yengil hisoblagich).
