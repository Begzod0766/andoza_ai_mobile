# Xona turlari bo'yicha foydalanuvchi QA — dizayn

Sana: 2026-12-03. Egasi tasdiqladi («ha»).

## Maqsad va sabab

Har bir xona turi oddiy foydalanuvchi uchun qanchalik tayyor ekanini bilish.
Sinov xuddi foydalanuvchiga o'xshab o'tadi: kodga qaralmaydi. Har qadamda bitta
savol beriladi: «oddiy odam buni tushunib, qoqilmasdan bajara oladimi?»

Natija: har bir xona turi uchun foiz va topilgan xatolar ro'yxati, og'irligi bo'yicha.

## Maqsadlar / maqsad emas

- **Maqsad:** 7 xona turi (mehmonxona, yotoqxona, bolalar, oshxona, kabinet,
  hammom, balkon) bo'yicha foiz; mehmon yo'lini ham baholash.
- **Maqsad emas:** sinov paytida tuzatish. Xatolar keyin alohida tuzatiladi.
- **Bo'lmasligi kerak:** egasining mavjud loyihalarini ochish yoki o'zgartirish;
  pullik so'rov yuborish (render, AI).

## Cheklovlar

- Prod (andozaai.uz), iOS simulyatori. Bir vaqtda faqat bitta simulyator.
- User qismi «iPhone 17 Pro (Andoza)» simulyatorida, egasining doimiy
  akkauntida (u yerda allaqachon kirilgan). Parol kiritilmaydi, akkauntdan
  chiqilmaydi.
- Egasining akkauntida faqat yangi «QA sinov» loyihasi ochiladi; qolgan
  loyihalarga tegilmaydi.
- Mehmon qismi «iPhone 17 Pro (Web)» simulyatorida, ilova mehmon rejimida.
  Simulyatorlar navbat bilan ishlaydi.
- Render va AI faqat «tugma bor va ochiladi» darajasida tekshiriladi.
- Ilovalar simulyatordan o'chirilmaydi. Safari'da egasining akkaunti ishlatilmaydi.

## Yondashuvlar

1. **Bitta sessiya, ketma-ket (tanlandi).** Simulyator bitta, shuning uchun
   hamma xonani bitta sessiya navbat bilan o'tadi; baholash bir xil bo'ladi.
2. Har bir xona turiga alohida sessiya, parallel. Rad etildi: simulyatorlar
   bir-birini o'chirib yuboradi (2026-12-03 da shunday bo'lgan).
3. Lokal serverda sinov akkaunti bilan. Rad etildi: egasi o'z akkauntini
   ishlatishni aytdi, haqiqiy muhit muhim.

## Sinov qamrovi

**User qismi:** «QA sinov» loyihasida har bir xona turidan bittadan xona.
Ilova wizard'idan boshlab, Studio'ning hamma bosqichi:
montaj, suvoq, shpaklovka, bo'yoq, pol, chiroq, mebel. Hammom va oshxonada
qo'shimcha quvurlar, santexnika va jihozlar. Oxirida smeta.
Har bir bosqichda foydalanuvchi qiladigan amallar ro'yxati tuziladi
(masalan: o'lcham kiritish, eshik/deraza qo'yish, rang tanlash, mebel qo'yish va surish).

**Mehmon qismi:** 2 xona turi (hammom, mehmonxona). Ro'yxatdan o'tmasdan
boshlash, Studio'da ishlash, saqlashda nima bo'lishi, ro'yxatdan o'tishga
taklif. Ro'yxatdan o'tish oxirigacha qilinmaydi (parol kerak bo'ladi).

## Baholash

- Har bir amal: ✅ ishladi = 1, ⚠️ ishladi lekin chalkash yoki xunuk = 0.5,
  ❌ ishlamadi yoki qotib qoldi = 0.
- Xona turi foizi = ballar yig'indisi ÷ amallar soni.
- Har bir ❌ va ⚠️ uchun skrinshot va qisqa yozuv: nima qildim, nima kutdim,
  nima bo'ldi.

## Natija

- Hisobot `docs/qa/2026-12-xona-turlari-qa.md`: foiz jadvali, har bir xona
  turi bo'yicha amallar jadvali, xatolar ro'yxati og'irligi bo'yicha
  (bloklovchi / jiddiy / kichik), skrinshotlar `docs/qa/screens/` da.
- Egasiga o'zbekcha qisqa hisobot jadval bilan.

## Tozalash

- «QA sinov» loyihasi egasining aniq «ha»sidan keyin o'chiriladi.
- Mehmon xonalari 14 kunda o'zi o'chadi.
- Oxirida simulyatorlar o'chiriladi.

## Quruvchiga qoldirilgan

- Har bir bosqichdagi aniq amallar ro'yxati (Studio'da ko'rinadigan narsalarga qarab).
- Xona o'lchamlari va tanlanadigan materiallar (har xil bo'lgani ma'qul).
