# Sotuvchi formalari uchun umumiy asos va ishlatilmaydigan kodni o'chirish

Sana: 2026-12-27. Asos: `main` 92462bd (1.0.13+47).

## Nima uchun

Sotuvchining 8 ta «mahsulot qo'shish» formasi (jami 4 200 qator) yarmigacha bir xil kod.
Dekabrdagi 7 ta umumiy tuzatishning (masalan `eb704c4`, `6abb926`, `da01964`) har biri 7–8 ta
faylda alohida qilingan. Maqsad: umumiy tuzatish bitta joyda qilinsin.

## Maqsadlar

- Formalarning bir xil qismi bitta joyda turadi, har bir formada faqat o'z maydonlari qoladi.
- Ishlatilmaydigan kod va tarjimalar o'chiriladi.

## Maqsad emas

- Ko'rinish, matn, tekshiruv qoidalari va serverga boradigan so'rovlar o'zgarmaydi.
- Oboy (`add_wallpaper_screen.dart`) va 3D model (`add_product_screen.dart`) formalariga tegilmaydi.
- `SellerMaterialRepository` metodlari, router va backend o'zgarmaydi.
- Yangi versiya yoki do'konga reliz bu ishga kirmaydi.

## Yondashuvlar

| Usul | Mazmuni | Kamchiligi |
|---|---|---|
| **A. Umumiy asos (egasi tanladi)** | Umumiy holat va mantiq mixin'da, umumiy sahifa va vidjetlar alohida; formalar o'z maydonlarini beradi | 8 ta fayl qoladi |
| B. Bitta deklarativ forma | Maydonlar ro'yxat bilan beriladi | Bo'yoq va kafel uchun ko'p istisno, xato 8 tasini birdan buzadi |
| C. Faqat vidjetlar | Mantiq har formada qoladi | Takrorlangan tuzatishlarning bir qismi qolaveradi |

## 1-qism: ishlatilmaydigan kod (alohida PR)

`main.dart` dan import orqali yetib bo'lmaydigan 13 fayl (1 570 qator):

- `features/seller_mode/seller_mode.dart`
- `providers/`: `design_persistence_provider`, `measurement_provider`, `wallpaper_provider`
- `repositories/`: `decoration_repository`, `electrical_repository`, `wallpaper_repository`
- `utils/catalog_rail.dart`
- `widgets/common/`: `device_rail`, `drag_drop_target`, `material_rail`
- `widgets/room/room_canvas.dart`, `widgets/room_3d_rail.dart`

Testlar: `room_canvas_test.dart` va `catalog_rail_test.dart` o'chiriladi. `seller_mode_test.dart`
ishlayotgan ekranlarni tekshiradi, shuning uchun qoladi va `appModeProvider` ga o'tkaziladi.

Kodda uchramaydigan 114 ta tarjima kaliti uchala `.arb` dan `@` izohi bilan o'chiriladi, keyin
`flutter gen-l10n`. Ulardan ikkitasi (`newProjectWizardTitle`, `sellerHomeTitle`) testlarda bor:
test shu matn ekranda YO'Qligini tekshirsa, kutilgan matn testga yoziladi.

## 2-qism: umumiy asos (ikkinchi PR)

Yangi papka: `lib/screens/business/material_form/`.

**`material_form_state.dart`** — `mixin MaterialFormState<W extends ConsumerStatefulWidget> on ConsumerState<W>`:
- holat: nom, narx, brend va rang maydonlari; rasm; `submitted`, `busy`, `saved`, `error`;
- 8 tasida bir xil mantiq: rasm tanlash va olib tashlash, narx qiymati, narx chegarasi
  (1 000–20 000 000), brend, rang kodi (`#RRGGBB`), «qayta tekshiruv» oynasi;
- yuborish tartibi: tekshirish → kerak bo'lsa tasdiq → so'rov → ro'yxatni yangilash → xabar → yopish,
  xato bo'lsa server matni.

Forma beradigan qismlar: tahrirlanayotgan mahsulot, qo'shimcha maydonlar, `formValid`,
`reviewedChanged`, `hasExtraInput` va `save(photo)` (qaysi repository metodi chaqirilishi).

**`material_form_scaffold.dart`** — sahifa: sarlavha, saqlanmagan o'zgarishlar himoyasi, holat
izohi, rasm va kamera/galereya tugmalari, formaning o'z maydonlari, xato qatori, saqlash tugmasi.

**`material_form_fields.dart`** — kichik vidjetlar: yozuv, izoh, xato qatori, tanlov tugmalari,
rang tugmalari, eslatma, rasm ko'rinishi (`BoxFit` parametr: kafel va bo'yoqda `cover`, boshqalarda `contain`).

`FinishImagePicker` turi ham shu papkaga ko'chadi.

Saqlanadigan farqlar:
- kafel/parketda brend va rang maydonlari yo'q;
- kafel/parket va eshik/derazada rasm majburiy, qolganlarida ixtiyoriy;
- bo'yoqda rang majburiy va qayta tekshiruvga tushadi, qolganlarida ixtiyoriy;
- vidjet kalitlari (`plumbName`, `elecVariant…`), fayl nomlari va maydonlar tartibi.

Tartib: asos santexnika formasi bilan birga yoziladi, keyin elektr, qurilish materiallari, shift,
plintus/radiator, eshik/deraza, bo'yoq, kafel/parket. Har bir forma alohida commit.

## Tekshiruv

- Formalarning mavjud 71 ta testi o'zgartirilmasdan har commitda o'tadi.
- Asos uchun yangi testlar: narx va rang tekshiruvi, tasdiqlangan mahsulotda qayta tekshiruv
  oynasi, rasm tanlash xatosi, server xatosi, saqlanmagan o'zgarish.
- Har PR'da `flutter analyze` va to'liq `flutter test`.
- Ko'chirishdan oldin va keyin 8 ta formaning skrinshoti solishtiriladi.

## Quruvchiga qoladi

Ichki nomlar, vidjetlarning aniq parametrlari, mayda bo'linish. Merge faqat egasining so'zi bilan.
