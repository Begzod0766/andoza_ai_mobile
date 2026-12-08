# Rol rejimi: bir martalik eslatma va Uy'dagi almashtirgich — dizayn

Sana: 2026-12-08. Egasi tasdiqlagan (asosiy sessiya orqali), 1.0.6 (40) dan keyin.

## Muammo

1.0.6 da do'kon egasi ilovani yangilab, birdan sotuvchi menyusiga tushdi va
xaridor rejimiga qanday qaytishni bilmadi: almashtirgich faqat Profil'da edi.

## Yechim

1. **Rejim belgisi (chip) Uy tepasida.** `HomeRoute` hisobda 2+ rejim bo'lsa,
   ekran tepasida o'ng tomonda kichik chip chizadi: «Sotuvchi ▾» / «Usta ▾» /
   «Xaridor ▾». Bosilsa root navigator'da bottom sheet ochiladi (pastki menyu
   ustida), mavjud rejimlar ro'yxati, joriysi belgili. Tanlanganda
   `appModePreferenceProvider.set(m)` va `context.go('/')` — Profil'dagi
   tugmalar bilan bir xil (ular qoladi). Oddiy foydalanuvchi va rollar hali
   kelmaganda hech narsa chizilmaydi — Uy avvalgidek.
   - Chip va eslatma `HomeRoute` darajasida, uchala Uy ustida bitta joyda:
     xaridor Uy'ining holatlari ko'p (yuklanish, xato, bo'sh, ro'yxat), har
     biriga alohida qo'shish xato manbai bo'lardi. Ichki ekranlarning yuqori
     SafeArea bo'shlig'i `MediaQuery.removePadding(removeTop: true)` bilan olib
     tashlanadi, ikki marta chizilmaydi.
2. **Bir martalik eslatma.** Sotuvchi yoki usta rejimida, qurilmada hali
   ko'rsatilmagan bo'lsa, chip ostida yopiladigan karta: «Endi sizda sotuvchi
   (usta) menyusi. Xaridor rejimiga Profil'dan yoki tepadagi belgidan
   o'tishingiz mumkin».
   - Bayroq: `shared_preferences`, `app_mode.hint_shown` (`appModePrefKey`
     yonida, `lib/features/app_mode/mode_hint.dart`).
   - Karta birinchi chizilganda bayroq yoziladi (ilova qayta ochilsa yana
     chiqmaydi); shu ishga tushishda × bosilguncha yoki chipdan rejim
     almashtirilguncha turadi.
   - Xaridor rejimida va oddiy foydalanuvchida hech qachon chiqmaydi va bayroq
     yozilmaydi: keyin sotuvchi rejimiga o'tsa, eslatma o'shanda chiqadi.
   - Usta panelidagi eski bir martalik karta (`app_mode.usta_intro_seen`,
     «Profil → Xaridor rejimi») olib tashlandi: endi usta ham shu eslatmani
     oladi, ikki karta ustma-ust turmaydi.

## Maqsad emas

- Rejim qoidalari (`availableModes`, standart rejim) o'zgarmaydi.
- Backend o'zgarmaydi. Versiya ko'tarilmaydi (alohida).

## Testlar (`test/widget/app_mode_shell_test.dart`)

- Eslatma: sotuvchi va usta rejimida chiqadi, bayroq yoziladi, qayta ochilganda
  chiqmaydi; × yopadi; xaridor rejimida va oddiy foydalanuvchida chiqmaydi.
- Almashtirgich: faqat 2+ rejimda ko'rinadi; sheet'da rejim tanlansa menyu va
  Uy almashadi; xaridor Uy'ida ham bor.
