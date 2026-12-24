// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Andoza AI';

  @override
  String get actionRetry => 'Qayta urinish';

  @override
  String get actionBack => 'Orqaga';

  @override
  String get actionNext => 'Keyingi';

  @override
  String get actionContinue => 'Davom etish';

  @override
  String get actionCancel => 'Bekor qilish';

  @override
  String get actionSave => 'Saqlash';

  @override
  String get actionClose => 'Yopish';

  @override
  String get actionDone => 'Tayyor';

  @override
  String get navHome => 'Uy';

  @override
  String get navShop => 'Do\'kon';

  @override
  String get navMasters => 'Ustalar';

  @override
  String get navProfile => 'Profil';

  @override
  String get loginEmailHint => 'Email';

  @override
  String get loginPasswordHint => 'Parol';

  @override
  String get loginShowPassword => 'Parolni ko\'rsatish';

  @override
  String get loginHidePassword => 'Parolni yashirish';

  @override
  String get loginButton => 'Kirish';

  @override
  String get loginEmptyFields => 'Barcha maydonlarni to\'ldiring';

  @override
  String get brandName => 'AndozaAI';

  @override
  String get navAddProject => 'Yangi loyiha qo\'shish';

  @override
  String get loginPhoneLabel => 'Telefon raqam';

  @override
  String get loginPhoneSubtitle => 'Kirish uchun telefon raqamingizni kiriting';

  @override
  String get loginPhoneHint => '90 123 45 67';

  @override
  String get loginPhoneSmsHint => 'Sms kod shu raqamga yuboriladi';

  @override
  String get loginSendOtp => 'OTP Yuborish';

  @override
  String get loginOtpInfoBox =>
      'Siz kiritgan raqamga 6 xonali kod yuboriladi. Agar SMS kelmaydigan bo\'lsa, 2-3 minutdan keyin qayta urinib ko\'ring.';

  @override
  String get loginWithUsername => 'Login va parol bilan kirish';

  @override
  String get loginCodeSentTitle => '✓ Kod yuborildi';

  @override
  String get loginCodeSentSuffix => ' raqamiga 6 xonali kod yuboramiz';

  @override
  String get loginVerify => 'Tasdiqlash';

  @override
  String get loginResend => 'Qayta yuborish';

  @override
  String loginResendCountdown(int seconds) {
    return 'Qayta yuborish ($seconds s)';
  }

  @override
  String get loginBackArrow => '← Orqaga';

  @override
  String get loginSignIn => 'Kirish';

  @override
  String get loginUsernameHint => 'Foydalanuvchi nomi';

  @override
  String get loginPasswordLabel => 'Parol';

  @override
  String get loginNoAccount => 'Akkauntingiz yo\'qmi? ';

  @override
  String get loginRegister => 'Ro\'yxatdan o\'tish';

  @override
  String get loginNameHint => 'Ism (ixtiyoriy)';

  @override
  String get loginConfirmPasswordHint => 'Parolni tasdiqlang';

  @override
  String get loginHaveAccount => 'Allaqachon akkauntingiz bormi? ';

  @override
  String get loginWithGoogle => 'Google bilan kirish';

  @override
  String get loginGoogleFailed =>
      'Google orqali kirib bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get loginOr => 'yoki';

  @override
  String get loginTagline => 'Ta\'mir va interyer loyihalaringiz bir joyda';

  @override
  String loginVersion(String version) {
    return 'AndozaAI v$version';
  }

  @override
  String get loginErrorInvalidPhone =>
      'Telefon raqam noto\'g\'ri. Masalan: 90 123 45 67';

  @override
  String get loginErrorServer => 'Serverda xatolik. Qayta urinib ko\'ring.';

  @override
  String get loginErrorInvalidCode => 'Kod noto\'g\'ri yoki eskirgan.';

  @override
  String get loginErrorCredentialsRequired =>
      'Foydalanuvchi nomi va parol majburiy.';

  @override
  String get loginErrorWrongCredentials =>
      'Foydalanuvchi nomi yoki parol noto\'g\'ri.';

  @override
  String get loginErrorUsernameShort =>
      'Foydalanuvchi nomi kamida 3 ta belgidan iborat bo\'lishi kerak.';

  @override
  String get loginErrorUsernameLong =>
      'Foydalanuvchi nomi 50 ta belgidan oshmasin.';

  @override
  String get loginErrorPasswordShort =>
      'Parol kamida 6 ta belgidan iborat bo\'lishi kerak.';

  @override
  String get loginErrorPasswordMismatch => 'Parollar mos kelmadi.';

  @override
  String get loginErrorUsernameTaken =>
      'Bu foydalanuvchi nomi allaqachon band.';

  @override
  String get loginErrorRegisterFailed =>
      'Ro\'yxatdan o\'tishda xato yuz berdi.';

  @override
  String get homeWelcome => 'Xush kelibsiz';

  @override
  String homeGreetingNamed(String name) {
    return 'Salom, $name! 👋';
  }

  @override
  String get homeGreeting => 'Salom! 👋';

  @override
  String get homeEmptyTitle => 'Birinchi xonangizni qo\'shing';

  @override
  String get homeEmptyMessage => 'Hali loyiha yo\'q — yangi loyiha boshlang';

  @override
  String get homeEmptyAction => '+ Loyiha qo\'shish';

  @override
  String get homeQuickActions => 'Tezkor amallar';

  @override
  String get homeQuickScan => 'Xonani skanlash';

  @override
  String get homeQuickEstimate => 'Smeta';

  @override
  String get homeQuickDealers => 'Dilerlar';

  @override
  String get homeProjectsLoadError => 'Loyihalarni yuklab bo\'lmadi';

  @override
  String get homeLoadMore => 'Yana ko\'rsatish';

  @override
  String get homeLegendExisting => 'Mavjud (hisoblanmaydi)';

  @override
  String get homeLegendNeeded => 'Kerak (delta)';

  @override
  String get homeResume => 'Davom etish';

  @override
  String get homeNoRoomYet => 'Bu loyihada hali xona yo\'q';

  @override
  String homeStageProgress(int current, int total) {
    return 'Bosqich $current/$total';
  }

  @override
  String get studioStageDemontaj => 'Demontaj';

  @override
  String get studioStageQuvurlar => 'Quvurlar';

  @override
  String get studioStageSuvoq => 'Suvoq';

  @override
  String get studioStageShpaklovka => 'Shpaklovka';

  @override
  String get studioStageBoyoq => 'Bo\'yoq/Oboi';

  @override
  String get studioStagePol => 'Pol';

  @override
  String get studioStageMontaj => 'Montaj';

  @override
  String get studioStageJihozlar => 'Jihozlar';

  @override
  String get studioStageChiroq => 'Chiroq';

  @override
  String get studioStageMebel => 'Mebel';

  @override
  String get homeStagePickerTitle => 'Bosqichni tanlang';

  @override
  String homeStageOption(int index, int total, String label) {
    return 'Bosqich $index/$total · $label';
  }

  @override
  String get homeStageSaveError => 'Bosqichni saqlab bo\'lmadi';

  @override
  String homeRoomCount(int count) {
    return '$count xona';
  }

  @override
  String get homeStatAreaLabel => 'Maydon';

  @override
  String get homeStatModelsLabel => '3D model';

  @override
  String get homeStatEstimateLabel => 'Smeta';

  @override
  String homeAreaValue(String area) {
    return '$area m²';
  }

  @override
  String homeEstimateMln(String amount) {
    return '$amount mln';
  }

  @override
  String get homeStatDash => '—';

  @override
  String get stageSuvoq => 'suvoq';

  @override
  String get stageShpaklovka => 'shpaklovka';

  @override
  String get stageBoyoqOboi => 'bo\'yoq/oboi';

  @override
  String get stagePol => 'pol';

  @override
  String get stageMebel => 'mebel';

  @override
  String get stageElektr => 'elektr';

  @override
  String get stageYoruglik => 'yorug\'lik';

  @override
  String get stageSantexnika => 'santexnika';

  @override
  String get commonYes => 'Ha';

  @override
  String get commonNo => 'Yo\'q';

  @override
  String get shopCartTooltip => 'Savatcha';

  @override
  String get shopSearchHint => 'Material qidirish...';

  @override
  String get shopFilterAll => 'Barchasi';

  @override
  String get shopInProjectTag => 'Loyihada';

  @override
  String get shopMaterialsTitle => 'Loyiha materiallari';

  @override
  String shopMaterialsAutoCalc(String area, int count) {
    return 'App loyihangiz asosida avtomatik hisobladi — $area m², $count bosqich';
  }

  @override
  String get shopSelectedRoomNotLoaded =>
      'Tanlangan xona o\'lchamlari hali yuklanmadi';

  @override
  String get shopAddAllToCart => 'Tanlanganlarni savatga';

  @override
  String get shopSelectRoomLabel => 'Qaysi xona uchun?';

  @override
  String shopSelectedCount(int count) {
    return '$count ta tanlandi';
  }

  @override
  String get shopOfficialDealer => '✓ Rasmiy diler';

  @override
  String shopProjectNeed(String quantity, String unit) {
    return 'Loyihangiz uchun ~$quantity $unit kerak';
  }

  @override
  String get shopQuantityLabel => 'Miqdor:';

  @override
  String shopQuantityTotal(String price) {
    return 'Jami: $price';
  }

  @override
  String get shopQuantityEnterTitle => 'Miqdorni kiriting';

  @override
  String get shopQuantityEditHint => 'Bosib, miqdorni yozing';

  @override
  String get shopUnitM2 => 'm²';

  @override
  String get shopUnitM => 'm';

  @override
  String get shopUnitRoll => 'rulon';

  @override
  String get shopUnitBag => 'qop';

  @override
  String get shopUnitPiece => 'dona';

  @override
  String get shopUnitSheet => 'list';

  @override
  String get shopUnitLitre => 'litr';

  @override
  String get shopUnitSet => 'komplekt';

  @override
  String get shopUnitKg => 'kg';

  @override
  String get currencySom => 'so\'m';

  @override
  String get shopSpecCoverage => 'Qoplama';

  @override
  String get shopSpecDryingTime => 'Quriish vaqti';

  @override
  String get shopSpecWashable => 'Yuvilishi';

  @override
  String shopWhereToBuy(String name) {
    return 'Qayerdan olish — $name';
  }

  @override
  String shopPriceFromDealer(String dealer) {
    return '$dealer narxi';
  }

  @override
  String get shopAddedToCart => 'Savatga qo\'shildi';

  @override
  String shopAddToCartPrice(String price) {
    return 'Savatga qo\'shish · $price';
  }

  @override
  String get shopDealerCompareTitle => 'Diler taqqoslash';

  @override
  String get shopFilterCheapest => 'Eng arzon';

  @override
  String get shopFilterOfficial => 'Rasmiy diler';

  @override
  String get shopFilterFastest => 'Eng tez';

  @override
  String get shopBestRibbon => 'ENG YAXSHI';

  @override
  String shopDeliveryDays(String district, int days) {
    return '$district · $days kunda yetkazish';
  }

  @override
  String get shopSelect => 'Tanlash';

  @override
  String get shopCartTitle => 'Savat';

  @override
  String get shopCartEmpty => 'Savat bo\'sh';

  @override
  String get shopMaterials => 'Materiallar';

  @override
  String get shopDelivery => 'Yetkazish';

  @override
  String get shopDeliveryByAgreement => 'Do\'kon bilan kelishiladi';

  @override
  String get shopGrandTotal => 'Umumiy summa';

  @override
  String get shopCheckout => 'Buyurtmani rasmiylashtirish';

  @override
  String get shopCheckoutTitle => 'Rasmiylashtirish';

  @override
  String get shopDeliveryAddress => 'Yetkazish manzili';

  @override
  String get shopAddressHint => 'Shahar, tuman, ko\'cha, uy';

  @override
  String get shopPhoneHint => 'Telefon raqami';

  @override
  String get shopPaymentMethod => 'To\'lov usuli';

  @override
  String get shopPaymentCashTitle => 'Naqd (yetkazganda)';

  @override
  String get shopPaymentCashHint =>
      'Ilovada pul yechilmaydi. Buyurtma yetkazilganda kuryerga to\'laysiz.';

  @override
  String get shopPlaceOrder => 'Buyurtma berish';

  @override
  String get shopOrderSummary => 'Buyurtma xulosasi';

  @override
  String shopOrderSaveError(String error) {
    return 'Buyurtmani serverga saqlashda xatolik: $error';
  }

  @override
  String get shopOrderStatusTitle => 'Buyurtma holati';

  @override
  String get shopOrderContents => 'Buyurtma tarkibi';

  @override
  String get shopTotal => 'Jami';

  @override
  String get shopMasterNotified => 'Usta xabardor qilindi';

  @override
  String get shopHandToMaster => 'Ustaga topshirish';

  @override
  String get shopBackToShop => 'Do\'konga qaytish';

  @override
  String get mastersNotFound => 'Usta topilmadi';

  @override
  String get unsavedChangesTitle => 'Saqlanmagan o\'zgarishlar';

  @override
  String get unsavedChangesBody => 'Chiqsangiz, kiritganlaringiz yo\'qoladi.';

  @override
  String get unsavedChangesLeave => 'Chiqish';

  @override
  String get unsavedChangesStay => 'Qolish';

  @override
  String get roomSaveFailed =>
      'Xona serverga saqlanmadi. Internetni tekshirib, qayta urinib ko\'ring.';

  @override
  String get newProjectArScanTitle => 'Kamera bilan o\'lchash';

  @override
  String get newProjectArScanCaption =>
      'Pol burchaklarini kamera bilan belgilang';

  @override
  String get arScanFindFloor => 'Telefonni polga qaratib sekin aylantiring';

  @override
  String get arScanCornersHint =>
      'Nishonni keyingi burchakka qo\'yib, burchak qo\'shing';

  @override
  String get arScanAddCorner => 'Burchak qo\'shish';

  @override
  String get arScanUndo => 'Bekor qilish';

  @override
  String get arScanSnapToFirst =>
      'Birinchi burchakka yaqinlashing — kontur yopiladi';

  @override
  String get arScanAimCeiling =>
      'Telefonni yuqoriga burib, chiziqni shiftgacha torting';

  @override
  String get arScanConfirm => 'Tasdiqlash';

  @override
  String get arScanExit => 'Chiqish';

  @override
  String get arScanExitConfirm =>
      'O\'lchovni to\'xtatasizmi? Belgilangan burchaklar yo\'qoladi.';

  @override
  String get arScanTrackingLost =>
      'Yorug\'lik kam yoki telefon tez harakatlandi';

  @override
  String get arScanFloorHint =>
      'Yorug\'roq joyda, gilam yoki naqshli polga qarating';

  @override
  String get arScanCornersLost =>
      'Ba\'zi burchaklar yo\'qoldi — ularni qayta belgilang';

  @override
  String get arScanNoFloorHere =>
      'Nishon polga tushmayapti — telefonni pastroq qarating';

  @override
  String get arScanKeepMeasuring => 'O\'lchashni davom ettirish';

  @override
  String get arScanBaseHint =>
      'Nishonni devor va pol tutashgan burchakka qo\'ying';

  @override
  String get arScanStart => 'Boshlash';

  @override
  String get arScanCloseRoom => 'Xonani yopish';

  @override
  String get arScanCreatePlan => 'Rejani yaratish';

  @override
  String get arScanDoneHint => 'Xona tayyor. Xato bo\'lsa, ↶ bilan qayting';

  @override
  String get arScanPerimeter => 'Perimetr';

  @override
  String get arScanArea => 'Maydon';

  @override
  String get arScanVolume => 'Hajm';

  @override
  String get arScanUnitCm => 'sm';

  @override
  String get arScanUnitM => 'm';

  @override
  String get arScanRescan => 'Qayta o\'lchash';

  @override
  String get arScanNotInstalled =>
      'Kamera bilan o\'lchash uchun \"Google Play Services for AR\" kerak';

  @override
  String get arScanInstall => 'O\'rnatish';

  @override
  String get arScanCameraDenied =>
      'Xonani o\'lchash uchun kameraga ruxsat bering';

  @override
  String get arScanOpenSettings => 'Sozlamalarni ochish';

  @override
  String get arScanUnsupported =>
      'Bu telefonda kamera bilan o\'lchab bo\'lmaydi. Xonani chizib yoki o\'lchamlarini kiritib qo\'shing.';

  @override
  String get arScanFailed => 'O\'lchab bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get arScanRejected_too_few_corners => 'Kamida 3 ta burchak kerak';

  @override
  String get arScanRejected_self_intersecting =>
      'Devorlar bir-birini kesib o\'tdi — burchaklarni tartib bilan belgilang';

  @override
  String get arScanRejected_wall_too_long =>
      'Bitta devor 30 m dan uzun chiqdi — burchak noto\'g\'ri joyga tushgan';

  @override
  String get scanReviewArcoreAccuracy =>
      'Kamera o\'lchovi: ±3–5% xato bo\'lishi mumkin, muhim devorlarni ruletka bilan tekshiring';

  @override
  String get shopNoResults => 'Hech narsa topilmadi';

  @override
  String get shopSearchResultsTitle => 'Qidiruv natijalari';

  @override
  String get shopFilterForProject => 'Loyihamga mos';

  @override
  String get shopFilterRating => 'Reyting';

  @override
  String get shopRecentSearches => 'Oxirgi qidiruvlar';

  @override
  String get shopRecentClear => 'Tozalash';

  @override
  String get shopSearchForProject => 'Loyihangiz uchun';

  @override
  String get shopSearchCategories => 'Kategoriyalar';

  @override
  String get mastersPopularTrades => 'Ko\'p qidiriladi';

  @override
  String get mastersTopRated => 'Eng yuqori reytingli ustalar';

  @override
  String get mastersOnMap => 'Xaritada';

  @override
  String mastersJobsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ta ish',
    );
    return '$_temp0';
  }

  @override
  String mastersPriceFrom(String price) {
    return '$price dan';
  }

  @override
  String shopResultCount(int count) {
    return '$count ta natija';
  }

  @override
  String get commonVerifiedBadge => '✓ Tasdiqlangan';

  @override
  String get mastersSearchHint => 'Qanday usta kerak?';

  @override
  String mastersAreaDistance(String area, String distance) {
    return '$area · ~$distance km';
  }

  @override
  String get mastersViewProfile => 'Profilni ko\'rish';

  @override
  String get mastersStatRating => 'reyting';

  @override
  String get mastersStatJobs => 'ishlar';

  @override
  String get mastersPortfolio => 'Portfolio';

  @override
  String get mastersPortfolioEmpty => 'Hali portfolio surat qo\'shilmagan';

  @override
  String get mastersServices => 'Xizmatlar';

  @override
  String mastersServiceTrade(String trade) {
    return '$trade ishlari';
  }

  @override
  String get mastersServiceConsultation => 'Konsultatsiya';

  @override
  String get mastersLocation => 'Joylashuv';

  @override
  String get mastersSendEstimate => 'Smetani yuborish';

  @override
  String get mastersSendMessage => 'Xabar yozish';

  @override
  String mastersSendConfirmTitle(String name) {
    return 'Loyihangizni $name akaga yuborasizmi?';
  }

  @override
  String get mastersProjectPickTitle => 'Qaysi loyiha bo\'yicha?';

  @override
  String get mastersNoProjects =>
      'Sizda hali loyiha yo\'q. So\'rov loyihasiz yuboriladi: usta siz bilan telefonda kelishadi.';

  @override
  String get mastersProjectsLoadFailed => 'Loyihalarni yuklab bo\'lmadi';

  @override
  String mastersProjectSummaryValue(String area, String price) {
    return '$area m² · $price';
  }

  @override
  String get mastersCommentHint => 'Izoh (ixtiyoriy)';

  @override
  String get phoneErrorInvalid =>
      'Telefon raqami noto\'g\'ri. Masalan: +998 90 123 45 67';

  @override
  String get mastersPhoneLabel => 'Telefon raqamingiz';

  @override
  String get mastersEstimateNote =>
      'Usta smetani ko\'rib, o\'z narxini taklif qiladi';

  @override
  String get mastersEstimateSent => 'Smeta yuborildi';

  @override
  String get mastersSend => 'Yuborish';

  @override
  String get profileDefaultName => 'Foydalanuvchi';

  @override
  String get profileComingSoon => 'Tez kunda';

  @override
  String get profileStatProjects => 'loyiha';

  @override
  String get profileStatOrders => 'buyurtma';

  @override
  String get profileStatSaved => 'tejaldi';

  @override
  String profileSavedMln(String amount) {
    return '$amount mln';
  }

  @override
  String get profileMenuProjects => 'Loyihalarim';

  @override
  String get profileMenuOrders => 'Buyurtmalarim';

  @override
  String get profileMenuSavedDesigns => 'Saqlangan dizaynlar';

  @override
  String get profileMenuAddresses => 'Manzillarim';

  @override
  String get profileMenuPaymentMethods => 'To\'lov usullari';

  @override
  String get profileMenuLanguage => 'Til';

  @override
  String get profileMenuSettings => 'Sozlamalar';

  @override
  String get profileMenuHelp => 'Yordam';

  @override
  String get profileMenuLogout => 'Chiqish';

  @override
  String get profileLanguageUzbek => 'O\'zbekcha';

  @override
  String get profileFilterOngoing => 'Davom etayotgan';

  @override
  String get profileFilterFinished => 'Tugagan';

  @override
  String get profileProjectsEmptyTitle => 'Hali loyiha yo\'q';

  @override
  String get profileProjectsEmptyMessage => 'Birinchi loyihangizni boshlang';

  @override
  String get profileProjectsEmptyAction => '+ Yangi loyiha';

  @override
  String profileProjectMeta(int count, String details) {
    return '$count xona · $details';
  }

  @override
  String get profileOrdersEmptyTitle => 'Buyurtma yo\'q';

  @override
  String get profileOrdersEmptyMessage =>
      'Do\'kondan xarid qilganingizda shu yerda ko\'rinadi';

  @override
  String get orderStepAccepted => 'Qabul qilindi';

  @override
  String get orderStepGathering => 'Yig\'ilmoqda';

  @override
  String get orderStepOnTheWay => 'Yo\'lda';

  @override
  String get orderStepDelivered => 'Yetkazildi';

  @override
  String get orderStepCancelled => 'Bekor qilindi';

  @override
  String get orderStepUnknown => 'Holat aniqlanmadi';

  @override
  String orderCancelReason(String reason) {
    return 'Sabab: $reason';
  }

  @override
  String get orderCancelledMessage => 'Bu buyurtma bekor qilingan.';

  @override
  String get orderUnknownStatusMessage =>
      'Buyurtma holatini ko\'rsatib bo\'lmadi. Ilovani yangilang.';

  @override
  String get profileSavedDesignsEmptyTitle => 'Saqlangan dizayn yo\'q';

  @override
  String get profileSavedDesignsEmptyMessage =>
      'Yoqqan dizaynlaringizni shu yerda saqlab qo\'ying';

  @override
  String get onboardingDemoTitle => 'Demo qo\'llanma';

  @override
  String get onboardingDemoStep1 =>
      'Xona qo\'shing: LiDAR bilan skanerlang, o\'lchamlarini yozing yoki shaklini chizing';

  @override
  String get onboardingDemoStep2 =>
      'Skanerda turini tanlang: «Oddiy» (o\'lcham, eshik, deraza) yoki «Real» (haqiqiy rang va jihozlar); oxirida xona turini tasdiqlang';

  @override
  String get onboardingDemoStep3 =>
      '3D Studio\'da xonaning hozirgi holatini belgilang: smetaga faqat o\'zgaradigan qismi kiradi';

  @override
  String get onboardingDemoStep4 =>
      'Devor yoki polga bosib material va mebel tanlang; rozetka, chiroq va santexnika ham Studio\'da';

  @override
  String get onboardingDemoStep5 =>
      'Smetani ko\'ring va materiallarni do\'kondan sotib oling';

  @override
  String get onboardingDemoWatchVideo => 'Videoni ko\'rish';

  @override
  String get onboardingDemoTryMyself => 'O\'zim sinab ko\'raman';

  @override
  String get interiorWallpaperAdded => '✓ Oboy kutubxonaga qo\'shildi';

  @override
  String interiorUploadFailed(String error) {
    return 'Yuklab bo\'lmadi: $error';
  }

  @override
  String get interiorWallpaperLibrary => 'Oboy kutubxonasi';

  @override
  String get interiorUploading => 'Yuklanmoqda…';

  @override
  String get interiorUploadImage => 'Rasm yuklash';

  @override
  String get interiorNoWallpapers =>
      'Hali oboy yo\'q — birinchi bo\'lib rasm yuklang';

  @override
  String get estimateTitlePrefix => 'Remont smetasi';

  @override
  String get estimateDefaultRoomName => 'Mehmonxona';

  @override
  String estimatePdfFailed(String error) {
    return 'PDF yuklab bo\'lmadi: $error';
  }

  @override
  String get estimateSomeWork => 'Ba\'zi ishlar';

  @override
  String get estimateStageFallback => 'Bosqich';

  @override
  String get estimateFloorUnpriced =>
      'Pol turi tanlangan, lekin mahsulot tanlanmagan — pol smetaga kirmadi.';

  @override
  String get estimateFloorPick => 'Polni tanlash';

  @override
  String get estimateAdjust => 'Smeta sozlash';

  @override
  String get estimateApproxTotal => 'Taxminiy umumiy narx';

  @override
  String get estimateLabor => 'Ishchi kuchi';

  @override
  String estimateSavingsBanner(String label, String amount) {
    return '$label allaqachon bor edi — $amount tejaldingiz';
  }

  @override
  String get estimateExcludedNote => 'sizda mavjud — hisoblanmadi';

  @override
  String get estimateZeroSom => '0 so\'m';

  @override
  String get estimatePreparingPdf => 'Tayyorlanmoqda…';

  @override
  String get estimateBuyFromShops => 'Do\'konlardan xarid qilish';

  @override
  String get estimateSendToMaster => 'Ustaga yuborish';

  @override
  String get estimateMaterialsTotal => 'Materiallar jami';

  @override
  String get estimateStageTotal => 'Bosqich jami';

  @override
  String get estimateAddMaterialsToCart => 'Materiallarni savatga';

  @override
  String get estimateQualityLevel => 'Sifat darajasi';

  @override
  String get estimateExcludeLabor => 'Ishchi kuchini qo\'shmaslik';

  @override
  String get estimateDiySubtitle =>
      'O\'zim bajaraman — faqat materiallar hisoblanadi';

  @override
  String estimateDeltaSavings(String stage) {
    return 'Delta tejash ($stage)';
  }

  @override
  String get estimateNewTotal => 'Yangi jami';

  @override
  String get estimateSaveEstimate => 'Smetani saqlash';

  @override
  String get studioAiDesignerInStudio => 'AI dizayner (3D Studio)';

  @override
  String get studioAiDesigner => 'AI dizayner';

  @override
  String get studioAiApplied => '✓ AI o\'zgarishlari qo\'llanildi';

  @override
  String studioApplyFailed(String error) {
    return 'Qo\'llab bo\'lmadi: $error';
  }

  @override
  String get studioAiHint =>
      'Masalan: \"Devorlarni iliq bej rangga bo\'ya va divan qo\'sh\"';

  @override
  String get studioAiStyleLabel => 'Uslub (ixtiyoriy)';

  @override
  String get studioGenerating => 'Ishlanmoqda…';

  @override
  String get studioGenerate => 'Yaratish';

  @override
  String studioActionLabel(String name) {
    return 'Amal: $name';
  }

  @override
  String studioDoneLabel(String name) {
    return 'Bajarildi: $name';
  }

  @override
  String studioAiNoResponse(String message) {
    return 'AI hozircha javob berolmadi.\n$message';
  }

  @override
  String studioChangeCeiling(String height) {
    return 'Shift balandligi: $height m';
  }

  @override
  String studioChangeSurfaces(int count) {
    return '$count ta yuza materiali';
  }

  @override
  String studioChangeWalls(int count) {
    return '$count ta devor o\'lchami';
  }

  @override
  String studioChangeFurniture(int count) {
    return '$count ta mebel';
  }

  @override
  String studioChangeLights(int count) {
    return '$count ta chiroq';
  }

  @override
  String get studioApply => 'Qo\'llash';

  @override
  String get studioLoginRequired => 'Studio ochish uchun tizimga kiring.';

  @override
  String get studioLoading => 'Studio yuklanmoqda…';

  @override
  String studioLoadFailed(String error) {
    return 'Studio yuklanmadi: $error';
  }

  @override
  String get studioWebViewTitle => '3D Studio';

  @override
  String get actionPrev => 'Ortga';

  @override
  String get roomDefaultName => 'Xona';

  @override
  String get myRoomDefaultName => 'Mening xonam';

  @override
  String get ceilingHeightLabel => 'Shift balandligi';

  @override
  String get measureLength => 'Uzunlik';

  @override
  String get openingAddSpaced => 'Eshik / Deraza qo\'shish';

  @override
  String get openingTypeDoor => 'Eshik';

  @override
  String get openingTypeWindow => 'Deraza';

  @override
  String get openingTypeBalcony => 'Balkon eshigi';

  @override
  String get openingSizeLabel => 'O\'lcham (sm)';

  @override
  String get openingSizeOther => 'Boshqa o\'lcham…';

  @override
  String get openingPositionLabel => 'Devor bo\'ylab joylashuvi';

  @override
  String get openingAddToWall => 'Devorga qo\'shish';

  @override
  String get newProjectTitle => 'Yangi loyiha';

  @override
  String get newProjectSubtitle => 'Xonani qanday qo\'shmoqchisiz?';

  @override
  String get newProjectWizardTitle => '3D Master';

  @override
  String get newProjectWizardCaption => 'Xona o\'lchamlarini kiriting';

  @override
  String get newProjectLidarTitle => 'LiDAR skaner';

  @override
  String get newProjectLidarCaption => 'Xonani LiDAR bilan skanerlang';

  @override
  String get newProjectDrawTitle => 'O\'zingiz chizing';

  @override
  String get newProjectDrawCaption => 'Xonani barmoq bilan chizing';

  @override
  String summaryOpeningsCount(int count) {
    return '$count ta';
  }

  @override
  String get roomSetupDefaultProjectName => 'Mehmonxona ta\'miri';

  @override
  String get roomSetupWallLabelA => 'Devor A';

  @override
  String get roomSetupWallLabelB => 'Devor B';

  @override
  String get roomSetupWallLabelC => 'Devor C';

  @override
  String get roomSetupWallLabelD => 'Devor D';

  @override
  String get roomSetupWallLabelFallback => 'Devor';

  @override
  String get wizardTitle => 'Yangi xona';

  @override
  String get wizardCeilingQuestion => 'Shiftning balandligi?';

  @override
  String get wizardCeilingHint => 'Odatda 2.5–3.2 metr oralig\'ida';

  @override
  String get wizardExactValue => 'Aniq qiymat (m)';

  @override
  String wizardCeilingOutOfRange(String min, String max) {
    return 'Shift balandligi $min m dan $max m gacha bo\'lishi kerak';
  }

  @override
  String wizardWallTitle(String letter) {
    return '$letter devor';
  }

  @override
  String get wizardWallSubtitle => 'Uzunligini kiriting';

  @override
  String get wizardSummaryTitle => 'O\'lchamlar tayyor';

  @override
  String get wizardSummarySubtitle =>
      'Smeta yoki bezashni tanlang — xona shunda saqlanadi';

  @override
  String get wizardStatFloor => 'POL MAYDONI';

  @override
  String get wizardStatWallNet => 'DEVOR MAYDONI (NETTO)';

  @override
  String get wizardStatPerimeter => 'PERIMETR';

  @override
  String get wizardStatOpenings => 'ESHIK/DERAZALAR';

  @override
  String get wizardViewSmeta => 'Smeta ko\'rish';

  @override
  String get wizardOpening => 'Ochilmoqda…';

  @override
  String get wizardStartDesign => 'Bezashni boshlash';

  @override
  String get lidarScanning => 'Skanerlanyapti...';

  @override
  String get lidarMoveHint => 'Telefonni sekin harakatlantiring';

  @override
  String get lidarLabelWall => 'devor';

  @override
  String get lidarLabelDoor => 'eshik';

  @override
  String get lidarLabelWindow => 'deraza';

  @override
  String get scanReviewTitle => 'Skan natijasi';

  @override
  String scanReviewDetected(String value) {
    return 'Aniqlangan: $value';
  }

  @override
  String scanReviewWalls(int count) {
    return 'Devorlar ($count)';
  }

  @override
  String scanReviewWall(int number) {
    return 'Devor $number';
  }

  @override
  String scanReviewObjects(int count) {
    return 'Topilgan buyumlar ($count)';
  }

  @override
  String get scanReviewNoObjects => 'Buyum topilmadi';

  @override
  String scanReviewObjectsDetectedNotice(int count) {
    return '$count ta buyum aniqlandi — Studio\'da \"Skan ko\'rinishi\"da ko\'rasiz';
  }

  @override
  String get scanReviewRescan => 'Qayta skanerlash';

  @override
  String get scanReviewSummaryTitle => 'Nimalar aniqlandi';

  @override
  String get scanReviewSummaryWalls => 'Devor';

  @override
  String get scanReviewSummaryDoors => 'Eshik';

  @override
  String get scanReviewSummaryWindows => 'Deraza';

  @override
  String get scanReviewSummaryObjects => 'Buyum';

  @override
  String scanReviewSummaryLowConfidence(int count) {
    return '$count ta element past aniqlikda o\'lchandi — o\'lchamlarni tekshiring.';
  }

  @override
  String get scanReviewSummaryNoOpenings =>
      'Eshik yoki deraza topilmadi. Shisha va ochiq eshiklar ko\'pincha aniqlanmaydi.';

  @override
  String get scanReviewSummaryRescanHint =>
      'Yaqinroqdan, sekinroq qayta skanerlang.';

  @override
  String get scanReviewMissedOpeningTitle => 'Eshik yoki deraza qolib ketdimi?';

  @override
  String get scanReviewMissedOpeningTap =>
      'Rejada devorni bosing — o\'sha joyga eshik yoki deraza qo\'shasiz.';

  @override
  String get flatReviewMissedOpeningHint =>
      'Xona ostidagi «Eshik va derazalar» tugmasini bosing va qo\'shing.';

  @override
  String flatReviewRoomOpenings(int count) {
    return 'Eshik va derazalar: $count';
  }

  @override
  String get flatReviewRoomOpeningsDone => 'Tayyor';

  @override
  String get scanReviewEditsNotSaved =>
      'Skan natijasidagi o\'zgarishlar (eshik, deraza, shift balandligi) saqlanmadi — Studiyada tuzating.';

  @override
  String get scanReviewSaveFailed =>
      'Xonani saqlab bo\'lmadi. Internetni tekshiring.';

  @override
  String get scanReviewSaveRejected =>
      'Server xonani qabul qilmadi. Skan telefonda saqlandi — qayta urinib ko\'ring.';

  @override
  String get scanReviewSaveServerError =>
      'Xonani saqlashda xatolik yuz berdi. Skan telefonda saqlandi — birozdan so\'ng qayta urinib ko\'ring.';

  @override
  String scanReviewUploadFailed(String error) {
    return 'Skan fayllari yuklanmadi: $error Xona saqlandi, keyinroq qayta skanerlashingiz mumkin.';
  }

  @override
  String scanReviewThumbnailFailed(String error) {
    return 'Xona ko\'rinishi yuklanmadi: $error Loyiha kartasi rasmsiz ko\'rinadi.';
  }

  @override
  String scanReviewError(String error) {
    return 'Xatolik: $error';
  }

  @override
  String scanReviewCeilingHeightValue(String h) {
    return '$h m';
  }

  @override
  String get pendingScanTitle => 'Tugallanmagan skan topildi';

  @override
  String get pendingScanBody =>
      'Siz oldin xonani skanerlagansiz, lekin \"Davom etish\"ni bosmasdan chiqib ketgansiz. Davom ettiramizmi?';

  @override
  String get pendingScanResume => 'Davom etish';

  @override
  String get pendingScanDiscard => 'Bekor qilish';

  @override
  String get scanCategoryTable => 'Stol';

  @override
  String get scanCategoryChair => 'Stul';

  @override
  String get scanCategorySofa => 'Divan';

  @override
  String get scanCategoryBed => 'Karavot';

  @override
  String get scanCategoryStorage => 'Shkaf';

  @override
  String get scanCategoryRefrigerator => 'Muzlatgich';

  @override
  String get scanCategoryStove => 'Plita';

  @override
  String get scanCategorySink => 'Rakovina';

  @override
  String get scanCategoryToilet => 'Unitaz';

  @override
  String get scanCategoryBathtub => 'Vanna';

  @override
  String get scanCategoryWasher => 'Kir yuvish mashinasi';

  @override
  String get scanCategoryTelevision => 'Televizor';

  @override
  String get scanCategoryFireplace => 'Kamin';

  @override
  String get scanCategoryStairs => 'Zina';

  @override
  String get scanCategoryOther => 'Boshqa';

  @override
  String get scanBusy => 'Skaner allaqachon ishlayapti.';

  @override
  String get scanFailedRetry => 'Skanerlashda xatolik. Qayta urinib ko\'ring.';

  @override
  String scanErrorPrefixed(String message) {
    return 'Xatolik: $message';
  }

  @override
  String get scanNotDetected => 'Xona aniqlanmadi. Qayta urinib ko\'ring.';

  @override
  String get scanLidarUnavailableTitle => 'LiDAR mavjud emas';

  @override
  String get scanLidarUnavailableBody =>
      'LiDAR skaner faqat LiDAR\'li qurilmalarda ishlaydi: iPhone Pro (12 Pro va undan yangilari) yoki iPad Pro. Xonani boshqa usulda qo\'shing:';

  @override
  String get scanInProgress => 'Xona skanerlanmoqda…';

  @override
  String get a11yQuantityDecrease => 'Miqdorni kamaytirish';

  @override
  String get a11yQuantityIncrease => 'Miqdorni oshirish';

  @override
  String get a11yRemoveFromCart => 'Savatdan olib tashlash';

  @override
  String get a11yAddToCart => 'Savatga qo\'shish';

  @override
  String get a11yCallDealer => 'Qo\'ng\'iroq qilish';

  @override
  String get a11yMessageDealer => 'Xabar yuborish';

  @override
  String shopDealerPhoneUnavailable(String dealer) {
    return '$dealer: telefon raqami hali mavjud emas';
  }

  @override
  String shopDealerMessageUnavailable(String dealer) {
    return '$dealer bilan xabar almashish hali mavjud emas';
  }

  @override
  String get a11yEditProfile => 'Profilni tahrirlash';

  @override
  String get a11yMastersListView => 'Ro\'yxat ko\'rinishi';

  @override
  String get settingsScreenTitle => 'Sozlamalar';

  @override
  String get settingsNotificationsSectionTitle => 'Bildirishnomalar';

  @override
  String get settingsPushNotificationsTitle => 'Push-bildirishnomalar';

  @override
  String get settingsPushNotificationsSubtitle =>
      'Loyihalar va pudratchilar haqida yangiliklarni oling';

  @override
  String get settingsEmailDigestTitle => 'Elektron pochta xulosasi';

  @override
  String get settingsEmailDigestSubtitle =>
      'Loyihalaringiz bo\'yicha haftalik xulosa';

  @override
  String get settingsMarketingEmailsTitle => 'Reklama xabarlari';

  @override
  String get settingsMarketingEmailsSubtitle =>
      'Yangi imkoniyatlar va takliflar haqida xabarlar';

  @override
  String get settingsUnitsDisplaySectionTitle => 'O\'lchov birliklari va ekran';

  @override
  String get settingsMeasurementUnitsTitle => 'O\'lchov birliklari';

  @override
  String get settingsUnitMetric => 'Metrik (m²)';

  @override
  String get settingsUnitImperial => 'Imperial (ft²)';

  @override
  String get settingsThemeTitle => 'Mavzu';

  @override
  String get settingsThemeLight => 'Yorug\'';

  @override
  String get settingsThemeDark => 'Qorong\'i';

  @override
  String get settingsThemeSystem => 'Tizim';

  @override
  String get settingsLargeTextTitle => 'Katta matn';

  @override
  String get settingsLargeTextSubtitle =>
      'O\'qishni qulaylashtirish uchun matn hajmini kattalashtiring';

  @override
  String get settingsProjectSettingsSectionTitle => 'Loyiha sozlamalari';

  @override
  String get settingsAutoSaveTitle => 'Loyihalarni avtomatik saqlash';

  @override
  String get settingsAutoSaveSubtitle =>
      'Ishingiz jarayonida avtomatik ravishda saqlanadi';

  @override
  String get settingsCloudSyncTitle => 'Bulutli sinxronizatsiya';

  @override
  String get settingsCloudSyncSubtitle =>
      'Loyihalarni barcha qurilmalaringizda sinxronlang';

  @override
  String get settingsCloudSyncEnabledMessage => 'Cloud sync yoqildi';

  @override
  String get settingsCloudSyncDisabledMessage => 'Cloud sync o\'chirildi';

  @override
  String get settingsClearCacheTitle => 'Keshni tozalash';

  @override
  String get settingsClearCacheSubtitle =>
      'Xotiradagi bo\'sh joyni ko\'paytiring';

  @override
  String get settingsClearingCacheInProgress => 'Tozalanmoqda...';

  @override
  String get settingsCacheClearedMessage => 'Kesh tozalandi';

  @override
  String settingsCacheClearFailedMessage(String error) {
    return 'Keshni tozalab bo\'lmadi: $error';
  }

  @override
  String get settingsPrivacySecuritySectionTitle => 'Maxfiylik va xavfsizlik';

  @override
  String get settingsPrivacyPolicyTitle => 'Maxfiylik siyosati';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'Maxfiylik siyosatimiz bilan tanishing';

  @override
  String get settingsTermsOfServiceTitle => 'Foydalanish shartlari';

  @override
  String get settingsTermsOfServiceSubtitle =>
      'Shartlar va qoidalarni ko\'rib chiqing';

  @override
  String settingsLinkOpenFailedMessage(String url) {
    return 'Havolani ochib bo\'lmadi: $url';
  }

  @override
  String get settingsAboutSectionTitle => 'Ilova haqida';

  @override
  String get settingsAppVersionLabel => 'Ilova versiyasi';

  @override
  String get settingsBuildNumberLabel => 'Build raqami';

  @override
  String get settingsCheckForUpdatesButton => 'Yangilanishlarni tekshirish';

  @override
  String get settingsUpdatesDialogTitle => 'Yangilanishlar';

  @override
  String get settingsUpdatesDialogBody =>
      'Siz ilovaning eng so\'nggi versiyasidasiz.';

  @override
  String get settingsUpdatesDialogOk => 'OK';

  @override
  String get registerRoleTitle => 'Siz kimsiz?';

  @override
  String get roleUser => 'Foydalanuvchi';

  @override
  String get roleUserDesc => 'O\'z ta\'mir va dizayn loyihalarim uchun';

  @override
  String get roleShop => 'Do\'kon egasi';

  @override
  String get roleShopDesc => 'Mebel va materiallarimni sotaman';

  @override
  String get roleUsta => 'Usta';

  @override
  String get roleUstaDesc => 'Ta\'mir xizmatlarini taklif qilaman';

  @override
  String get businessApplyShopTitle => 'Do\'kon arizasi';

  @override
  String get businessApplyUstaTitle => 'Usta arizasi';

  @override
  String get businessApplyIntro =>
      'Ma\'lumotlaringizni kiriting. Adminlar ko\'rib chiqib, tasdiqlagach ro\'yxatda ko\'rinasiz.';

  @override
  String get businessFieldShopName => 'Do\'kon nomi';

  @override
  String get businessFieldUstaName => 'Ismingiz yoki jamoa nomi';

  @override
  String get businessFieldTrade => 'Kasbingiz';

  @override
  String get businessFieldDistrict => 'Tuman';

  @override
  String get businessFieldPhone => 'Telefon (+998...)';

  @override
  String get businessFieldTelegram => 'Telegram (ixtiyoriy)';

  @override
  String get businessFieldAddress => 'Manzil (ko\'cha, uy)';

  @override
  String get businessFieldLandmark => 'Mo\'ljal (ixtiyoriy)';

  @override
  String get businessErrorAddress => 'Do\'kon manzilini kiriting';

  @override
  String get shopLocationTitle => 'Do\'kon xaritada';

  @override
  String get shopLocationPick => 'Xaritada belgilash (ixtiyoriy)';

  @override
  String get shopLocationChange => 'O\'zgartirish';

  @override
  String get shopLocationClear => 'Olib tashlash';

  @override
  String get shopLocationHint =>
      'Xaritani surib, pinni do\'kon ustiga keltiring';

  @override
  String get shopLocationConfirm => 'Shu joy';

  @override
  String get shopLocationSet => 'Joy belgilandi';

  @override
  String get businessFieldPriceMin => 'Dan';

  @override
  String get businessFieldPriceMax => 'Gacha';

  @override
  String get businessFieldPriceTitle => 'Narx (so\'m)';

  @override
  String get businessSubmit => 'Arizani yuborish';

  @override
  String get businessSkip => 'Keyinroq';

  @override
  String get businessErrorName => 'Nomni kiriting';

  @override
  String get businessErrorPhone => 'Telefonni +998 bilan to\'liq kiriting';

  @override
  String get businessErrorPrice => 'Maksimal narx minimaldan kam bo\'lmasin';

  @override
  String get businessErrorExists => 'Sizda allaqachon bunday ariza bor';

  @override
  String get businessErrorFailed =>
      'Arizani yuborib bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get businessTitle => 'Biznesim';

  @override
  String get businessShopSection => 'Do\'kon';

  @override
  String get businessUstaSection => 'Usta profilim';

  @override
  String get businessStatusPending => 'Ko\'rib chiqilmoqda';

  @override
  String get businessStatusApproved => 'Tasdiqlangan';

  @override
  String get businessStatusRejected => 'Rad etilgan';

  @override
  String get businessPendingHint =>
      'Ariza adminlar tomonidan ko\'rib chiqilmoqda. Tasdiqlangach ro\'yxatda ko\'rinasiz.';

  @override
  String get businessApprovedHint => 'Profilingiz ro\'yxatda ko\'rinadi.';

  @override
  String get businessResubmit => 'Qayta yuborish';

  @override
  String get businessComingProducts => 'Mahsulotlar boshqaruvi tez kunda';

  @override
  String get businessComingRequests => 'Mijoz so\'rovlari tez kunda';

  @override
  String get businessLoadFailed => 'Ma\'lumotni yuklab bo\'lmadi';

  @override
  String get profileMenuBusiness => 'Biznesim';

  @override
  String get profileMenuBecomePartner =>
      'Do\'kon yoki usta sifatida qo\'shilish';

  @override
  String get tradeElektrik => 'Elektrik';

  @override
  String get tradeElektrikLoyihachi => 'Elektr loyihachi';

  @override
  String get tradeSantexnik => 'Santexnik';

  @override
  String get tradeMalyar => 'Malyar';

  @override
  String get tradeOboy => 'Oboy ustasi';

  @override
  String get tradeLaminat => 'Laminat ustasi';

  @override
  String get tradeBrigada => 'Brigada';

  @override
  String businessRejectedReason(String note) {
    return 'Sabab: $note';
  }

  @override
  String get shopProductsTitle => 'Mahsulotlarim';

  @override
  String get shopProductsEmpty =>
      'Hali mahsulot yo\'q. Rasm olib, birinchi mahsulotni qo\'shing.';

  @override
  String get shopProductsOpen => 'Mahsulotlarni boshqarish';

  @override
  String get shopProductVisible => 'Katalogda ko\'rinadi';

  @override
  String get shopProductEdit => 'Tahrirlash';

  @override
  String get shopProductName => 'Nomi';

  @override
  String get shopProductPrice => 'Narxi (so\'m)';

  @override
  String get shopProductSave => 'Saqlash';

  @override
  String get shopProductDelete => 'O\'chirish';

  @override
  String get shopProductDeleteConfirm =>
      'Mahsulot o\'chirilsin? Buni qaytarib bo\'lmaydi.';

  @override
  String get shopProductCancel => 'Bekor qilish';

  @override
  String get shopProductFailed =>
      'Amalni bajarib bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get shopProductNoPrice => 'Narx ko\'rsatilmagan';

  @override
  String get wallpaperTabFurniture => '3D modellar';

  @override
  String get wallpaperTabWallpapers => 'Oboylar';

  @override
  String get wallpapersEmpty =>
      'Hali oboy yo\'q. Rasm olib, birinchi oboyni qo\'shing.';

  @override
  String get wallpaperAddTitle => 'Oboy qo\'shish';

  @override
  String get wallpaperEditTitle => 'Oboyni tahrirlash';

  @override
  String get wallpaperPhotoHint =>
      'Oboyning naqshi aniq ko\'rinadigan, tekis rasm. Bu rasm Studio\'da devorga yopishtiriladi.';

  @override
  String get wallpaperCleaning => 'Rasm tozalanmoqda…';

  @override
  String get wallpaperCleaned => 'Tozalangan';

  @override
  String get wallpaperOriginal => 'Asl';

  @override
  String get wallpaperCleanedHint =>
      'Yorug\'lik tekislandi, yaltirash kamaydi, chetlari devorda ulanadi. Naqsh o\'zgarmaydi.';

  @override
  String get wallpaperBrightness => 'Yorqinlik';

  @override
  String get wallpaperRapport => 'Naqsh takrori (sm)';

  @override
  String get wallpaperRapportHint =>
      'Bir xil naqshlar orasidagi vertikal masofani kiriting. Bilmasangiz, bo‘sh qoldiring.';

  @override
  String get wallpaperRapportInvalid => '1 dan 200 sm gacha kiriting.';

  @override
  String get wallpaperWidthHint =>
      'Rulonning haqiqiy enini kiriting. Bu devordagi naqsh kengligini belgilaydi.';

  @override
  String get wallpaperPreserveTone => 'Surat yorqinligi (100%)';

  @override
  String get wallpaperHighGain =>
      'Avto rejim kulrang va kumush tuslarni oqartirishi mumkin. Naqsh xiralashsa, 100% ni tanlang.';

  @override
  String get wallpaperBrightnessHint =>
      'Yorqinlikni haqiqiy oboyga moslang. 100% surat yorqinligini saqlaydi.';

  @override
  String get wallpaperBrightnessReset => 'Qaytarish';

  @override
  String get wallpaperBrightnessAuto => 'Avto';

  @override
  String get wallpaperCleanFailed => 'Tozalab bo\'lmadi — asl rasm ishlatiladi';

  @override
  String get wallpaperSavedPending =>
      'Admin tasdiqlagach Studio\'da ko\'rinadi.';

  @override
  String get wallpaperUpdated => 'Saqlandi';

  @override
  String get wallpaperWidth => 'Eni (sm)';

  @override
  String get wallpaperLength => 'Rulon uzunligi (m)';

  @override
  String get wallpaperWidthInvalid => 'Eni 30 dan 150 sm gacha bo\'lsin';

  @override
  String get wallpaperLengthInvalid => 'Uzunlik 1 dan 50 m gacha bo\'lsin';

  @override
  String get wallpaperPriceInvalid => 'Narx 0 dan katta bo\'lsin';

  @override
  String get wallpaperNeedPhoto => 'Oboy rasmini tanlang';

  @override
  String get wallpaperRemoved => 'Olib tashlangan';

  @override
  String get wallpaperRestore => 'Qaytarish';

  @override
  String get wallpaperDeleteConfirm => 'Oboy Studio\'dan olib tashlansinmi?';

  @override
  String get wallpaperFailed =>
      'Oboyni saqlab bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String wallpaperSize(String width, String length) {
    return '$width sm × $length m';
  }

  @override
  String get doorModelType => '3D eshiklar';

  @override
  String get doorModelHint =>
      'Romsiz bitta eshik tabaqasini .glb formatida tanlang. Old tomondan qaraganda tutqich o‘ngda bo‘lsin. Tasdiqlangach, Studio’da eshikni bosib ushlab, modelni tanlang.';

  @override
  String get doorModelPick => '.glb fayl tanlash';

  @override
  String get doorModelInvalid => 'GLB 2.0 formatidagi eshik faylini tanlang.';

  @override
  String get doorModelWidth => 'Eni (sm)';

  @override
  String get doorModelHeight => 'Balandligi (sm)';

  @override
  String get doorModelDepth => 'Qalinligi (sm)';

  @override
  String get doorModelYaw => 'Modelni burish';

  @override
  String get doorModelSizeError =>
      'Eshikning eni, balandligi va qalinligini santimetrda kiriting.';

  @override
  String get doorModelSubmit => 'Eshikni tekshiruvga yuborish';

  @override
  String get doorModelFailed =>
      'Eshik yuklanmadi. Fayl va o‘lchamlarni tekshiring.';

  @override
  String get doorModelPhoto => 'Katalog uchun rasm (ixtiyoriy)';

  @override
  String get addProductTitle => 'Yangi model';

  @override
  String get addProductPhotoHint =>
      'Mebelning aniq rasmini oling (toza fon yaxshi). 3D modelni o\'zimiz yaratamiz.';

  @override
  String get addProductGallery => 'Galereyadan';

  @override
  String get addProductCamera => 'Kameradan';

  @override
  String get addProductCategory => 'Turi';

  @override
  String get addProductRoom => 'Xona';

  @override
  String get addProductRoomAll => 'Barcha xonalar';

  @override
  String get addProductPlacement => 'Joylashuvi';

  @override
  String get addProductSubmit => '3D model yaratish va qo\'shish';

  @override
  String get addProductBuilding =>
      '3D model yaratilmoqda… taxminan 1–2 daqiqa, ilovani yopmang';

  @override
  String get addProductUploading => 'Mahsulot do\'konga qo\'shilmoqda…';

  @override
  String get addProductDone =>
      'Mahsulot qo\'shildi. Admin tasdiqlagach katalogda ko\'rinadi.';

  @override
  String get addProductNeedPhoto => 'Avval rasm tanlang';

  @override
  String get addProductNeedName => 'Nomini kiriting';

  @override
  String get addProductFailed =>
      '3D modelni yaratib bo\'lmadi. Boshqa rasm bilan urinib ko\'ring.';

  @override
  String get addProductUnavailable => '3D model xizmati hozir mavjud emas';

  @override
  String get addProductLimit =>
      'Bugungi limit tugadi. Ertaga qayta urinib ko\'ring.';

  @override
  String get addProductTooMany =>
      'Tasdiqlanmagan mahsulotlar ko\'p. Ular ko\'rib chiqilishini kuting.';

  @override
  String get categoryDivan => 'Divan';

  @override
  String get categoryStol => 'Stol';

  @override
  String get categoryStul => 'Stul';

  @override
  String get categoryKaravot => 'Karavot';

  @override
  String get categoryShkaf => 'Shkaf';

  @override
  String get categoryLampa => 'Lampa';

  @override
  String get categoryBoshqa => 'Boshqa';

  @override
  String get roomMehmonxona => 'Mehmonxona';

  @override
  String get roomOshxona => 'Oshxona';

  @override
  String get roomYotoqxona => 'Yotoqxona';

  @override
  String get roomHammom => 'Hammom';

  @override
  String get roomBalkon => 'Balkon';

  @override
  String get roomBolalar => 'Bolalar xonasi';

  @override
  String get roomKabinet => 'Uy kabineti';

  @override
  String get wizardRoomTypeQuestion => 'Qanday xona?';

  @override
  String get wizardRoomTypeHint =>
      'Turi tanlansa, devorlar shu xonaning odatiy o\'lchamidan boshlanadi';

  @override
  String get scanReviewRoomType => 'Xona turi';

  @override
  String get scanReviewRoomTypeChange => 'O\'zgartirish';

  @override
  String get roomDahliz => 'Dahliz';

  @override
  String get roomOfis => 'Ofis';

  @override
  String get roomSinf => 'O\'quv xonasi';

  @override
  String get scanReviewRoomTypeUnknown =>
      'Skaner xona turini aniqlay olmadi. Qanday xona ekanini tanlang.';

  @override
  String get scanReviewRoomTypeRequired => 'Avval xona turini tanlang';

  @override
  String get placementPol => 'Polda';

  @override
  String get placementDevor => 'Devorda';

  @override
  String get placementShift => 'Shiftda';

  @override
  String get ustaLeadsTitle => 'Mijoz so\'rovlari';

  @override
  String get ustaLeadsOpen => 'Mijoz so\'rovlari';

  @override
  String get ustaLeadsEmpty =>
      'Hali so\'rov yo\'q. Mijozlar sizga smeta bilan murojaat qilganda shu yerda ko\'rinadi.';

  @override
  String get ustaLeadCall => 'Qo\'ng\'iroq qilish';

  @override
  String get ustaLeadNoPhone => 'Telefon ko\'rsatilmagan';

  @override
  String get ustaLeadClient => 'Mijoz';

  @override
  String ustaLeadEstimate(String total, int lines) {
    return 'Smeta: $total ($lines ta qator)';
  }

  @override
  String get leadStatusNew => 'Yangi';

  @override
  String get leadStatusViewed => 'Ko\'rildi';

  @override
  String get leadStatusContacted => 'Bog\'lanildi';

  @override
  String get leadStatusClosed => 'Yopildi';

  @override
  String get ustaLeadMarkViewed => 'Ko\'rildi';

  @override
  String get ustaLeadMarkContacted => 'Bog\'lanildi';

  @override
  String get ustaLeadMarkClosed => 'Yopish';

  @override
  String get ustaEditOpen => 'Profilni tahrirlash';

  @override
  String get ustaEditTitle => 'Usta profilim';

  @override
  String get ustaEditSave => 'Saqlash';

  @override
  String get ustaEditFailed => 'Saqlab bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get ustaLocationTitle => 'Xaritadagi joylashuv';

  @override
  String get ustaLocationNone => 'Xaritada joy tanlanmagan';

  @override
  String get ustaLocationPrivacy =>
      'Mijozlarga aniq manzil emas, taxminiy hudud ko\'rsatiladi.';

  @override
  String get ustaLocationPick => 'Xaritadan tanlash';

  @override
  String get ustaLocationChange => 'O\'zgartirish';

  @override
  String get locationPickerTitle => 'Joyni tanlang';

  @override
  String get locationPickerHint => 'Ish joyingizni xaritada bosing';

  @override
  String get locationPickerConfirm => 'Shu joyni tanlash';

  @override
  String get shopEditTitle => 'Do\'kon profili';

  @override
  String get addProductMoreAngles => 'Boshqa burchaklar (ixtiyoriy)';

  @override
  String get addProductMoreAnglesHint =>
      'Chap, orqa va o\'ng tomondan suratlar 3D modelni aniqroq qiladi.';

  @override
  String get addProductAngleLeft => 'Chap';

  @override
  String get addProductAngleBack => 'Orqa';

  @override
  String get addProductAngleRight => 'O\'ng';

  @override
  String get addProductAngleRemove => 'O\'chirish';

  @override
  String get shopInquiriesTitle => 'Mijoz murojaatlari';

  @override
  String get shopInquiriesOpen => 'Murojaatlar';

  @override
  String shopInquiriesOpenWithNew(int count) {
    return 'Murojaatlar ($count yangi)';
  }

  @override
  String get shopInquiriesEmpty =>
      'Hali murojaat yo\'q. Mijozlar mahsulotingiz haqida so\'rasa, shu yerda ko\'rinadi.';

  @override
  String shopInquiryProduct(String name) {
    return 'Mahsulot: $name';
  }

  @override
  String get shopStatsOpen => 'Statistika';

  @override
  String get shopStatsTitle => 'Do\'kon statistikasi';

  @override
  String get shopStatsProducts => 'Mahsulotlar';

  @override
  String get shopStatsApproved => 'Tasdiqlangan';

  @override
  String get shopStatsPending => 'Ko\'rib chiqilmoqda';

  @override
  String get shopStatsRejected => 'Rad etilgan';

  @override
  String get shopStatsVisible => 'Katalogda ko\'rinadi';

  @override
  String get shopStatsInquiries => 'Murojaatlar';

  @override
  String get shopStatsNewInquiries => 'Yangi murojaatlar';

  @override
  String get shopStatsPlacements => 'Xonalarga joylashtirilgan';

  @override
  String get shopStatsTop => 'Eng ko\'p tanlangan mahsulotlar';

  @override
  String get shopStatsTopEmpty => 'Hali ma\'lumot yo\'q.';

  @override
  String get mastersSendFailed => 'Yuborib bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String shopCheckoutUnlinkedLines(String names) {
    return 'Savatdagi ba\'zi mahsulotlar do\'kon katalogiga bog\'lanmagan, shuning uchun buyurtma berib bo\'lmaydi: $names. Ularni savatdan olib tashlang.';
  }

  @override
  String get shopPriceChangedTitle => 'Narx o\'zgardi';

  @override
  String shopPriceChangedLine(String name, String oldPrice, String newPrice) {
    return '$name: $oldPrice → $newPrice';
  }

  @override
  String shopPriceChangedNewTotal(String total) {
    return 'Yangi jami: $total';
  }

  @override
  String get shopPriceChangedConfirm => 'Yangi narxda buyurtma berish';

  @override
  String shopOrderOutOfStock(String dealer, String items) {
    return '$dealer: hozir do\'konda yo\'q — $items. Ular savatda qoldi.';
  }

  @override
  String shopOrderPartial(String dealer, String error) {
    return '$dealer buyurtmasi qabul qilinmadi: $error Qolgan buyurtmalar yuborildi.';
  }

  @override
  String get shopOrdersTitle => 'Buyurtmalar';

  @override
  String get shopOrdersOpen => 'Buyurtmalar';

  @override
  String get shopOrdersEmpty =>
      'Hali buyurtma yo\'q. Mijozlar buyurtma bersa, shu yerda ko\'rinadi.';

  @override
  String get shopOrderMarkGathering => 'Yig\'ilmoqda deb belgilash';

  @override
  String get shopOrderMarkOnTheWay => 'Yo\'lda deb belgilash';

  @override
  String get shopOrderMarkDelivered => 'Yetkazildi deb belgilash';

  @override
  String shopOrderAddressLine(String value) {
    return 'Manzil: $value';
  }

  @override
  String shopOrderPaymentLine(String value) {
    return 'To\'lov: $value';
  }

  @override
  String get shopOrderPayCash => 'Naqd (yetkazganda)';

  @override
  String get shopOrderPayCard => 'Karta (yetkazganda kuryerga)';

  @override
  String get tradePlitkachi => 'Plitkachi';

  @override
  String get tradeShtukatur => 'Shtukatur';

  @override
  String get tradeGipsokartonchi => 'Gipsokartonchi';

  @override
  String get tradeEshikOyna => 'Eshik-oyna ustasi';

  @override
  String get tradeIsitishKonditsioner => 'Isitish va konditsioner ustasi';

  @override
  String get tradeDemontaj => 'Demontajchi';

  @override
  String get ustaPortfolioOpen => 'Portfolio';

  @override
  String get ustaPortfolioTitle => 'Mening portfolioim';

  @override
  String get ustaPortfolioEmpty =>
      'Hali ish rasmlari yo\'q. Bajargan ishlaringizni qo\'shing.';

  @override
  String get ustaPortfolioAdd => 'Rasm qo\'shish';

  @override
  String get ustaPortfolioCaption => 'Izoh (ixtiyoriy)';

  @override
  String get ustaPortfolioUpload => 'Yuklash';

  @override
  String get ustaPortfolioDeleteConfirm =>
      'Rasm o\'chirilsin? Buni qaytarib bo\'lmaydi.';

  @override
  String get ustaPortfolioLoadFailed => 'Portfolioni yuklab bo\'lmadi.';

  @override
  String ustaLeadMessage(String message) {
    return 'Mijoz xabari: $message';
  }

  @override
  String get profileMenuDeleteAccount => 'Hisobni o\'chirish';

  @override
  String get deleteAccountTitle => 'Hisobni o\'chirasizmi?';

  @override
  String get deleteAccountBody =>
      'Hisobingiz bilan birga barcha loyihalaringiz, rasmlaringiz, buyurtmalaringiz hamda do\'koningiz yoki usta profilingiz o\'chiriladi. Bu doimiy va uni qaytarib bo\'lmaydi.';

  @override
  String get deleteAccountPasswordLabel => 'Parol';

  @override
  String get deleteAccountPasswordHint =>
      'Telefon kodi, Google yoki Apple orqali kirgan bo\'lsangiz, bo\'sh qoldiring';

  @override
  String get deleteAccountDone => 'Hisobingiz o\'chirildi';

  @override
  String scanFailedReason(String reason) {
    return 'Sabab: $reason';
  }

  @override
  String get shopCategoryBoyoq => 'Bo\'yoq';

  @override
  String get shopCategoryOboy => 'Oboy';

  @override
  String get shopCategoryLaminat => 'Laminat';

  @override
  String get shopCategoryKafel => 'Kafel';

  @override
  String get shopCategoryParket => 'Parket';

  @override
  String get shopCategoryGips => 'Gips';

  @override
  String get shopCategorySement => 'Sement';

  @override
  String get shopCategorySantexnika => 'Santexnika';

  @override
  String get shopCategoryElektr => 'Elektr';

  @override
  String get shopCategoryEshik => 'Eshik';

  @override
  String get shopCategoryDeraza => 'Deraza';

  @override
  String get tradeBoshqa => 'Boshqa usta';

  @override
  String get qualityTierEkonom => 'Ekonom';

  @override
  String get qualityTierStandart => 'Standart';

  @override
  String get qualityTierPremium => 'Premium';

  @override
  String get estimateOpen3dStudio => '3D Studio';

  @override
  String get actionDelete => 'O\'chirish';

  @override
  String get mapAttribution => '© OpenStreetMap hissadorlari';

  @override
  String get pushPromptTitle => 'Xabar beraylikmi?';

  @override
  String get pushPromptBody =>
      'Dizayningiz tayyor bo\'lganda yoki buyurtma holati o\'zgarganda xabar beramiz.';

  @override
  String get pushPromptYes => 'Ha';

  @override
  String get pushPromptLater => 'Keyinroq';

  @override
  String get settingsNotificationsTitle => 'Bildirishnomalar';

  @override
  String get settingsNotificationsOn => 'Yoqilgan';

  @override
  String get settingsNotificationsOff => 'O\'chirilgan';

  @override
  String get pushChannelName => 'Andoza yangiliklari';

  @override
  String get sharePinTitle => 'Pinterest pin';

  @override
  String get sharePinChooseRoom => 'Qaysi xonaga qo\'llaymiz?';

  @override
  String get sharePinHint => 'Studio\'dagi AI dizayner shu pin bilan ochiladi.';

  @override
  String get sharePinNoRooms =>
      'Hali xona yo\'q. Avval \"+\" orqali xona qo\'shing.';

  @override
  String get sharePinNotPin => 'Bu Pinterest pin havolasi emas';

  @override
  String get sharePinNotPinHint =>
      'Pinterest ilovasida pinni oching va \"Ulashish\" → Andoza AI ni tanlang.';

  @override
  String get furnitureStylesLabel => 'Uslublar';

  @override
  String get furnitureStylesAll => 'Hamma uslubga mos';

  @override
  String get furnitureStyleNeoklassika => 'Neoklassika';

  @override
  String get furnitureStyleKlassik => 'Klassik';

  @override
  String get furnitureStyleZamonaviy => 'Zamonaviy';

  @override
  String get furnitureStyleHitech => 'Hi-Tech';

  @override
  String get furnitureStyleMinimalist => 'Minimalist';

  @override
  String get furnitureStyleSkandinav => 'Skandinav';

  @override
  String get furnitureStyleLoft => 'Loft';

  @override
  String get furnitureStyleMilliy => 'Milliy';

  @override
  String get estimateFloorStandIn =>
      'Pol mahsuloti tanlanmagan — narx do\'kondagi o\'rtacha poldan olindi (taxminiy).';

  @override
  String get scanChoiceOneRoom => 'Bitta xona';

  @override
  String get scanChoiceFlat => 'Bir nechta xona (kvartira)';

  @override
  String get scanChoiceFlatHint =>
      'Xonalarni ketma-ket skanerlang — ular rejada o\'z joyiga tushadi';

  @override
  String get scanModeTitle => 'Skaner turi';

  @override
  String get scanModeSimpleTitle => 'Oddiy';

  @override
  String get scanModeSimpleBody => 'Xona o\'lchami, deraza va eshik';

  @override
  String get scanModeSimpleNote => 'Tezroq: rasm olinmaydi';

  @override
  String get scanModeRealTitle => 'Real';

  @override
  String get scanModeRealBody =>
      'Xonaning haqiqiy ranglari va jihozlari, 3D\'da real ko\'rinish';

  @override
  String get scanModeRealNote => 'Devor, pol va shipni ham suratga oladi';

  @override
  String get scanModeStart => 'Skanerni boshlash';

  @override
  String get scanNextRoom => 'Keyingi xona';

  @override
  String get scanFinish => 'Tugatish';

  @override
  String scanRoomN(int n) {
    return '$n-xona';
  }

  @override
  String get flatReviewTitle => 'Skanerlangan xonalar';

  @override
  String get flatReviewRoomName => 'Xona nomi';

  @override
  String get flatReviewContinue => 'Studiyada ochish';

  @override
  String flatReviewPartial(int n) {
    return 'Skaner to\'xtadi — $n ta xona saqlandi';
  }

  @override
  String flatReviewDropped(int n) {
    return '$n ta xona o\'qilmadi va qo\'shilmadi';
  }

  @override
  String flatReviewSavedSome(int saved, int total) {
    return '$total ta xonadan $saved tasi saqlandi — qolganlarini qayta skanerlang';
  }

  @override
  String get loginWithApple => 'Apple bilan kirish';

  @override
  String get loginAppleFailed =>
      'Apple orqali kirib bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get reportAction => 'Shikoyat qilish';

  @override
  String get reportTitle => 'Shikoyat';

  @override
  String get reportHint =>
      'Nima noto\'g\'ri? Shikoyatingizni moderatorlar ko\'rib chiqadi.';

  @override
  String get reportReasonSpam => 'Spam yoki reklama';

  @override
  String get reportReasonInappropriate => 'Nomaqbul kontent';

  @override
  String get reportReasonFraud => 'Firibgarlik';

  @override
  String get reportReasonOther => 'Boshqa';

  @override
  String get reportDetails => 'Izoh (ixtiyoriy)';

  @override
  String get reportSend => 'Yuborish';

  @override
  String get reportSent => 'Rahmat! Shikoyatingiz yuborildi.';

  @override
  String get blockUstaAction => 'Bloklash';

  @override
  String get blockUstaTitle => 'Ustani bloklaysizmi?';

  @override
  String get blockUstaBody =>
      'U endi xaritada va ro\'yxatda sizga ko\'rinmaydi.';

  @override
  String get blockUstaConfirm => 'Bloklash';

  @override
  String get blockUstaDone => 'Usta bloklandi';

  @override
  String get shopFurnitureSection => 'Mebel';

  @override
  String get shopFurnitureEstimatedPrice => 'Taxminiy narx';

  @override
  String get shopFurnitureNoPrice => 'Narxi kelishiladi';

  @override
  String storePageOpen(String name) {
    return '$name do\'koni';
  }

  @override
  String get storeLoadFailed => 'Do\'konni ochib bo\'lmadi';

  @override
  String get storeCall => 'Qo\'ng\'iroq';

  @override
  String get storeTelegram => 'Telegram';

  @override
  String get storeNoProducts => 'Bu do\'konda hozircha mahsulot yo\'q';

  @override
  String get storeReport => 'Do\'kon haqida shikoyat';

  @override
  String get furnitureSize => 'O\'lchami';

  @override
  String furnitureSizeValue(String size) {
    return '$size sm';
  }

  @override
  String get furniturePlaceInRoom => 'Xonamga qo\'yish';

  @override
  String get furniturePickRoom => 'Qaysi xonaga qo\'yamiz?';

  @override
  String get furnitureNoRooms => 'Avval xona yarating yoki skanerlang';

  @override
  String get furnitureNoModel =>
      'Bu mahsulotning 3D modeli yo\'q, uni xonaga qo\'yib bo\'lmaydi';

  @override
  String get furnitureLoadFailed => 'Mahsulotni ochib bo\'lmadi';

  @override
  String get profileMenuMebel => 'Mebel ishlab chiqarish';

  @override
  String get profileMenuMebelHint =>
      'Ustaxonalar uchun: shkaf detallari, kromka va narx';

  @override
  String get mebelExportFailed => 'Faylni ochib bo\'lmadi';

  @override
  String get scanHintStart => 'Xonani sekin aylanib skanerlang';

  @override
  String get scanCoachMoveCloser => 'Telefonni devorga yaqinroq tuting';

  @override
  String get scanCoachMoveAway => 'Telefonni devordan birozroq uzoqlashtiring';

  @override
  String get scanCoachSlowDown =>
      'Juda tez harakatlanyapsiz — sekinroq aylaning';

  @override
  String get scanCoachTurnOnLight => 'Xona qorong\'i — yorug\'likni yoqing';

  @override
  String get scanCoachLowTexture =>
      'Bu yuza silliq/bir xil — kamerani boshqa tomonga burang';

  @override
  String get scanCoachGood =>
      'Zo\'r ketyapti — xonani shu tezlikda aylanib chiqing';

  @override
  String get scanCoachKeepGoing => 'Skanerlashda davom eting';

  @override
  String get scanFinishHint => 'Devorlar rangini ham olyapmiz';

  @override
  String scanWallCoverage(String done, String total) {
    return 'Devor rangi: $done/$total';
  }

  @override
  String get scanGuideTitle => 'Bu devorlarga 2 soniya qarating';

  @override
  String get scanGuideLeft => '← Chapga buriling';

  @override
  String get scanGuideRight => 'O\'ngga buriling →';

  @override
  String get scanGuideBehind => '↻ Orqaga o\'giriling';

  @override
  String get scanGuideAhead =>
      'Devorga 1–3 m dan to\'g\'ri qarab, qimirlamay turing';

  @override
  String get scanGuideSkip => 'O\'tkazib yuborish';

  @override
  String get scanGuideFloorTitle => 'Polga 2 soniya qarating';

  @override
  String get scanGuideFloor => '↓ Telefonni pastga, polga qarating';

  @override
  String get scanGuideCeilingTitle => 'Shipga 2 soniya qarating';

  @override
  String get scanGuideCeiling => '↑ Telefonni yuqoriga, shipga qarating';

  @override
  String get errorNoInternet => 'Internet aloqasi yo\'q. Ulanishni tekshiring.';

  @override
  String get errorTimeout => 'Server javob bermadi. Qayta urinib ko\'ring.';

  @override
  String get errorValidation =>
      'Kiritilgan ma\'lumotlar noto\'g\'ri. Tekshirib, qaytadan kiriting.';

  @override
  String get errorSession => 'Sessiya tugadi. Iltimos, qaytadan kiring.';

  @override
  String get errorForbidden => 'Bu amalni bajarishga ruxsatingiz yo\'q.';

  @override
  String get errorNotFound => 'Ma\'lumot topilmadi.';

  @override
  String get errorConflict =>
      'Ma\'lumotlarda ziddiyat yuz berdi. Iltimos, qaytadan urinib ko\'ring.';

  @override
  String get errorServer =>
      'Serverda xatolik yuz berdi. Birozdan so\'ng urinib ko\'ring.';

  @override
  String get errorGeneric => 'Xatolik yuz berdi. Qayta urinib ko\'ring.';

  @override
  String get projectMenuTooltip => 'Loyiha amallari';

  @override
  String get projectRename => 'Nomini o\'zgartirish';

  @override
  String get projectRooms => 'Xonalar';

  @override
  String get projectDelete => 'Loyihani o\'chirish';

  @override
  String get projectDefaultName => 'Mening uyim';

  @override
  String get projectRenameTitle => 'Loyiha nomi';

  @override
  String get roomRenameTitle => 'Xona nomi';

  @override
  String get projectDeleteTitle => 'Loyihani o\'chirasizmi?';

  @override
  String projectDeleteBody(String name, int rooms) {
    return '«$name» va undagi $rooms ta xona butunlay o\'chiriladi. Buni qaytarib bo\'lmaydi.';
  }

  @override
  String get roomDeleteTitle => 'Xonani o\'chirasizmi?';

  @override
  String roomDeleteBody(String name) {
    return '«$name» xonasi va uning dizayni butunlay o\'chiriladi. Buni qaytarib bo\'lmaydi.';
  }

  @override
  String roomMenuTooltip(String name) {
    return '«$name» amallari';
  }

  @override
  String get openingWidthCm => 'Eni (sm)';

  @override
  String get openingHeightCm => 'Bo\'yi (sm)';

  @override
  String get openingSillCm => 'Deraza tagi (sm)';

  @override
  String get openingSave => 'Saqlash';

  @override
  String get openingDelete => 'O\'chirish';

  @override
  String openingSizeCm(String width, String height) {
    return '$width×$height sm';
  }

  @override
  String get openingOffsetCm => 'Chapdan (sm)';

  @override
  String get scanReviewOpeningsTitle => 'Eshik va derazalar';

  @override
  String get scanReviewOpeningAdd => '+ Qo\'shish';

  @override
  String get scanReviewPickWall => 'Qaysi devorga?';

  @override
  String get scanReviewOpeningsEmpty => 'Hali eshik yoki deraza yo\'q';

  @override
  String get roomThumbnailScanBadge => 'SKAN';

  @override
  String get homeTourNewProjectTitle => 'Yangi loyiha';

  @override
  String get homeTourNewProjectBody =>
      'Xonani LiDAR bilan skanerlang, o\'lchamlarini yozing yoki shaklini chizing';

  @override
  String get homeTourResumeTitle => 'Davom etish';

  @override
  String get homeTourResumeBody =>
      '3D Studio\'ni ochadi: pol, devor, mebel, santexnika va boshqalarni shu yerda tanlaysiz';

  @override
  String get homeTourEstimateTitle => 'Smeta';

  @override
  String get homeTourEstimateBody =>
      'Ta\'mir taxminan qanchaga tushishi. Batafsil smeta Studio\'da';

  @override
  String get homeTourShopTitle => 'Do\'kon';

  @override
  String get homeTourShopBody => 'Materiallar va mebel, do\'konlardan';

  @override
  String get homeTourMastersTitle => 'Ustalar';

  @override
  String get homeTourMastersBody =>
      'Elektrik, santexnik, plitkachi va boshqa ustalar, xaritada va ro\'yxatda';

  @override
  String get homeTourHelpTitle => 'Qo\'llanma';

  @override
  String get homeTourHelpBody =>
      'Bu qo\'llanmani istalgan payt shu yerdan qayta ko\'ring';

  @override
  String get tourNext => 'Keyingi';

  @override
  String get tourSkip => 'O\'tkazib yuborish';

  @override
  String get tourDone => 'Tushunarli';

  @override
  String get tourHelpTooltip => 'Qo\'llanma';

  @override
  String tourStepOf(int current, int total) {
    return '$current/$total';
  }

  @override
  String get loginContinueAsGuest => 'Ro\'yxatdan o\'tmasdan davom etish';

  @override
  String get loginContinueAsGuestHint =>
      'Xonalaringiz bu qurilmada mehmon sifatida saqlanadi.';

  @override
  String get guestSessionFailed =>
      'Hozir ulanib bo\'lmadi. Qayta urinib ko\'ring yoki tizimga kiring.';

  @override
  String get guestSheetTitle => 'Bu imkoniyat uchun ro\'yxatdan o\'ting';

  @override
  String get guestSheetBody =>
      'Xonalaringiz saqlanib qoladi va hisobingizga o\'tadi.';

  @override
  String get guestSheetSignUp => 'Ro\'yxatdan o\'tish';

  @override
  String get guestSheetLater => 'Keyinroq';

  @override
  String get guestFeatureAiDesign => 'AI dizayner';

  @override
  String get guestFeatureAiBuild => 'AI quruvchi';

  @override
  String get guestFeatureRender => 'Fotoreal render';

  @override
  String get guestFeatureSmetaAsk => 'Smeta bo\'yicha savol';

  @override
  String get guestFeatureMebelAi => 'Mebel AI';

  @override
  String get guestFeaturePhotoModel => 'Fotodan 3D model';

  @override
  String get guestFeatureContact => 'Usta yoki do\'kon bilan bog\'lanish';

  @override
  String get guestFeatureOrder => 'Buyurtma';

  @override
  String get guestFeatureWorkshopLink => 'Ustaxona havolasi';

  @override
  String get guestFeatureBusiness => 'Sotuvchi va usta bo\'limi';

  @override
  String get guestFeatureMarketPrices => 'Do\'kon katalogi narxlari';

  @override
  String get profileGuestTitle => 'Mehmon';

  @override
  String get profileGuestBody =>
      'Siz ro\'yxatdan o\'tmagansiz. Ilovani o\'chirsangiz, xonalaringiz yo\'qoladi.';

  @override
  String get profileGuestCta => 'Ro\'yxatdan o\'tish yoki kirish';

  @override
  String get profileGuestDelete => 'Mehmon ma\'lumotlarini o\'chirish';

  @override
  String get guestDeleteConfirm =>
      'Barcha xonalaringiz o\'chiriladi. Buni qaytarib bo\'lmaydi.';

  @override
  String guestMergedRooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count xona akkauntingizga qo\'shildi',
    );
    return '$_temp0';
  }

  @override
  String get estimateGuestPricesNote =>
      'Narxlar taxminiy. Ro\'yxatdan o\'tsangiz, aniqlashtiriladi.';

  @override
  String get loginForgotPassword => 'Parolni unutdingizmi?';

  @override
  String get forgotPasswordUnavailable =>
      'Hozircha parolni ilovaning o\'zida tiklab bo\'lmaydi.';

  @override
  String get forgotPasswordUseSocial =>
      'Hisobni Google yoki Apple orqali ochgan bo\'lsangiz, o\'sha tugma bilan kiring.';

  @override
  String get forgotPasswordContactSupport => 'Yordamga yozish';

  @override
  String get arScanDoor => 'Eshik';

  @override
  String get arScanWindow => 'Deraza';

  @override
  String get arScanOpeningTooNarrow => 'Juda tor — burchakni kengroq torting';

  @override
  String get arScanOpeningOverlap =>
      'Bu joyda allaqachon eshik yoki deraza bor';

  @override
  String get arScanAimWallBase =>
      'Nishonni eshik ostidagi polga, devor tagiga olib boring';

  @override
  String get arScanAddOpenings => 'Eshik/deraza qo\'shish';

  @override
  String get arScanOpeningsDone => 'Tayyor';

  @override
  String get arScanPlacePoint => 'Nuqta qo\'yish';

  @override
  String get arScanDoorStartHint =>
      'Nishonni eshikning bir chetidagi polga, devor tagiga qo\'ying';

  @override
  String get arScanWindowStartHint =>
      'Nishonni derazaning bir burchagiga qo\'ying';

  @override
  String get arScanStretchHint =>
      'Telefonni qarama-qarshi burchakka buring, so\'ng «Tasdiqlash»ni bosing';

  @override
  String get arScanAimWall => 'Nishonni devorga qarating';

  @override
  String get arScanOpeningTooShort => 'Juda past — burchakni balandroq torting';

  @override
  String get arScanChooseDoorType => 'Eshik turini tanlang';

  @override
  String get arScanDoorTypeTitle => 'Eshik turi';

  @override
  String get arScanDoorOrientationTitle => 'Eshik qayerga ochiladi';

  @override
  String get arScanDoorPictureHint => 'Xona ichidan eshikka qaraganingizdek';

  @override
  String get arScanDoorKindOpening => 'Eshiksiz o\'tish joyi';

  @override
  String get arScanDoorKindHinged => 'Bir tabaqali';

  @override
  String get arScanDoorKindDoubleHinged => 'Ikki tabaqali';

  @override
  String get arScanDoorKindSliding => 'Surma';

  @override
  String get arScanDoorKindDoubleSliding => 'Ikki tabaqali surma';

  @override
  String get arScanDoorLeftIn => 'Ilgagi chapda, xonaga ochiladi';

  @override
  String get arScanDoorRightIn => 'Ilgagi o\'ngda, xonaga ochiladi';

  @override
  String get arScanDoorLeftOut => 'Ilgagi chapda, tashqariga ochiladi';

  @override
  String get arScanDoorRightOut => 'Ilgagi o\'ngda, tashqariga ochiladi';

  @override
  String get arScanDoorRotationLeft => 'Ilgagi chapda, ikki tomonga';

  @override
  String get arScanDoorRotationRight => 'Ilgagi o\'ngda, ikki tomonga';

  @override
  String get arScanDoorInside => 'Xonaga ochiladi';

  @override
  String get arScanDoorOutside => 'Tashqariga ochiladi';

  @override
  String get arScanDoorBothWays => 'Ikki tomonga ochiladi';

  @override
  String get arScanDoorSlideLeft => 'Chapga suriladi';

  @override
  String get arScanDoorSlideRight => 'O\'ngga suriladi';

  @override
  String get newProjectTaskSubtitle => 'Xonangizni qanday kiritamiz?';

  @override
  String get newProjectSelfTitle => 'Xonamni o\'zim chizaman';

  @override
  String get newProjectSelfCaption => 'Eni, bo\'yi va balandligini yozasiz';

  @override
  String get newProjectSelfTime => 'Taxminan 1–2 daqiqa';

  @override
  String get newProjectAnyPhone => 'Har qanday telefon';

  @override
  String get newProjectSelfResult => '3D xona va taxminiy smeta';

  @override
  String get newProjectCameraTitle => 'Xonamni kamera orqali o\'lchayman';

  @override
  String get newProjectCameraCaption => 'Telefonni xona bo\'ylab aylantirasiz';

  @override
  String get newProjectCameraTime => 'Taxminan 2–5 daqiqa';

  @override
  String get newProjectCameraDeviceIphone => 'iPhone Pro (LiDAR)';

  @override
  String get newProjectCameraDeviceOk => 'Sizning telefoningiz mos';

  @override
  String get newProjectCameraDeviceNoLidar =>
      'iPhone 12 Pro yoki yangirog\'i kerak';

  @override
  String get newProjectCameraDeviceAndroid => 'ARCore qo\'llaydigan telefon';

  @override
  String get newProjectCameraResult => 'Aniq shakl, eshik va derazalar';

  @override
  String get newProjectTemplateTitle =>
      'Tayyor xona namunasi orqali boshlayman';

  @override
  String get newProjectTemplateCaption =>
      'Odatiy o\'lchamni tanlab, keyin o\'zgartirasiz';

  @override
  String get newProjectTemplateTime => 'Taxminan 30 soniya';

  @override
  String get newProjectTemplateResult => 'Darhol taxminiy smeta';

  @override
  String get newProjectTimeLabel => 'Vaqt';

  @override
  String get newProjectDeviceLabel => 'Qurilma';

  @override
  String get newProjectResultLabel => 'Natija';

  @override
  String get quickRoomTitle => 'Xona o\'lchamlari';

  @override
  String get quickRoomType => 'Xona turi';

  @override
  String get quickRoomWidth => 'Eni (m)';

  @override
  String get quickRoomLength => 'Bo\'yi (m)';

  @override
  String get quickRoomHeight => 'Balandligi (m)';

  @override
  String quickRoomOutOfRange(String min, String max) {
    return '$min–$max m oralig\'ida kiriting';
  }

  @override
  String get quickRoomFloorArea => 'pol maydoni';

  @override
  String get quickRoomOpenings => 'Eshik va derazalarni qo\'shish';

  @override
  String get quickRoomOpeningsHint =>
      'Ixtiyoriy: har devorni alohida o\'lchab, smetani aniqlashtiradi';

  @override
  String get quickRoomDrawShape =>
      'Xona to\'rtburchak emasmi? Shaklini chizing';

  @override
  String get quickRoomStartDesign => 'Bezashni boshlash (3D)';

  @override
  String get templatesTitle => 'Tayyor namuna';

  @override
  String get templatesFlatHeader => 'Butun kvartira (korobka)';

  @override
  String templatesFlatName(int count) {
    return '$count xonali kvartira';
  }

  @override
  String templatesFlatArea(String area, int rooms) {
    return '~$area m² · xonalar: $rooms';
  }

  @override
  String get templatesRoomHeader => 'Bitta xona';

  @override
  String get templatesApproxNote =>
      'Hammasi taxminiy — keyin o\'zgartirasiz. Koridor hisobga olinmagan.';

  @override
  String get templatesCreating => 'Kvartira yaratilmoqda…';

  @override
  String get templatesCreateFailed =>
      'Kvartirani yaratib bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get templateEstimateTitle => 'Kvartira smetasi';

  @override
  String get templateEstimateTotal => 'Taxminiy jami';

  @override
  String get templateEstimateNote =>
      'Namuna o\'lchamlari bo\'yicha taxminiy hisob. Xonani Studio\'da o\'zgartirsangiz, smeta yangilanadi.';

  @override
  String get templateEstimateFailed => 'Smetani hisoblab bo\'lmadi';

  @override
  String get templateEstimateHome => 'Bosh sahifaga';

  @override
  String get addTypeTitle => 'Nima qo\'shasiz?';

  @override
  String get addTypeFurniture => 'Mebel';

  @override
  String get addTypeFurnitureHint =>
      'Mebel rasmini yoki 3D eshik faylini yuklang';

  @override
  String get addTypeWallpaper => 'Oboy';

  @override
  String get addTypeWallpaperHint => 'Rasm, narx, rulon o\'lchami';

  @override
  String get sellerHomeTitle => 'Mening do\'konim';

  @override
  String get sellerHomeSeeAll => 'Hammasini ko\'rish';

  @override
  String get sellerHomeAdd => 'Qo\'shish';

  @override
  String get wallpaperApprovedPhotoLocked =>
      'Tasdiqlangan oboy rasmini almashtirib bo\'lmaydi — yangi oboy qo\'shing.';

  @override
  String get wallpaperRejectedResubmit =>
      'Saqlangach qayta tekshiruvga yuboriladi.';

  @override
  String get wizardWallLengthField => 'Aniq uzunlik';

  @override
  String get quickRoomProjectName => 'Loyiha nomi';

  @override
  String get guestStudioNudge =>
      'Siz mehmon sifatida ishlayapsiz. Ro\'yxatdan o\'tsangiz, xonalaringiz hisobingizda saqlanadi va boshqa qurilmada ham ochiladi.';

  @override
  String get navAddProduct => 'Mahsulot qo\'shish';

  @override
  String get sellerModeToBuyer => 'Xaridor rejimiga o\'tish';

  @override
  String get sellerModeToBuyerHint => 'Studio va loyihalaringiz';

  @override
  String get sellerModeToSeller => 'Sotuvchi rejimiga qaytish';

  @override
  String get sellerModeToSellerHint =>
      'Do\'koningiz, mahsulotlar va buyurtmalar';

  @override
  String get ustaModeToUsta => 'Usta rejimiga qaytish';

  @override
  String get ustaModeToUstaHint => 'So\'rovlar, portfolio va loyihalaringiz';

  @override
  String get sellerPanelStats => 'Statistika';

  @override
  String get sellerPanelOrdersEmpty => 'Hali buyurtma yo\'q';

  @override
  String sellerPanelOrderItems(int count) {
    return '$count ta mahsulot';
  }

  @override
  String get sellerStatCatalog => 'Katalogda';

  @override
  String get sellerStatReview => 'Tekshiruvda';

  @override
  String get sellerStatInquiries => 'Murojaatlar';

  @override
  String get sellerStatPlacements => 'Xonalarda';

  @override
  String sellerAttentionRejected(int count) {
    return '$count ta mahsulot rad etildi — ko\'rib chiqing';
  }

  @override
  String get sellerProductsFilterAll => 'Hammasi';

  @override
  String get sellerProductsFilterEmpty => 'Bu holatda mahsulot yo\'q';

  @override
  String get sellerProductNoPrice => 'Narx yo\'q';

  @override
  String navBadgeSemantic(String label, int count) {
    return '$label, $count ta yangi';
  }

  @override
  String get navOrders => 'Buyurtmalar';

  @override
  String get navInquiries => 'Murojaatlar';

  @override
  String get navAddWork => 'Ish qo\'shish';

  @override
  String get navAddWorkSemantic => 'Portfolioga ish qo\'shish';

  @override
  String get navAddWorkShort => 'Ish';

  @override
  String get navNewProjectShort => 'Loyiha';

  @override
  String get ustaPanelStatNew => 'Yangi';

  @override
  String get ustaPanelStatTotal => 'Jami so\'rov';

  @override
  String get ustaPanelStatPortfolio => 'Portfolio';

  @override
  String get ustaPanelRecent => 'Oxirgi so\'rovlar';

  @override
  String get ustaPanelNoLeads => 'Hali so\'rov yo\'q';

  @override
  String get ustaPanelNoLeadsHint =>
      'Portfolio to\'liq bo\'lsa, mijozlar tezroq yozadi';

  @override
  String get ustaPanelPortfolioEmpty =>
      'Ishlaringiz rasmini qo\'shing — mijozlar shunga qarab tanlaydi';

  @override
  String get ustaPanelProjects => 'Mening loyihalarim';

  @override
  String get ustaPanelRejectedFix => 'Tuzatib qayta yuborish';

  @override
  String get portfolioUploading => 'Yuklanmoqda…';

  @override
  String get portfolioUploaded => 'Ish portfolioga qo\'shildi';

  @override
  String get appModeHintSeller =>
      'Endi sizda sotuvchi menyusi. Xaridor rejimiga Profil\'dan yoki tepadagi belgidan o\'tishingiz mumkin';

  @override
  String get appModeHintUsta =>
      'Endi sizda usta menyusi. Xaridor rejimiga Profil\'dan yoki tepadagi belgidan o\'tishingiz mumkin';

  @override
  String get appModeBuyer => 'Xaridor';

  @override
  String get appModeSeller => 'Sotuvchi';

  @override
  String get appModeUsta => 'Usta';

  @override
  String get appModeSheetTitle => 'Rejimni tanlang';

  @override
  String get appModeSwitcherTooltip => 'Rejimni almashtirish';

  @override
  String get scanReviewScreenSetAside => 'Televizorga o\'xshaydi, qo\'shilmadi';

  @override
  String scanReviewScreensNote(int count) {
    return 'Televizorga o\'xshash $count ta deraza rejaga qo\'shilmadi. Haqiqiy deraza bo\'lsa, «Bu deraza» ni bosing.';
  }

  @override
  String get scanReviewKeepWindow => 'Bu deraza';

  @override
  String scanReviewCeilingScanned(String value) {
    return 'Skan: $value';
  }

  @override
  String scanReviewArea(String area) {
    return '$area m²';
  }

  @override
  String get furnitureTypeOshxona => 'Oshxona mebeli';

  @override
  String get furnitureTypeKaravot => 'Yotoqxona mebeli';

  @override
  String get furnitureTypeDivan => 'Divan / kreslo';

  @override
  String get furnitureTypeStol => 'Stol';

  @override
  String get furnitureTypeStul => 'Stul';

  @override
  String get furnitureTypeShkaf => 'Shkaf / javon';

  @override
  String get furnitureTypeBolalar => 'Bolalar mebeli';

  @override
  String get furnitureTypeOfis => 'Ofis mebeli';

  @override
  String get furnitureTypeHammom => 'Hammom mebeli';

  @override
  String get furnitureTypeLampa => 'Lyustra va chiroqlar';

  @override
  String get furnitureTypeBoshqa => 'Boshqa';

  @override
  String get addProductType => 'Turi';

  @override
  String get addProductNeedType => 'Model turini tanlang';

  @override
  String get finishAddTileTitle => 'Kafel qo\'shish';

  @override
  String get finishAddBoardTitle => 'Parket / laminat qo\'shish';

  @override
  String get finishEditTitle => 'Mahsulotni tahrirlash';

  @override
  String get finishPhotoHint =>
      'Yuzasini yaqindan, tekis yorug\'likda suratga oling';

  @override
  String get finishNeedPhoto => 'Rasm qo\'shing';

  @override
  String get finishFinish => 'Yuzasi';

  @override
  String get finishGlossy => 'Glyanets';

  @override
  String get finishMatte => 'Mat';

  @override
  String get finishNeedFinish => 'Yuzasini tanlang';

  @override
  String get finishSize => 'O\'lchami';

  @override
  String get finishSizeOther => 'Boshqa';

  @override
  String get finishSizeW => 'Eni, sm';

  @override
  String get finishSizeH => 'Bo\'yi, sm';

  @override
  String get finishNeedSize => 'O\'lchamini tanlang';

  @override
  String get finishSizeInvalid => '5 dan 200 sm gacha';

  @override
  String get finishWhere => 'Qayerga';

  @override
  String get finishPol => 'Pol';

  @override
  String get finishDevor => 'Devor';

  @override
  String get finishBoth => 'Ikkalasiga';

  @override
  String get finishNeedWhere => 'Qayerga ekanini tanlang';

  @override
  String get finishPrice => 'Narxi, so\'m/m²';

  @override
  String get finishNeedPrice => 'Narxini kiriting';

  @override
  String get finishPriceInvalid => '1 000 dan 20 000 000 so\'mgacha';

  @override
  String get finishBoardType => 'Turi';

  @override
  String get finishParket => 'Parket';

  @override
  String get finishLaminat => 'Laminat';

  @override
  String get finishNeedBoardType => 'Turini tanlang';

  @override
  String get finishThickness => 'Qalinligi, mm (ixtiyoriy)';

  @override
  String get finishThicknessInvalid => '2 dan 30 mm gacha';

  @override
  String get photoPickFailed => 'Rasmni ochib bo\'lmadi. Yana bir bor bosing.';

  @override
  String get finishFaceSize => 'Rasmdagi pol o\'lchami (ixtiyoriy)';

  @override
  String get finishFaceHint =>
      'Rasm polning qancha joyini ko\'rsatadi, mm. Studiya rasmni shu o\'lchamda yotqizadi.';

  @override
  String get finishFaceW => 'Eni, mm';

  @override
  String get finishFaceH => 'Bo\'yi, mm';

  @override
  String get finishFaceInvalid => 'Eni va bo\'yi birga, 50–5000 mm';

  @override
  String get finishSentForReview => 'Tekshiruvga yuborildi';

  @override
  String get finishUpdated => 'Saqlandi';

  @override
  String get finishPhotoLocked =>
      'Tasdiqlangan mahsulot rasmini almashtirib bo\'lmaydi — yangisini qo\'shing.';

  @override
  String get finishRejectedResubmit =>
      'Rad etilgan. Saqlasangiz, qayta tekshiruvga yuboriladi.';

  @override
  String get finishRecheckTitle => 'Qayta tekshiruv';

  @override
  String get finishRecheckBody =>
      'Narx yoki xususiyat o\'zgarsa, mahsulot qayta tekshiruvga tushadi';

  @override
  String get finishRecheckConfirm => 'Davom etish';

  @override
  String get finishFailed => 'Saqlab bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get addTypeTile => 'Kafel';

  @override
  String get addTypeTileHint => 'Glyanets yoki mat, o\'lcham, m² narx';

  @override
  String get addTypeBoard => 'Parket / laminat';

  @override
  String get addTypeBoardHint => 'Parket yoki laminat, m² narx';

  @override
  String get shopTabFinishes => 'Kafel, parket, bo\'yoq';

  @override
  String get shopFinishesEmpty => 'Hali kafel, parket yoki bo\'yoq yo\'q';

  @override
  String shopFinishSize(String w, String h) {
    return '$w×$h sm';
  }

  @override
  String shopFinishThickness(String mm) {
    return '$mm mm';
  }

  @override
  String get shopFinishDeleteTitle => 'Mahsulotni o\'chirasizmi?';

  @override
  String get shopFinishAdd => 'Kafel, parket, bo\'yoq';

  @override
  String get addTypePaint => 'Bo\'yoq';

  @override
  String get addTypePaintHint => 'Devor bo\'yog\'i: rang, banka, narx';

  @override
  String get paintAddTitle => 'Bo\'yoq qo\'shish';

  @override
  String get paintEditTitle => 'Bo\'yoqni tahrirlash';

  @override
  String get paintPhotoHint => 'Banka rasmi — ixtiyoriy';

  @override
  String get paintColor => 'Rang';

  @override
  String get paintColorHex => 'Rang kodi (#RRGGBB)';

  @override
  String get paintNeedColor => 'Rangini tanlang';

  @override
  String get paintHexInvalid =>
      'Faqat 0–9 va A–F, #RRGGBB ko\'rinishida, masalan #F5F0E8';

  @override
  String get paintHexHint => '6 belgi: 0–9 va A–F';

  @override
  String get paintFinish => 'Yuzasi';

  @override
  String get paintSatin => 'Yarim mat';

  @override
  String get paintPack => 'Banka hajmi';

  @override
  String get paintNeedPack => 'Banka hajmini kiriting';

  @override
  String get paintPackInvalid => '0.1 dan 100 gacha bo\'lsin';

  @override
  String get paintLitre => 'litr';

  @override
  String get paintKg => 'kg';

  @override
  String get paintPrice => 'Bir banka narxi, so\'m';

  @override
  String get paintBrand => 'Brend (ixtiyoriy)';

  @override
  String get paintCoverageLitre => '1 litr necha m² bo\'yaydi (ixtiyoriy)';

  @override
  String get paintCoverageKg => '1 kg necha m² bo\'yaydi';

  @override
  String get paintCoverageHint =>
      'Banka yorlig\'ida yozilgan, bir qatlam uchun. Smeta shu bilan hisoblanadi';

  @override
  String get paintNeedCoverage =>
      'Kg bankada 1 kg necha m² bo\'yashini kiriting';

  @override
  String get paintCoverageInvalid => '1 dan 30 m² gacha bo\'lsin';

  @override
  String get addTypeDoor => 'Eshik';

  @override
  String get addTypeDoorHint => 'Rasm, o\'lcham, turi, narx';

  @override
  String get addTypeWindow => 'Deraza';

  @override
  String get addTypeWindowHint => 'Rasm, o\'lcham, rom, narx';

  @override
  String get openingDoorAddTitle => 'Eshik qo\'shish';

  @override
  String get openingDoorEditTitle => 'Eshikni tahrirlash';

  @override
  String get openingWindowAddTitle => 'Deraza qo\'shish';

  @override
  String get openingWindowEditTitle => 'Derazani tahrirlash';

  @override
  String get openingDoorPhotoHint =>
      'Eshikni old tomondan, to\'liq ko\'rinadigan qilib suratga oling: Studio shu rasmni eshik tabaqasiga qo\'yadi';

  @override
  String get openingWindowPhotoHint =>
      'Derazani old tomondan, to\'liq ko\'rinadigan qilib suratga oling: Studio shu rasmni derazaga qo\'yadi';

  @override
  String get openingSizeHint =>
      'Studio buni shu o\'lchamga (±10 sm) yaqin teshiklarga taklif qiladi';

  @override
  String get openingWidth => 'Eni, mm';

  @override
  String get openingHeight => 'Bo\'yi, mm';

  @override
  String get openingNeedWidth => 'Enini kiriting';

  @override
  String get openingNeedHeight => 'Bo\'yini kiriting';

  @override
  String openingSizeInvalid(int min, int max) {
    return '$min dan $max mm gacha bo\'lsin';
  }

  @override
  String get openingDoorKind => 'Ochilishi';

  @override
  String get doorKindHinged => 'Bir tabaqali';

  @override
  String get doorKindDoubleHinged => 'Ikki tabaqali';

  @override
  String get doorKindSliding => 'Ko\'chma';

  @override
  String get doorKindDoubleSliding => 'Ikki tabaqali ko\'chma';

  @override
  String get openingNeedDoorKind => 'Ochilishini tanlang';

  @override
  String get openingDoorUse => 'Qaysi eshik';

  @override
  String get doorUseInterior => 'Ichki';

  @override
  String get doorUseEntrance => 'Kirish';

  @override
  String get openingNeedDoorUse => 'Ichki yoki kirish eshik ekanini tanlang';

  @override
  String get openingWindowScheme => 'Ochilish sxemasi';

  @override
  String get windowSchemeFixed => 'Ochilmaydigan';

  @override
  String get windowSchemeCasement => 'Ochiladigan';

  @override
  String get windowSchemeTiltTurn => 'Burilib-qayriladigan';

  @override
  String get windowSchemeSliding => 'Surma';

  @override
  String get openingNeedScheme => 'Ochilish sxemasini tanlang';

  @override
  String get openingFrame => 'Rom';

  @override
  String get frameMaterialPvc => 'PVX';

  @override
  String get frameMaterialAluminum => 'Alyuminiy';

  @override
  String get frameMaterialWood => 'Yog\'och';

  @override
  String get openingNeedFrame => 'Romini tanlang';

  @override
  String get openingGlazing => 'Oyna qavati';

  @override
  String openingGlazingN(int n) {
    return '$n qavat';
  }

  @override
  String get openingNeedGlazing => 'Oyna qavatini tanlang';

  @override
  String get openingColor => 'Rang (ixtiyoriy)';

  @override
  String get openingPrice => 'Bir dona narxi, so\'m';

  @override
  String get addTypeCeiling => 'Shift';

  @override
  String get addTypeCeilingHint =>
      'Plyonka, gipsokarton, profil, lenta, galtel';

  @override
  String get ceilingTypeTitle => 'Qaysi shift materiali?';

  @override
  String get ceilingFilm => 'Natyajnoy plyonka';

  @override
  String get ceilingFilmHint => 'm² narxi, yuza, rang';

  @override
  String get ceilingBoard => 'Gipsokarton';

  @override
  String get ceilingBoardHint => 'List o\'lchami, list narxi';

  @override
  String get ceilingProfile => 'Profil';

  @override
  String get ceilingProfileHint => 'Uzunligi, dona narxi';

  @override
  String get ceilingStrip => 'LED lenta';

  @override
  String get ceilingStripHint => 'O\'ram uzunligi, narxi';

  @override
  String get ceilingCornice => 'Galtel';

  @override
  String get ceilingCorniceHint => 'Polosa uzunligi, rang, narx';

  @override
  String get ceilingFinish => 'Yuzasi';

  @override
  String get ceilingFilmMatte => 'Mat';

  @override
  String get ceilingFilmGlossy => 'Yaltiroq';

  @override
  String get ceilingNeedFinish => 'Yuzasini tanlang';

  @override
  String get ceilingColor => 'Rangi';

  @override
  String get ceilingColorOptional => 'Rangi (ixtiyoriy)';

  @override
  String get ceilingNeedColor => 'Rangini tanlang';

  @override
  String get ceilingSheetHint => 'Bitta list o\'lchami, mm. Odatda 1200×2500.';

  @override
  String get ceilingThickness => 'Qalinligi, mm (ixtiyoriy)';

  @override
  String get ceilingThicknessInvalid => '6 dan 25 mm gacha bo\'lsin';

  @override
  String get ceilingLength => 'Uzunligi, m';

  @override
  String get ceilingLengthHint =>
      'Bitta dona (o\'ram, polosa) uzunligi. Metrlab sotsangiz 1 yozing.';

  @override
  String get ceilingNeedLength => 'Uzunligini kiriting';

  @override
  String get ceilingPricePerM2 => 'Narxi, so\'m/m²';

  @override
  String get ceilingPricePerSheet => 'Narxi, so\'m/list';

  @override
  String get ceilingPricePerPiece => 'Narxi, so\'m/dona';

  @override
  String get ceilingPhotoHint =>
      'Rasm ixtiyoriy: Studioda nomi, narxi va rangi ko\'rinadi.';

  @override
  String ceilingAddTitle(String kind) {
    return '$kind qo\'shish';
  }

  @override
  String ceilingEditTitle(String kind) {
    return '${kind}ni tahrirlash';
  }

  @override
  String ceilingLengthInvalid(String min, String max) {
    return '$min dan $max m gacha bo\'lsin';
  }

  @override
  String get addTypeElectrical => 'Elektr';

  @override
  String get addTypeElectricalHint => 'Rozetka, kalit, kabel, shchit, chiroq';

  @override
  String get elecTypeTitle => 'Qaysi elektr mahsuloti?';

  @override
  String get elecSocket => 'Rozetka';

  @override
  String get elecSocketHint => 'Turi, rangi, narxi';

  @override
  String get elecSwitch => 'Kalit (vyklyuchatel)';

  @override
  String get elecSwitchHint => '1 yoki 2 tugmali, narxi';

  @override
  String get elecCable => 'Kabel';

  @override
  String get elecCableHint => 'Kesimi, 1 metr narxi';

  @override
  String get elecPanel => 'Elektr shchiti';

  @override
  String get elecPanelHint => 'Modullar soni, narxi';

  @override
  String get elecLight => 'Chiroq';

  @override
  String get elecLightHint => 'Studiodagi chiroq turi, narxi';

  @override
  String get elecVariant => 'Turi';

  @override
  String get elecNeedVariant => 'Turini tanlang';

  @override
  String get elecSocketSingle => 'Bitta';

  @override
  String get elecSocketDouble => 'Ikkitalik (qo\'sh)';

  @override
  String get elecSocketMedia => 'Media (TV, internet)';

  @override
  String get elecSocketPower => 'Plita uchun (32 A)';

  @override
  String get elecSocketIp44 => 'Namga chidamli (IP44)';

  @override
  String get elecSwitchOne => '1 tugmali';

  @override
  String get elecSwitchTwo => '2 tugmali';

  @override
  String get elecCableSection => 'Kesimi (3 tomirli kabel)';

  @override
  String get elecNeedSection => 'Kesimini tanlang';

  @override
  String get elecCableSectionHint =>
      '3×6 mm² plita liniyasiga, qolganlari xonadagi oddiy simlarga hisoblanadi.';

  @override
  String get elecPanelModules => 'Modullar soni';

  @override
  String get elecNeedModules => 'Modullar sonini kiriting';

  @override
  String get elecModulesInvalid => '2 dan 72 gacha bo\'lsin';

  @override
  String get elecLightType => 'Chiroq turi';

  @override
  String get elecLightTypeHint =>
      'Studioda shu turdagi chiroq qo\'yilganda xaridor sizning chirog\'ingizni tanlay oladi.';

  @override
  String get elecPricePerMetre => 'Narxi, so\'m/metr';

  @override
  String get elecPhotoHint =>
      'Rasm ixtiyoriy: Studioda nomi, narxi va do\'koningiz ko\'rinadi.';

  @override
  String elecModulesN(int n) {
    return '$n modul';
  }

  @override
  String get lightPendant => 'Osma chiroq';

  @override
  String get lightChandelier => 'Qandil';

  @override
  String get lightCeiling => 'Shift chirog\'i';

  @override
  String get lightDownlight => 'Downlight';

  @override
  String get lightSpotlight => 'Spot chiroq';

  @override
  String get lightIes => 'IES spot';

  @override
  String get lightLedPanel => 'LED panel';

  @override
  String get lightLedLinear => 'LED chiziqli';

  @override
  String get lightTrack => 'Trek (shina)';

  @override
  String get lightLedTrack => 'LED trek chirog\'i';

  @override
  String get lightBra => 'Bra';

  @override
  String get lightBath => 'Vanna chirog\'i';

  @override
  String get lightFloorLamp => 'Torsher';

  @override
  String get addTypePlumbing => 'Santexnika';

  @override
  String get addTypePlumbingHint => 'Smesitel, sifon, boyler, sochiq quritgich';

  @override
  String get plumbTypeTitle => 'Qaysi santexnika qismi?';

  @override
  String get plumbMixer => 'Smesitel';

  @override
  String get plumbMixerHint => 'Rakovina, oshxona, vanna, dush, bide';

  @override
  String get plumbTrap => 'Sifon va trap';

  @override
  String get plumbTrapHint => 'Sifon, pol trapi, unitaz gofrasi';

  @override
  String get plumbRail => 'Sochiq quritgich';

  @override
  String get plumbRailHint => 'Suvli yoki elektr, o\'lchami bilan';

  @override
  String get plumbHeater => 'Boyler';

  @override
  String get plumbHeaterHint => 'Suv isitgich, hajmi litrda';

  @override
  String get plumbFrame => 'Installyatsiya';

  @override
  String get plumbFrameHint => 'Osma unitaz uchun rama';

  @override
  String get plumbPart => 'Kran va boshqa qismlar';

  @override
  String get plumbPartHint => 'Kran, shlang, kollektor, hisoblagich, filtr';

  @override
  String get plumbVariant => 'Qaysi biri uchun';

  @override
  String get plumbVariantHint => 'Smetada aynan shu qator narxini beradi';

  @override
  String get plumbMixerBasin => 'Rakovina';

  @override
  String get plumbMixerKitchen => 'Oshxona (moyka)';

  @override
  String get plumbMixerBath => 'Vanna va dush';

  @override
  String get plumbMixerShower => 'Dush';

  @override
  String get plumbMixerBidet => 'Gigiyenik (bide)';

  @override
  String get plumbTrapBasin => 'Rakovina sifoni';

  @override
  String get plumbTrapKitchen => 'Oshxona sifoni';

  @override
  String get plumbTrapBath => 'Vanna sifoni';

  @override
  String get plumbTrapShower => 'Dush poddoni sifoni';

  @override
  String get plumbTrapFloor => 'Pol trapi';

  @override
  String get plumbTrapToilet => 'Unitaz gofrasi';

  @override
  String get plumbTrapWasher => 'Kir yuvish mashinasi sifoni';

  @override
  String get plumbTrapDish => 'Idish yuvish mashinasi sifoni';

  @override
  String get plumbRailWater => 'Suvli';

  @override
  String get plumbRailElectric => 'Elektr';

  @override
  String get plumbPartTapWasher => 'Kir yuvish mashinasi krani';

  @override
  String get plumbPartTapDish => 'Idish yuvish mashinasi krani';

  @override
  String get plumbPartHose => 'Ulash shlangi (podvodka)';

  @override
  String get plumbPartCollector => 'Suv kollektori';

  @override
  String get plumbPartMeter => 'Suv hisoblagichi';

  @override
  String get plumbPartFilter => 'Dag\'al filtr';

  @override
  String get plumbPartReducer => 'Bosim reduktori';

  @override
  String get plumbPartCheckValve => 'Teskari klapan';

  @override
  String get plumbRailSize => 'O\'lchami (eni × bo\'yi, mm)';

  @override
  String get plumbRailSizeHint => 'Studiodagi sochiq quritgich o\'lchamlari';

  @override
  String get plumbNeedSize => 'O\'lchamni tanlang';

  @override
  String get plumbVolume => 'Hajmi, litr';

  @override
  String get plumbNeedVolume => 'Hajmini yozing';

  @override
  String get plumbVolumeInvalid => '10–300 litr bo\'lishi kerak';

  @override
  String get plumbPhotoHint =>
      'Rasm ixtiyoriy: Studioda nomi, narxi va do\'koningiz ko\'rinadi';

  @override
  String get plumbColorChrome => 'Xrom';

  @override
  String get plumbColorBlack => 'Qora';

  @override
  String get plumbColorGold => 'Oltin';

  @override
  String get plumbColorWhite => 'Oq';

  @override
  String get plumbColorBronze => 'Bronza';

  @override
  String get plumbColorGraphite => 'Grafit';

  @override
  String plumbVolumeN(int n) {
    return '$n l';
  }

  @override
  String get addTypePlinth => 'Plintus';

  @override
  String get addTypePlinthHint => 'MDF, PVX, yog\'och, alyuminiy';

  @override
  String get addTypeRadiator => 'Radiator';

  @override
  String get addTypeRadiatorHint => 'Alyuminiy, bimetall, po\'lat panel';

  @override
  String get prMaterial => 'Materiali';

  @override
  String get prNeedMaterial => 'Materialini tanlang';

  @override
  String get prBodyMdf => 'MDF';

  @override
  String get prBodyPvc => 'PVX';

  @override
  String get prBodyWood => 'Yog\'och';

  @override
  String get prBodyAluminum => 'Alyuminiy';

  @override
  String get prBodyPolyurethane => 'Poliuretan';

  @override
  String get prBodyBimetal => 'Bimetall';

  @override
  String get prBodySteel => 'Po\'lat panel';

  @override
  String get prHeight => 'Balandligi, mm';

  @override
  String get prThickness => 'Qalinligi, mm';

  @override
  String get prWidth => 'Eni, mm';

  @override
  String get prLength => 'Bir dona uzunligi, m';

  @override
  String get prPlinthHint =>
      'Studioda plintus shu o\'lchamda chiziladi. Metrlab sotsangiz uzunlikka 1 yozing.';

  @override
  String get prNeedHeight => 'Balandligini yozing';

  @override
  String get prNeedThickness => 'Qalinligini yozing';

  @override
  String get prNeedWidth => 'Enini yozing';

  @override
  String get prNeedLength => 'Uzunligini yozing';

  @override
  String prRangeMm(int min, int max) {
    return '$min–$max mm bo\'lishi kerak';
  }

  @override
  String get prLengthInvalid => '0.5–4 m bo\'lishi kerak';

  @override
  String get prSections => 'Seksiyalar soni';

  @override
  String get prSectionsHint =>
      'Bir dona necha seksiyadan iborat. Seksiyalab sotsangiz 1 yozing — smeta seksiya bo\'yicha hisoblanadi.';

  @override
  String get prNeedSections => 'Seksiyalar sonini yozing';

  @override
  String get prSectionsInvalid => '1–40 bo\'lishi kerak';

  @override
  String get prPanelHint => 'Studioda radiator shu enida chiziladi.';

  @override
  String get prHeat => 'Issiqlik quvvati, Vt (ixtiyoriy)';

  @override
  String get prHeatInvalid => '50–10000 Vt bo\'lishi kerak';

  @override
  String get prColorWhite => 'Oq';

  @override
  String get prColorCream => 'Krem';

  @override
  String get prColorWalnut => 'Yong\'oq';

  @override
  String get prColorWenge => 'Venge';

  @override
  String get prColorGrey => 'Kulrang';

  @override
  String get prColorBlack => 'Qora';

  @override
  String get prColorAnthracite => 'Antrasit';

  @override
  String prSectionsN(int n) {
    return '$n seksiya';
  }

  @override
  String prHeatN(int n) {
    return '$n Vt';
  }

  @override
  String get addTypeBuilding => 'Qurilish materiallari';

  @override
  String get addTypeBuildingHint =>
      'Suvoq, shpaklyovka, grunt, kafel yelimi, zatirka, gidroizolyatsiya…';

  @override
  String get bmTypeTitle => 'Qaysi material?';

  @override
  String get bmPlaster => 'Suvoq (shtukaturka)';

  @override
  String get bmPlasterHint => 'Qop, kg';

  @override
  String get bmPutty => 'Shpaklyovka';

  @override
  String get bmPuttyHint => 'Qop, kg';

  @override
  String get bmPrimer => 'Grunt';

  @override
  String get bmPrimerHint => 'Kanistra yoki qop, l yoki kg';

  @override
  String get bmTileGlue => 'Kafel yelimi';

  @override
  String get bmTileGlueHint => 'Qop, kg';

  @override
  String get bmGrout => 'Zatirka';

  @override
  String get bmGroutHint => 'Qadoq, kg, rangi bilan';

  @override
  String get bmMastic => 'Gidroizolyatsiya mastikasi';

  @override
  String get bmMasticHint => 'Chelak, kg';

  @override
  String get bmTape => 'Gidroizolyatsiya lentasi';

  @override
  String get bmTapeHint => 'Rulon, m';

  @override
  String get bmSkinali => 'Skinali (shisha fartuk)';

  @override
  String get bmSkinaliHint => '1 m² narxi';

  @override
  String get bmScreed => 'Styajka aralashmasi';

  @override
  String get bmScreedHint => 'Qop, kg';

  @override
  String get bmSilicone => 'Sanitariya silikoni';

  @override
  String get bmSiliconeHint => 'Tyubik';

  @override
  String get bmPhotoHint =>
      'Rasm ixtiyoriy: Studio ro\'yxatida nomi, qadog\'i, do\'kon va narx ko\'rinadi.';

  @override
  String get bmPackKg => 'Qadoq hajmi, kg';

  @override
  String get bmPackSize => 'Qadoq hajmi';

  @override
  String get bmTapeLength => 'Rulon uzunligi, m';

  @override
  String get bmNeedPack => 'Qadoq hajmini kiriting';

  @override
  String bmPackInvalid(String min, String max, String unit) {
    return '$min–$max $unit bo\'lishi kerak';
  }

  @override
  String bmConsumption(String unit) {
    return '1 m² ga sarf, $unit (ixtiyoriy)';
  }

  @override
  String get bmConsumptionPlasterHint =>
      '10 mm qatlam uchun. Qadoqda yoziladi. Bo\'sh qolsa, smeta o\'z me\'yorini oladi.';

  @override
  String get bmConsumptionLitreHint =>
      'Qadoqda yoziladi. Litrli grunt uchun majburiy.';

  @override
  String get bmConsumptionLitre => '1 m² ga sarf, l';

  @override
  String get bmConsumptionHint =>
      'Qadoqda yoziladi. Bo\'sh qolsa, smeta o\'z me\'yorini oladi.';

  @override
  String get bmNeedConsumptionLitre =>
      'Litrli grunt uchun 1 m² ga necha litr ketishini yozing';

  @override
  String get bmPricePerBag => 'Qop narxi';

  @override
  String get bmPricePerPack => 'Qadoq narxi';

  @override
  String get bmPricePerRoll => 'Rulon narxi';

  @override
  String get bmPricePerM2 => '1 m² narxi';

  @override
  String get bmPricePerTube => 'Tyubik narxi';

  @override
  String get bmColorWhite => 'Oq';

  @override
  String get bmColorLightGrey => 'Och kulrang';

  @override
  String get bmColorGrey => 'Kulrang';

  @override
  String get bmColorAnthracite => 'Antratsit';

  @override
  String get bmColorBeige => 'Bej';

  @override
  String get bmColorBlack => 'Qora';

  @override
  String bmConsumptionN(String n, String unit) {
    return '$n $unit/m²';
  }

  @override
  String get paintEnamelNote =>
      'Nomida «emal» yoki «ПФ-115» bor: bunday emal metall va yog\'och uchun, Studio uni devor bo\'yoqlari ro\'yxatida ko\'rsatmaydi.';

  @override
  String get sellerTourAddTitle => 'Mahsulot qo\'shish';

  @override
  String get sellerTourAddBody =>
      'Avval turini tanlang: mebel, oboy, kafel va pol, bo\'yoq, eshik-deraza, ship, elektr, santexnika, plintus, radiator yoki qurilish materiali. Keyin rasm, narx va o\'lchamni kiriting';

  @override
  String get sellerTourModerationTitle => 'Tekshiruv';

  @override
  String get sellerTourModerationBody =>
      'Yangi mahsulot avval tekshiruvdan o\'tadi. Tasdiqlangach xaridorlar uni Do\'konda va 3D Studio\'da ko\'radi';

  @override
  String get sellerTourStatusTitle => 'Holati';

  @override
  String get sellerTourStatusBody =>
      'Har bir mahsulotda holati yozilgan: Tekshiruvda, Tasdiqlangan yoki Rad etilgan. «Hammasini ko\'rish»da holat bo\'yicha saralaysiz';

  @override
  String get demoVideoSectionTitle => 'Qo\'llanma videolari';

  @override
  String get demoVideoProfileHint =>
      'Foydalanuvchi, do\'kon egasi va usta uchun';

  @override
  String get demoVideoRoleUser => 'Foydalanuvchi';

  @override
  String get demoVideoRoleSeller => 'Do\'kon egasi (sotuvchi)';

  @override
  String get demoVideoRoleUsta => 'Usta';

  @override
  String get demoVideoError =>
      'Videoni yuklab bo\'lmadi. Internetni tekshirib, qayta urinib ko\'ring.';

  @override
  String get demoVideoPlay => 'Ijro etish';

  @override
  String get demoVideoPause => 'Pauza';

  @override
  String get demoVideoPanelTooltip => 'Qo\'llanma videosi';

  @override
  String get updateForcedTitle => 'Yangi versiyani o\'rnating';

  @override
  String get updateForcedBody =>
      'Ilovaning bu versiyasi endi ishlamaydi. Davom etish uchun yangilang.';

  @override
  String get updateButton => 'Yangilash';

  @override
  String get updateAvailableTitle => 'Yangi versiya bor';

  @override
  String updateAvailableBody(String version) {
    return 'Andoza AI $version chiqdi: tuzatishlar va yangi imkoniyatlar. Yangilab oling.';
  }

  @override
  String get updateLater => 'Keyinroq';

  @override
  String get updateDownloaded => 'Yangilanish yuklandi';

  @override
  String get updateRestart => 'Qayta ishga tushirish';
}
