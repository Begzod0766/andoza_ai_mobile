# Xona turlari bo'yicha foydalanuvchi QA — reja

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to run this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Bu kod emas, sinov: «test» o'rnida har bir amalning bahosi va dalili (skrinshot) turadi.

**Goal:** 7 xona turi va mehmon yo'li uchun foydalanuvchi ko'zi bilan foiz va xatolar ro'yxati.

**Architecture:** Bitta sessiya, iOS simulyatorida prod ilova bilan, xona turlarini navbat bilan o'tadi. Har bir amal baholanib, hisobot jadvaliga darhol yoziladi. Hech narsa tuzatilmaydi.

**Tech Stack:** iOS Simulator (mcp `Claude_Code_iOS_Simulator`), ilova `uz.andozaai.app` debug build prod sozlamalari bilan, Studio — andozaai.uz WebView.

**Spec:** `docs/superpowers/specs/2026-12-03-xona-turlari-qa-design.md`

## Global Constraints

- Prod: `API_URL=https://andozaai.uz/api/v1`, `API_BASE_URL=https://andozaai.uz`, `STUDIO_BASE_URL=https://andozaai.uz`.
- User qismi: simulyator «iPhone 17 Pro (Andoza)» (UDID `0DD9E792-4C29-4068-8D8C-34B457549BEE`), egasining akkaunti, allaqachon kirilgan. Parol kiritilmaydi, akkauntdan chiqilmaydi.
- Mehmon qismi: simulyator «iPhone 17 Pro (Web)», ilova mehmon rejimida. Bir vaqtda faqat bitta simulyator yoqiq.
- Egasining akkauntida faqat «QA sinov» loyihasi yaratiladi; boshqa loyihalar ochilmaydi va o'zgartirilmaydi.
- Render va AI: faqat «tugma bor va ochiladi»; generatsiya/yuborish bosilmaydi.
- Ilovalarni simulyatordan o'chirmang. DerivedData yoki build papkalarini so'ramasdan o'chirmang. Parol, kod, shartlarni qabul qilish yo'q.
- Baholash: ✅ = 1, ⚠️ = 0.5, ❌ = 0. Foiz = ballar ÷ amallar soni.
- Har bir ⚠️/❌: skrinshot `docs/qa/screens/<xona>-<nn>.png` va «nima qildim / nima kutdim / nima bo'ldi».
- Hisobot: `docs/qa/2026-12-xona-turlari-qa.md`. Matn o'zbekcha.

## Review Focus

- **Ilova fonga o'tib qaytishi:** Studio'dan chiqib qaytganda ish yo'qolmasligi kerak — har bir xonada bir marta tekshiriladi (Task 2 amallar ro'yxatida).
- **Studio'dan ← bilan qaytish:** uy ekranidagi «QA sinov» kartasi xonalar soni va m² ni darhol yangilashi kerak — har bir xonadan keyin.
- **Kichik/katta o'lcham:** kamida bitta xonada juda kichik (masalan 1.2 × 1.0 m) va bitta xonada katta (8 × 6 m) o'lcham — ilova rad etishi yoki to'g'ri ishlashi kerak, qotib qolmasligi.
- **Tarmoq sekin:** yuklanishda bo'sh oq ekran 10 s dan oshsa ⚠️ deb yoziladi.
- **Bekor qilish:** har bir bosqichda bir marta «orqaga/bekor qilish» (undo) — oldingi holat qaytishi kerak.

---

### Task 1: Tayyorgarlik

**Files:**
- Create: `docs/qa/2026-12-xona-turlari-qa.md` (shablon: umumiy jadval + 7 xona bo'limi + mehmon bo'limi + xatolar ro'yxati)
- Create: `docs/qa/screens/`

**Interfaces:**
- Produces: hisobot shabloni. Har bir xona bo'limida jadval ustunlari: `# | Bosqich | Amal | Baho | Izoh | Skrinshot`.

- [ ] **Step 1:** origin/main dan prod sozlamalari bilan debug build qiling va «iPhone 17 Pro (Andoza)» ga o'rnating (ilovani o'chirmasdan, ustidan). Kutilgan natija: ilova ochiladi, uy ekranida egasining loyihalari ko'rinadi (kirilgan holat).
- [ ] **Step 2:** Agar ilova kirish ekranini ko'rsatsa — TO'XTANG va koordinatorga yozing (parol kiritilmaydi).
- [ ] **Step 3:** Hisobot shablonini yarating va commit qiling.

### Task 2: User qismi — 7 xona turi

**Files:**
- Modify: `docs/qa/2026-12-xona-turlari-qa.md` (har bir xona bo'limi)
- Create: `docs/qa/screens/*.png`

**Interfaces:**
- Consumes: Task 1 shabloni.
- Produces: har bir xona turi uchun to'ldirilgan jadval va foiz.

Tartib: mehmonxona → yotoqxona → bolalar → kabinet → balkon → oshxona → hammom (oddiylaridan murakkabiga).
Birinchi xona «Yangi loyiha» orqali «QA sinov» nomli loyiha ochib yaratiladi; qolganlari shu loyihaga qo'shiladi.

Har bir xona turi uchun quyidagi amallar baholanadi (bosqichda ko'ringan qo'shimcha amallar ham qo'shiladi):

| Bosqich | Amallar |
|---|---|
| Wizard | xona turini tanlash; o'lcham kiritish; shift balandligi; Studio'ga o'tish |
| Montaj | devor o'lchamini o'zgartirish; eshik qo'yish; deraza qo'yish; ularni surish; o'chirish |
| Suvoq / Shpaklovka | qatlam yoqish; material tanlash; smetada qatorining paydo bo'lishi |
| Bo'yoq | rang tanlash; bitta devorga boshqa rang; gulqog'oz (bo'lsa) |
| Pol | material tanlash (laminat/parket/plitka); naqsh yo'nalishi |
| Chiroq | qandil/spot qo'yish; surish; o'chirish |
| Quvurlar, santexnika, jihozlar (oshxona, hammom) | quvur chizish; rakovina/vanna/unitaz qo'yish; jihoz qo'yish |
| Mebel | katalogdan mebel qo'yish; surish; aylantirish; o'chirish |
| Render / AI | tugma bor va ochiladi (yuborilmaydi) |
| Smeta | smeta ochiladi; summalar mantiqli; qatorlar bosqichlarga mos |
| Umumiy | ← bilan uyga qaytish va kartaning yangilanishi; ilova fonga o'tib qaytishi; undo |

- [ ] **Step 1 (har bir xona):** Xonani yarating, jadvaldagi amallarni bajaring, har birini darhol baholab hisobotga yozing; ⚠️/❌ uchun skrinshot.
- [ ] **Step 2 (har bir xona):** Foizni hisoblang va umumiy jadvalga yozing.
- [ ] **Step 3 (har bir xona):** Commit: `git add docs/qa && git commit -m "docs(qa): <xona> natijasi"`.
- [ ] **Step 4:** 7 xona tugagach simulyatorni o'chiring (`xcrun simctl shutdown 0DD9E792-4C29-4068-8D8C-34B457549BEE`).

### Task 3: Mehmon qismi — hammom va mehmonxona

**Files:**
- Modify: `docs/qa/2026-12-xona-turlari-qa.md` (mehmon bo'limi)

**Interfaces:**
- Consumes: Task 2 dagi amallar jadvali (qisqartirilgan: wizard, montaj, bo'yoq, pol, mebel, smeta).

- [ ] **Step 1:** «iPhone 17 Pro (Web)» ni yoqing (Andoza o'chiq ekanini tekshiring), ilovani prod sozlamalari bilan o'rnating, mehmon sifatida boshlang. Kirish so'ralsa — «mehmon» yo'lini tanlang, ro'yxatdan o'tmang.
- [ ] **Step 2:** Hammom va mehmonxonada qisqartirilgan amallarni bajaring va baholang. Qo'shimcha: saqlashda nima bo'ladi; ro'yxatdan o'tish taklifi tushunarlimi (oxirigacha bosilmaydi).
- [ ] **Step 3:** Foiz, commit, simulyatorni o'chirish.

### Task 4: Yakuniy hisobot

**Files:**
- Modify: `docs/qa/2026-12-xona-turlari-qa.md` (umumiy jadval va xatolar ro'yxati)

- [ ] **Step 1:** Umumiy jadval: xona turi | amallar | ✅ | ⚠️ | ❌ | foiz.
- [ ] **Step 2:** Xatolar ro'yxati og'irligi bo'yicha: bloklovchi (davom etib bo'lmaydi) / jiddiy (ishlaydi, lekin noto'g'ri) / kichik (ko'rinish, matn). Har biri: xona, bosqich, qisqa tavsif, skrinshot, tuzatish qayerda (mobil yoki andoza_ai web).
- [ ] **Step 3:** Branch'ni push qiling va PR oching (faqat `docs/qa/**`), merge QILMANG.
- [ ] **Step 4:** Koordinatorga o'zbekcha qisqa hisobot jadval bilan. «QA sinov» loyihasini o'chirmang — bu egasining «ha»si bilan keyin.
