import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz'),
  ];

  /// Product name. Shown as the login screen heading and used as the app's brand label.
  ///
  /// In uz, this message translates to:
  /// **'Andoza AI'**
  String get appTitle;

  /// Retry. Button on error views that re-attempts the failed action.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get actionRetry;

  /// Back. Navigates to the previous screen/step.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get actionBack;

  /// Next. Advances to the next screen/step.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi'**
  String get actionNext;

  /// Continue. Proceeds with the current flow.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get actionContinue;

  /// Cancel. Dismisses a dialog/sheet without applying changes.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get actionCancel;

  /// Save. Persists the current changes/selection.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get actionSave;

  /// Close. Dismisses a sheet, dialog or overlay.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get actionClose;

  /// Done. Confirms completion of a step/action.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get actionDone;

  /// Bottom navigation tab: Home.
  ///
  /// In uz, this message translates to:
  /// **'Uy'**
  String get navHome;

  /// Bottom navigation tab: Shop (materials marketplace).
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon'**
  String get navShop;

  /// Bottom navigation tab: Masters (craftsman marketplace).
  ///
  /// In uz, this message translates to:
  /// **'Ustalar'**
  String get navMasters;

  /// Bottom navigation tab: Profile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// Login screen: hint text for the email/username field.
  ///
  /// In uz, this message translates to:
  /// **'Email'**
  String get loginEmailHint;

  /// Login screen: hint text for the password field.
  ///
  /// In uz, this message translates to:
  /// **'Parol'**
  String get loginPasswordHint;

  /// Login screen: tooltip on the eye icon that reveals the password.
  ///
  /// In uz, this message translates to:
  /// **'Parolni ko\'rsatish'**
  String get loginShowPassword;

  /// Login screen: tooltip on the eye icon that masks the password.
  ///
  /// In uz, this message translates to:
  /// **'Parolni yashirish'**
  String get loginHidePassword;

  /// Login screen: submit button label.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get loginButton;

  /// Login screen: snackbar shown when the user submits with an empty email or password.
  ///
  /// In uz, this message translates to:
  /// **'Barcha maydonlarni to\'ldiring'**
  String get loginEmptyFields;

  /// Brand wordmark (no space). Shown on the splash screen and the Home status pill.
  ///
  /// In uz, this message translates to:
  /// **'AndozaAI'**
  String get brandName;

  /// Accessibility label for the center orange FAB in the bottom nav that opens the new-project sheet.
  ///
  /// In uz, this message translates to:
  /// **'Yangi loyiha qo\'shish'**
  String get navAddProject;

  /// Login (phone-OTP step): heading and the phone-number field label.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqam'**
  String get loginPhoneLabel;

  /// Login (phone-OTP step): subtitle under the heading explaining a phone number is required to log in.
  ///
  /// In uz, this message translates to:
  /// **'Kirish uchun telefon raqamingizni kiriting'**
  String get loginPhoneSubtitle;

  /// Login (phone-OTP step): placeholder text inside the phone-number input.
  ///
  /// In uz, this message translates to:
  /// **'90 123 45 67'**
  String get loginPhoneHint;

  /// Login (phone-OTP step): helper note that the SMS code goes to the entered number.
  ///
  /// In uz, this message translates to:
  /// **'Sms kod shu raqamga yuboriladi'**
  String get loginPhoneSmsHint;

  /// Login (phone-OTP step): primary button that requests the OTP code.
  ///
  /// In uz, this message translates to:
  /// **'OTP Yuborish'**
  String get loginSendOtp;

  /// Login (phone-OTP step): informational tip box about the 6-digit code and retrying if SMS is delayed.
  ///
  /// In uz, this message translates to:
  /// **'Siz kiritgan raqamga 6 xonali kod yuboriladi. Agar SMS kelmaydigan bo\'lsa, 2-3 minutdan keyin qayta urinib ko\'ring.'**
  String get loginOtpInfoBox;

  /// Login (phone-OTP step): outlined button switching to the username/password login form.
  ///
  /// In uz, this message translates to:
  /// **'Login va parol bilan kirish'**
  String get loginWithUsername;

  /// Login (OTP code step): heading confirming the code was sent.
  ///
  /// In uz, this message translates to:
  /// **'✓ Kod yuborildi'**
  String get loginCodeSentTitle;

  /// Login (OTP code step): sentence fragment following the phone number ('... we will send a 6-digit code to <number>').
  ///
  /// In uz, this message translates to:
  /// **' raqamiga 6 xonali kod yuboramiz'**
  String get loginCodeSentSuffix;

  /// Login (OTP code step): primary button that verifies the entered code.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash'**
  String get loginVerify;

  /// Login (OTP code step): button to resend the code once the cooldown elapses.
  ///
  /// In uz, this message translates to:
  /// **'Qayta yuborish'**
  String get loginResend;

  /// Login (OTP code step): resend button label during the cooldown, showing remaining seconds.
  ///
  /// In uz, this message translates to:
  /// **'Qayta yuborish ({seconds} s)'**
  String loginResendCountdown(int seconds);

  /// Login (OTP code step): text button with a left arrow returning to the phone-entry step.
  ///
  /// In uz, this message translates to:
  /// **'← Orqaga'**
  String get loginBackArrow;

  /// Login (username step): heading and submit button label ('Sign in').
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get loginSignIn;

  /// Login/register: floating label of the username field (the account name chosen at sign-up, not a phone or email).
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi nomi'**
  String get loginUsernameHint;

  /// Login/register: placeholder text for the password field.
  ///
  /// In uz, this message translates to:
  /// **'Parol'**
  String get loginPasswordLabel;

  /// Login (username step): prompt preceding the register link ('No account? ').
  ///
  /// In uz, this message translates to:
  /// **'Akkauntingiz yo\'qmi? '**
  String get loginNoAccount;

  /// Register: link, heading and submit button label ('Sign up').
  ///
  /// In uz, this message translates to:
  /// **'Ro\'yxatdan o\'tish'**
  String get loginRegister;

  /// Register: placeholder for the optional name field.
  ///
  /// In uz, this message translates to:
  /// **'Ism (ixtiyoriy)'**
  String get loginNameHint;

  /// Register: placeholder for the confirm-password field.
  ///
  /// In uz, this message translates to:
  /// **'Parolni tasdiqlang'**
  String get loginConfirmPasswordHint;

  /// Register: prompt preceding the sign-in link ('Already have an account? ').
  ///
  /// In uz, this message translates to:
  /// **'Allaqachon akkauntingiz bormi? '**
  String get loginHaveAccount;

  /// Login: outlined button that signs in with a Google account.
  ///
  /// In uz, this message translates to:
  /// **'Google bilan kirish'**
  String get loginWithGoogle;

  /// Login error: Google sign-in failed (invalid token or Google error).
  ///
  /// In uz, this message translates to:
  /// **'Google orqali kirib bo\'lmadi. Qayta urinib ko\'ring.'**
  String get loginGoogleFailed;

  /// Login: 'or' divider between the OTP and username entry points.
  ///
  /// In uz, this message translates to:
  /// **'yoki'**
  String get loginOr;

  /// Login: tagline under the brand name above the auth card.
  ///
  /// In uz, this message translates to:
  /// **'Ta\'mir va interyer loyihalaringiz bir joyda'**
  String get loginTagline;

  /// Login: app-version footnote below the auth card. {version} is the installed app version from package_info_plus, e.g. 1.0.3.
  ///
  /// In uz, this message translates to:
  /// **'AndozaAI v{version}'**
  String loginVersion(String version);

  /// Login error: the entered phone number is invalid, with an example format.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqam noto\'g\'ri. Masalan: 90 123 45 67'**
  String get loginErrorInvalidPhone;

  /// Login error: a generic server failure, asking the user to retry.
  ///
  /// In uz, this message translates to:
  /// **'Serverda xatolik. Qayta urinib ko\'ring.'**
  String get loginErrorServer;

  /// Login error: the entered OTP code is wrong or expired.
  ///
  /// In uz, this message translates to:
  /// **'Kod noto\'g\'ri yoki eskirgan.'**
  String get loginErrorInvalidCode;

  /// Login error: username and password are both required.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi nomi va parol majburiy.'**
  String get loginErrorCredentialsRequired;

  /// Login error: the username or password is incorrect.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi nomi yoki parol noto\'g\'ri.'**
  String get loginErrorWrongCredentials;

  /// Register error: username must be at least 3 characters.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi nomi kamida 3 ta belgidan iborat bo\'lishi kerak.'**
  String get loginErrorUsernameShort;

  /// Register error: username is longer than the 50 characters the server accepts.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi nomi 50 ta belgidan oshmasin.'**
  String get loginErrorUsernameLong;

  /// Register error: password must be at least 6 characters.
  ///
  /// In uz, this message translates to:
  /// **'Parol kamida 6 ta belgidan iborat bo\'lishi kerak.'**
  String get loginErrorPasswordShort;

  /// Register error: the two passwords do not match.
  ///
  /// In uz, this message translates to:
  /// **'Parollar mos kelmadi.'**
  String get loginErrorPasswordMismatch;

  /// Register error: the chosen username is already taken.
  ///
  /// In uz, this message translates to:
  /// **'Bu foydalanuvchi nomi allaqachon band.'**
  String get loginErrorUsernameTaken;

  /// Register error: a generic registration failure.
  ///
  /// In uz, this message translates to:
  /// **'Ro\'yxatdan o\'tishda xato yuz berdi.'**
  String get loginErrorRegisterFailed;

  /// Home header: small 'Welcome' label above the user's name.
  ///
  /// In uz, this message translates to:
  /// **'Xush kelibsiz'**
  String get homeWelcome;

  /// Home header: personalized greeting when the user's name is known.
  ///
  /// In uz, this message translates to:
  /// **'Salom, {name}! 👋'**
  String homeGreetingNamed(String name);

  /// Home header: greeting fallback when the user's name is unknown.
  ///
  /// In uz, this message translates to:
  /// **'Salom! 👋'**
  String get homeGreeting;

  /// Home empty state: title prompting the user to add their first room.
  ///
  /// In uz, this message translates to:
  /// **'Birinchi xonangizni qo\'shing'**
  String get homeEmptyTitle;

  /// Home empty state: message noting there are no projects yet.
  ///
  /// In uz, this message translates to:
  /// **'Hali loyiha yo\'q — yangi loyiha boshlang'**
  String get homeEmptyMessage;

  /// Home empty state: button that starts a new project.
  ///
  /// In uz, this message translates to:
  /// **'+ Loyiha qo\'shish'**
  String get homeEmptyAction;

  /// Home: section title above the quick-action grid.
  ///
  /// In uz, this message translates to:
  /// **'Tezkor amallar'**
  String get homeQuickActions;

  /// Home quick action: scan a room.
  ///
  /// In uz, this message translates to:
  /// **'Xonani skanlash'**
  String get homeQuickScan;

  /// Home quick action: cost estimate.
  ///
  /// In uz, this message translates to:
  /// **'Smeta'**
  String get homeQuickEstimate;

  /// Home quick action: dealers/shops.
  ///
  /// In uz, this message translates to:
  /// **'Dilerlar'**
  String get homeQuickDealers;

  /// Home (with projects): error-view title when the project list fails to load.
  ///
  /// In uz, this message translates to:
  /// **'Loyihalarni yuklab bo\'lmadi'**
  String get homeProjectsLoadError;

  /// Home (with projects): button revealing the next page of project cards.
  ///
  /// In uz, this message translates to:
  /// **'Yana ko\'rsatish'**
  String get homeLoadMore;

  /// Home (with projects): progress legend for stages that already existed and are not counted.
  ///
  /// In uz, this message translates to:
  /// **'Mavjud (hisoblanmaydi)'**
  String get homeLegendExisting;

  /// Home (with projects): progress legend for stages still needed (the delta).
  ///
  /// In uz, this message translates to:
  /// **'Kerak (delta)'**
  String get homeLegendNeeded;

  /// Home (with projects): resume CTA that continues the active project in the 3D Studio.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get homeResume;

  /// Home (with projects): snackbar shown when resuming a project that has no room yet.
  ///
  /// In uz, this message translates to:
  /// **'Bu loyihada hali xona yo\'q'**
  String get homeNoRoomYet;

  /// Home/E5 project card: renovation stage progress, N of the web Studio's stages for the card's room (8, or 10 for a bathroom/kitchen).
  ///
  /// In uz, this message translates to:
  /// **'Bosqich {current}/{total}'**
  String homeStageProgress(int current, int total);

  /// Name of the web Studio's renovation stage 'demontaj' (stripping the old finish; same text as the Studio's stage list), shown on the Home card's stage picker.
  ///
  /// In uz, this message translates to:
  /// **'Demontaj'**
  String get studioStageDemontaj;

  /// Name of the web Studio's renovation stage 'quvurlar' (same text as the Studio's stage list), shown on the Home card's stage picker.
  ///
  /// In uz, this message translates to:
  /// **'Quvurlar'**
  String get studioStageQuvurlar;

  /// Name of the web Studio's renovation stage 'suvoq' (same text as the Studio's stage list), shown on the Home card's stage picker.
  ///
  /// In uz, this message translates to:
  /// **'Suvoq'**
  String get studioStageSuvoq;

  /// Name of the web Studio's renovation stage 'shpaklovka' (same text as the Studio's stage list), shown on the Home card's stage picker.
  ///
  /// In uz, this message translates to:
  /// **'Shpaklovka'**
  String get studioStageShpaklovka;

  /// Name of the web Studio's renovation stage 'boyoq' (same text as the Studio's stage list), shown on the Home card's stage picker.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'yoq/Oboi'**
  String get studioStageBoyoq;

  /// Name of the web Studio's renovation stage 'pol' (same text as the Studio's stage list), shown on the Home card's stage picker.
  ///
  /// In uz, this message translates to:
  /// **'Pol'**
  String get studioStagePol;

  /// Name of the web Studio's renovation stage 'montaj' (same text as the Studio's stage list), shown on the Home card's stage picker.
  ///
  /// In uz, this message translates to:
  /// **'Montaj'**
  String get studioStageMontaj;

  /// Name of the web Studio's renovation stage 'jihozlar' (same text as the Studio's stage list), shown on the Home card's stage picker.
  ///
  /// In uz, this message translates to:
  /// **'Jihozlar'**
  String get studioStageJihozlar;

  /// Name of the web Studio's renovation stage 'chiroq' (same text as the Studio's stage list), shown on the Home card's stage picker.
  ///
  /// In uz, this message translates to:
  /// **'Chiroq'**
  String get studioStageChiroq;

  /// Name of the web Studio's renovation stage 'mebel' (same text as the Studio's stage list), shown on the Home card's stage picker.
  ///
  /// In uz, this message translates to:
  /// **'Mebel'**
  String get studioStageMebel;

  /// Home (with projects): title of the stage-picker bottom sheet ('Choose a stage').
  ///
  /// In uz, this message translates to:
  /// **'Bosqichni tanlang'**
  String get homeStagePickerTitle;

  /// Home (with projects): a single stage option row in the stage picker: position of the total Studio stages, and its name.
  ///
  /// In uz, this message translates to:
  /// **'Bosqich {index}/{total} · {label}'**
  String homeStageOption(int index, int total, String label);

  /// Home (with projects): snackbar shown when saving the selected stage fails.
  ///
  /// In uz, this message translates to:
  /// **'Bosqichni saqlab bo\'lmadi'**
  String get homeStageSaveError;

  /// Home (with projects): room count shown under a project's name (hero card and list rows).
  ///
  /// In uz, this message translates to:
  /// **'{count} xona'**
  String homeRoomCount(int count);

  /// Home (with projects): stat-chip label for the room's floor area.
  ///
  /// In uz, this message translates to:
  /// **'Maydon'**
  String get homeStatAreaLabel;

  /// Home (with projects): stat-chip label for the count of placed 3D furniture models.
  ///
  /// In uz, this message translates to:
  /// **'3D model'**
  String get homeStatModelsLabel;

  /// Home (with projects): stat-chip label for the room's cost estimate.
  ///
  /// In uz, this message translates to:
  /// **'Smeta'**
  String get homeStatEstimateLabel;

  /// Home (with projects): floor-area stat-chip value, e.g. "24.5 m²".
  ///
  /// In uz, this message translates to:
  /// **'{area} m²'**
  String homeAreaValue(String area);

  /// Home (with projects): estimate stat-chip value in millions of UZS, e.g. "12.4 mln".
  ///
  /// In uz, this message translates to:
  /// **'{amount} mln'**
  String homeEstimateMln(String amount);

  /// Home (with projects): stat-chip value shown when the room has no data for that stat yet.
  ///
  /// In uz, this message translates to:
  /// **'—'**
  String get homeStatDash;

  /// Renovation stage name: plastering (suvoq).
  ///
  /// In uz, this message translates to:
  /// **'suvoq'**
  String get stageSuvoq;

  /// Renovation stage name: putty/finishing (shpaklovka).
  ///
  /// In uz, this message translates to:
  /// **'shpaklovka'**
  String get stageShpaklovka;

  /// Renovation stage name: paint/wallpaper (bo'yoq/oboi).
  ///
  /// In uz, this message translates to:
  /// **'bo\'yoq/oboi'**
  String get stageBoyoqOboi;

  /// Renovation stage name: flooring (pol).
  ///
  /// In uz, this message translates to:
  /// **'pol'**
  String get stagePol;

  /// Renovation stage name: furniture (mebel).
  ///
  /// In uz, this message translates to:
  /// **'mebel'**
  String get stageMebel;

  /// Renovation stage name: electrical (elektr).
  ///
  /// In uz, this message translates to:
  /// **'elektr'**
  String get stageElektr;

  /// Renovation stage name: lighting (yorug'lik).
  ///
  /// In uz, this message translates to:
  /// **'yorug\'lik'**
  String get stageYoruglik;

  /// Renovation stage name: plumbing (santexnika).
  ///
  /// In uz, this message translates to:
  /// **'santexnika'**
  String get stageSantexnika;

  /// Generic affirmative ('Yes'). Used for boolean spec values.
  ///
  /// In uz, this message translates to:
  /// **'Ha'**
  String get commonYes;

  /// Generic negative ('No'). Used for boolean spec values.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'q'**
  String get commonNo;

  /// S1 shop home: tooltip on the cart icon button in the app bar.
  ///
  /// In uz, this message translates to:
  /// **'Savatcha'**
  String get shopCartTooltip;

  /// Shop: placeholder text in the material search field (S1 and E10).
  ///
  /// In uz, this message translates to:
  /// **'Material qidirish...'**
  String get shopSearchHint;

  /// Shop: filter/category chip for 'All' (S1 categories, S4 and E10 filters).
  ///
  /// In uz, this message translates to:
  /// **'Barchasi'**
  String get shopFilterAll;

  /// Shop: small tag on product cards/rows marking an item the active project needs (S1 and E10).
  ///
  /// In uz, this message translates to:
  /// **'Loyihada'**
  String get shopInProjectTag;

  /// S2 project materials: app bar title ('Project materials').
  ///
  /// In uz, this message translates to:
  /// **'Loyiha materiallari'**
  String get shopMaterialsTitle;

  /// S2 project materials: green banner stating the app auto-computed area and stage count from the project.
  ///
  /// In uz, this message translates to:
  /// **'App loyihangiz asosida avtomatik hisobladi — {area} m², {count} bosqich'**
  String shopMaterialsAutoCalc(String area, int count);

  /// S2 project materials: shown in the green banner instead of the area while the picked room's data is still loading (or failed); no quantities are computed until then.
  ///
  /// In uz, this message translates to:
  /// **'Tanlangan xona o\'lchamlari hali yuklanmadi'**
  String get shopSelectedRoomNotLoaded;

  /// S2 project materials: sticky button that adds every checked material to the cart.
  ///
  /// In uz, this message translates to:
  /// **'Tanlanganlarni savatga'**
  String get shopAddAllToCart;

  /// S2 project materials: label above the room picker chips.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi xona uchun?'**
  String get shopSelectRoomLabel;

  /// S2 project materials: count of checked materials shown in the totals bar.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta tanlandi'**
  String shopSelectedCount(int count);

  /// S3 product detail: badge shown when the product is sold by an official dealer.
  ///
  /// In uz, this message translates to:
  /// **'✓ Rasmiy diler'**
  String get shopOfficialDealer;

  /// S3 product detail: recommendation line stating the computed quantity the project needs; a coverage note may be appended.
  ///
  /// In uz, this message translates to:
  /// **'Loyihangiz uchun ~{quantity} {unit} kerak'**
  String shopProjectNeed(String quantity, String unit);

  /// S3 product detail: label preceding the quantity stepper ('Quantity:').
  ///
  /// In uz, this message translates to:
  /// **'Miqdor:'**
  String get shopQuantityLabel;

  /// S3 product detail: line under the quantity stepper with quantity × price, updated as the number changes.
  ///
  /// In uz, this message translates to:
  /// **'Jami: {price}'**
  String shopQuantityTotal(String price);

  /// Shop quantity stepper: title of the dialog that opens when the number is tapped, to type it.
  ///
  /// In uz, this message translates to:
  /// **'Miqdorni kiriting'**
  String get shopQuantityEnterTitle;

  /// Shop quantity stepper: screen-reader hint on the number between − and +.
  ///
  /// In uz, this message translates to:
  /// **'Bosib, miqdorni yozing'**
  String get shopQuantityEditHint;

  /// Selling unit: square metre (catalog value m2).
  ///
  /// In uz, this message translates to:
  /// **'m²'**
  String get shopUnitM2;

  /// Selling unit: metre (catalog value m).
  ///
  /// In uz, this message translates to:
  /// **'m'**
  String get shopUnitM;

  /// Selling unit: roll, e.g. wallpaper (catalog value rulon).
  ///
  /// In uz, this message translates to:
  /// **'rulon'**
  String get shopUnitRoll;

  /// Selling unit: bag, e.g. cement (catalog value qop).
  ///
  /// In uz, this message translates to:
  /// **'qop'**
  String get shopUnitBag;

  /// Selling unit: piece (catalog value dona).
  ///
  /// In uz, this message translates to:
  /// **'dona'**
  String get shopUnitPiece;

  /// Selling unit: a sheet, e.g. a gypsum board (catalog value list).
  ///
  /// In uz, this message translates to:
  /// **'list'**
  String get shopUnitSheet;

  /// Selling unit: litre (catalog value litr).
  ///
  /// In uz, this message translates to:
  /// **'litr'**
  String get shopUnitLitre;

  /// Selling unit: set (catalog value komplekt).
  ///
  /// In uz, this message translates to:
  /// **'komplekt'**
  String get shopUnitSet;

  /// Selling unit: kilogram (catalog value kg).
  ///
  /// In uz, this message translates to:
  /// **'kg'**
  String get shopUnitKg;

  /// Currency word after a price (Uzbek som), e.g. "345 210 so'm".
  ///
  /// In uz, this message translates to:
  /// **'so\'m'**
  String get currencySom;

  /// S3 product detail: spec row label for coverage.
  ///
  /// In uz, this message translates to:
  /// **'Qoplama'**
  String get shopSpecCoverage;

  /// S3 product detail: spec row label for drying time.
  ///
  /// In uz, this message translates to:
  /// **'Quriish vaqti'**
  String get shopSpecDryingTime;

  /// S3 product detail: spec row label for whether the product is washable.
  ///
  /// In uz, this message translates to:
  /// **'Yuvilishi'**
  String get shopSpecWashable;

  /// S3 product detail: row opening the dealer comparison, naming the default dealer.
  ///
  /// In uz, this message translates to:
  /// **'Qayerdan olish — {name}'**
  String shopWhereToBuy(String name);

  /// S3 product detail: small caption under the headline price, naming which dealer that price is from (the auto-selected cheapest dealer, not necessarily the product's catalog brand).
  ///
  /// In uz, this message translates to:
  /// **'{dealer} narxi'**
  String shopPriceFromDealer(String dealer);

  /// Shop: snackbar confirming an item was added to the cart (S3, S4, E10).
  ///
  /// In uz, this message translates to:
  /// **'Savatga qo\'shildi'**
  String get shopAddedToCart;

  /// S3 product detail: add-to-cart button label with the computed line price.
  ///
  /// In uz, this message translates to:
  /// **'Savatga qo\'shish · {price}'**
  String shopAddToCartPrice(String price);

  /// S4 dealer comparison: app bar title ('Compare dealers').
  ///
  /// In uz, this message translates to:
  /// **'Diler taqqoslash'**
  String get shopDealerCompareTitle;

  /// Shop: filter chip for cheapest offers (S4 and E10).
  ///
  /// In uz, this message translates to:
  /// **'Eng arzon'**
  String get shopFilterCheapest;

  /// S4 dealer comparison: filter chip for official dealers only.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiy diler'**
  String get shopFilterOfficial;

  /// S4 dealer comparison: filter chip for fastest delivery.
  ///
  /// In uz, this message translates to:
  /// **'Eng tez'**
  String get shopFilterFastest;

  /// S4 dealer comparison: green ribbon marking the best (cheapest) dealer offer ('BEST').
  ///
  /// In uz, this message translates to:
  /// **'ENG YAXSHI'**
  String get shopBestRibbon;

  /// S4 dealer comparison: dealer subtitle showing district and delivery time in days.
  ///
  /// In uz, this message translates to:
  /// **'{district} · {days} kunda yetkazish'**
  String shopDeliveryDays(String district, int days);

  /// S4 dealer comparison: button that selects a dealer offer and adds it to the cart.
  ///
  /// In uz, this message translates to:
  /// **'Tanlash'**
  String get shopSelect;

  /// S5 cart: app bar title ('Cart').
  ///
  /// In uz, this message translates to:
  /// **'Savat'**
  String get shopCartTitle;

  /// S5 cart: empty-state message when the cart has no items.
  ///
  /// In uz, this message translates to:
  /// **'Savat bo\'sh'**
  String get shopCartEmpty;

  /// Shop: summary row label for the materials subtotal (S5 and S6).
  ///
  /// In uz, this message translates to:
  /// **'Materiallar'**
  String get shopMaterials;

  /// Shop: summary/row label for the delivery fee (S5 dealer block, S5 and S6 summaries).
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish'**
  String get shopDelivery;

  /// Cart and checkout: delivery has no price in the app; the buyer agrees it with the shop.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon bilan kelishiladi'**
  String get shopDeliveryByAgreement;

  /// S5 cart: grand-total label in the footer ('Total').
  ///
  /// In uz, this message translates to:
  /// **'Umumiy summa'**
  String get shopGrandTotal;

  /// S5 cart: primary button proceeding to checkout ('Place order').
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani rasmiylashtirish'**
  String get shopCheckout;

  /// S6 checkout: app bar title ('Checkout'). Not 'Payment': nothing is paid in the app.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiylashtirish'**
  String get shopCheckoutTitle;

  /// S6 checkout: section title above the delivery-address fields.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish manzili'**
  String get shopDeliveryAddress;

  /// S6 checkout: hint text in the empty delivery-address field (what to type).
  ///
  /// In uz, this message translates to:
  /// **'Shahar, tuman, ko\'cha, uy'**
  String get shopAddressHint;

  /// S6 checkout: hint text in the phone-number field.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqami'**
  String get shopPhoneHint;

  /// S6 checkout: section title above the payment-method card.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov usuli'**
  String get shopPaymentMethod;

  /// S6 checkout: the only payment method until Payme/Click are integrated — cash or an agreement with the seller.
  ///
  /// In uz, this message translates to:
  /// **'Naqd (yetkazganda)'**
  String get shopPaymentCashTitle;

  /// S6 checkout: line under the cash payment method — the app charges nothing; the seller calls to agree on payment.
  ///
  /// In uz, this message translates to:
  /// **'Ilovada pul yechilmaydi. Buyurtma yetkazilganda kuryerga to\'laysiz.'**
  String get shopPaymentCashHint;

  /// S6 checkout: primary button that sends the order to the seller ('Place order'). Not 'Pay': no payment happens in the app.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma berish'**
  String get shopPlaceOrder;

  /// S6 checkout: section title above the order summary.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma xulosasi'**
  String get shopOrderSummary;

  /// S6 checkout: snackbar shown when persisting the placed order to the server fails.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani serverga saqlashda xatolik: {error}'**
  String shopOrderSaveError(String error);

  /// S7 order confirmation: app bar title ('Order status').
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma holati'**
  String get shopOrderStatusTitle;

  /// S7 order confirmation: section title above the ordered items list.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma tarkibi'**
  String get shopOrderContents;

  /// S7 order confirmation: total label ('Total').
  ///
  /// In uz, this message translates to:
  /// **'Jami'**
  String get shopTotal;

  /// S7 order confirmation: snackbar confirming the craftsman was notified.
  ///
  /// In uz, this message translates to:
  /// **'Usta xabardor qilindi'**
  String get shopMasterNotified;

  /// S7 order confirmation: secondary button that notifies the craftsman the materials arrived.
  ///
  /// In uz, this message translates to:
  /// **'Ustaga topshirish'**
  String get shopHandToMaster;

  /// S7 order confirmation: text button returning to the shop home ('Back to shop').
  ///
  /// In uz, this message translates to:
  /// **'Do\'konga qaytish'**
  String get shopBackToShop;

  /// U4/U5 opened without a craftsman (deep link / restored route)
  ///
  /// In uz, this message translates to:
  /// **'Usta topilmadi'**
  String get mastersNotFound;

  /// Back from a screen with unsaved edits: confirm dialog
  ///
  /// In uz, this message translates to:
  /// **'Saqlanmagan o\'zgarishlar'**
  String get unsavedChangesTitle;

  /// Back from a screen with unsaved edits: confirm dialog
  ///
  /// In uz, this message translates to:
  /// **'Chiqsangiz, kiritganlaringiz yo\'qoladi.'**
  String get unsavedChangesBody;

  /// Back from a screen with unsaved edits: confirm dialog
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get unsavedChangesLeave;

  /// Back from a screen with unsaved edits: confirm dialog
  ///
  /// In uz, this message translates to:
  /// **'Qolish'**
  String get unsavedChangesStay;

  /// Wizard: creating the room on the server failed; offered with a retry
  ///
  /// In uz, this message translates to:
  /// **'Xona serverga saqlanmadi. Internetni tekshirib, qayta urinib ko\'ring.'**
  String get roomSaveFailed;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Kamera bilan o\'lchash'**
  String get newProjectArScanTitle;

  /// New-project card on Android: camera (ARCore) measure caption (3-5 words, read by screen readers too).
  ///
  /// In uz, this message translates to:
  /// **'Pol burchaklarini kamera bilan belgilang'**
  String get newProjectArScanCaption;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Telefonni polga qaratib sekin aylantiring'**
  String get arScanFindFloor;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Nishonni keyingi burchakka qo\'yib, burchak qo\'shing'**
  String get arScanCornersHint;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Burchak qo\'shish'**
  String get arScanAddCorner;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get arScanUndo;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Birinchi burchakka yaqinlashing — kontur yopiladi'**
  String get arScanSnapToFirst;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Telefonni yuqoriga burib, chiziqni shiftgacha torting'**
  String get arScanAimCeiling;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash'**
  String get arScanConfirm;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get arScanExit;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'O\'lchovni to\'xtatasizmi? Belgilangan burchaklar yo\'qoladi.'**
  String get arScanExitConfirm;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Yorug\'lik kam yoki telefon tez harakatlandi'**
  String get arScanTrackingLost;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Yorug\'roq joyda, gilam yoki naqshli polga qarating'**
  String get arScanFloorHint;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Ba\'zi burchaklar yo\'qoldi — ularni qayta belgilang'**
  String get arScanCornersLost;

  /// Android ARCore floor-plan scanner: 'Add corner' tapped with no floor under the reticle
  ///
  /// In uz, this message translates to:
  /// **'Nishon polga tushmayapti — telefonni pastroq qarating'**
  String get arScanNoFloorHere;

  /// Android ARCore floor-plan scanner: cancel button of the exit confirmation
  ///
  /// In uz, this message translates to:
  /// **'O\'lchashni davom ettirish'**
  String get arScanKeepMeasuring;

  /// Android ARCore floor-plan scanner: base point: aim where the wall meets the floor
  ///
  /// In uz, this message translates to:
  /// **'Nishonni devor va pol tutashgan burchakka qo\'ying'**
  String get arScanBaseHint;

  /// Android ARCore floor-plan scanner: button that places the base point
  ///
  /// In uz, this message translates to:
  /// **'Boshlash'**
  String get arScanStart;

  /// Android ARCore floor-plan scanner: button joining the last corner to the first
  ///
  /// In uz, this message translates to:
  /// **'Xonani yopish'**
  String get arScanCloseRoom;

  /// Android ARCore floor-plan scanner: final button: finish and open the review
  ///
  /// In uz, this message translates to:
  /// **'Rejani yaratish'**
  String get arScanCreatePlan;

  /// Android ARCore floor-plan scanner: hint once the room is closed; ↶ is the undo icon
  ///
  /// In uz, this message translates to:
  /// **'Xona tayyor. Xato bo\'lsa, ↶ bilan qayting'**
  String get arScanDoneHint;

  /// Android ARCore floor-plan scanner: summary label: floor perimeter
  ///
  /// In uz, this message translates to:
  /// **'Perimetr'**
  String get arScanPerimeter;

  /// Android ARCore floor-plan scanner: summary label: floor area
  ///
  /// In uz, this message translates to:
  /// **'Maydon'**
  String get arScanArea;

  /// Android ARCore floor-plan scanner: summary label: room volume
  ///
  /// In uz, this message translates to:
  /// **'Hajm'**
  String get arScanVolume;

  /// Android ARCore floor-plan scanner: unit after wall lengths and height (centimetres)
  ///
  /// In uz, this message translates to:
  /// **'sm'**
  String get arScanUnitCm;

  /// Android ARCore floor-plan scanner: unit after summary values (metres; m² and m³ add the superscript)
  ///
  /// In uz, this message translates to:
  /// **'m'**
  String get arScanUnitM;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Qayta o\'lchash'**
  String get arScanRescan;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Kamera bilan o\'lchash uchun \"Google Play Services for AR\" kerak'**
  String get arScanNotInstalled;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'O\'rnatish'**
  String get arScanInstall;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Xonani o\'lchash uchun kameraga ruxsat bering'**
  String get arScanCameraDenied;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalarni ochish'**
  String get arScanOpenSettings;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Bu telefonda kamera bilan o\'lchab bo\'lmaydi. Xonani chizib yoki o\'lchamlarini kiritib qo\'shing.'**
  String get arScanUnsupported;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'O\'lchab bo\'lmadi. Qayta urinib ko\'ring.'**
  String get arScanFailed;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Kamida 3 ta burchak kerak'**
  String get arScanRejected_too_few_corners;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Devorlar bir-birini kesib o\'tdi — burchaklarni tartib bilan belgilang'**
  String get arScanRejected_self_intersecting;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Bitta devor 30 m dan uzun chiqdi — burchak noto\'g\'ri joyga tushgan'**
  String get arScanRejected_wall_too_long;

  /// Android ARCore floor-plan scanner
  ///
  /// In uz, this message translates to:
  /// **'Kamera o\'lchovi: ±3–5% xato bo\'lishi mumkin, muhim devorlarni ruletka bilan tekshiring'**
  String get scanReviewArcoreAccuracy;

  /// Shop list: loaded fine, but nothing matches
  ///
  /// In uz, this message translates to:
  /// **'Hech narsa topilmadi'**
  String get shopNoResults;

  /// E10 search results: app bar title ('Search results').
  ///
  /// In uz, this message translates to:
  /// **'Qidiruv natijalari'**
  String get shopSearchResultsTitle;

  /// E10 search results: filter chip limiting results to items matching the active project.
  ///
  /// In uz, this message translates to:
  /// **'Loyihamga mos'**
  String get shopFilterForProject;

  /// E10 search results: filter chip sorting by rating.
  ///
  /// In uz, this message translates to:
  /// **'Reyting'**
  String get shopFilterRating;

  /// Shop search page: heading over the searches saved on this device
  ///
  /// In uz, this message translates to:
  /// **'Oxirgi qidiruvlar'**
  String get shopRecentSearches;

  /// Shop search page: button that forgets the recent searches
  ///
  /// In uz, this message translates to:
  /// **'Tozalash'**
  String get shopRecentClear;

  /// Shop search page: heading over the categories the active project's estimate needs
  ///
  /// In uz, this message translates to:
  /// **'Loyihangiz uchun'**
  String get shopSearchForProject;

  /// Shop search page: heading over all material categories
  ///
  /// In uz, this message translates to:
  /// **'Kategoriyalar'**
  String get shopSearchCategories;

  /// Masters search page: heading over the trades with the most craftsmen
  ///
  /// In uz, this message translates to:
  /// **'Ko\'p qidiriladi'**
  String get mastersPopularTrades;

  /// Masters search page: heading over the recommended craftsmen (verified, then rating)
  ///
  /// In uz, this message translates to:
  /// **'Eng yuqori reytingli ustalar'**
  String get mastersTopRated;

  /// Masters search page: button that shows the current results on the map
  ///
  /// In uz, this message translates to:
  /// **'Xaritada'**
  String get mastersOnMap;

  /// Masters search card: jobs done through the app
  ///
  /// In uz, this message translates to:
  /// **'{count, plural, other{{count} ta ish}}'**
  String mastersJobsCount(int count);

  /// Masters search card: price when only the minimum is known
  ///
  /// In uz, this message translates to:
  /// **'{price} dan'**
  String mastersPriceFrom(String price);

  /// E10 search results: count of matching results.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta natija'**
  String shopResultCount(int count);

  /// Verified badge label shown on a master profile (U4) and the user profile (E4).
  ///
  /// In uz, this message translates to:
  /// **'✓ Tasdiqlangan'**
  String get commonVerifiedBadge;

  /// U1 masters map: search field hint ('What kind of master do you need?').
  ///
  /// In uz, this message translates to:
  /// **'Qanday usta kerak?'**
  String get mastersSearchHint;

  /// Masters: approximate area name plus distance in km.
  ///
  /// In uz, this message translates to:
  /// **'{area} · ~{distance} km'**
  String mastersAreaDistance(String area, String distance);

  /// U1/U2 master pin sheet: button to open the full master profile.
  ///
  /// In uz, this message translates to:
  /// **'Profilni ko\'rish'**
  String get mastersViewProfile;

  /// U4 master profile: stat card label for rating.
  ///
  /// In uz, this message translates to:
  /// **'reyting'**
  String get mastersStatRating;

  /// U4 master profile: stat card label for completed jobs.
  ///
  /// In uz, this message translates to:
  /// **'ishlar'**
  String get mastersStatJobs;

  /// U4 master profile: portfolio section title.
  ///
  /// In uz, this message translates to:
  /// **'Portfolio'**
  String get mastersPortfolio;

  /// U4 master profile: empty state shown when the master has no portfolio photos.
  ///
  /// In uz, this message translates to:
  /// **'Hali portfolio surat qo\'shilmagan'**
  String get mastersPortfolioEmpty;

  /// U4 master profile: services section title.
  ///
  /// In uz, this message translates to:
  /// **'Xizmatlar'**
  String get mastersServices;

  /// U4 master profile: service row naming the master's trade works.
  ///
  /// In uz, this message translates to:
  /// **'{trade} ishlari'**
  String mastersServiceTrade(String trade);

  /// U4 master profile: consultation service row.
  ///
  /// In uz, this message translates to:
  /// **'Konsultatsiya'**
  String get mastersServiceConsultation;

  /// U4 master profile: location section title.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuv'**
  String get mastersLocation;

  /// U4 master profile: primary button to send the estimate to the master.
  ///
  /// In uz, this message translates to:
  /// **'Smetani yuborish'**
  String get mastersSendEstimate;

  /// U4 master profile: secondary button to write a message.
  ///
  /// In uz, this message translates to:
  /// **'Xabar yozish'**
  String get mastersSendMessage;

  /// U5 send-smeta sheet: personalized confirmation title.
  ///
  /// In uz, this message translates to:
  /// **'Loyihangizni {name} akaga yuborasizmi?'**
  String mastersSendConfirmTitle(String name);

  /// U5 send-smeta sheet: heading over the list of the customer's rooms to send.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi loyiha bo\'yicha?'**
  String get mastersProjectPickTitle;

  /// U5 send-smeta sheet: the customer has no projects; the request is sent without a room.
  ///
  /// In uz, this message translates to:
  /// **'Sizda hali loyiha yo\'q. So\'rov loyihasiz yuboriladi: usta siz bilan telefonda kelishadi.'**
  String get mastersNoProjects;

  /// U5 send-smeta sheet: the customer's projects could not be loaded.
  ///
  /// In uz, this message translates to:
  /// **'Loyihalarni yuklab bo\'lmadi'**
  String get mastersProjectsLoadFailed;

  /// U5 send-smeta sheet: project summary area and price.
  ///
  /// In uz, this message translates to:
  /// **'{area} m² · {price}'**
  String mastersProjectSummaryValue(String area, String price);

  /// U5 send-smeta sheet: optional comment field hint.
  ///
  /// In uz, this message translates to:
  /// **'Izoh (ixtiyoriy)'**
  String get mastersCommentHint;

  /// Shared form error (checkout, call-an-usta, shop/usta forms): the phone is not an Uzbek number; same text as the web app.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqami noto\'g\'ri. Masalan: +998 90 123 45 67'**
  String get phoneErrorInvalid;

  /// U5 send-to-usta screen: label of the phone field the usta calls back on.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamingiz'**
  String get mastersPhoneLabel;

  /// U5 send-smeta sheet: note explaining the master will review and propose a price.
  ///
  /// In uz, this message translates to:
  /// **'Usta smetani ko\'rib, o\'z narxini taklif qiladi'**
  String get mastersEstimateNote;

  /// U5 send-smeta sheet: snackbar shown after the estimate is sent.
  ///
  /// In uz, this message translates to:
  /// **'Smeta yuborildi'**
  String get mastersEstimateSent;

  /// U5 send-smeta sheet: primary send button.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get mastersSend;

  /// E4 profile: fallback display name when the user has no name ('User').
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi'**
  String get profileDefaultName;

  /// E4 profile: snackbar for not-yet-available features ('Coming soon').
  ///
  /// In uz, this message translates to:
  /// **'Tez kunda'**
  String get profileComingSoon;

  /// E4 profile: stat card label for project count.
  ///
  /// In uz, this message translates to:
  /// **'loyiha'**
  String get profileStatProjects;

  /// E4 profile: stat card label for order count.
  ///
  /// In uz, this message translates to:
  /// **'buyurtma'**
  String get profileStatOrders;

  /// E4 profile: stat card label for total money saved.
  ///
  /// In uz, this message translates to:
  /// **'tejaldi'**
  String get profileStatSaved;

  /// E4 profile: saved amount in millions of som.
  ///
  /// In uz, this message translates to:
  /// **'{amount} mln'**
  String profileSavedMln(String amount);

  /// E4 profile menu / E5 title: 'My projects'.
  ///
  /// In uz, this message translates to:
  /// **'Loyihalarim'**
  String get profileMenuProjects;

  /// E4 profile menu / E6 title: 'My orders'.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalarim'**
  String get profileMenuOrders;

  /// E4 profile menu / E11 title: 'Saved designs'.
  ///
  /// In uz, this message translates to:
  /// **'Saqlangan dizaynlar'**
  String get profileMenuSavedDesigns;

  /// E4 profile menu: 'My addresses'.
  ///
  /// In uz, this message translates to:
  /// **'Manzillarim'**
  String get profileMenuAddresses;

  /// E4 profile menu: 'Payment methods'.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov usullari'**
  String get profileMenuPaymentMethods;

  /// E4 profile menu: 'Language'.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get profileMenuLanguage;

  /// E4 profile menu: 'Settings'.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get profileMenuSettings;

  /// E4 profile menu: 'Help'.
  ///
  /// In uz, this message translates to:
  /// **'Yordam'**
  String get profileMenuHelp;

  /// E4 profile menu: 'Log out'.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get profileMenuLogout;

  /// E4 profile: snackbar showing the current language ('Uzbek').
  ///
  /// In uz, this message translates to:
  /// **'O\'zbekcha'**
  String get profileLanguageUzbek;

  /// E5 projects: filter chip / status badge for ongoing projects.
  ///
  /// In uz, this message translates to:
  /// **'Davom etayotgan'**
  String get profileFilterOngoing;

  /// E5 projects: filter chip / status badge for finished projects.
  ///
  /// In uz, this message translates to:
  /// **'Tugagan'**
  String get profileFilterFinished;

  /// E5 projects: empty state title ('No projects yet').
  ///
  /// In uz, this message translates to:
  /// **'Hali loyiha yo\'q'**
  String get profileProjectsEmptyTitle;

  /// E5 projects: empty state message ('Start your first project').
  ///
  /// In uz, this message translates to:
  /// **'Birinchi loyihangizni boshlang'**
  String get profileProjectsEmptyMessage;

  /// E5 projects: empty state action button ('+ New project').
  ///
  /// In uz, this message translates to:
  /// **'+ Yangi loyiha'**
  String get profileProjectsEmptyAction;

  /// E5 projects: project card metadata line: rooms, then 'location · date' (or just the date when there is no address).
  ///
  /// In uz, this message translates to:
  /// **'{count} xona · {details}'**
  String profileProjectMeta(int count, String details);

  /// E6 orders: empty state title ('No orders').
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma yo\'q'**
  String get profileOrdersEmptyTitle;

  /// E6 orders: empty state message ('Your shop purchases appear here').
  ///
  /// In uz, this message translates to:
  /// **'Do\'kondan xarid qilganingizda shu yerda ko\'rinadi'**
  String get profileOrdersEmptyMessage;

  /// Order status: order accepted.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilindi'**
  String get orderStepAccepted;

  /// Order status: items being gathered.
  ///
  /// In uz, this message translates to:
  /// **'Yig\'ilmoqda'**
  String get orderStepGathering;

  /// Order status: order out for delivery.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lda'**
  String get orderStepOnTheWay;

  /// Order status: order delivered.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazildi'**
  String get orderStepDelivered;

  /// Order status: order cancelled (by the buyer, the shop or an administrator).
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilindi'**
  String get orderStepCancelled;

  /// Order status the app does not recognise (newer server status); shown instead of guessing a stage.
  ///
  /// In uz, this message translates to:
  /// **'Holat aniqlanmadi'**
  String get orderStepUnknown;

  /// S7 order status: the reason the order was cancelled, as written by whoever cancelled it.
  ///
  /// In uz, this message translates to:
  /// **'Sabab: {reason}'**
  String orderCancelReason(String reason);

  /// S7 order status: shown instead of the delivery stepper when the order was cancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bu buyurtma bekor qilingan.'**
  String get orderCancelledMessage;

  /// S7 order status: shown instead of the stepper when the server sent a status this app version does not know.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma holatini ko\'rsatib bo\'lmadi. Ilovani yangilang.'**
  String get orderUnknownStatusMessage;

  /// E11 saved designs: empty state title ('No saved designs').
  ///
  /// In uz, this message translates to:
  /// **'Saqlangan dizayn yo\'q'**
  String get profileSavedDesignsEmptyTitle;

  /// E11 saved designs: empty state message ('Save designs you like here').
  ///
  /// In uz, this message translates to:
  /// **'Yoqqan dizaynlaringizni shu yerda saqlab qo\'ying'**
  String get profileSavedDesignsEmptyMessage;

  /// E8 tutorial: app bar title ('Demo guide').
  ///
  /// In uz, this message translates to:
  /// **'Demo qo\'llanma'**
  String get onboardingDemoTitle;

  /// E8 tutorial: step 1.
  ///
  /// In uz, this message translates to:
  /// **'Xona qo\'shing: LiDAR bilan skanerlang, o\'lchamlarini yozing yoki shaklini chizing'**
  String get onboardingDemoStep1;

  /// E8 tutorial: step 2.
  ///
  /// In uz, this message translates to:
  /// **'Skanerda turini tanlang: «Oddiy» (o\'lcham, eshik, deraza) yoki «Real» (haqiqiy rang va jihozlar); oxirida xona turini tasdiqlang'**
  String get onboardingDemoStep2;

  /// E8 tutorial: step 3.
  ///
  /// In uz, this message translates to:
  /// **'3D Studio\'da xonaning hozirgi holatini belgilang: smetaga faqat o\'zgaradigan qismi kiradi'**
  String get onboardingDemoStep3;

  /// E8 tutorial: step 4.
  ///
  /// In uz, this message translates to:
  /// **'Devor yoki polga bosib material va mebel tanlang; rozetka, chiroq va santexnika ham Studio\'da'**
  String get onboardingDemoStep4;

  /// E8 tutorial: step 5.
  ///
  /// In uz, this message translates to:
  /// **'Smetani ko\'ring va materiallarni do\'kondan sotib oling'**
  String get onboardingDemoStep5;

  /// E8 tutorial: video placeholder caption ('Watch the video').
  ///
  /// In uz, this message translates to:
  /// **'Videoni ko\'rish'**
  String get onboardingDemoWatchVideo;

  /// E8 tutorial: button to try the app directly ('I'll try it myself').
  ///
  /// In uz, this message translates to:
  /// **'O\'zim sinab ko\'raman'**
  String get onboardingDemoTryMyself;

  /// Wallpaper library sheet: snackbar confirming an uploaded wallpaper was added to the library.
  ///
  /// In uz, this message translates to:
  /// **'✓ Oboy kutubxonaga qo\'shildi'**
  String get interiorWallpaperAdded;

  /// Wallpaper library sheet: snackbar shown when the wallpaper upload fails.
  ///
  /// In uz, this message translates to:
  /// **'Yuklab bo\'lmadi: {error}'**
  String interiorUploadFailed(String error);

  /// Wallpaper library sheet: title ('Wallpaper library').
  ///
  /// In uz, this message translates to:
  /// **'Oboy kutubxonasi'**
  String get interiorWallpaperLibrary;

  /// Wallpaper library sheet: upload button label while an image is uploading.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda…'**
  String get interiorUploading;

  /// Wallpaper library sheet: upload button label ('Upload image').
  ///
  /// In uz, this message translates to:
  /// **'Rasm yuklash'**
  String get interiorUploadImage;

  /// Wallpaper library sheet: empty-state message inviting the user to upload the first wallpaper.
  ///
  /// In uz, this message translates to:
  /// **'Hali oboy yo\'q — birinchi bo\'lib rasm yuklang'**
  String get interiorNoWallpapers;

  /// E1 estimation: app bar title prefix, followed by the room name and dimensions ('Renovation estimate').
  ///
  /// In uz, this message translates to:
  /// **'Remont smetasi'**
  String get estimateTitlePrefix;

  /// E1 estimation: fallback room name shown in the title when the room has none ('Living room').
  ///
  /// In uz, this message translates to:
  /// **'Mehmonxona'**
  String get estimateDefaultRoomName;

  /// E1 estimation: snackbar shown when downloading the smeta PDF fails.
  ///
  /// In uz, this message translates to:
  /// **'PDF yuklab bo\'lmadi: {error}'**
  String estimatePdfFailed(String error);

  /// E1 estimation: fallback label in the savings banner for already-done work ('Some work').
  ///
  /// In uz, this message translates to:
  /// **'Ba\'zi ishlar'**
  String get estimateSomeWork;

  /// E1 estimation: generic fallback stage label in the savings banner ('Stage').
  ///
  /// In uz, this message translates to:
  /// **'Bosqich'**
  String get estimateStageFallback;

  /// E1 smeta: warning banner when the Studio has a floor type but no floor product, so the floor is missing from the estimate.
  ///
  /// In uz, this message translates to:
  /// **'Pol turi tanlangan, lekin mahsulot tanlanmagan — pol smetaga kirmadi.'**
  String get estimateFloorUnpriced;

  /// E1 smeta: button on the floor warning that opens the Studio to pick a floor product.
  ///
  /// In uz, this message translates to:
  /// **'Polni tanlash'**
  String get estimateFloorPick;

  /// Estimate adjust: E1 tooltip and E3 app bar title ('Adjust estimate').
  ///
  /// In uz, this message translates to:
  /// **'Smeta sozlash'**
  String get estimateAdjust;

  /// E1 estimation: label above the big total price card ('Approximate total price').
  ///
  /// In uz, this message translates to:
  /// **'Taxminiy umumiy narx'**
  String get estimateApproxTotal;

  /// Estimate: labour cost column/summary label ('Labour') (E1, E2, E3).
  ///
  /// In uz, this message translates to:
  /// **'Ishchi kuchi'**
  String get estimateLabor;

  /// E1 estimation: green savings banner stating a stage already existed and how much was saved.
  ///
  /// In uz, this message translates to:
  /// **'{label} allaqachon bor edi — {amount} tejaldingiz'**
  String estimateSavingsBanner(String label, String amount);

  /// E1 estimation: note on an excluded stage row ('you already have it — not counted').
  ///
  /// In uz, this message translates to:
  /// **'sizda mavjud — hisoblanmadi'**
  String get estimateExcludedNote;

  /// E1 estimation: struck-through price shown for excluded stages ('0 som').
  ///
  /// In uz, this message translates to:
  /// **'0 so\'m'**
  String get estimateZeroSom;

  /// E1 estimation: PDF button label while the PDF is being prepared.
  ///
  /// In uz, this message translates to:
  /// **'Tayyorlanmoqda…'**
  String get estimatePreparingPdf;

  /// E1 estimation: primary button to buy materials from shops.
  ///
  /// In uz, this message translates to:
  /// **'Do\'konlardan xarid qilish'**
  String get estimateBuyFromShops;

  /// E1 estimation: secondary button to send the estimate to a craftsman.
  ///
  /// In uz, this message translates to:
  /// **'Ustaga yuborish'**
  String get estimateSendToMaster;

  /// E2 material costs: materials subtotal row label ('Materials total').
  ///
  /// In uz, this message translates to:
  /// **'Materiallar jami'**
  String get estimateMaterialsTotal;

  /// E2 material costs: sticky stage total label ('Stage total').
  ///
  /// In uz, this message translates to:
  /// **'Bosqich jami'**
  String get estimateStageTotal;

  /// E2 material costs: button adding this stage's materials to the cart.
  ///
  /// In uz, this message translates to:
  /// **'Materiallarni savatga'**
  String get estimateAddMaterialsToCart;

  /// E3 labor costs: section title above the quality-tier options ('Quality level').
  ///
  /// In uz, this message translates to:
  /// **'Sifat darajasi'**
  String get estimateQualityLevel;

  /// E3 labor costs: DIY switch title ('Don't include labour').
  ///
  /// In uz, this message translates to:
  /// **'Ishchi kuchini qo\'shmaslik'**
  String get estimateExcludeLabor;

  /// E3 labor costs: DIY switch subtitle ('I'll do it myself — only materials are counted').
  ///
  /// In uz, this message translates to:
  /// **'O\'zim bajaraman — faqat materiallar hisoblanadi'**
  String get estimateDiySubtitle;

  /// E3 labor costs: summary row for the delta savings from an excluded stage.
  ///
  /// In uz, this message translates to:
  /// **'Delta tejash ({stage})'**
  String estimateDeltaSavings(String stage);

  /// E3 labor costs: sticky new total label ('New total').
  ///
  /// In uz, this message translates to:
  /// **'Yangi jami'**
  String get estimateNewTotal;

  /// E3 labor costs: primary button saving the estimate and returning to E1.
  ///
  /// In uz, this message translates to:
  /// **'Smetani saqlash'**
  String get estimateSaveEstimate;

  /// E1 button that opens the 3D Studio, where the new web AI designer lives.
  ///
  /// In uz, this message translates to:
  /// **'AI dizayner (3D Studio)'**
  String get studioAiDesignerInStudio;

  /// AI designer: E1 button and AI builder sheet header ('AI designer').
  ///
  /// In uz, this message translates to:
  /// **'AI dizayner'**
  String get studioAiDesigner;

  /// AI builder sheet: snackbar confirming the AI's changes were applied.
  ///
  /// In uz, this message translates to:
  /// **'✓ AI o\'zgarishlari qo\'llanildi'**
  String get studioAiApplied;

  /// AI builder sheet: snackbar shown when applying the AI patch fails.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'llab bo\'lmadi: {error}'**
  String studioApplyFailed(String error);

  /// AI builder sheet: example prompt hint in the request text field.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: \"Devorlarni iliq bej rangga bo\'ya va divan qo\'sh\"'**
  String get studioAiHint;

  /// AI builder sheet: heading over the optional furniture style chips; the chosen style is put in front of the request.
  ///
  /// In uz, this message translates to:
  /// **'Uslub (ixtiyoriy)'**
  String get studioAiStyleLabel;

  /// AI builder sheet: generate button label while the AI is working.
  ///
  /// In uz, this message translates to:
  /// **'Ishlanmoqda…'**
  String get studioGenerating;

  /// AI builder sheet: generate button label ('Generate').
  ///
  /// In uz, this message translates to:
  /// **'Yaratish'**
  String get studioGenerate;

  /// AI builder sheet: streamed event row for a tool call the agent made.
  ///
  /// In uz, this message translates to:
  /// **'Amal: {name}'**
  String studioActionLabel(String name);

  /// AI builder sheet: streamed event row for a completed tool result.
  ///
  /// In uz, this message translates to:
  /// **'Bajarildi: {name}'**
  String studioDoneLabel(String name);

  /// AI builder sheet: error tile shown when the AI could not respond, followed by the error detail.
  ///
  /// In uz, this message translates to:
  /// **'AI hozircha javob berolmadi.\n{message}'**
  String studioAiNoResponse(String message);

  /// AI builder sheet: proposed change line for the new ceiling height in meters.
  ///
  /// In uz, this message translates to:
  /// **'Shift balandligi: {height} m'**
  String studioChangeCeiling(String height);

  /// AI builder sheet: proposed change line for how many surface materials changed.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta yuza materiali'**
  String studioChangeSurfaces(int count);

  /// AI builder sheet: proposed change line for how many wall dimensions changed.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta devor o\'lchami'**
  String studioChangeWalls(int count);

  /// AI builder sheet: proposed change line for how many furniture items changed.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mebel'**
  String studioChangeFurniture(int count);

  /// AI builder sheet: proposed change line for how many lights changed.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta chiroq'**
  String studioChangeLights(int count);

  /// AI builder sheet: button applying the AI's proposed changes ('Apply').
  ///
  /// In uz, this message translates to:
  /// **'Qo\'llash'**
  String get studioApply;

  /// Studio WebView: error shown when opening the studio while unauthenticated ('Log in to open the studio').
  ///
  /// In uz, this message translates to:
  /// **'Studio ochish uchun tizimga kiring.'**
  String get studioLoginRequired;

  /// Studio WebView: line under the spinner while the studio page loads, before its first paint ('Loading the Studio…').
  ///
  /// In uz, this message translates to:
  /// **'Studio yuklanmoqda…'**
  String get studioLoading;

  /// Studio WebView: error shown when the studio page fails to load.
  ///
  /// In uz, this message translates to:
  /// **'Studio yuklanmadi: {error}'**
  String studioLoadFailed(String error);

  /// Studio WebView: default app-bar title when no room-specific title is given.
  ///
  /// In uz, this message translates to:
  /// **'3D Studio'**
  String get studioWebViewTitle;

  /// Previous-step button label ('Back') in the wall-measurement and 3D wizard step navigation.
  ///
  /// In uz, this message translates to:
  /// **'Ortga'**
  String get actionPrev;

  /// Fallback room name used when the user leaves the room-name field empty.
  ///
  /// In uz, this message translates to:
  /// **'Xona'**
  String get roomDefaultName;

  /// Name of a room saved from a scan or a drawing (and of its project on Home), in the app's language.
  ///
  /// In uz, this message translates to:
  /// **'Mening xonam'**
  String get myRoomDefaultName;

  /// Label above the ceiling-height control on the scan-review and draw-room screens.
  ///
  /// In uz, this message translates to:
  /// **'Shift balandligi'**
  String get ceilingHeightLabel;

  /// Label for the wall-length value/slider on the wall-measurement and 3D wizard steps.
  ///
  /// In uz, this message translates to:
  /// **'Uzunlik'**
  String get measureLength;

  /// Add door/window button label on the 3D wizard wall step (spaced variant).
  ///
  /// In uz, this message translates to:
  /// **'Eshik / Deraza qo\'shish'**
  String get openingAddSpaced;

  /// Door/window sheet type chip: door.
  ///
  /// In uz, this message translates to:
  /// **'Eshik'**
  String get openingTypeDoor;

  /// Door/window sheet type chip: window.
  ///
  /// In uz, this message translates to:
  /// **'Deraza'**
  String get openingTypeWindow;

  /// Door/window sheet type chip: balcony door.
  ///
  /// In uz, this message translates to:
  /// **'Balkon eshigi'**
  String get openingTypeBalcony;

  /// Door/window sheet: size (cm) section label.
  ///
  /// In uz, this message translates to:
  /// **'O\'lcham (sm)'**
  String get openingSizeLabel;

  /// Door/window sheet: custom-size chip ('Other size…').
  ///
  /// In uz, this message translates to:
  /// **'Boshqa o\'lcham…'**
  String get openingSizeOther;

  /// Door/window sheet: position-along-wall slider label.
  ///
  /// In uz, this message translates to:
  /// **'Devor bo\'ylab joylashuvi'**
  String get openingPositionLabel;

  /// Door/window sheet: confirm button that adds the opening to the wall.
  ///
  /// In uz, this message translates to:
  /// **'Devorga qo\'shish'**
  String get openingAddToWall;

  /// New-project bottom sheet title.
  ///
  /// In uz, this message translates to:
  /// **'Yangi loyiha'**
  String get newProjectTitle;

  /// New-project bottom sheet subtitle ('How do you want to add the room?').
  ///
  /// In uz, this message translates to:
  /// **'Xonani qanday qo\'shmoqchisiz?'**
  String get newProjectSubtitle;

  /// New-project entry: 3D wizard title.
  ///
  /// In uz, this message translates to:
  /// **'3D Master'**
  String get newProjectWizardTitle;

  /// New-project card: 3D wizard caption (3-5 words, read by screen readers too).
  ///
  /// In uz, this message translates to:
  /// **'Xona o\'lchamlarini kiriting'**
  String get newProjectWizardCaption;

  /// New-project entry and scan screen app bar: LiDAR scanner title.
  ///
  /// In uz, this message translates to:
  /// **'LiDAR skaner'**
  String get newProjectLidarTitle;

  /// New-project card: LiDAR scanner caption (3-5 words, read by screen readers too).
  ///
  /// In uz, this message translates to:
  /// **'Xonani LiDAR bilan skanerlang'**
  String get newProjectLidarCaption;

  /// New-project entry and unsupported-LiDAR fallback: draw-it-yourself title.
  ///
  /// In uz, this message translates to:
  /// **'O\'zingiz chizing'**
  String get newProjectDrawTitle;

  /// New-project card: draw-it-yourself caption (3-5 words, read by screen readers too).
  ///
  /// In uz, this message translates to:
  /// **'Xonani barmoq bilan chizing'**
  String get newProjectDrawCaption;

  /// Room summary / wizard openings count value (e.g. '3 ta').
  ///
  /// In uz, this message translates to:
  /// **'{count} ta'**
  String summaryOpeningsCount(int count);

  /// Default name given to a newly measured room/project, used until the user renames it.
  ///
  /// In uz, this message translates to:
  /// **'Mehmonxona ta\'miri'**
  String get roomSetupDefaultProjectName;

  /// Wall measurements screen: app-bar title for wall A.
  ///
  /// In uz, this message translates to:
  /// **'Devor A'**
  String get roomSetupWallLabelA;

  /// Wall measurements screen: app-bar title for wall B.
  ///
  /// In uz, this message translates to:
  /// **'Devor B'**
  String get roomSetupWallLabelB;

  /// Wall measurements screen: app-bar title for wall C.
  ///
  /// In uz, this message translates to:
  /// **'Devor C'**
  String get roomSetupWallLabelC;

  /// Wall measurements screen: app-bar title for wall D.
  ///
  /// In uz, this message translates to:
  /// **'Devor D'**
  String get roomSetupWallLabelD;

  /// Wall measurements screen: generic app-bar title fallback for an unknown wall type.
  ///
  /// In uz, this message translates to:
  /// **'Devor'**
  String get roomSetupWallLabelFallback;

  /// 3D room wizard app bar title ('New room').
  ///
  /// In uz, this message translates to:
  /// **'Yangi xona'**
  String get wizardTitle;

  /// 3D wizard ceiling step question ('Ceiling height?').
  ///
  /// In uz, this message translates to:
  /// **'Shiftning balandligi?'**
  String get wizardCeilingQuestion;

  /// 3D wizard ceiling step hint ('Usually between 2.5–3.2 metres').
  ///
  /// In uz, this message translates to:
  /// **'Odatda 2.5–3.2 metr oralig\'ida'**
  String get wizardCeilingHint;

  /// 3D wizard ceiling step: exact-value field label.
  ///
  /// In uz, this message translates to:
  /// **'Aniq qiymat (m)'**
  String get wizardExactValue;

  /// Room wizard, ceiling step: the typed height is not a number in the accepted range; Next stays disabled.
  ///
  /// In uz, this message translates to:
  /// **'Shift balandligi {min} m dan {max} m gacha bo\'lishi kerak'**
  String wizardCeilingOutOfRange(String min, String max);

  /// 3D wizard wall step heading, e.g. 'A devor'.
  ///
  /// In uz, this message translates to:
  /// **'{letter} devor'**
  String wizardWallTitle(String letter);

  /// 3D wizard wall step subtitle ('Enter its length').
  ///
  /// In uz, this message translates to:
  /// **'Uzunligini kiriting'**
  String get wizardWallSubtitle;

  /// Wizard last step: dimensions entered but not yet saved (saved by the buttons below)
  ///
  /// In uz, this message translates to:
  /// **'O\'lchamlar tayyor'**
  String get wizardSummaryTitle;

  /// 3D wizard summary subtitle confirming the room parameters were recorded.
  ///
  /// In uz, this message translates to:
  /// **'Smeta yoki bezashni tanlang — xona shunda saqlanadi'**
  String get wizardSummarySubtitle;

  /// 3D wizard summary stat: floor area (uppercase).
  ///
  /// In uz, this message translates to:
  /// **'POL MAYDONI'**
  String get wizardStatFloor;

  /// 3D wizard summary stat: net wall area (uppercase).
  ///
  /// In uz, this message translates to:
  /// **'DEVOR MAYDONI (NETTO)'**
  String get wizardStatWallNet;

  /// 3D wizard summary stat: perimeter (uppercase).
  ///
  /// In uz, this message translates to:
  /// **'PERIMETR'**
  String get wizardStatPerimeter;

  /// 3D wizard summary stat: openings (uppercase).
  ///
  /// In uz, this message translates to:
  /// **'ESHIK/DERAZALAR'**
  String get wizardStatOpenings;

  /// 3D wizard summary primary CTA ('View estimate').
  ///
  /// In uz, this message translates to:
  /// **'Smeta ko\'rish'**
  String get wizardViewSmeta;

  /// 3D wizard summary: loading label while the studio is opening.
  ///
  /// In uz, this message translates to:
  /// **'Ochilmoqda…'**
  String get wizardOpening;

  /// 3D wizard summary secondary CTA ('Start decorating').
  ///
  /// In uz, this message translates to:
  /// **'Bezashni boshlash'**
  String get wizardStartDesign;

  /// LiDAR scanning screen: 'Scanning...' status.
  ///
  /// In uz, this message translates to:
  /// **'Skanerlanyapti...'**
  String get lidarScanning;

  /// LiDAR scanning screen hint: 'Move the phone slowly'.
  ///
  /// In uz, this message translates to:
  /// **'Telefonni sekin harakatlantiring'**
  String get lidarMoveHint;

  /// LiDAR scanning found-stat label: wall (used as '{count} devor').
  ///
  /// In uz, this message translates to:
  /// **'devor'**
  String get lidarLabelWall;

  /// LiDAR scanning found-stat label: door.
  ///
  /// In uz, this message translates to:
  /// **'eshik'**
  String get lidarLabelDoor;

  /// LiDAR scanning found-stat label: window.
  ///
  /// In uz, this message translates to:
  /// **'deraza'**
  String get lidarLabelWindow;

  /// Room-scan review page app bar title ('Scan result').
  ///
  /// In uz, this message translates to:
  /// **'Skan natijasi'**
  String get scanReviewTitle;

  /// Room-scan review: detected ceiling height.
  ///
  /// In uz, this message translates to:
  /// **'Aniqlangan: {value}'**
  String scanReviewDetected(String value);

  /// Room-scan review: walls section header with count.
  ///
  /// In uz, this message translates to:
  /// **'Devorlar ({count})'**
  String scanReviewWalls(int count);

  /// Room-scan review: per-wall row label, e.g. 'Devor 1'.
  ///
  /// In uz, this message translates to:
  /// **'Devor {number}'**
  String scanReviewWall(int number);

  /// Room-scan review: detected-objects section header with count.
  ///
  /// In uz, this message translates to:
  /// **'Topilgan buyumlar ({count})'**
  String scanReviewObjects(int count);

  /// Room-scan review: shown when no objects were detected.
  ///
  /// In uz, this message translates to:
  /// **'Buyum topilmadi'**
  String get scanReviewNoObjects;

  /// Room-scan review: snackbar shown right after continuing to the studio, when the scan detected at least one object, pointing the user at the studio's scan-overlay toggle so the detection isn't missed.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta buyum aniqlandi — Studio\'da \"Skan ko\'rinishi\"da ko\'rasiz'**
  String scanReviewObjectsDetectedNotice(int count);

  /// Room-scan review: re-scan button.
  ///
  /// In uz, this message translates to:
  /// **'Qayta skanerlash'**
  String get scanReviewRescan;

  /// Room-scan review: header of the compact 'what we detected' summary shown under the 2-D preview.
  ///
  /// In uz, this message translates to:
  /// **'Nimalar aniqlandi'**
  String get scanReviewSummaryTitle;

  /// Room-scan review summary chip label: walls.
  ///
  /// In uz, this message translates to:
  /// **'Devor'**
  String get scanReviewSummaryWalls;

  /// Room-scan review summary chip label: doors.
  ///
  /// In uz, this message translates to:
  /// **'Eshik'**
  String get scanReviewSummaryDoors;

  /// Room-scan review summary chip label: windows.
  ///
  /// In uz, this message translates to:
  /// **'Deraza'**
  String get scanReviewSummaryWindows;

  /// Room-scan review summary chip label: detected objects.
  ///
  /// In uz, this message translates to:
  /// **'Buyum'**
  String get scanReviewSummaryObjects;

  /// Room-scan review summary: warning that some detected items carry a low RoomPlan confidence.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta element past aniqlikda o\'lchandi — o\'lchamlarni tekshiring.'**
  String scanReviewSummaryLowConfidence(int count);

  /// Room-scan review summary hint shown when zero doors or zero windows were detected.
  ///
  /// In uz, this message translates to:
  /// **'Eshik yoki deraza topilmadi. Shisha va ochiq eshiklar ko\'pincha aniqlanmaydi.'**
  String get scanReviewSummaryNoOpenings;

  /// Room-scan review summary hint: second line telling the user how to improve the scan.
  ///
  /// In uz, this message translates to:
  /// **'Yaqinroqdan, sekinroq qayta skanerlang.'**
  String get scanReviewSummaryRescanHint;

  /// Room-scan review: heading above the scanned plan asking whether the scan missed a door or window (e.g. a flush door RoomPlan cannot see).
  ///
  /// In uz, this message translates to:
  /// **'Eshik yoki deraza qolib ketdimi?'**
  String get scanReviewMissedOpeningTitle;

  /// Room-scan review: under the missed-opening heading; tapping a wall on the plan opens the door/window sheet at that spot.
  ///
  /// In uz, this message translates to:
  /// **'Rejada devorni bosing — o\'sha joyga eshik yoki deraza qo\'shasiz.'**
  String get scanReviewMissedOpeningTap;

  /// Multi-room scan review: under the missed-opening heading; points to the per-room doors-and-windows button.
  ///
  /// In uz, this message translates to:
  /// **'Xona ostidagi «Eshik va derazalar» tugmasini bosing va qo\'shing.'**
  String get flatReviewMissedOpeningHint;

  /// Multi-room scan review: button under a room's name that opens its plan and door/window list; count = doors and windows in that room.
  ///
  /// In uz, this message translates to:
  /// **'Eshik va derazalar: {count}'**
  String flatReviewRoomOpenings(int count);

  /// Multi-room scan review: closes one room's doors-and-windows sheet.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get flatReviewRoomOpeningsDone;

  /// Snackbar after saving a scanned room when the user's review edits could not be written back over the server's scan conversion.
  ///
  /// In uz, this message translates to:
  /// **'Skan natijasidagi o\'zgarishlar (eshik, deraza, shift balandligi) saqlanmadi — Studiyada tuzating.'**
  String get scanReviewEditsNotSaved;

  /// Room-scan review: snackbar when the room could not be saved.
  ///
  /// In uz, this message translates to:
  /// **'Xonani saqlab bo\'lmadi. Internetni tekshiring.'**
  String get scanReviewSaveFailed;

  /// Room-scan review: snackbar when the server refused the scanned room (HTTP 400/422). The scan stays on the phone for a retry.
  ///
  /// In uz, this message translates to:
  /// **'Server xonani qabul qilmadi. Skan telefonda saqlandi — qayta urinib ko\'ring.'**
  String get scanReviewSaveRejected;

  /// Room-scan review: snackbar when saving the scanned room failed on the server (5xx or unexpected). The scan stays on the phone for a retry.
  ///
  /// In uz, this message translates to:
  /// **'Xonani saqlashda xatolik yuz berdi. Skan telefonda saqlandi — birozdan so\'ng qayta urinib ko\'ring.'**
  String get scanReviewSaveServerError;

  /// Room-scan review: snackbar shown in the studio when the scan artifact (mesh/USDZ) upload failed; the room itself was still created.
  ///
  /// In uz, this message translates to:
  /// **'Skan fayllari yuklanmadi: {error} Xona saqlandi, keyinroq qayta skanerlashingiz mumkin.'**
  String scanReviewUploadFailed(String error);

  /// Room-scan review: snackbar shown in the studio when uploading the generated floor-plan thumbnail failed; the room itself was still created and only its project-card preview stays empty.
  ///
  /// In uz, this message translates to:
  /// **'Xona ko\'rinishi yuklanmadi: {error} Loyiha kartasi rasmsiz ko\'rinadi.'**
  String scanReviewThumbnailFailed(String error);

  /// Room-scan review: generic error snackbar with detail.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik: {error}'**
  String scanReviewError(String error);

  /// Room-scan review: ceiling-height choice chip label, e.g. '2.7 m'.
  ///
  /// In uz, this message translates to:
  /// **'{h} m'**
  String scanReviewCeilingHeightValue(String h);

  /// Dialog title offered at app start when a LiDAR scan was interrupted before being saved.
  ///
  /// In uz, this message translates to:
  /// **'Tugallanmagan skan topildi'**
  String get pendingScanTitle;

  /// Dialog body for the resume-interrupted-scan prompt.
  ///
  /// In uz, this message translates to:
  /// **'Siz oldin xonani skanerlagansiz, lekin \"Davom etish\"ni bosmasdan chiqib ketgansiz. Davom ettiramizmi?'**
  String get pendingScanBody;

  /// Resume-interrupted-scan dialog: button to go back to the review screen.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get pendingScanResume;

  /// Resume-interrupted-scan dialog: button to discard the saved scan.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get pendingScanDiscard;

  /// Detected-object category label: table.
  ///
  /// In uz, this message translates to:
  /// **'Stol'**
  String get scanCategoryTable;

  /// Detected-object category label: chair.
  ///
  /// In uz, this message translates to:
  /// **'Stul'**
  String get scanCategoryChair;

  /// Detected-object category label: sofa.
  ///
  /// In uz, this message translates to:
  /// **'Divan'**
  String get scanCategorySofa;

  /// Detected-object category label: bed.
  ///
  /// In uz, this message translates to:
  /// **'Karavot'**
  String get scanCategoryBed;

  /// Detected-object category label: storage (cabinet/wardrobe).
  ///
  /// In uz, this message translates to:
  /// **'Shkaf'**
  String get scanCategoryStorage;

  /// Detected-object category label: refrigerator.
  ///
  /// In uz, this message translates to:
  /// **'Muzlatgich'**
  String get scanCategoryRefrigerator;

  /// Detected-object category label: stove.
  ///
  /// In uz, this message translates to:
  /// **'Plita'**
  String get scanCategoryStove;

  /// Detected-object category label: sink.
  ///
  /// In uz, this message translates to:
  /// **'Rakovina'**
  String get scanCategorySink;

  /// Detected-object category label: toilet.
  ///
  /// In uz, this message translates to:
  /// **'Unitaz'**
  String get scanCategoryToilet;

  /// Detected-object category label: bathtub.
  ///
  /// In uz, this message translates to:
  /// **'Vanna'**
  String get scanCategoryBathtub;

  /// Detected-object category label: washing machine.
  ///
  /// In uz, this message translates to:
  /// **'Kir yuvish mashinasi'**
  String get scanCategoryWasher;

  /// Detected-object category label: television.
  ///
  /// In uz, this message translates to:
  /// **'Televizor'**
  String get scanCategoryTelevision;

  /// Detected-object category label: fireplace.
  ///
  /// In uz, this message translates to:
  /// **'Kamin'**
  String get scanCategoryFireplace;

  /// Detected-object category label: stairs.
  ///
  /// In uz, this message translates to:
  /// **'Zina'**
  String get scanCategoryStairs;

  /// Detected-object category label: fallback for an unrecognized category.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get scanCategoryOther;

  /// Room-scan screen error: a scan is already running.
  ///
  /// In uz, this message translates to:
  /// **'Skaner allaqachon ishlayapti.'**
  String get scanBusy;

  /// Room-scan screen error: scanning failed, try again.
  ///
  /// In uz, this message translates to:
  /// **'Skanerlashda xatolik. Qayta urinib ko\'ring.'**
  String get scanFailedRetry;

  /// Room-scan screen error with underlying message.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik: {message}'**
  String scanErrorPrefixed(String message);

  /// Room-scan screen error: no valid room detected.
  ///
  /// In uz, this message translates to:
  /// **'Xona aniqlanmadi. Qayta urinib ko\'ring.'**
  String get scanNotDetected;

  /// Unsupported-device sheet title ('LiDAR not available').
  ///
  /// In uz, this message translates to:
  /// **'LiDAR mavjud emas'**
  String get scanLidarUnavailableTitle;

  /// Unsupported-device sheet body explaining LiDAR requirements and offering alternatives.
  ///
  /// In uz, this message translates to:
  /// **'LiDAR skaner faqat LiDAR\'li qurilmalarda ishlaydi: iPhone Pro (12 Pro va undan yangilari) yoki iPad Pro. Xonani boshqa usulda qo\'shing:'**
  String get scanLidarUnavailableBody;

  /// Room-scan screen: 'Scanning the room…' progress label.
  ///
  /// In uz, this message translates to:
  /// **'Xona skanerlanmoqda…'**
  String get scanInProgress;

  /// Accessibility label for the icon-only button that decreases an item quantity.
  ///
  /// In uz, this message translates to:
  /// **'Miqdorni kamaytirish'**
  String get a11yQuantityDecrease;

  /// Accessibility label for the icon-only button that increases an item quantity.
  ///
  /// In uz, this message translates to:
  /// **'Miqdorni oshirish'**
  String get a11yQuantityIncrease;

  /// Accessibility label for the icon-only button that removes a line item from the cart.
  ///
  /// In uz, this message translates to:
  /// **'Savatdan olib tashlash'**
  String get a11yRemoveFromCart;

  /// Accessibility label for the icon-only button that adds a product to the cart.
  ///
  /// In uz, this message translates to:
  /// **'Savatga qo\'shish'**
  String get a11yAddToCart;

  /// Accessibility label for the icon-only call button in the order status screen.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq qilish'**
  String get a11yCallDealer;

  /// Accessibility label for the icon-only message button in the order status screen.
  ///
  /// In uz, this message translates to:
  /// **'Xabar yuborish'**
  String get a11yMessageDealer;

  /// S7 order confirmation: snackbar shown when tapping the dealer's call button before it's wired up.
  ///
  /// In uz, this message translates to:
  /// **'{dealer}: telefon raqami hali mavjud emas'**
  String shopDealerPhoneUnavailable(String dealer);

  /// S7 order confirmation: snackbar shown when tapping the dealer's message button before it's wired up.
  ///
  /// In uz, this message translates to:
  /// **'{dealer} bilan xabar almashish hali mavjud emas'**
  String shopDealerMessageUnavailable(String dealer);

  /// Accessibility label for the icon-only edit button next to the profile name.
  ///
  /// In uz, this message translates to:
  /// **'Profilni tahrirlash'**
  String get a11yEditProfile;

  /// Accessibility label for the button that switches the masters map to the list view.
  ///
  /// In uz, this message translates to:
  /// **'Ro\'yxat ko\'rinishi'**
  String get a11yMastersListView;

  /// E9 preferences screen: AppBar title.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get settingsScreenTitle;

  /// E9 preferences screen: 'Notifications' section header.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar'**
  String get settingsNotificationsSectionTitle;

  /// E9 preferences screen: push notifications toggle title.
  ///
  /// In uz, this message translates to:
  /// **'Push-bildirishnomalar'**
  String get settingsPushNotificationsTitle;

  /// E9 preferences screen: push notifications toggle subtitle.
  ///
  /// In uz, this message translates to:
  /// **'Loyihalar va pudratchilar haqida yangiliklarni oling'**
  String get settingsPushNotificationsSubtitle;

  /// E9 preferences screen: email digest toggle title.
  ///
  /// In uz, this message translates to:
  /// **'Elektron pochta xulosasi'**
  String get settingsEmailDigestTitle;

  /// E9 preferences screen: email digest toggle subtitle.
  ///
  /// In uz, this message translates to:
  /// **'Loyihalaringiz bo\'yicha haftalik xulosa'**
  String get settingsEmailDigestSubtitle;

  /// E9 preferences screen: marketing emails toggle title.
  ///
  /// In uz, this message translates to:
  /// **'Reklama xabarlari'**
  String get settingsMarketingEmailsTitle;

  /// E9 preferences screen: marketing emails toggle subtitle.
  ///
  /// In uz, this message translates to:
  /// **'Yangi imkoniyatlar va takliflar haqida xabarlar'**
  String get settingsMarketingEmailsSubtitle;

  /// E9 preferences screen: 'Units & Display' section header.
  ///
  /// In uz, this message translates to:
  /// **'O\'lchov birliklari va ekran'**
  String get settingsUnitsDisplaySectionTitle;

  /// E9 preferences screen: measurement units dropdown label.
  ///
  /// In uz, this message translates to:
  /// **'O\'lchov birliklari'**
  String get settingsMeasurementUnitsTitle;

  /// E9 preferences screen: metric unit system dropdown option.
  ///
  /// In uz, this message translates to:
  /// **'Metrik (m²)'**
  String get settingsUnitMetric;

  /// E9 preferences screen: imperial unit system dropdown option.
  ///
  /// In uz, this message translates to:
  /// **'Imperial (ft²)'**
  String get settingsUnitImperial;

  /// E9 preferences screen: theme dropdown label.
  ///
  /// In uz, this message translates to:
  /// **'Mavzu'**
  String get settingsThemeTitle;

  /// E9 preferences screen: light theme dropdown option.
  ///
  /// In uz, this message translates to:
  /// **'Yorug\''**
  String get settingsThemeLight;

  /// E9 preferences screen: dark theme dropdown option.
  ///
  /// In uz, this message translates to:
  /// **'Qorong\'i'**
  String get settingsThemeDark;

  /// E9 preferences screen: system theme dropdown option.
  ///
  /// In uz, this message translates to:
  /// **'Tizim'**
  String get settingsThemeSystem;

  /// E9 preferences screen: large text toggle title.
  ///
  /// In uz, this message translates to:
  /// **'Katta matn'**
  String get settingsLargeTextTitle;

  /// E9 preferences screen: large text toggle subtitle.
  ///
  /// In uz, this message translates to:
  /// **'O\'qishni qulaylashtirish uchun matn hajmini kattalashtiring'**
  String get settingsLargeTextSubtitle;

  /// E9 preferences screen: 'Project Settings' section header.
  ///
  /// In uz, this message translates to:
  /// **'Loyiha sozlamalari'**
  String get settingsProjectSettingsSectionTitle;

  /// E9 preferences screen: auto-save toggle title.
  ///
  /// In uz, this message translates to:
  /// **'Loyihalarni avtomatik saqlash'**
  String get settingsAutoSaveTitle;

  /// E9 preferences screen: auto-save toggle subtitle.
  ///
  /// In uz, this message translates to:
  /// **'Ishingiz jarayonida avtomatik ravishda saqlanadi'**
  String get settingsAutoSaveSubtitle;

  /// E9 preferences screen: cloud sync toggle title.
  ///
  /// In uz, this message translates to:
  /// **'Bulutli sinxronizatsiya'**
  String get settingsCloudSyncTitle;

  /// E9 preferences screen: cloud sync toggle subtitle.
  ///
  /// In uz, this message translates to:
  /// **'Loyihalarni barcha qurilmalaringizda sinxronlang'**
  String get settingsCloudSyncSubtitle;

  /// E9 preferences screen: snackbar shown after turning cloud sync on.
  ///
  /// In uz, this message translates to:
  /// **'Cloud sync yoqildi'**
  String get settingsCloudSyncEnabledMessage;

  /// E9 preferences screen: snackbar shown after turning cloud sync off.
  ///
  /// In uz, this message translates to:
  /// **'Cloud sync o\'chirildi'**
  String get settingsCloudSyncDisabledMessage;

  /// E9 preferences screen: clear cache action tile title.
  ///
  /// In uz, this message translates to:
  /// **'Keshni tozalash'**
  String get settingsClearCacheTitle;

  /// E9 preferences screen: clear cache action tile subtitle.
  ///
  /// In uz, this message translates to:
  /// **'Xotiradagi bo\'sh joyni ko\'paytiring'**
  String get settingsClearCacheSubtitle;

  /// E9 preferences screen: clear cache action tile subtitle while the cache clear is in progress.
  ///
  /// In uz, this message translates to:
  /// **'Tozalanmoqda...'**
  String get settingsClearingCacheInProgress;

  /// E9 preferences screen: snackbar shown after cache is cleared successfully.
  ///
  /// In uz, this message translates to:
  /// **'Kesh tozalandi'**
  String get settingsCacheClearedMessage;

  /// E9 preferences screen: snackbar shown when clearing the cache fails.
  ///
  /// In uz, this message translates to:
  /// **'Keshni tozalab bo\'lmadi: {error}'**
  String settingsCacheClearFailedMessage(String error);

  /// E9 preferences screen: 'Privacy & Security' section header.
  ///
  /// In uz, this message translates to:
  /// **'Maxfiylik va xavfsizlik'**
  String get settingsPrivacySecuritySectionTitle;

  /// E9 preferences screen: privacy policy action tile title.
  ///
  /// In uz, this message translates to:
  /// **'Maxfiylik siyosati'**
  String get settingsPrivacyPolicyTitle;

  /// E9 preferences screen: privacy policy action tile subtitle.
  ///
  /// In uz, this message translates to:
  /// **'Maxfiylik siyosatimiz bilan tanishing'**
  String get settingsPrivacyPolicySubtitle;

  /// E9 preferences screen: terms of service action tile title.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanish shartlari'**
  String get settingsTermsOfServiceTitle;

  /// E9 preferences screen: terms of service action tile subtitle.
  ///
  /// In uz, this message translates to:
  /// **'Shartlar va qoidalarni ko\'rib chiqing'**
  String get settingsTermsOfServiceSubtitle;

  /// E9 preferences screen: snackbar shown when a privacy/terms link fails to open.
  ///
  /// In uz, this message translates to:
  /// **'Havolani ochib bo\'lmadi: {url}'**
  String settingsLinkOpenFailedMessage(String url);

  /// E9 preferences screen: 'About' section header.
  ///
  /// In uz, this message translates to:
  /// **'Ilova haqida'**
  String get settingsAboutSectionTitle;

  /// E9 preferences screen: app version row label.
  ///
  /// In uz, this message translates to:
  /// **'Ilova versiyasi'**
  String get settingsAppVersionLabel;

  /// E9 preferences screen: build number row label.
  ///
  /// In uz, this message translates to:
  /// **'Build raqami'**
  String get settingsBuildNumberLabel;

  /// E9 preferences screen: 'Check for Updates' button.
  ///
  /// In uz, this message translates to:
  /// **'Yangilanishlarni tekshirish'**
  String get settingsCheckForUpdatesButton;

  /// E9 preferences screen: check-for-updates dialog title.
  ///
  /// In uz, this message translates to:
  /// **'Yangilanishlar'**
  String get settingsUpdatesDialogTitle;

  /// E9 preferences screen: check-for-updates dialog body.
  ///
  /// In uz, this message translates to:
  /// **'Siz ilovaning eng so\'nggi versiyasidasiz.'**
  String get settingsUpdatesDialogBody;

  /// E9 preferences screen: check-for-updates dialog dismiss button.
  ///
  /// In uz, this message translates to:
  /// **'OK'**
  String get settingsUpdatesDialogOk;

  /// No description provided for @registerRoleTitle.
  ///
  /// In uz, this message translates to:
  /// **'Siz kimsiz?'**
  String get registerRoleTitle;

  /// No description provided for @roleUser.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi'**
  String get roleUser;

  /// No description provided for @roleUserDesc.
  ///
  /// In uz, this message translates to:
  /// **'O\'z ta\'mir va dizayn loyihalarim uchun'**
  String get roleUserDesc;

  /// No description provided for @roleShop.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon egasi'**
  String get roleShop;

  /// No description provided for @roleShopDesc.
  ///
  /// In uz, this message translates to:
  /// **'Mebel va materiallarimni sotaman'**
  String get roleShopDesc;

  /// No description provided for @roleUsta.
  ///
  /// In uz, this message translates to:
  /// **'Usta'**
  String get roleUsta;

  /// No description provided for @roleUstaDesc.
  ///
  /// In uz, this message translates to:
  /// **'Ta\'mir xizmatlarini taklif qilaman'**
  String get roleUstaDesc;

  /// No description provided for @businessApplyShopTitle.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon arizasi'**
  String get businessApplyShopTitle;

  /// No description provided for @businessApplyUstaTitle.
  ///
  /// In uz, this message translates to:
  /// **'Usta arizasi'**
  String get businessApplyUstaTitle;

  /// No description provided for @businessApplyIntro.
  ///
  /// In uz, this message translates to:
  /// **'Ma\'lumotlaringizni kiriting. Adminlar ko\'rib chiqib, tasdiqlagach ro\'yxatda ko\'rinasiz.'**
  String get businessApplyIntro;

  /// No description provided for @businessFieldShopName.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon nomi'**
  String get businessFieldShopName;

  /// No description provided for @businessFieldUstaName.
  ///
  /// In uz, this message translates to:
  /// **'Ismingiz yoki jamoa nomi'**
  String get businessFieldUstaName;

  /// No description provided for @businessFieldTrade.
  ///
  /// In uz, this message translates to:
  /// **'Kasbingiz'**
  String get businessFieldTrade;

  /// No description provided for @businessFieldDistrict.
  ///
  /// In uz, this message translates to:
  /// **'Tuman'**
  String get businessFieldDistrict;

  /// No description provided for @businessFieldPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon (+998...)'**
  String get businessFieldPhone;

  /// No description provided for @businessFieldTelegram.
  ///
  /// In uz, this message translates to:
  /// **'Telegram (ixtiyoriy)'**
  String get businessFieldTelegram;

  /// Shop application/edit form: street address of the shop; required in the application.
  ///
  /// In uz, this message translates to:
  /// **'Manzil (ko\'cha, uy)'**
  String get businessFieldAddress;

  /// Shop application/edit form: a nearby landmark, e.g. 'next to the metro'.
  ///
  /// In uz, this message translates to:
  /// **'Mo\'ljal (ixtiyoriy)'**
  String get businessFieldLandmark;

  /// Shop application: error when the address is left empty.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon manzilini kiriting'**
  String get businessErrorAddress;

  /// Shop application/edit form: heading of the map point field, and title of the full-screen picker.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon xaritada'**
  String get shopLocationTitle;

  /// Shop application/edit form: button that opens the map picker when no point is set.
  ///
  /// In uz, this message translates to:
  /// **'Xaritada belgilash (ixtiyoriy)'**
  String get shopLocationPick;

  /// Shop map point field: button to move an already set point.
  ///
  /// In uz, this message translates to:
  /// **'O\'zgartirish'**
  String get shopLocationChange;

  /// Shop map point field: button that removes the set point.
  ///
  /// In uz, this message translates to:
  /// **'Olib tashlash'**
  String get shopLocationClear;

  /// Full-screen map picker: hint over the map; the pin stays in the middle and the map moves.
  ///
  /// In uz, this message translates to:
  /// **'Xaritani surib, pinni do\'kon ustiga keltiring'**
  String get shopLocationHint;

  /// Full-screen map picker: button that saves the point under the pin.
  ///
  /// In uz, this message translates to:
  /// **'Shu joy'**
  String get shopLocationConfirm;

  /// Shop map point field: status line when a point is set.
  ///
  /// In uz, this message translates to:
  /// **'Joy belgilandi'**
  String get shopLocationSet;

  /// No description provided for @businessFieldPriceMin.
  ///
  /// In uz, this message translates to:
  /// **'Dan'**
  String get businessFieldPriceMin;

  /// No description provided for @businessFieldPriceMax.
  ///
  /// In uz, this message translates to:
  /// **'Gacha'**
  String get businessFieldPriceMax;

  /// Usta apply/edit forms: heading above the two price fields (from / up to), so the fields themselves can carry short labels that fit half the width.
  ///
  /// In uz, this message translates to:
  /// **'Narx (so\'m)'**
  String get businessFieldPriceTitle;

  /// No description provided for @businessSubmit.
  ///
  /// In uz, this message translates to:
  /// **'Arizani yuborish'**
  String get businessSubmit;

  /// No description provided for @businessSkip.
  ///
  /// In uz, this message translates to:
  /// **'Keyinroq'**
  String get businessSkip;

  /// No description provided for @businessErrorName.
  ///
  /// In uz, this message translates to:
  /// **'Nomni kiriting'**
  String get businessErrorName;

  /// No description provided for @businessErrorPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefonni +998 bilan to\'liq kiriting'**
  String get businessErrorPhone;

  /// No description provided for @businessErrorPrice.
  ///
  /// In uz, this message translates to:
  /// **'Maksimal narx minimaldan kam bo\'lmasin'**
  String get businessErrorPrice;

  /// No description provided for @businessErrorExists.
  ///
  /// In uz, this message translates to:
  /// **'Sizda allaqachon bunday ariza bor'**
  String get businessErrorExists;

  /// No description provided for @businessErrorFailed.
  ///
  /// In uz, this message translates to:
  /// **'Arizani yuborib bo\'lmadi. Qayta urinib ko\'ring.'**
  String get businessErrorFailed;

  /// No description provided for @businessTitle.
  ///
  /// In uz, this message translates to:
  /// **'Biznesim'**
  String get businessTitle;

  /// No description provided for @businessShopSection.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon'**
  String get businessShopSection;

  /// No description provided for @businessUstaSection.
  ///
  /// In uz, this message translates to:
  /// **'Usta profilim'**
  String get businessUstaSection;

  /// No description provided for @businessStatusPending.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'rib chiqilmoqda'**
  String get businessStatusPending;

  /// No description provided for @businessStatusApproved.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlangan'**
  String get businessStatusApproved;

  /// No description provided for @businessStatusRejected.
  ///
  /// In uz, this message translates to:
  /// **'Rad etilgan'**
  String get businessStatusRejected;

  /// No description provided for @businessPendingHint.
  ///
  /// In uz, this message translates to:
  /// **'Ariza adminlar tomonidan ko\'rib chiqilmoqda. Tasdiqlangach ro\'yxatda ko\'rinasiz.'**
  String get businessPendingHint;

  /// No description provided for @businessApprovedHint.
  ///
  /// In uz, this message translates to:
  /// **'Profilingiz ro\'yxatda ko\'rinadi.'**
  String get businessApprovedHint;

  /// No description provided for @businessResubmit.
  ///
  /// In uz, this message translates to:
  /// **'Qayta yuborish'**
  String get businessResubmit;

  /// No description provided for @businessComingProducts.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlar boshqaruvi tez kunda'**
  String get businessComingProducts;

  /// No description provided for @businessComingRequests.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz so\'rovlari tez kunda'**
  String get businessComingRequests;

  /// No description provided for @businessLoadFailed.
  ///
  /// In uz, this message translates to:
  /// **'Ma\'lumotni yuklab bo\'lmadi'**
  String get businessLoadFailed;

  /// No description provided for @profileMenuBusiness.
  ///
  /// In uz, this message translates to:
  /// **'Biznesim'**
  String get profileMenuBusiness;

  /// No description provided for @profileMenuBecomePartner.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon yoki usta sifatida qo\'shilish'**
  String get profileMenuBecomePartner;

  /// No description provided for @tradeElektrik.
  ///
  /// In uz, this message translates to:
  /// **'Elektrik'**
  String get tradeElektrik;

  /// No description provided for @tradeElektrikLoyihachi.
  ///
  /// In uz, this message translates to:
  /// **'Elektr loyihachi'**
  String get tradeElektrikLoyihachi;

  /// No description provided for @tradeSantexnik.
  ///
  /// In uz, this message translates to:
  /// **'Santexnik'**
  String get tradeSantexnik;

  /// No description provided for @tradeMalyar.
  ///
  /// In uz, this message translates to:
  /// **'Malyar'**
  String get tradeMalyar;

  /// No description provided for @tradeOboy.
  ///
  /// In uz, this message translates to:
  /// **'Oboy ustasi'**
  String get tradeOboy;

  /// No description provided for @tradeLaminat.
  ///
  /// In uz, this message translates to:
  /// **'Laminat ustasi'**
  String get tradeLaminat;

  /// No description provided for @tradeBrigada.
  ///
  /// In uz, this message translates to:
  /// **'Brigada'**
  String get tradeBrigada;

  /// No description provided for @businessRejectedReason.
  ///
  /// In uz, this message translates to:
  /// **'Sabab: {note}'**
  String businessRejectedReason(String note);

  /// No description provided for @shopProductsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlarim'**
  String get shopProductsTitle;

  /// No description provided for @shopProductsEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali mahsulot yo\'q. Rasm olib, birinchi mahsulotni qo\'shing.'**
  String get shopProductsEmpty;

  /// No description provided for @shopProductsOpen.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlarni boshqarish'**
  String get shopProductsOpen;

  /// No description provided for @shopProductVisible.
  ///
  /// In uz, this message translates to:
  /// **'Katalogda ko\'rinadi'**
  String get shopProductVisible;

  /// No description provided for @shopProductEdit.
  ///
  /// In uz, this message translates to:
  /// **'Tahrirlash'**
  String get shopProductEdit;

  /// No description provided for @shopProductName.
  ///
  /// In uz, this message translates to:
  /// **'Nomi'**
  String get shopProductName;

  /// No description provided for @shopProductPrice.
  ///
  /// In uz, this message translates to:
  /// **'Narxi (so\'m)'**
  String get shopProductPrice;

  /// No description provided for @shopProductSave.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get shopProductSave;

  /// No description provided for @shopProductDelete.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirish'**
  String get shopProductDelete;

  /// No description provided for @shopProductDeleteConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot o\'chirilsin? Buni qaytarib bo\'lmaydi.'**
  String get shopProductDeleteConfirm;

  /// No description provided for @shopProductCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get shopProductCancel;

  /// No description provided for @shopProductFailed.
  ///
  /// In uz, this message translates to:
  /// **'Amalni bajarib bo\'lmadi. Qayta urinib ko\'ring.'**
  String get shopProductFailed;

  /// No description provided for @shopProductNoPrice.
  ///
  /// In uz, this message translates to:
  /// **'Narx ko\'rsatilmagan'**
  String get shopProductNoPrice;

  /// Tab in the shop's products screen: furniture list
  ///
  /// In uz, this message translates to:
  /// **'3D modellar'**
  String get wallpaperTabFurniture;

  /// Tab in the shop's products screen: wallpapers list
  ///
  /// In uz, this message translates to:
  /// **'Oboylar'**
  String get wallpaperTabWallpapers;

  /// Empty state of the wallpapers tab
  ///
  /// In uz, this message translates to:
  /// **'Hali oboy yo\'q. Rasm olib, birinchi oboyni qo\'shing.'**
  String get wallpapersEmpty;

  /// Title of the add-wallpaper screen and of the wallpaper tab's add button
  ///
  /// In uz, this message translates to:
  /// **'Oboy qo\'shish'**
  String get wallpaperAddTitle;

  /// Title of the edit-wallpaper screen
  ///
  /// In uz, this message translates to:
  /// **'Oboyni tahrirlash'**
  String get wallpaperEditTitle;

  /// Hint above the wallpaper photo picker
  ///
  /// In uz, this message translates to:
  /// **'Oboyning naqshi aniq ko\'rinadigan, tekis rasm. Bu rasm Studio\'da devorga yopishtiriladi.'**
  String get wallpaperPhotoHint;

  /// Progress line while the server evens out the wallpaper photo's light and edges
  ///
  /// In uz, this message translates to:
  /// **'Rasm tozalanmoqda…'**
  String get wallpaperCleaning;

  /// Choice: the cleaned wallpaper photo (even light, less glare, edges that meet)
  ///
  /// In uz, this message translates to:
  /// **'Tozalangan'**
  String get wallpaperCleaned;

  /// Choice: the wallpaper photo as taken (only straightened)
  ///
  /// In uz, this message translates to:
  /// **'Asl'**
  String get wallpaperOriginal;

  /// Explains what the cleaned wallpaper photo changes
  ///
  /// In uz, this message translates to:
  /// **'Yorug\'lik tekislandi, yaltirash kamaydi, chetlari devorda ulanadi. Naqsh o\'zgarmaydi.'**
  String get wallpaperCleanedHint;

  /// Label of the slider that makes a shop wallpaper photo lighter or darker
  ///
  /// In uz, this message translates to:
  /// **'Yorqinlik'**
  String get wallpaperBrightness;

  /// Seller wallpaper form — Pattern repeat (cm)
  ///
  /// In uz, this message translates to:
  /// **'Naqsh takrori (sm)'**
  String get wallpaperRapport;

  /// Seller wallpaper form — Enter the vertical distance between repeats. Leave blank if unknown.
  ///
  /// In uz, this message translates to:
  /// **'Bir xil naqshlar orasidagi vertikal masofani kiriting. Bilmasangiz, bo‘sh qoldiring.'**
  String get wallpaperRapportHint;

  /// Seller wallpaper form — Enter a value from 1 to 200 cm.
  ///
  /// In uz, this message translates to:
  /// **'1 dan 200 sm gacha kiriting.'**
  String get wallpaperRapportInvalid;

  /// Seller wallpaper form — Enter the actual roll width. It sets the width of the pattern on the wall.
  ///
  /// In uz, this message translates to:
  /// **'Rulonning haqiqiy enini kiriting. Bu devordagi naqsh kengligini belgilaydi.'**
  String get wallpaperWidthHint;

  /// Seller wallpaper form — Photo brightness (100%)
  ///
  /// In uz, this message translates to:
  /// **'Surat yorqinligi (100%)'**
  String get wallpaperPreserveTone;

  /// Seller wallpaper form — Auto can wash out grey and silver tones. Choose 100% if the pattern fades.
  ///
  /// In uz, this message translates to:
  /// **'Avto rejim kulrang va kumush tuslarni oqartirishi mumkin. Naqsh xiralashsa, 100% ni tanlang.'**
  String get wallpaperHighGain;

  /// Under the brightness slider: match the real roll; an approved wallpaper is not sent back to review
  ///
  /// In uz, this message translates to:
  /// **'Yorqinlikni haqiqiy oboyga moslang. 100% surat yorqinligini saqlaydi.'**
  String get wallpaperBrightnessHint;

  /// Button that puts the brightness slider back to 100%
  ///
  /// In uz, this message translates to:
  /// **'Qaytarish'**
  String get wallpaperBrightnessReset;

  /// Oboy formasidagi yorqinlik: server tanlagan qiymat belgisi va unga qaytarish tugmasi
  ///
  /// In uz, this message translates to:
  /// **'Avto'**
  String get wallpaperBrightnessAuto;

  /// Shown when the photo cleanup failed; saving still works with the original
  ///
  /// In uz, this message translates to:
  /// **'Tozalab bo\'lmadi — asl rasm ishlatiladi'**
  String get wallpaperCleanFailed;

  /// Snackbar after a wallpaper is created (it starts pending)
  ///
  /// In uz, this message translates to:
  /// **'Admin tasdiqlagach Studio\'da ko\'rinadi.'**
  String get wallpaperSavedPending;

  /// Snackbar after a wallpaper is edited
  ///
  /// In uz, this message translates to:
  /// **'Saqlandi'**
  String get wallpaperUpdated;

  /// Field label: wallpaper roll width in cm
  ///
  /// In uz, this message translates to:
  /// **'Eni (sm)'**
  String get wallpaperWidth;

  /// Field label: wallpaper roll length in metres
  ///
  /// In uz, this message translates to:
  /// **'Rulon uzunligi (m)'**
  String get wallpaperLength;

  /// Validation: width outside 30-150 cm
  ///
  /// In uz, this message translates to:
  /// **'Eni 30 dan 150 sm gacha bo\'lsin'**
  String get wallpaperWidthInvalid;

  /// Validation: length outside 1-50 m
  ///
  /// In uz, this message translates to:
  /// **'Uzunlik 1 dan 50 m gacha bo\'lsin'**
  String get wallpaperLengthInvalid;

  /// Validation: price not above 0
  ///
  /// In uz, this message translates to:
  /// **'Narx 0 dan katta bo\'lsin'**
  String get wallpaperPriceInvalid;

  /// Shown when no photo is chosen yet
  ///
  /// In uz, this message translates to:
  /// **'Oboy rasmini tanlang'**
  String get wallpaperNeedPhoto;

  /// Label on a wallpaper the shop removed (hidden but kept)
  ///
  /// In uz, this message translates to:
  /// **'Olib tashlangan'**
  String get wallpaperRemoved;

  /// Button to bring back a wallpaper the shop removed
  ///
  /// In uz, this message translates to:
  /// **'Qaytarish'**
  String get wallpaperRestore;

  /// Delete confirmation; must not promise permanent deletion
  ///
  /// In uz, this message translates to:
  /// **'Oboy Studio\'dan olib tashlansinmi?'**
  String get wallpaperDeleteConfirm;

  /// Generic failure when saving a wallpaper
  ///
  /// In uz, this message translates to:
  /// **'Oboyni saqlab bo\'lmadi. Qayta urinib ko\'ring.'**
  String get wallpaperFailed;

  /// Wallpaper roll size line on a tile
  ///
  /// In uz, this message translates to:
  /// **'{width} sm × {length} m'**
  String wallpaperSize(String width, String length);

  /// Seller 3D door form — 3D doors
  ///
  /// In uz, this message translates to:
  /// **'3D eshiklar'**
  String get doorModelType;

  /// Seller 3D door form — Choose a .glb with one door leaf, no frame and the handle on the right when viewed from the front. After approval, press and hold a door in Studio to select the model.
  ///
  /// In uz, this message translates to:
  /// **'Romsiz bitta eshik tabaqasini .glb formatida tanlang. Old tomondan qaraganda tutqich o‘ngda bo‘lsin. Tasdiqlangach, Studio’da eshikni bosib ushlab, modelni tanlang.'**
  String get doorModelHint;

  /// Seller 3D door form — Choose .glb file
  ///
  /// In uz, this message translates to:
  /// **'.glb fayl tanlash'**
  String get doorModelPick;

  /// Seller 3D door form — Choose a GLB 2.0 door model.
  ///
  /// In uz, this message translates to:
  /// **'GLB 2.0 formatidagi eshik faylini tanlang.'**
  String get doorModelInvalid;

  /// Seller 3D door form — Width (cm)
  ///
  /// In uz, this message translates to:
  /// **'Eni (sm)'**
  String get doorModelWidth;

  /// Seller 3D door form — Height (cm)
  ///
  /// In uz, this message translates to:
  /// **'Balandligi (sm)'**
  String get doorModelHeight;

  /// Seller 3D door form — Thickness (cm)
  ///
  /// In uz, this message translates to:
  /// **'Qalinligi (sm)'**
  String get doorModelDepth;

  /// Seller 3D door form — Model rotation
  ///
  /// In uz, this message translates to:
  /// **'Modelni burish'**
  String get doorModelYaw;

  /// Seller 3D door form — Enter door width, height and thickness in centimetres.
  ///
  /// In uz, this message translates to:
  /// **'Eshikning eni, balandligi va qalinligini santimetrda kiriting.'**
  String get doorModelSizeError;

  /// Seller 3D door form — Submit door for review
  ///
  /// In uz, this message translates to:
  /// **'Eshikni tekshiruvga yuborish'**
  String get doorModelSubmit;

  /// Seller 3D door form — Door upload failed. Check the file and dimensions.
  ///
  /// In uz, this message translates to:
  /// **'Eshik yuklanmadi. Fayl va o‘lchamlarni tekshiring.'**
  String get doorModelFailed;

  /// Seller 3D door form — Catalogue photo (optional)
  ///
  /// In uz, this message translates to:
  /// **'Katalog uchun rasm (ixtiyoriy)'**
  String get doorModelPhoto;

  /// No description provided for @addProductTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yangi model'**
  String get addProductTitle;

  /// No description provided for @addProductPhotoHint.
  ///
  /// In uz, this message translates to:
  /// **'Mebelning aniq rasmini oling (toza fon yaxshi). 3D modelni o\'zimiz yaratamiz.'**
  String get addProductPhotoHint;

  /// No description provided for @addProductGallery.
  ///
  /// In uz, this message translates to:
  /// **'Galereyadan'**
  String get addProductGallery;

  /// No description provided for @addProductCamera.
  ///
  /// In uz, this message translates to:
  /// **'Kameradan'**
  String get addProductCamera;

  /// No description provided for @addProductCategory.
  ///
  /// In uz, this message translates to:
  /// **'Turi'**
  String get addProductCategory;

  /// No description provided for @addProductRoom.
  ///
  /// In uz, this message translates to:
  /// **'Xona'**
  String get addProductRoom;

  /// No description provided for @addProductRoomAll.
  ///
  /// In uz, this message translates to:
  /// **'Barcha xonalar'**
  String get addProductRoomAll;

  /// No description provided for @addProductPlacement.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvi'**
  String get addProductPlacement;

  /// No description provided for @addProductSubmit.
  ///
  /// In uz, this message translates to:
  /// **'3D model yaratish va qo\'shish'**
  String get addProductSubmit;

  /// No description provided for @addProductBuilding.
  ///
  /// In uz, this message translates to:
  /// **'3D model yaratilmoqda… taxminan 1–2 daqiqa, ilovani yopmang'**
  String get addProductBuilding;

  /// No description provided for @addProductUploading.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot do\'konga qo\'shilmoqda…'**
  String get addProductUploading;

  /// No description provided for @addProductDone.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot qo\'shildi. Admin tasdiqlagach katalogda ko\'rinadi.'**
  String get addProductDone;

  /// No description provided for @addProductNeedPhoto.
  ///
  /// In uz, this message translates to:
  /// **'Avval rasm tanlang'**
  String get addProductNeedPhoto;

  /// No description provided for @addProductNeedName.
  ///
  /// In uz, this message translates to:
  /// **'Nomini kiriting'**
  String get addProductNeedName;

  /// No description provided for @addProductFailed.
  ///
  /// In uz, this message translates to:
  /// **'3D modelni yaratib bo\'lmadi. Boshqa rasm bilan urinib ko\'ring.'**
  String get addProductFailed;

  /// No description provided for @addProductUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'3D model xizmati hozir mavjud emas'**
  String get addProductUnavailable;

  /// No description provided for @addProductLimit.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi limit tugadi. Ertaga qayta urinib ko\'ring.'**
  String get addProductLimit;

  /// No description provided for @addProductTooMany.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlanmagan mahsulotlar ko\'p. Ular ko\'rib chiqilishini kuting.'**
  String get addProductTooMany;

  /// No description provided for @categoryDivan.
  ///
  /// In uz, this message translates to:
  /// **'Divan'**
  String get categoryDivan;

  /// No description provided for @categoryStol.
  ///
  /// In uz, this message translates to:
  /// **'Stol'**
  String get categoryStol;

  /// No description provided for @categoryStul.
  ///
  /// In uz, this message translates to:
  /// **'Stul'**
  String get categoryStul;

  /// No description provided for @categoryKaravot.
  ///
  /// In uz, this message translates to:
  /// **'Karavot'**
  String get categoryKaravot;

  /// No description provided for @categoryShkaf.
  ///
  /// In uz, this message translates to:
  /// **'Shkaf'**
  String get categoryShkaf;

  /// No description provided for @categoryLampa.
  ///
  /// In uz, this message translates to:
  /// **'Lampa'**
  String get categoryLampa;

  /// No description provided for @categoryBoshqa.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get categoryBoshqa;

  /// No description provided for @roomMehmonxona.
  ///
  /// In uz, this message translates to:
  /// **'Mehmonxona'**
  String get roomMehmonxona;

  /// No description provided for @roomOshxona.
  ///
  /// In uz, this message translates to:
  /// **'Oshxona'**
  String get roomOshxona;

  /// No description provided for @roomYotoqxona.
  ///
  /// In uz, this message translates to:
  /// **'Yotoqxona'**
  String get roomYotoqxona;

  /// No description provided for @roomHammom.
  ///
  /// In uz, this message translates to:
  /// **'Hammom'**
  String get roomHammom;

  /// No description provided for @roomBalkon.
  ///
  /// In uz, this message translates to:
  /// **'Balkon'**
  String get roomBalkon;

  /// Room type: children's room
  ///
  /// In uz, this message translates to:
  /// **'Bolalar xonasi'**
  String get roomBolalar;

  /// Room type: a study at home (not an office, which is roomOfis)
  ///
  /// In uz, this message translates to:
  /// **'Uy kabineti'**
  String get roomKabinet;

  /// Wizard first step: room type question
  ///
  /// In uz, this message translates to:
  /// **'Qanday xona?'**
  String get wizardRoomTypeQuestion;

  /// Wizard: explains that picking a type sets the usual wall size
  ///
  /// In uz, this message translates to:
  /// **'Turi tanlansa, devorlar shu xonaning odatiy o\'lchamidan boshlanadi'**
  String get wizardRoomTypeHint;

  /// Scan review: room type picker label
  ///
  /// In uz, this message translates to:
  /// **'Xona turi'**
  String get scanReviewRoomType;

  /// Scan review: button on the folded room-type line that opens the type grid again
  ///
  /// In uz, this message translates to:
  /// **'O\'zgartirish'**
  String get scanReviewRoomTypeChange;

  /// Room type: hallway / entrance hall
  ///
  /// In uz, this message translates to:
  /// **'Dahliz'**
  String get roomDahliz;

  /// Room type: office (a workplace, not a home study)
  ///
  /// In uz, this message translates to:
  /// **'Ofis'**
  String get roomOfis;

  /// Room type: classroom, training or computer class
  ///
  /// In uz, this message translates to:
  /// **'O\'quv xonasi'**
  String get roomSinf;

  /// Scan review: shown above the room type chips when the LiDAR scan could not tell the room type
  ///
  /// In uz, this message translates to:
  /// **'Skaner xona turini aniqlay olmadi. Qanday xona ekanini tanlang.'**
  String get scanReviewRoomTypeUnknown;

  /// Scan review: error when Continue is tapped with no room type picked
  ///
  /// In uz, this message translates to:
  /// **'Avval xona turini tanlang'**
  String get scanReviewRoomTypeRequired;

  /// No description provided for @placementPol.
  ///
  /// In uz, this message translates to:
  /// **'Polda'**
  String get placementPol;

  /// No description provided for @placementDevor.
  ///
  /// In uz, this message translates to:
  /// **'Devorda'**
  String get placementDevor;

  /// No description provided for @placementShift.
  ///
  /// In uz, this message translates to:
  /// **'Shiftda'**
  String get placementShift;

  /// No description provided for @ustaLeadsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz so\'rovlari'**
  String get ustaLeadsTitle;

  /// No description provided for @ustaLeadsOpen.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz so\'rovlari'**
  String get ustaLeadsOpen;

  /// No description provided for @ustaLeadsEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali so\'rov yo\'q. Mijozlar sizga smeta bilan murojaat qilganda shu yerda ko\'rinadi.'**
  String get ustaLeadsEmpty;

  /// No description provided for @ustaLeadCall.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq qilish'**
  String get ustaLeadCall;

  /// No description provided for @ustaLeadNoPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon ko\'rsatilmagan'**
  String get ustaLeadNoPhone;

  /// No description provided for @ustaLeadClient.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz'**
  String get ustaLeadClient;

  /// No description provided for @ustaLeadEstimate.
  ///
  /// In uz, this message translates to:
  /// **'Smeta: {total} ({lines} ta qator)'**
  String ustaLeadEstimate(String total, int lines);

  /// No description provided for @leadStatusNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangi'**
  String get leadStatusNew;

  /// No description provided for @leadStatusViewed.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'rildi'**
  String get leadStatusViewed;

  /// No description provided for @leadStatusContacted.
  ///
  /// In uz, this message translates to:
  /// **'Bog\'lanildi'**
  String get leadStatusContacted;

  /// No description provided for @leadStatusClosed.
  ///
  /// In uz, this message translates to:
  /// **'Yopildi'**
  String get leadStatusClosed;

  /// No description provided for @ustaLeadMarkViewed.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'rildi'**
  String get ustaLeadMarkViewed;

  /// No description provided for @ustaLeadMarkContacted.
  ///
  /// In uz, this message translates to:
  /// **'Bog\'lanildi'**
  String get ustaLeadMarkContacted;

  /// No description provided for @ustaLeadMarkClosed.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get ustaLeadMarkClosed;

  /// No description provided for @ustaEditOpen.
  ///
  /// In uz, this message translates to:
  /// **'Profilni tahrirlash'**
  String get ustaEditOpen;

  /// No description provided for @ustaEditTitle.
  ///
  /// In uz, this message translates to:
  /// **'Usta profilim'**
  String get ustaEditTitle;

  /// No description provided for @ustaEditSave.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get ustaEditSave;

  /// No description provided for @ustaEditFailed.
  ///
  /// In uz, this message translates to:
  /// **'Saqlab bo\'lmadi. Qayta urinib ko\'ring.'**
  String get ustaEditFailed;

  /// Usta profile form: heading of the map-location section.
  ///
  /// In uz, this message translates to:
  /// **'Xaritadagi joylashuv'**
  String get ustaLocationTitle;

  /// Usta profile form: shown when the usta has not picked a map point yet.
  ///
  /// In uz, this message translates to:
  /// **'Xaritada joy tanlanmagan'**
  String get ustaLocationNone;

  /// Usta profile form: privacy note under the map-location section.
  ///
  /// In uz, this message translates to:
  /// **'Mijozlarga aniq manzil emas, taxminiy hudud ko\'rsatiladi.'**
  String get ustaLocationPrivacy;

  /// Usta profile form: button that opens the map picker when no point is set.
  ///
  /// In uz, this message translates to:
  /// **'Xaritadan tanlash'**
  String get ustaLocationPick;

  /// Usta profile form: button that opens the map picker to move an existing point.
  ///
  /// In uz, this message translates to:
  /// **'O\'zgartirish'**
  String get ustaLocationChange;

  /// Map picker screen: app bar title.
  ///
  /// In uz, this message translates to:
  /// **'Joyni tanlang'**
  String get locationPickerTitle;

  /// Map picker screen: hint shown over the map.
  ///
  /// In uz, this message translates to:
  /// **'Ish joyingizni xaritada bosing'**
  String get locationPickerHint;

  /// Map picker screen: confirm button, enabled after a tap on the map.
  ///
  /// In uz, this message translates to:
  /// **'Shu joyni tanlash'**
  String get locationPickerConfirm;

  /// No description provided for @shopEditTitle.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon profili'**
  String get shopEditTitle;

  /// No description provided for @addProductMoreAngles.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa burchaklar (ixtiyoriy)'**
  String get addProductMoreAngles;

  /// No description provided for @addProductMoreAnglesHint.
  ///
  /// In uz, this message translates to:
  /// **'Chap, orqa va o\'ng tomondan suratlar 3D modelni aniqroq qiladi.'**
  String get addProductMoreAnglesHint;

  /// No description provided for @addProductAngleLeft.
  ///
  /// In uz, this message translates to:
  /// **'Chap'**
  String get addProductAngleLeft;

  /// No description provided for @addProductAngleBack.
  ///
  /// In uz, this message translates to:
  /// **'Orqa'**
  String get addProductAngleBack;

  /// No description provided for @addProductAngleRight.
  ///
  /// In uz, this message translates to:
  /// **'O\'ng'**
  String get addProductAngleRight;

  /// No description provided for @addProductAngleRemove.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirish'**
  String get addProductAngleRemove;

  /// No description provided for @shopInquiriesTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz murojaatlari'**
  String get shopInquiriesTitle;

  /// No description provided for @shopInquiriesOpen.
  ///
  /// In uz, this message translates to:
  /// **'Murojaatlar'**
  String get shopInquiriesOpen;

  /// No description provided for @shopInquiriesOpenWithNew.
  ///
  /// In uz, this message translates to:
  /// **'Murojaatlar ({count} yangi)'**
  String shopInquiriesOpenWithNew(int count);

  /// No description provided for @shopInquiriesEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali murojaat yo\'q. Mijozlar mahsulotingiz haqida so\'rasa, shu yerda ko\'rinadi.'**
  String get shopInquiriesEmpty;

  /// No description provided for @shopInquiryProduct.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot: {name}'**
  String shopInquiryProduct(String name);

  /// No description provided for @shopStatsOpen.
  ///
  /// In uz, this message translates to:
  /// **'Statistika'**
  String get shopStatsOpen;

  /// No description provided for @shopStatsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon statistikasi'**
  String get shopStatsTitle;

  /// No description provided for @shopStatsProducts.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlar'**
  String get shopStatsProducts;

  /// No description provided for @shopStatsApproved.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlangan'**
  String get shopStatsApproved;

  /// No description provided for @shopStatsPending.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'rib chiqilmoqda'**
  String get shopStatsPending;

  /// No description provided for @shopStatsRejected.
  ///
  /// In uz, this message translates to:
  /// **'Rad etilgan'**
  String get shopStatsRejected;

  /// No description provided for @shopStatsVisible.
  ///
  /// In uz, this message translates to:
  /// **'Katalogda ko\'rinadi'**
  String get shopStatsVisible;

  /// No description provided for @shopStatsInquiries.
  ///
  /// In uz, this message translates to:
  /// **'Murojaatlar'**
  String get shopStatsInquiries;

  /// No description provided for @shopStatsNewInquiries.
  ///
  /// In uz, this message translates to:
  /// **'Yangi murojaatlar'**
  String get shopStatsNewInquiries;

  /// No description provided for @shopStatsPlacements.
  ///
  /// In uz, this message translates to:
  /// **'Xonalarga joylashtirilgan'**
  String get shopStatsPlacements;

  /// No description provided for @shopStatsTop.
  ///
  /// In uz, this message translates to:
  /// **'Eng ko\'p tanlangan mahsulotlar'**
  String get shopStatsTop;

  /// No description provided for @shopStatsTopEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali ma\'lumot yo\'q.'**
  String get shopStatsTopEmpty;

  /// No description provided for @mastersSendFailed.
  ///
  /// In uz, this message translates to:
  /// **'Yuborib bo\'lmadi. Qayta urinib ko\'ring.'**
  String get mastersSendFailed;

  /// No description provided for @shopCheckoutUnlinkedLines.
  ///
  /// In uz, this message translates to:
  /// **'Savatdagi ba\'zi mahsulotlar do\'kon katalogiga bog\'lanmagan, shuning uchun buyurtma berib bo\'lmaydi: {names}. Ularni savatdan olib tashlang.'**
  String shopCheckoutUnlinkedLines(String names);

  /// S6 checkout: title of the dialog shown when the server refused the order because some catalog prices changed since the items went into the cart (409 price_changed).
  ///
  /// In uz, this message translates to:
  /// **'Narx o\'zgardi'**
  String get shopPriceChangedTitle;

  /// S6 price-changed dialog: one product with its old and new unit price (both already formatted with the currency).
  ///
  /// In uz, this message translates to:
  /// **'{name}: {oldPrice} → {newPrice}'**
  String shopPriceChangedLine(String name, String oldPrice, String newPrice);

  /// S6 price-changed dialog: the cart total at the new prices (formatted with the currency).
  ///
  /// In uz, this message translates to:
  /// **'Yangi jami: {total}'**
  String shopPriceChangedNewTotal(String total);

  /// S6 price-changed dialog: button that accepts the new prices and sends the order again.
  ///
  /// In uz, this message translates to:
  /// **'Yangi narxda buyurtma berish'**
  String get shopPriceChangedConfirm;

  /// S6 checkout: the shop has no stock of these products (409 out_of_stock); their lines stay in the cart.
  ///
  /// In uz, this message translates to:
  /// **'{dealer}: hozir do\'konda yo\'q — {items}. Ular savatda qoldi.'**
  String shopOrderOutOfStock(String dealer, String items);

  /// No description provided for @shopOrderPartial.
  ///
  /// In uz, this message translates to:
  /// **'{dealer} buyurtmasi qabul qilinmadi: {error} Qolgan buyurtmalar yuborildi.'**
  String shopOrderPartial(String dealer, String error);

  /// No description provided for @shopOrdersTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar'**
  String get shopOrdersTitle;

  /// No description provided for @shopOrdersOpen.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar'**
  String get shopOrdersOpen;

  /// No description provided for @shopOrdersEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali buyurtma yo\'q. Mijozlar buyurtma bersa, shu yerda ko\'rinadi.'**
  String get shopOrdersEmpty;

  /// No description provided for @shopOrderMarkGathering.
  ///
  /// In uz, this message translates to:
  /// **'Yig\'ilmoqda deb belgilash'**
  String get shopOrderMarkGathering;

  /// No description provided for @shopOrderMarkOnTheWay.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lda deb belgilash'**
  String get shopOrderMarkOnTheWay;

  /// No description provided for @shopOrderMarkDelivered.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazildi deb belgilash'**
  String get shopOrderMarkDelivered;

  /// No description provided for @shopOrderAddressLine.
  ///
  /// In uz, this message translates to:
  /// **'Manzil: {value}'**
  String shopOrderAddressLine(String value);

  /// No description provided for @shopOrderPaymentLine.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov: {value}'**
  String shopOrderPaymentLine(String value);

  /// No description provided for @shopOrderPayCash.
  ///
  /// In uz, this message translates to:
  /// **'Naqd (yetkazganda)'**
  String get shopOrderPayCash;

  /// No description provided for @shopOrderPayCard.
  ///
  /// In uz, this message translates to:
  /// **'Karta (yetkazganda kuryerga)'**
  String get shopOrderPayCard;

  /// No description provided for @tradePlitkachi.
  ///
  /// In uz, this message translates to:
  /// **'Plitkachi'**
  String get tradePlitkachi;

  /// No description provided for @tradeShtukatur.
  ///
  /// In uz, this message translates to:
  /// **'Shtukatur'**
  String get tradeShtukatur;

  /// No description provided for @tradeGipsokartonchi.
  ///
  /// In uz, this message translates to:
  /// **'Gipsokartonchi'**
  String get tradeGipsokartonchi;

  /// No description provided for @tradeEshikOyna.
  ///
  /// In uz, this message translates to:
  /// **'Eshik-oyna ustasi'**
  String get tradeEshikOyna;

  /// No description provided for @tradeIsitishKonditsioner.
  ///
  /// In uz, this message translates to:
  /// **'Isitish va konditsioner ustasi'**
  String get tradeIsitishKonditsioner;

  /// No description provided for @tradeDemontaj.
  ///
  /// In uz, this message translates to:
  /// **'Demontajchi'**
  String get tradeDemontaj;

  /// No description provided for @ustaPortfolioOpen.
  ///
  /// In uz, this message translates to:
  /// **'Portfolio'**
  String get ustaPortfolioOpen;

  /// No description provided for @ustaPortfolioTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mening portfolioim'**
  String get ustaPortfolioTitle;

  /// No description provided for @ustaPortfolioEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali ish rasmlari yo\'q. Bajargan ishlaringizni qo\'shing.'**
  String get ustaPortfolioEmpty;

  /// No description provided for @ustaPortfolioAdd.
  ///
  /// In uz, this message translates to:
  /// **'Rasm qo\'shish'**
  String get ustaPortfolioAdd;

  /// No description provided for @ustaPortfolioCaption.
  ///
  /// In uz, this message translates to:
  /// **'Izoh (ixtiyoriy)'**
  String get ustaPortfolioCaption;

  /// No description provided for @ustaPortfolioUpload.
  ///
  /// In uz, this message translates to:
  /// **'Yuklash'**
  String get ustaPortfolioUpload;

  /// No description provided for @ustaPortfolioDeleteConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Rasm o\'chirilsin? Buni qaytarib bo\'lmaydi.'**
  String get ustaPortfolioDeleteConfirm;

  /// No description provided for @ustaPortfolioLoadFailed.
  ///
  /// In uz, this message translates to:
  /// **'Portfolioni yuklab bo\'lmadi.'**
  String get ustaPortfolioLoadFailed;

  /// No description provided for @ustaLeadMessage.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz xabari: {message}'**
  String ustaLeadMessage(String message);

  /// No description provided for @profileMenuDeleteAccount.
  ///
  /// In uz, this message translates to:
  /// **'Hisobni o\'chirish'**
  String get profileMenuDeleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hisobni o\'chirasizmi?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In uz, this message translates to:
  /// **'Hisobingiz bilan birga barcha loyihalaringiz, rasmlaringiz, buyurtmalaringiz hamda do\'koningiz yoki usta profilingiz o\'chiriladi. Bu doimiy va uni qaytarib bo\'lmaydi.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountPasswordLabel.
  ///
  /// In uz, this message translates to:
  /// **'Parol'**
  String get deleteAccountPasswordLabel;

  /// No description provided for @deleteAccountPasswordHint.
  ///
  /// In uz, this message translates to:
  /// **'Telefon kodi, Google yoki Apple orqali kirgan bo\'lsangiz, bo\'sh qoldiring'**
  String get deleteAccountPasswordHint;

  /// No description provided for @deleteAccountDone.
  ///
  /// In uz, this message translates to:
  /// **'Hisobingiz o\'chirildi'**
  String get deleteAccountDone;

  /// No description provided for @scanFailedReason.
  ///
  /// In uz, this message translates to:
  /// **'Sabab: {reason}'**
  String scanFailedReason(String reason);

  /// No description provided for @shopCategoryBoyoq.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'yoq'**
  String get shopCategoryBoyoq;

  /// No description provided for @shopCategoryOboy.
  ///
  /// In uz, this message translates to:
  /// **'Oboy'**
  String get shopCategoryOboy;

  /// No description provided for @shopCategoryLaminat.
  ///
  /// In uz, this message translates to:
  /// **'Laminat'**
  String get shopCategoryLaminat;

  /// No description provided for @shopCategoryKafel.
  ///
  /// In uz, this message translates to:
  /// **'Kafel'**
  String get shopCategoryKafel;

  /// No description provided for @shopCategoryParket.
  ///
  /// In uz, this message translates to:
  /// **'Parket'**
  String get shopCategoryParket;

  /// No description provided for @shopCategoryGips.
  ///
  /// In uz, this message translates to:
  /// **'Gips'**
  String get shopCategoryGips;

  /// No description provided for @shopCategorySement.
  ///
  /// In uz, this message translates to:
  /// **'Sement'**
  String get shopCategorySement;

  /// No description provided for @shopCategorySantexnika.
  ///
  /// In uz, this message translates to:
  /// **'Santexnika'**
  String get shopCategorySantexnika;

  /// No description provided for @shopCategoryElektr.
  ///
  /// In uz, this message translates to:
  /// **'Elektr'**
  String get shopCategoryElektr;

  /// Shop category chip/label: doors (server category `eshik`).
  ///
  /// In uz, this message translates to:
  /// **'Eshik'**
  String get shopCategoryEshik;

  /// Shop category chip/label: windows (server category `deraza`).
  ///
  /// In uz, this message translates to:
  /// **'Deraza'**
  String get shopCategoryDeraza;

  /// No description provided for @tradeBoshqa.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa usta'**
  String get tradeBoshqa;

  /// No description provided for @qualityTierEkonom.
  ///
  /// In uz, this message translates to:
  /// **'Ekonom'**
  String get qualityTierEkonom;

  /// No description provided for @qualityTierStandart.
  ///
  /// In uz, this message translates to:
  /// **'Standart'**
  String get qualityTierStandart;

  /// No description provided for @qualityTierPremium.
  ///
  /// In uz, this message translates to:
  /// **'Premium'**
  String get qualityTierPremium;

  /// No description provided for @estimateOpen3dStudio.
  ///
  /// In uz, this message translates to:
  /// **'3D Studio'**
  String get estimateOpen3dStudio;

  /// No description provided for @actionDelete.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirish'**
  String get actionDelete;

  /// No description provided for @mapAttribution.
  ///
  /// In uz, this message translates to:
  /// **'© OpenStreetMap hissadorlari'**
  String get mapAttribution;

  /// Title of the one-time dialog asking whether to send push notifications.
  ///
  /// In uz, this message translates to:
  /// **'Xabar beraylikmi?'**
  String get pushPromptTitle;

  /// Body of the one-time push notification dialog.
  ///
  /// In uz, this message translates to:
  /// **'Dizayningiz tayyor bo\'lganda yoki buyurtma holati o\'zgarganda xabar beramiz.'**
  String get pushPromptBody;

  /// Confirm button of the push notification dialog; triggers the system permission request.
  ///
  /// In uz, this message translates to:
  /// **'Ha'**
  String get pushPromptYes;

  /// Dismiss button of the push notification dialog.
  ///
  /// In uz, this message translates to:
  /// **'Keyinroq'**
  String get pushPromptLater;

  /// Settings screen: notifications row title; opens system settings.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar'**
  String get settingsNotificationsTitle;

  /// Settings screen: notifications row subtitle when permission is granted.
  ///
  /// In uz, this message translates to:
  /// **'Yoqilgan'**
  String get settingsNotificationsOn;

  /// Settings screen: notifications row subtitle when permission is not granted.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirilgan'**
  String get settingsNotificationsOff;

  /// Android notification channel name shown in system settings.
  ///
  /// In uz, this message translates to:
  /// **'Andoza yangiliklari'**
  String get pushChannelName;

  /// Share screen (a pin shared from the Pinterest app): app-bar title.
  ///
  /// In uz, this message translates to:
  /// **'Pinterest pin'**
  String get sharePinTitle;

  /// Share screen: heading above the list of the user's rooms.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi xonaga qo\'llaymiz?'**
  String get sharePinChooseRoom;

  /// Share screen: what happens after a room is picked.
  ///
  /// In uz, this message translates to:
  /// **'Studio\'dagi AI dizayner shu pin bilan ochiladi.'**
  String get sharePinHint;

  /// Share screen: shown when the user has no rooms to apply the pin to.
  ///
  /// In uz, this message translates to:
  /// **'Hali xona yo\'q. Avval \"+\" orqali xona qo\'shing.'**
  String get sharePinNoRooms;

  /// Share screen: the shared text has no Pinterest pin link (same wording as the API's 422).
  ///
  /// In uz, this message translates to:
  /// **'Bu Pinterest pin havolasi emas'**
  String get sharePinNotPin;

  /// Share screen: how to share a pin, under the not-a-pin message.
  ///
  /// In uz, this message translates to:
  /// **'Pinterest ilovasida pinni oching va \"Ulashish\" → Andoza AI ni tanlang.'**
  String get sharePinNotPinHint;

  /// Seller product forms: heading above the furniture style chips.
  ///
  /// In uz, this message translates to:
  /// **'Uslublar'**
  String get furnitureStylesLabel;

  /// Seller product forms: shown under the style chips when none is picked.
  ///
  /// In uz, this message translates to:
  /// **'Hamma uslubga mos'**
  String get furnitureStylesAll;

  /// Furniture style chip (API id neoklassika).
  ///
  /// In uz, this message translates to:
  /// **'Neoklassika'**
  String get furnitureStyleNeoklassika;

  /// Furniture style chip (API id klassik).
  ///
  /// In uz, this message translates to:
  /// **'Klassik'**
  String get furnitureStyleKlassik;

  /// Furniture style chip (API id zamonaviy).
  ///
  /// In uz, this message translates to:
  /// **'Zamonaviy'**
  String get furnitureStyleZamonaviy;

  /// Furniture style chip (API id hitech).
  ///
  /// In uz, this message translates to:
  /// **'Hi-Tech'**
  String get furnitureStyleHitech;

  /// Furniture style chip (API id minimalist).
  ///
  /// In uz, this message translates to:
  /// **'Minimalist'**
  String get furnitureStyleMinimalist;

  /// Furniture style chip (API id skandinav).
  ///
  /// In uz, this message translates to:
  /// **'Skandinav'**
  String get furnitureStyleSkandinav;

  /// Furniture style chip (API id loft).
  ///
  /// In uz, this message translates to:
  /// **'Loft'**
  String get furnitureStyleLoft;

  /// Furniture style chip (API id milliy).
  ///
  /// In uz, this message translates to:
  /// **'Milliy'**
  String get furnitureStyleMilliy;

  /// E1 smeta: floor type chosen without a product; the server priced it from the median shop product.
  ///
  /// In uz, this message translates to:
  /// **'Pol mahsuloti tanlanmagan — narx do\'kondagi o\'rtacha poldan olindi (taxminiy).'**
  String get estimateFloorStandIn;

  /// Scan choice sheet: option to scan a single room.
  ///
  /// In uz, this message translates to:
  /// **'Bitta xona'**
  String get scanChoiceOneRoom;

  /// Scan choice sheet: option to scan several rooms in one session.
  ///
  /// In uz, this message translates to:
  /// **'Bir nechta xona (kvartira)'**
  String get scanChoiceFlat;

  /// Scan choice sheet: hint under the several-rooms option.
  ///
  /// In uz, this message translates to:
  /// **'Xonalarni ketma-ket skanerlang — ular rejada o\'z joyiga tushadi'**
  String get scanChoiceFlatHint;

  /// Scan screen: title of the sheet where the user chooses the scan type before a LiDAR scan (Oddiy or Real).
  ///
  /// In uz, this message translates to:
  /// **'Skaner turi'**
  String get scanModeTitle;

  /// Scan type card: the simple scan (geometry only, no photos, no AI).
  ///
  /// In uz, this message translates to:
  /// **'Oddiy'**
  String get scanModeSimpleTitle;

  /// Scan type card: what the simple scan gives.
  ///
  /// In uz, this message translates to:
  /// **'Xona o\'lchami, deraza va eshik'**
  String get scanModeSimpleBody;

  /// Scan type card: small note under the simple scan's description.
  ///
  /// In uz, this message translates to:
  /// **'Tezroq: rasm olinmaydi'**
  String get scanModeSimpleNote;

  /// Scan type card: the real scan (photos of walls, floor and ceiling read by AI).
  ///
  /// In uz, this message translates to:
  /// **'Real'**
  String get scanModeRealTitle;

  /// Scan type card: what the real scan gives.
  ///
  /// In uz, this message translates to:
  /// **'Xonaning haqiqiy ranglari va jihozlari, 3D\'da real ko\'rinish'**
  String get scanModeRealBody;

  /// Scan type card: small note under the real scan's description (it asks the user to look at walls, floor, ceiling).
  ///
  /// In uz, this message translates to:
  /// **'Devor, pol va shipni ham suratga oladi'**
  String get scanModeRealNote;

  /// Scan type sheet: button that starts the scan (iPhones that scan one room at a time).
  ///
  /// In uz, this message translates to:
  /// **'Skanerni boshlash'**
  String get scanModeStart;

  /// Multi-room scanner button: finish this room and start the next.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi xona'**
  String get scanNextRoom;

  /// Multi-room scanner button: end the session.
  ///
  /// In uz, this message translates to:
  /// **'Tugatish'**
  String get scanFinish;

  /// Multi-room scanner: the current room's number, and the default name of scanned room n.
  ///
  /// In uz, this message translates to:
  /// **'{n}-xona'**
  String scanRoomN(int n);

  /// Title of the review page after a multi-room scan.
  ///
  /// In uz, this message translates to:
  /// **'Skanerlangan xonalar'**
  String get flatReviewTitle;

  /// Multi-room review: label of a room's name field.
  ///
  /// In uz, this message translates to:
  /// **'Xona nomi'**
  String get flatReviewRoomName;

  /// Multi-room review: button that saves the rooms and opens the 3D studio.
  ///
  /// In uz, this message translates to:
  /// **'Studiyada ochish'**
  String get flatReviewContinue;

  /// Multi-room review: the session ended early (app went to the background); n rooms were kept.
  ///
  /// In uz, this message translates to:
  /// **'Skaner to\'xtadi — {n} ta xona saqlandi'**
  String flatReviewPartial(int n);

  /// Multi-room review: n scanned rooms could not be converted into a plan.
  ///
  /// In uz, this message translates to:
  /// **'{n} ta xona o\'qilmadi va qo\'shilmadi'**
  String flatReviewDropped(int n);

  /// Multi-room review: saving stopped part-way; only some rooms were saved (the rest are lost and must be scanned again).
  ///
  /// In uz, this message translates to:
  /// **'{total} ta xonadan {saved} tasi saqlandi — qolganlarini qayta skanerlang'**
  String flatReviewSavedSome(int saved, int total);

  /// Login: black button (iOS only) that signs in with an Apple ID.
  ///
  /// In uz, this message translates to:
  /// **'Apple bilan kirish'**
  String get loginWithApple;

  /// Login error: Sign in with Apple failed (invalid token or Apple error).
  ///
  /// In uz, this message translates to:
  /// **'Apple orqali kirib bo\'lmadi. Qayta urinib ko\'ring.'**
  String get loginAppleFailed;

  /// Menu item on a craftsman profile / product: opens the report sheet.
  ///
  /// In uz, this message translates to:
  /// **'Shikoyat qilish'**
  String get reportAction;

  /// Report sheet: title.
  ///
  /// In uz, this message translates to:
  /// **'Shikoyat'**
  String get reportTitle;

  /// Report sheet: one-line explanation under the title.
  ///
  /// In uz, this message translates to:
  /// **'Nima noto\'g\'ri? Shikoyatingizni moderatorlar ko\'rib chiqadi.'**
  String get reportHint;

  /// Report reason option.
  ///
  /// In uz, this message translates to:
  /// **'Spam yoki reklama'**
  String get reportReasonSpam;

  /// Report reason option: offensive or objectionable material.
  ///
  /// In uz, this message translates to:
  /// **'Nomaqbul kontent'**
  String get reportReasonInappropriate;

  /// Report reason option.
  ///
  /// In uz, this message translates to:
  /// **'Firibgarlik'**
  String get reportReasonFraud;

  /// Report reason option.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get reportReasonOther;

  /// Report sheet: label of the optional free-text field.
  ///
  /// In uz, this message translates to:
  /// **'Izoh (ixtiyoriy)'**
  String get reportDetails;

  /// Report sheet: submit button.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get reportSend;

  /// Snackbar after a report was sent.
  ///
  /// In uz, this message translates to:
  /// **'Rahmat! Shikoyatingiz yuborildi.'**
  String get reportSent;

  /// Menu item on a craftsman profile: hide this craftsman.
  ///
  /// In uz, this message translates to:
  /// **'Bloklash'**
  String get blockUstaAction;

  /// Block confirmation dialog: title.
  ///
  /// In uz, this message translates to:
  /// **'Ustani bloklaysizmi?'**
  String get blockUstaTitle;

  /// Block confirmation dialog: what blocking does.
  ///
  /// In uz, this message translates to:
  /// **'U endi xaritada va ro\'yxatda sizga ko\'rinmaydi.'**
  String get blockUstaBody;

  /// Block confirmation dialog: confirm button.
  ///
  /// In uz, this message translates to:
  /// **'Bloklash'**
  String get blockUstaConfirm;

  /// Snackbar after blocking a craftsman.
  ///
  /// In uz, this message translates to:
  /// **'Usta bloklandi'**
  String get blockUstaDone;

  /// Heading of the shops' furniture (3D models) section on the shop home and a shop's page.
  ///
  /// In uz, this message translates to:
  /// **'Mebel'**
  String get shopFurnitureSection;

  /// No description provided for @shopFurnitureEstimatedPrice.
  ///
  /// In uz, this message translates to:
  /// **'Taxminiy narx'**
  String get shopFurnitureEstimatedPrice;

  /// Furniture card/page when the shop set no price.
  ///
  /// In uz, this message translates to:
  /// **'Narxi kelishiladi'**
  String get shopFurnitureNoPrice;

  /// Row on a product page that opens the page of the shop selling it.
  ///
  /// In uz, this message translates to:
  /// **'{name} do\'koni'**
  String storePageOpen(String name);

  /// A shop's page could not load, or the shop is closed.
  ///
  /// In uz, this message translates to:
  /// **'Do\'konni ochib bo\'lmadi'**
  String get storeLoadFailed;

  /// Call button on a shop's page.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq'**
  String get storeCall;

  /// Telegram button on a shop's page.
  ///
  /// In uz, this message translates to:
  /// **'Telegram'**
  String get storeTelegram;

  /// A shop's page with no products.
  ///
  /// In uz, this message translates to:
  /// **'Bu do\'konda hozircha mahsulot yo\'q'**
  String get storeNoProducts;

  /// Menu item on a shop's page that reports the shop.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon haqida shikoyat'**
  String get storeReport;

  /// Label of the size row on a furniture page.
  ///
  /// In uz, this message translates to:
  /// **'O\'lchami'**
  String get furnitureSize;

  /// A furniture size, e.g. "220 × 90 × 80 cm".
  ///
  /// In uz, this message translates to:
  /// **'{size} sm'**
  String furnitureSizeValue(String size);

  /// Button that opens one of the user's rooms in the Studio with this furniture placed in it.
  ///
  /// In uz, this message translates to:
  /// **'Xonamga qo\'yish'**
  String get furniturePlaceInRoom;

  /// Title of the room picker before placing furniture.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi xonaga qo\'yamiz?'**
  String get furniturePickRoom;

  /// Shown when the user has no room to place furniture in.
  ///
  /// In uz, this message translates to:
  /// **'Avval xona yarating yoki skanerlang'**
  String get furnitureNoRooms;

  /// Furniture page of a photo-only listing.
  ///
  /// In uz, this message translates to:
  /// **'Bu mahsulotning 3D modeli yo\'q, uni xonaga qo\'yib bo\'lmaydi'**
  String get furnitureNoModel;

  /// A furniture page could not load, or the item is off sale.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotni ochib bo\'lmadi'**
  String get furnitureLoadFailed;

  /// Profile menu: opens the web furniture workshop (cabinet parts, cut lists, price) in a WebView. Same text as the web's profile.mebel.
  ///
  /// In uz, this message translates to:
  /// **'Mebel ishlab chiqarish'**
  String get profileMenuMebel;

  /// Profile menu: line under the furniture-workshop entry. Same text as the web's profile.mebel_izoh.
  ///
  /// In uz, this message translates to:
  /// **'Ustaxonalar uchun: shkaf detallari, kromka va narx'**
  String get profileMenuMebelHint;

  /// Furniture workshop: the PDF or CSV export could not be opened or shared.
  ///
  /// In uz, this message translates to:
  /// **'Faylni ochib bo\'lmadi'**
  String get mebelExportFailed;

  /// LiDAR scanner: hint at the bottom when the scan starts.
  ///
  /// In uz, this message translates to:
  /// **'Xonani sekin aylanib skanerlang'**
  String get scanHintStart;

  /// LiDAR scanner coaching: the phone is too far from the wall.
  ///
  /// In uz, this message translates to:
  /// **'Telefonni devorga yaqinroq tuting'**
  String get scanCoachMoveCloser;

  /// LiDAR scanner coaching: the phone is too close to the wall.
  ///
  /// In uz, this message translates to:
  /// **'Telefonni devordan birozroq uzoqlashtiring'**
  String get scanCoachMoveAway;

  /// LiDAR scanner coaching: the phone moves too fast.
  ///
  /// In uz, this message translates to:
  /// **'Juda tez harakatlanyapsiz — sekinroq aylaning'**
  String get scanCoachSlowDown;

  /// LiDAR scanner coaching: not enough light.
  ///
  /// In uz, this message translates to:
  /// **'Xona qorong\'i — yorug\'likni yoqing'**
  String get scanCoachTurnOnLight;

  /// LiDAR scanner coaching: the surface has too little texture to track.
  ///
  /// In uz, this message translates to:
  /// **'Bu yuza silliq/bir xil — kamerani boshqa tomonga burang'**
  String get scanCoachLowTexture;

  /// LiDAR scanner coaching: everything is fine, keep going.
  ///
  /// In uz, this message translates to:
  /// **'Zo\'r ketyapti — xonani shu tezlikda aylanib chiqing'**
  String get scanCoachGood;

  /// LiDAR scanner coaching: fallback for an instruction the app does not know.
  ///
  /// In uz, this message translates to:
  /// **'Skanerlashda davom eting'**
  String get scanCoachKeepGoing;

  /// LiDAR scanner: one short line under the top bar saying the app also takes wall photos to detect each wall's current colour or finish.
  ///
  /// In uz, this message translates to:
  /// **'Devorlar rangini ham olyapmiz'**
  String get scanFinishHint;

  /// LiDAR scanner: live count of the walls that already have a photo for detecting their colour/finish, e.g. 3/7. {done} and {total} are numbers filled in by the native scanner.
  ///
  /// In uz, this message translates to:
  /// **'Devor rangi: {done}/{total}'**
  String scanWallCoverage(String done, String total);

  /// LiDAR scanner, optional step after Finish: asks the user to point the phone at the walls that still have no colour photo for about 2 seconds each.
  ///
  /// In uz, this message translates to:
  /// **'Bu devorlarga 2 soniya qarating'**
  String get scanGuideTitle;

  /// LiDAR scanner guide step: the next wall without a photo is to the left; turn left.
  ///
  /// In uz, this message translates to:
  /// **'← Chapga buriling'**
  String get scanGuideLeft;

  /// LiDAR scanner guide step: the next wall without a photo is to the right; turn right.
  ///
  /// In uz, this message translates to:
  /// **'O\'ngga buriling →'**
  String get scanGuideRight;

  /// LiDAR scanner guide step: the next wall without a photo is behind the user; turn around.
  ///
  /// In uz, this message translates to:
  /// **'↻ Orqaga o\'giriling'**
  String get scanGuideBehind;

  /// LiDAR scanner guide step: the wall is in front but no good photo yet; face it square-on from 1–3 m and keep the phone still.
  ///
  /// In uz, this message translates to:
  /// **'Devorga 1–3 m dan to\'g\'ri qarab, qimirlamay turing'**
  String get scanGuideAhead;

  /// LiDAR scanner guide step: button to skip the optional wall-photo step and finish the scan now.
  ///
  /// In uz, this message translates to:
  /// **'O\'tkazib yuborish'**
  String get scanGuideSkip;

  /// LiDAR scanner guide step after the walls: asks the user to look at the floor for about 2 seconds so the app gets a floor photo (floor type and colour).
  ///
  /// In uz, this message translates to:
  /// **'Polga 2 soniya qarating'**
  String get scanGuideFloorTitle;

  /// LiDAR scanner guide step: tilt the phone down to point at the floor, about 1–2 m ahead, and hold still.
  ///
  /// In uz, this message translates to:
  /// **'↓ Telefonni pastga, polga qarating'**
  String get scanGuideFloor;

  /// LiDAR scanner guide step after the floor: asks the user to look at the ceiling for about 2 seconds so the app gets a ceiling photo.
  ///
  /// In uz, this message translates to:
  /// **'Shipga 2 soniya qarating'**
  String get scanGuideCeilingTitle;

  /// LiDAR scanner guide step: tilt the phone up to point at the ceiling and hold still.
  ///
  /// In uz, this message translates to:
  /// **'↑ Telefonni yuqoriga, shipga qarating'**
  String get scanGuideCeiling;

  /// Error message: the device has no network connection
  ///
  /// In uz, this message translates to:
  /// **'Internet aloqasi yo\'q. Ulanishni tekshiring.'**
  String get errorNoInternet;

  /// Error message: the server did not answer in time
  ///
  /// In uz, this message translates to:
  /// **'Server javob bermadi. Qayta urinib ko\'ring.'**
  String get errorTimeout;

  /// Error message: HTTP 400/422, invalid input
  ///
  /// In uz, this message translates to:
  /// **'Kiritilgan ma\'lumotlar noto\'g\'ri. Tekshirib, qaytadan kiriting.'**
  String get errorValidation;

  /// Error message: HTTP 401, the session expired
  ///
  /// In uz, this message translates to:
  /// **'Sessiya tugadi. Iltimos, qaytadan kiring.'**
  String get errorSession;

  /// Error message: HTTP 403
  ///
  /// In uz, this message translates to:
  /// **'Bu amalni bajarishga ruxsatingiz yo\'q.'**
  String get errorForbidden;

  /// Error message: HTTP 404
  ///
  /// In uz, this message translates to:
  /// **'Ma\'lumot topilmadi.'**
  String get errorNotFound;

  /// Error message: HTTP 409
  ///
  /// In uz, this message translates to:
  /// **'Ma\'lumotlarda ziddiyat yuz berdi. Iltimos, qaytadan urinib ko\'ring.'**
  String get errorConflict;

  /// Error message: HTTP 5xx or a bad certificate
  ///
  /// In uz, this message translates to:
  /// **'Serverda xatolik yuz berdi. Birozdan so\'ng urinib ko\'ring.'**
  String get errorServer;

  /// Error message: any other failure
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi. Qayta urinib ko\'ring.'**
  String get errorGeneric;

  /// Project card: tooltip of the ⋮ menu button
  ///
  /// In uz, this message translates to:
  /// **'Loyiha amallari'**
  String get projectMenuTooltip;

  /// Project/room menu: rename
  ///
  /// In uz, this message translates to:
  /// **'Nomini o\'zgartirish'**
  String get projectRename;

  /// Project menu: opens the list of the project's rooms
  ///
  /// In uz, this message translates to:
  /// **'Xonalar'**
  String get projectRooms;

  /// Project menu: delete the project
  ///
  /// In uz, this message translates to:
  /// **'Loyihani o\'chirish'**
  String get projectDelete;

  /// Name of a project the app creates for a new room; a number is added when the user already has one by this name
  ///
  /// In uz, this message translates to:
  /// **'Mening uyim'**
  String get projectDefaultName;

  /// Rename dialog title for a project
  ///
  /// In uz, this message translates to:
  /// **'Loyiha nomi'**
  String get projectRenameTitle;

  /// Rename dialog title for a room
  ///
  /// In uz, this message translates to:
  /// **'Xona nomi'**
  String get roomRenameTitle;

  /// Confirm dialog title before deleting a project
  ///
  /// In uz, this message translates to:
  /// **'Loyihani o\'chirasizmi?'**
  String get projectDeleteTitle;

  /// Confirm dialog body before deleting a project
  ///
  /// In uz, this message translates to:
  /// **'«{name}» va undagi {rooms} ta xona butunlay o\'chiriladi. Buni qaytarib bo\'lmaydi.'**
  String projectDeleteBody(String name, int rooms);

  /// Confirm dialog title before deleting a room
  ///
  /// In uz, this message translates to:
  /// **'Xonani o\'chirasizmi?'**
  String get roomDeleteTitle;

  /// Confirm dialog body before deleting a room
  ///
  /// In uz, this message translates to:
  /// **'«{name}» xonasi va uning dizayni butunlay o\'chiriladi. Buni qaytarib bo\'lmaydi.'**
  String roomDeleteBody(String name);

  /// Rooms sheet: tooltip of a room's ⋮ menu
  ///
  /// In uz, this message translates to:
  /// **'«{name}» amallari'**
  String roomMenuTooltip(String name);

  /// door/window sheet: width field, centimetres
  ///
  /// In uz, this message translates to:
  /// **'Eni (sm)'**
  String get openingWidthCm;

  /// door/window sheet: height field, centimetres
  ///
  /// In uz, this message translates to:
  /// **'Bo\'yi (sm)'**
  String get openingHeightCm;

  /// door/window sheet: window sill height above the floor, centimetres
  ///
  /// In uz, this message translates to:
  /// **'Deraza tagi (sm)'**
  String get openingSillCm;

  /// door/window sheet: save an edited opening
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get openingSave;

  /// door/window sheet: remove the opening
  ///
  /// In uz, this message translates to:
  /// **'O\'chirish'**
  String get openingDelete;

  /// door/window row: the opening's width × height in centimetres, e.g. 70×200 sm
  ///
  /// In uz, this message translates to:
  /// **'{width}×{height} sm'**
  String openingSizeCm(String width, String height);

  /// door/window sheet: distance from the wall start to the opening's left edge, centimetres
  ///
  /// In uz, this message translates to:
  /// **'Chapdan (sm)'**
  String get openingOffsetCm;

  /// Room-scan review: heading of the editable doors/windows list
  ///
  /// In uz, this message translates to:
  /// **'Eshik va derazalar'**
  String get scanReviewOpeningsTitle;

  /// Room-scan review: adds a door or window by hand
  ///
  /// In uz, this message translates to:
  /// **'+ Qo\'shish'**
  String get scanReviewOpeningAdd;

  /// Room-scan review: title of the wall picker before adding an opening
  ///
  /// In uz, this message translates to:
  /// **'Qaysi devorga?'**
  String get scanReviewPickWall;

  /// Room-scan review: the doors/windows list is empty
  ///
  /// In uz, this message translates to:
  /// **'Hali eshik yoki deraza yo\'q'**
  String get scanReviewOpeningsEmpty;

  /// Small badge on a room card placeholder marking a scanned room
  ///
  /// In uz, this message translates to:
  /// **'SKAN'**
  String get roomThumbnailScanBadge;

  /// Home tour: title of the NewProject step card
  ///
  /// In uz, this message translates to:
  /// **'Yangi loyiha'**
  String get homeTourNewProjectTitle;

  /// Home tour: body of the NewProject step card
  ///
  /// In uz, this message translates to:
  /// **'Xonani LiDAR bilan skanerlang, o\'lchamlarini yozing yoki shaklini chizing'**
  String get homeTourNewProjectBody;

  /// Home tour: title of the Resume step card
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get homeTourResumeTitle;

  /// Home tour: body of the Resume step card
  ///
  /// In uz, this message translates to:
  /// **'3D Studio\'ni ochadi: pol, devor, mebel, santexnika va boshqalarni shu yerda tanlaysiz'**
  String get homeTourResumeBody;

  /// Home tour: title of the Estimate step card
  ///
  /// In uz, this message translates to:
  /// **'Smeta'**
  String get homeTourEstimateTitle;

  /// Home tour: body of the Estimate step card
  ///
  /// In uz, this message translates to:
  /// **'Ta\'mir taxminan qanchaga tushishi. Batafsil smeta Studio\'da'**
  String get homeTourEstimateBody;

  /// Home tour: title of the Shop step card
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon'**
  String get homeTourShopTitle;

  /// Home tour: body of the Shop step card
  ///
  /// In uz, this message translates to:
  /// **'Materiallar va mebel, do\'konlardan'**
  String get homeTourShopBody;

  /// Home tour: title of the Masters step card
  ///
  /// In uz, this message translates to:
  /// **'Ustalar'**
  String get homeTourMastersTitle;

  /// Home tour: body of the Masters step card
  ///
  /// In uz, this message translates to:
  /// **'Elektrik, santexnik, plitkachi va boshqa ustalar, xaritada va ro\'yxatda'**
  String get homeTourMastersBody;

  /// Home tour: title of the Help step card
  ///
  /// In uz, this message translates to:
  /// **'Qo\'llanma'**
  String get homeTourHelpTitle;

  /// Home tour: body of the Help step card
  ///
  /// In uz, this message translates to:
  /// **'Bu qo\'llanmani istalgan payt shu yerdan qayta ko\'ring'**
  String get homeTourHelpBody;

  /// Tour card: advance button
  ///
  /// In uz, this message translates to:
  /// **'Keyingi'**
  String get tourNext;

  /// Tour card: skip button
  ///
  /// In uz, this message translates to:
  /// **'O\'tkazib yuborish'**
  String get tourSkip;

  /// Tour card: final-step button
  ///
  /// In uz, this message translates to:
  /// **'Tushunarli'**
  String get tourDone;

  /// Tooltip of the home app-bar button that replays the tour
  ///
  /// In uz, this message translates to:
  /// **'Qo\'llanma'**
  String get tourHelpTooltip;

  /// Tour card: step counter, e.g. 1/5
  ///
  /// In uz, this message translates to:
  /// **'{current}/{total}'**
  String tourStepOf(int current, int total);

  /// Login screen: button that starts a guest session (no account) instead of signing in.
  ///
  /// In uz, this message translates to:
  /// **'Ro\'yxatdan o\'tmasdan davom etish'**
  String get loginContinueAsGuest;

  /// Login screen: small note under the continue-without-signing-up button.
  ///
  /// In uz, this message translates to:
  /// **'Xonalaringiz bu qurilmada mehmon sifatida saqlanadi.'**
  String get loginContinueAsGuestHint;

  /// Snackbar when a guest session could not be started (offline, server limit, guest mode off).
  ///
  /// In uz, this message translates to:
  /// **'Hozir ulanib bo\'lmadi. Qayta urinib ko\'ring yoki tizimga kiring.'**
  String get guestSessionFailed;

  /// Sign-up sheet title, shown to a guest who tapped a paid or contact feature.
  ///
  /// In uz, this message translates to:
  /// **'Bu imkoniyat uchun ro\'yxatdan o\'ting'**
  String get guestSheetTitle;

  /// Sign-up sheet body: reassures the guest their rooms are kept.
  ///
  /// In uz, this message translates to:
  /// **'Xonalaringiz saqlanib qoladi va hisobingizga o\'tadi.'**
  String get guestSheetBody;

  /// Sign-up sheet: primary button that opens sign-up / sign-in.
  ///
  /// In uz, this message translates to:
  /// **'Ro\'yxatdan o\'tish'**
  String get guestSheetSignUp;

  /// Sign-up sheet: secondary button that closes the sheet.
  ///
  /// In uz, this message translates to:
  /// **'Keyinroq'**
  String get guestSheetLater;

  /// Sign-up sheet: name of the feature that needs an account (AI room design).
  ///
  /// In uz, this message translates to:
  /// **'AI dizayner'**
  String get guestFeatureAiDesign;

  /// Sign-up sheet: feature name (AI builder).
  ///
  /// In uz, this message translates to:
  /// **'AI quruvchi'**
  String get guestFeatureAiBuild;

  /// Sign-up sheet: feature name (photoreal render).
  ///
  /// In uz, this message translates to:
  /// **'Fotoreal render'**
  String get guestFeatureRender;

  /// Sign-up sheet: feature name (ask AI about the estimate).
  ///
  /// In uz, this message translates to:
  /// **'Smeta bo\'yicha savol'**
  String get guestFeatureSmetaAsk;

  /// Sign-up sheet: feature name (AI cabinet suggestions).
  ///
  /// In uz, this message translates to:
  /// **'Mebel AI'**
  String get guestFeatureMebelAi;

  /// Sign-up sheet: feature name (photo to 3D model).
  ///
  /// In uz, this message translates to:
  /// **'Fotodan 3D model'**
  String get guestFeaturePhotoModel;

  /// Sign-up sheet: feature name (sending a request to an usta or a shop).
  ///
  /// In uz, this message translates to:
  /// **'Usta yoki do\'kon bilan bog\'lanish'**
  String get guestFeatureContact;

  /// Sign-up sheet: feature name (placing an order).
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma'**
  String get guestFeatureOrder;

  /// Sign-up sheet: feature name (furniture workshop link).
  ///
  /// In uz, this message translates to:
  /// **'Ustaxona havolasi'**
  String get guestFeatureWorkshopLink;

  /// Sign-up sheet: feature name (shop/usta business section).
  ///
  /// In uz, this message translates to:
  /// **'Sotuvchi va usta bo\'limi'**
  String get guestFeatureBusiness;

  /// Sign-up sheet: feature name (estimate priced from the shop catalog).
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon katalogi narxlari'**
  String get guestFeatureMarketPrices;

  /// Profile for a guest (no account): card title.
  ///
  /// In uz, this message translates to:
  /// **'Mehmon'**
  String get profileGuestTitle;

  /// Profile for a guest: warns that uninstalling loses the rooms.
  ///
  /// In uz, this message translates to:
  /// **'Siz ro\'yxatdan o\'tmagansiz. Ilovani o\'chirsangiz, xonalaringiz yo\'qoladi.'**
  String get profileGuestBody;

  /// Profile for a guest: button that opens sign-up / sign-in.
  ///
  /// In uz, this message translates to:
  /// **'Ro\'yxatdan o\'tish yoki kirish'**
  String get profileGuestCta;

  /// Profile for a guest: destructive row that deletes the guest account and its rooms.
  ///
  /// In uz, this message translates to:
  /// **'Mehmon ma\'lumotlarini o\'chirish'**
  String get profileGuestDelete;

  /// Delete-guest-data dialog body.
  ///
  /// In uz, this message translates to:
  /// **'Barcha xonalaringiz o\'chiriladi. Buni qaytarib bo\'lmaydi.'**
  String get guestDeleteConfirm;

  /// Snackbar after a guest signed in to an existing account: how many of the guest's rooms moved into it.
  ///
  /// In uz, this message translates to:
  /// **'{count, plural, other{{count} xona akkauntingizga qo\'shildi}}'**
  String guestMergedRooms(int count);

  /// Estimate screen, guests only: AI and market prices were skipped, so the prices are approximate.
  ///
  /// In uz, this message translates to:
  /// **'Narxlar taxminiy. Ro\'yxatdan o\'tsangiz, aniqlashtiriladi.'**
  String get estimateGuestPricesNote;

  /// Login screen: link under the password field that opens the forgot-password sheet.
  ///
  /// In uz, this message translates to:
  /// **'Parolni unutdingizmi?'**
  String get loginForgotPassword;

  /// Forgot-password sheet: says password reset is not available in the app yet.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha parolni ilovaning o\'zida tiklab bo\'lmaydi.'**
  String get forgotPasswordUnavailable;

  /// Forgot-password sheet: hint above the Google/Apple sign-in buttons, for accounts created with them.
  ///
  /// In uz, this message translates to:
  /// **'Hisobni Google yoki Apple orqali ochgan bo\'lsangiz, o\'sha tugma bilan kiring.'**
  String get forgotPasswordUseSocial;

  /// Forgot-password sheet: button that opens the support contact (Telegram/email).
  ///
  /// In uz, this message translates to:
  /// **'Yordamga yozish'**
  String get forgotPasswordContactSupport;

  /// Android ARCore floor-plan scanner: opening type toggle: door
  ///
  /// In uz, this message translates to:
  /// **'Eshik'**
  String get arScanDoor;

  /// Android ARCore floor-plan scanner: opening type toggle: window
  ///
  /// In uz, this message translates to:
  /// **'Deraza'**
  String get arScanWindow;

  /// Android ARCore floor-plan scanner: notice: the opening is narrower than 30 cm
  ///
  /// In uz, this message translates to:
  /// **'Juda tor — burchakni kengroq torting'**
  String get arScanOpeningTooNarrow;

  /// Android ARCore floor-plan scanner: notice: the opening overlaps another one
  ///
  /// In uz, this message translates to:
  /// **'Bu joyda allaqachon eshik yoki deraza bor'**
  String get arScanOpeningOverlap;

  /// Android ARCore floor-plan scanner: hint: aiming a door's first point, the target is not near the foot of any wall
  ///
  /// In uz, this message translates to:
  /// **'Nishonni eshik ostidagi polga, devor tagiga olib boring'**
  String get arScanAimWallBase;

  /// Android ARCore scanner: pill in the finished room that starts marking doors and windows
  ///
  /// In uz, this message translates to:
  /// **'Eshik/deraza qo\'shish'**
  String get arScanAddOpenings;

  /// Android ARCore scanner: pill that ends marking doors and windows
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get arScanOpeningsDone;

  /// Android ARCore floor-plan scanner: main button on the doors-and-windows step: places the first corner of a door or window
  ///
  /// In uz, this message translates to:
  /// **'Nuqta qo\'yish'**
  String get arScanPlacePoint;

  /// Android ARCore floor-plan scanner: hint: a door's first point goes on the floor at the foot of the wall
  ///
  /// In uz, this message translates to:
  /// **'Nishonni eshikning bir chetidagi polga, devor tagiga qo\'ying'**
  String get arScanDoorStartHint;

  /// Android ARCore floor-plan scanner: hint: a window's first point goes on the wall, at one of its corners
  ///
  /// In uz, this message translates to:
  /// **'Nishonni derazaning bir burchagiga qo\'ying'**
  String get arScanWindowStartHint;

  /// Android ARCore floor-plan scanner: hint while the door/window rectangle stretches after the phone
  ///
  /// In uz, this message translates to:
  /// **'Telefonni qarama-qarshi burchakka buring, so\'ng «Tasdiqlash»ni bosing'**
  String get arScanStretchHint;

  /// Android ARCore floor-plan scanner: hint: aiming a window's first point, the target is not on any wall
  ///
  /// In uz, this message translates to:
  /// **'Nishonni devorga qarating'**
  String get arScanAimWall;

  /// Android ARCore floor-plan scanner: notice: the door is under 1 m or the window under 20 cm tall
  ///
  /// In uz, this message translates to:
  /// **'Juda past — burchakni balandroq torting'**
  String get arScanOpeningTooShort;

  /// Android ARCore floor-plan scanner: hint while the door type list is up
  ///
  /// In uz, this message translates to:
  /// **'Eshik turini tanlang'**
  String get arScanChooseDoorType;

  /// Android ARCore floor-plan scanner: title of the door type list
  ///
  /// In uz, this message translates to:
  /// **'Eshik turi'**
  String get arScanDoorTypeTitle;

  /// Android ARCore floor-plan scanner: title of the door orientation list
  ///
  /// In uz, this message translates to:
  /// **'Eshik qayerga ochiladi'**
  String get arScanDoorOrientationTitle;

  /// Android ARCore floor-plan scanner: caption under the door orientation sheet title: the pictures show the door as the user sees it standing inside the room (so left/right are the user's)
  ///
  /// In uz, this message translates to:
  /// **'Xona ichidan eshikka qaraganingizdek'**
  String get arScanDoorPictureHint;

  /// Android ARCore floor-plan scanner: door type: a doorway with no leaf
  ///
  /// In uz, this message translates to:
  /// **'Eshiksiz o\'tish joyi'**
  String get arScanDoorKindOpening;

  /// Android ARCore floor-plan scanner: door type: one hinged leaf
  ///
  /// In uz, this message translates to:
  /// **'Bir tabaqali'**
  String get arScanDoorKindHinged;

  /// Android ARCore floor-plan scanner: door type: two hinged leaves
  ///
  /// In uz, this message translates to:
  /// **'Ikki tabaqali'**
  String get arScanDoorKindDoubleHinged;

  /// Android ARCore floor-plan scanner: door type: one sliding leaf
  ///
  /// In uz, this message translates to:
  /// **'Surma'**
  String get arScanDoorKindSliding;

  /// Android ARCore floor-plan scanner: door type: two sliding leaves
  ///
  /// In uz, this message translates to:
  /// **'Ikki tabaqali surma'**
  String get arScanDoorKindDoubleSliding;

  /// Android ARCore floor-plan scanner: door orientation, as seen from inside the room
  ///
  /// In uz, this message translates to:
  /// **'Ilgagi chapda, xonaga ochiladi'**
  String get arScanDoorLeftIn;

  /// Android ARCore floor-plan scanner: door orientation, as seen from inside the room
  ///
  /// In uz, this message translates to:
  /// **'Ilgagi o\'ngda, xonaga ochiladi'**
  String get arScanDoorRightIn;

  /// Android ARCore floor-plan scanner: door orientation, as seen from inside the room
  ///
  /// In uz, this message translates to:
  /// **'Ilgagi chapda, tashqariga ochiladi'**
  String get arScanDoorLeftOut;

  /// Android ARCore floor-plan scanner: door orientation, as seen from inside the room
  ///
  /// In uz, this message translates to:
  /// **'Ilgagi o\'ngda, tashqariga ochiladi'**
  String get arScanDoorRightOut;

  /// Android ARCore floor-plan scanner: door orientation: a swing door, hinge on the left, as seen from inside
  ///
  /// In uz, this message translates to:
  /// **'Ilgagi chapda, ikki tomonga'**
  String get arScanDoorRotationLeft;

  /// Android ARCore floor-plan scanner: door orientation: a swing door, hinge on the right, as seen from inside
  ///
  /// In uz, this message translates to:
  /// **'Ilgagi o\'ngda, ikki tomonga'**
  String get arScanDoorRotationRight;

  /// Android ARCore floor-plan scanner: double door orientation
  ///
  /// In uz, this message translates to:
  /// **'Xonaga ochiladi'**
  String get arScanDoorInside;

  /// Android ARCore floor-plan scanner: double door orientation
  ///
  /// In uz, this message translates to:
  /// **'Tashqariga ochiladi'**
  String get arScanDoorOutside;

  /// Android ARCore floor-plan scanner: double door orientation
  ///
  /// In uz, this message translates to:
  /// **'Ikki tomonga ochiladi'**
  String get arScanDoorBothWays;

  /// Android ARCore floor-plan scanner: sliding door: the side it opens toward, as seen from inside
  ///
  /// In uz, this message translates to:
  /// **'Chapga suriladi'**
  String get arScanDoorSlideLeft;

  /// Android ARCore floor-plan scanner: sliding door: the side it opens toward, as seen from inside
  ///
  /// In uz, this message translates to:
  /// **'O\'ngga suriladi'**
  String get arScanDoorSlideRight;

  /// Subtitle of the new project sheet: how to enter the room
  ///
  /// In uz, this message translates to:
  /// **'Xonangizni qanday kiritamiz?'**
  String get newProjectTaskSubtitle;

  /// Card: enter the room size yourself
  ///
  /// In uz, this message translates to:
  /// **'Xonamni o\'zim chizaman'**
  String get newProjectSelfTitle;

  /// Caption of the self-entry card
  ///
  /// In uz, this message translates to:
  /// **'Eni, bo\'yi va balandligini yozasiz'**
  String get newProjectSelfCaption;

  /// Approximate time of the self-entry path
  ///
  /// In uz, this message translates to:
  /// **'Taxminan 1–2 daqiqa'**
  String get newProjectSelfTime;

  /// Device line: works on any phone
  ///
  /// In uz, this message translates to:
  /// **'Har qanday telefon'**
  String get newProjectAnyPhone;

  /// Result line of the self-entry card
  ///
  /// In uz, this message translates to:
  /// **'3D xona va taxminiy smeta'**
  String get newProjectSelfResult;

  /// Card: measure the room with the camera
  ///
  /// In uz, this message translates to:
  /// **'Xonamni kamera orqali o\'lchayman'**
  String get newProjectCameraTitle;

  /// Caption of the camera card
  ///
  /// In uz, this message translates to:
  /// **'Telefonni xona bo\'ylab aylantirasiz'**
  String get newProjectCameraCaption;

  /// Approximate time of the camera path (range, not measured on every phone)
  ///
  /// In uz, this message translates to:
  /// **'Taxminan 2–5 daqiqa'**
  String get newProjectCameraTime;

  /// Device line while support is unknown: iPhone with LiDAR
  ///
  /// In uz, this message translates to:
  /// **'iPhone Pro (LiDAR)'**
  String get newProjectCameraDeviceIphone;

  /// Device line: this phone supports the scanner
  ///
  /// In uz, this message translates to:
  /// **'Sizning telefoningiz mos'**
  String get newProjectCameraDeviceOk;

  /// Device line: this iPhone has no LiDAR
  ///
  /// In uz, this message translates to:
  /// **'iPhone 12 Pro yoki yangirog\'i kerak'**
  String get newProjectCameraDeviceNoLidar;

  /// Device line on Android
  ///
  /// In uz, this message translates to:
  /// **'ARCore qo\'llaydigan telefon'**
  String get newProjectCameraDeviceAndroid;

  /// Result line of the camera card
  ///
  /// In uz, this message translates to:
  /// **'Aniq shakl, eshik va derazalar'**
  String get newProjectCameraResult;

  /// Card: start from a ready-made room template
  ///
  /// In uz, this message translates to:
  /// **'Tayyor xona namunasi orqali boshlayman'**
  String get newProjectTemplateTitle;

  /// Caption of the template card
  ///
  /// In uz, this message translates to:
  /// **'Odatiy o\'lchamni tanlab, keyin o\'zgartirasiz'**
  String get newProjectTemplateCaption;

  /// Approximate time of the template path
  ///
  /// In uz, this message translates to:
  /// **'Taxminan 30 soniya'**
  String get newProjectTemplateTime;

  /// Result line of the template card
  ///
  /// In uz, this message translates to:
  /// **'Darhol taxminiy smeta'**
  String get newProjectTemplateResult;

  /// Screen reader label before the time line
  ///
  /// In uz, this message translates to:
  /// **'Vaqt'**
  String get newProjectTimeLabel;

  /// Screen reader label before the device line
  ///
  /// In uz, this message translates to:
  /// **'Qurilma'**
  String get newProjectDeviceLabel;

  /// Screen reader label before the result line
  ///
  /// In uz, this message translates to:
  /// **'Natija'**
  String get newProjectResultLabel;

  /// Title of the one-screen room size form
  ///
  /// In uz, this message translates to:
  /// **'Xona o\'lchamlari'**
  String get quickRoomTitle;

  /// Room type label on the size form
  ///
  /// In uz, this message translates to:
  /// **'Xona turi'**
  String get quickRoomType;

  /// Width field label, metres
  ///
  /// In uz, this message translates to:
  /// **'Eni (m)'**
  String get quickRoomWidth;

  /// Length field label, metres
  ///
  /// In uz, this message translates to:
  /// **'Bo\'yi (m)'**
  String get quickRoomLength;

  /// Ceiling height label, metres
  ///
  /// In uz, this message translates to:
  /// **'Balandligi (m)'**
  String get quickRoomHeight;

  /// Error under a size field out of range
  ///
  /// In uz, this message translates to:
  /// **'{min}–{max} m oralig\'ida kiriting'**
  String quickRoomOutOfRange(String min, String max);

  /// Caption under the floor area figure
  ///
  /// In uz, this message translates to:
  /// **'pol maydoni'**
  String get quickRoomFloorArea;

  /// Link: add doors and windows wall by wall
  ///
  /// In uz, this message translates to:
  /// **'Eshik va derazalarni qo\'shish'**
  String get quickRoomOpenings;

  /// Hint under the doors/windows link
  ///
  /// In uz, this message translates to:
  /// **'Ixtiyoriy: har devorni alohida o\'lchab, smetani aniqlashtiradi'**
  String get quickRoomOpeningsHint;

  /// Link to the drawing screen for non-rectangular rooms
  ///
  /// In uz, this message translates to:
  /// **'Xona to\'rtburchak emasmi? Shaklini chizing'**
  String get quickRoomDrawShape;

  /// Secondary button: open the 3D Studio
  ///
  /// In uz, this message translates to:
  /// **'Bezashni boshlash (3D)'**
  String get quickRoomStartDesign;

  /// Title of the template picker
  ///
  /// In uz, this message translates to:
  /// **'Tayyor namuna'**
  String get templatesTitle;

  /// Section: whole bare flat templates
  ///
  /// In uz, this message translates to:
  /// **'Butun kvartira (korobka)'**
  String get templatesFlatHeader;

  /// Name of an N-room flat template and its project
  ///
  /// In uz, this message translates to:
  /// **'{count} xonali kvartira'**
  String templatesFlatName(int count);

  /// Under a flat template: room floor area and room count
  ///
  /// In uz, this message translates to:
  /// **'~{area} m² · xonalar: {rooms}'**
  String templatesFlatArea(String area, int rooms);

  /// Section: single room templates
  ///
  /// In uz, this message translates to:
  /// **'Bitta xona'**
  String get templatesRoomHeader;

  /// Note: templates are approximate
  ///
  /// In uz, this message translates to:
  /// **'Hammasi taxminiy — keyin o\'zgartirasiz. Koridor hisobga olinmagan.'**
  String get templatesApproxNote;

  /// Shown while a flat is being created
  ///
  /// In uz, this message translates to:
  /// **'Kvartira yaratilmoqda…'**
  String get templatesCreating;

  /// Snackbar when the flat could not be created
  ///
  /// In uz, this message translates to:
  /// **'Kvartirani yaratib bo\'lmadi. Qayta urinib ko\'ring.'**
  String get templatesCreateFailed;

  /// Title of the flat estimate result
  ///
  /// In uz, this message translates to:
  /// **'Kvartira smetasi'**
  String get templateEstimateTitle;

  /// Label of the flat estimate total
  ///
  /// In uz, this message translates to:
  /// **'Taxminiy jami'**
  String get templateEstimateTotal;

  /// Note under the flat estimate
  ///
  /// In uz, this message translates to:
  /// **'Namuna o\'lchamlari bo\'yicha taxminiy hisob. Xonani Studio\'da o\'zgartirsangiz, smeta yangilanadi.'**
  String get templateEstimateNote;

  /// Shown when the flat estimate could not be loaded
  ///
  /// In uz, this message translates to:
  /// **'Smetani hisoblab bo\'lmadi'**
  String get templateEstimateFailed;

  /// Button back to the home screen
  ///
  /// In uz, this message translates to:
  /// **'Bosh sahifaga'**
  String get templateEstimateHome;

  /// Bottom sheet title before adding a product: furniture or wallpaper
  ///
  /// In uz, this message translates to:
  /// **'Nima qo\'shasiz?'**
  String get addTypeTitle;

  /// Add-type sheet: furniture option
  ///
  /// In uz, this message translates to:
  /// **'Mebel'**
  String get addTypeFurniture;

  /// Add-type sheet: furniture option subtitle
  ///
  /// In uz, this message translates to:
  /// **'Mebel rasmini yoki 3D eshik faylini yuklang'**
  String get addTypeFurnitureHint;

  /// Add-type sheet: wallpaper option
  ///
  /// In uz, this message translates to:
  /// **'Oboy'**
  String get addTypeWallpaper;

  /// Add-type sheet: wallpaper option subtitle
  ///
  /// In uz, this message translates to:
  /// **'Rasm, narx, rulon o\'lchami'**
  String get addTypeWallpaperHint;

  /// Title of the shop block on a shop owner's Home screen
  ///
  /// In uz, this message translates to:
  /// **'Mening do\'konim'**
  String get sellerHomeTitle;

  /// Shop block on Home: link to Mahsulotlarim
  ///
  /// In uz, this message translates to:
  /// **'Hammasini ko\'rish'**
  String get sellerHomeSeeAll;

  /// Shop block on Home: the add card at the end of the model row
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shish'**
  String get sellerHomeAdd;

  /// Edit-wallpaper screen: note on an approved wallpaper whose photo cannot change
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlangan oboy rasmini almashtirib bo\'lmaydi — yangi oboy qo\'shing.'**
  String get wallpaperApprovedPhotoLocked;

  /// Edit-wallpaper screen: note on a rejected wallpaper, saving sends it back to review
  ///
  /// In uz, this message translates to:
  /// **'Saqlangach qayta tekshiruvga yuboriladi.'**
  String get wallpaperRejectedResubmit;

  /// Wizard wall step: label of the field where the wall's length is typed in metres (besides the slider).
  ///
  /// In uz, this message translates to:
  /// **'Aniq uzunlik'**
  String get wizardWallLengthField;

  /// One-screen room form: label of the optional field naming the new project; empty keeps the default name.
  ///
  /// In uz, this message translates to:
  /// **'Loyiha nomi'**
  String get quickRoomProjectName;

  /// Snack bar shown to a guest (no account) coming back from the 3D Studio, at most every 3 days; its action is the sign-up button.
  ///
  /// In uz, this message translates to:
  /// **'Siz mehmon sifatida ishlayapsiz. Ro\'yxatdan o\'tsangiz, xonalaringiz hisobingizda saqlanadi va boshqa qurilmada ham ochiladi.'**
  String get guestStudioNudge;

  /// Bottom bar "+" in seller mode, read out by screen readers: opens the furniture/wallpaper choice
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot qo\'shish'**
  String get navAddProduct;

  /// Profil, seller mode: opens the ordinary buyer UI (Studio, projects)
  ///
  /// In uz, this message translates to:
  /// **'Xaridor rejimiga o\'tish'**
  String get sellerModeToBuyer;

  /// Subtitle under sellerModeToBuyer
  ///
  /// In uz, this message translates to:
  /// **'Studio va loyihalaringiz'**
  String get sellerModeToBuyerHint;

  /// Profil, buyer mode of a shop owner: returns to the seller panel
  ///
  /// In uz, this message translates to:
  /// **'Sotuvchi rejimiga qaytish'**
  String get sellerModeToSeller;

  /// Subtitle under sellerModeToSeller
  ///
  /// In uz, this message translates to:
  /// **'Do\'koningiz, mahsulotlar va buyurtmalar'**
  String get sellerModeToSellerHint;

  /// Profil, buyer/seller mode of a usta: returns to the usta panel
  ///
  /// In uz, this message translates to:
  /// **'Usta rejimiga qaytish'**
  String get ustaModeToUsta;

  /// Subtitle under ustaModeToUsta
  ///
  /// In uz, this message translates to:
  /// **'So\'rovlar, portfolio va loyihalaringiz'**
  String get ustaModeToUstaHint;

  /// Seller panel on Home: heading of the numbers from /seller/stats
  ///
  /// In uz, this message translates to:
  /// **'Statistika'**
  String get sellerPanelStats;

  /// Seller panel on Home: orders section with no orders
  ///
  /// In uz, this message translates to:
  /// **'Hali buyurtma yo\'q'**
  String get sellerPanelOrdersEmpty;

  /// Seller panel on Home: an order row's item count
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot'**
  String sellerPanelOrderItems(int count);

  /// Seller panel stat tile: models visible in the catalog (short, fits a quarter of the row)
  ///
  /// In uz, this message translates to:
  /// **'Katalogda'**
  String get sellerStatCatalog;

  /// Seller panel stat tile and product chip: models waiting for moderation (short)
  ///
  /// In uz, this message translates to:
  /// **'Tekshiruvda'**
  String get sellerStatReview;

  /// Seller panel stat tile: new buyer inquiries (short)
  ///
  /// In uz, this message translates to:
  /// **'Murojaatlar'**
  String get sellerStatInquiries;

  /// Seller panel stat tile: how many times the shop's models were placed in rooms (short)
  ///
  /// In uz, this message translates to:
  /// **'Xonalarda'**
  String get sellerStatPlacements;

  /// Seller panel warning when some models were rejected; tapping opens the rejected list
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot rad etildi — ko\'rib chiqing'**
  String sellerAttentionRejected(int count);

  /// Mahsulotlarim: filter chip that shows models in every status
  ///
  /// In uz, this message translates to:
  /// **'Hammasi'**
  String get sellerProductsFilterAll;

  /// Mahsulotlarim: empty list under a status filter
  ///
  /// In uz, this message translates to:
  /// **'Bu holatda mahsulot yo\'q'**
  String get sellerProductsFilterEmpty;

  /// Seller panel product card: the model has no price yet (short, fits a narrow card)
  ///
  /// In uz, this message translates to:
  /// **'Narx yo\'q'**
  String get sellerProductNoPrice;

  /// Bottom menu slot accessible name when it has a count badge
  ///
  /// In uz, this message translates to:
  /// **'{label}, {count} ta yangi'**
  String navBadgeSemantic(String label, int count);

  /// Bottom navigation tab in seller mode: incoming orders
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar'**
  String get navOrders;

  /// Bottom navigation tab in seller and usta modes: inquiries / client leads
  ///
  /// In uz, this message translates to:
  /// **'Murojaatlar'**
  String get navInquiries;

  /// Bottom bar "+" label in usta mode: add a portfolio work
  ///
  /// In uz, this message translates to:
  /// **'Ish qo\'shish'**
  String get navAddWork;

  /// Bottom bar "+" in usta mode, read out by screen readers
  ///
  /// In uz, this message translates to:
  /// **'Portfolioga ish qo\'shish'**
  String get navAddWorkSemantic;

  /// Bottom bar "+" label in usta mode, short enough to fit one slot (the full text is navAddWorkSemantic)
  ///
  /// In uz, this message translates to:
  /// **'Ish'**
  String get navAddWorkShort;

  /// Bottom bar "+" label in buyer mode, short enough to fit one slot (the full text is navAddProject)
  ///
  /// In uz, this message translates to:
  /// **'Loyiha'**
  String get navNewProjectShort;

  /// Usta panel stat card: new (unseen) requests
  ///
  /// In uz, this message translates to:
  /// **'Yangi'**
  String get ustaPanelStatNew;

  /// Usta panel stat card: total requests
  ///
  /// In uz, this message translates to:
  /// **'Jami so\'rov'**
  String get ustaPanelStatTotal;

  /// Usta panel stat card: portfolio works count
  ///
  /// In uz, this message translates to:
  /// **'Portfolio'**
  String get ustaPanelStatPortfolio;

  /// Usta panel section title: latest customer requests
  ///
  /// In uz, this message translates to:
  /// **'Oxirgi so\'rovlar'**
  String get ustaPanelRecent;

  /// Usta panel: empty requests list
  ///
  /// In uz, this message translates to:
  /// **'Hali so\'rov yo\'q'**
  String get ustaPanelNoLeads;

  /// Usta panel: tip under the empty requests list
  ///
  /// In uz, this message translates to:
  /// **'Portfolio to\'liq bo\'lsa, mijozlar tezroq yozadi'**
  String get ustaPanelNoLeadsHint;

  /// Usta panel: empty portfolio state
  ///
  /// In uz, this message translates to:
  /// **'Ishlaringiz rasmini qo\'shing — mijozlar shunga qarab tanlaydi'**
  String get ustaPanelPortfolioEmpty;

  /// Usta panel section title: the usta's own Studio projects
  ///
  /// In uz, this message translates to:
  /// **'Mening loyihalarim'**
  String get ustaPanelProjects;

  /// Usta panel: button shown when the usta profile was rejected; opens the edit form
  ///
  /// In uz, this message translates to:
  /// **'Tuzatib qayta yuborish'**
  String get ustaPanelRejectedFix;

  /// Snackbar while a portfolio photo uploads (shell + button / usta panel)
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda…'**
  String get portfolioUploading;

  /// Snackbar after a portfolio photo was added
  ///
  /// In uz, this message translates to:
  /// **'Ish portfolioga qo\'shildi'**
  String get portfolioUploaded;

  /// Home, seller mode: one-time dismissible hint after the role-modes update; «tepadagi belgi» is the mode chip at the top
  ///
  /// In uz, this message translates to:
  /// **'Endi sizda sotuvchi menyusi. Xaridor rejimiga Profil\'dan yoki tepadagi belgidan o\'tishingiz mumkin'**
  String get appModeHintSeller;

  /// Home, usta mode: one-time dismissible hint; «tepadagi belgi» is the mode chip at the top
  ///
  /// In uz, this message translates to:
  /// **'Endi sizda usta menyusi. Xaridor rejimiga Profil\'dan yoki tepadagi belgidan o\'tishingiz mumkin'**
  String get appModeHintUsta;

  /// Home mode chip and mode sheet: the buyer mode (ordinary app)
  ///
  /// In uz, this message translates to:
  /// **'Xaridor'**
  String get appModeBuyer;

  /// Home mode chip and mode sheet: the seller mode (shop owner menu)
  ///
  /// In uz, this message translates to:
  /// **'Sotuvchi'**
  String get appModeSeller;

  /// Home mode chip and mode sheet: the usta mode (master panel)
  ///
  /// In uz, this message translates to:
  /// **'Usta'**
  String get appModeUsta;

  /// Title of the bottom sheet opened from the Home mode chip
  ///
  /// In uz, this message translates to:
  /// **'Rejimni tanlang'**
  String get appModeSheetTitle;

  /// Screen-reader label / tooltip of the Home mode chip
  ///
  /// In uz, this message translates to:
  /// **'Rejimni almashtirish'**
  String get appModeSwitcherTooltip;

  /// Scan review, under a window shaped like a TV that was left out of the plan (shown greyed and struck through).
  ///
  /// In uz, this message translates to:
  /// **'Televizorga o\'xshaydi, qo\'shilmadi'**
  String get scanReviewScreenSetAside;

  /// Scan review, note above the doors/windows list: the scanner takes TVs for windows, so windows shaped like a TV start out of the plan; the button «Bu deraza» (scanReviewKeepWindow) puts one back.
  ///
  /// In uz, this message translates to:
  /// **'Televizorga o\'xshash {count} ta deraza rejaga qo\'shilmadi. Haqiqiy deraza bo\'lsa, «Bu deraza» ni bosing.'**
  String scanReviewScreensNote(int count);

  /// Scan review, button on a window left out because it looks like a TV: keep it, it is a real window.
  ///
  /// In uz, this message translates to:
  /// **'Bu deraza'**
  String get scanReviewKeepWindow;

  /// Scan review, the first ceiling-height choice: the height the scanner measured, e.g. «Skan: 4.41 m».
  ///
  /// In uz, this message translates to:
  /// **'Skan: {value}'**
  String scanReviewCeilingScanned(String value);

  /// Scan review, the scanned room's floor area at the top of the plan card, e.g. «60.5 m²».
  ///
  /// In uz, this message translates to:
  /// **'{area} m²'**
  String scanReviewArea(String area);

  /// Seller add-furniture form: furniture type tile (kitchen furniture). Code oshxona.
  ///
  /// In uz, this message translates to:
  /// **'Oshxona mebeli'**
  String get furnitureTypeOshxona;

  /// Seller add-furniture form: furniture type tile (bedroom furniture, beds). Code karavot.
  ///
  /// In uz, this message translates to:
  /// **'Yotoqxona mebeli'**
  String get furnitureTypeKaravot;

  /// Seller add-furniture form: furniture type tile (sofas, armchairs). Code divan.
  ///
  /// In uz, this message translates to:
  /// **'Divan / kreslo'**
  String get furnitureTypeDivan;

  /// Seller add-furniture form: furniture type tile (tables). Code stol.
  ///
  /// In uz, this message translates to:
  /// **'Stol'**
  String get furnitureTypeStol;

  /// Seller add-furniture form: furniture type tile (chairs). Code stul.
  ///
  /// In uz, this message translates to:
  /// **'Stul'**
  String get furnitureTypeStul;

  /// Seller add-furniture form: furniture type tile (wardrobes, shelves, dressers). Code shkaf.
  ///
  /// In uz, this message translates to:
  /// **'Shkaf / javon'**
  String get furnitureTypeShkaf;

  /// Seller add-furniture form: furniture type tile (children's furniture). Code bolalar.
  ///
  /// In uz, this message translates to:
  /// **'Bolalar mebeli'**
  String get furnitureTypeBolalar;

  /// Seller add-furniture form: furniture type tile (office furniture). Code ofis.
  ///
  /// In uz, this message translates to:
  /// **'Ofis mebeli'**
  String get furnitureTypeOfis;

  /// Seller add-furniture form: furniture type tile (bathroom furniture). Code hammom.
  ///
  /// In uz, this message translates to:
  /// **'Hammom mebeli'**
  String get furnitureTypeHammom;

  /// Seller add-furniture form: furniture type tile for chandeliers and lamps; names chandeliers so a seller finds them. Code lampa; the form places it on the ceiling unless the name says floor/table lamp or sconce.
  ///
  /// In uz, this message translates to:
  /// **'Lyustra va chiroqlar'**
  String get furnitureTypeLampa;

  /// Seller add-furniture form: furniture type tile (anything else). Code boshqa.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get furnitureTypeBoshqa;

  /// Seller add-furniture form: heading above the furniture type grid.
  ///
  /// In uz, this message translates to:
  /// **'Turi'**
  String get addProductType;

  /// Seller add-furniture form: error when submitting without picking a furniture type.
  ///
  /// In uz, this message translates to:
  /// **'Model turini tanlang'**
  String get addProductNeedType;

  /// Seller tile form: app bar title when adding.
  ///
  /// In uz, this message translates to:
  /// **'Kafel qo\'shish'**
  String get finishAddTileTitle;

  /// Seller parquet/laminate form: app bar title when adding.
  ///
  /// In uz, this message translates to:
  /// **'Parket / laminat qo\'shish'**
  String get finishAddBoardTitle;

  /// Seller tile or parquet form: app bar title when editing.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotni tahrirlash'**
  String get finishEditTitle;

  /// Seller tile or parquet form: hint above the photo.
  ///
  /// In uz, this message translates to:
  /// **'Yuzasini yaqindan, tekis yorug\'likda suratga oling'**
  String get finishPhotoHint;

  /// Seller tile or parquet form: error when submitting without a photo.
  ///
  /// In uz, this message translates to:
  /// **'Rasm qo\'shing'**
  String get finishNeedPhoto;

  /// Seller tile form: label above the glossy/matte choice.
  ///
  /// In uz, this message translates to:
  /// **'Yuzasi'**
  String get finishFinish;

  /// Seller tile form and product list: glossy tile.
  ///
  /// In uz, this message translates to:
  /// **'Glyanets'**
  String get finishGlossy;

  /// Seller tile form and product list: matte tile.
  ///
  /// In uz, this message translates to:
  /// **'Mat'**
  String get finishMatte;

  /// Seller tile form: error when glossy/matte is not chosen.
  ///
  /// In uz, this message translates to:
  /// **'Yuzasini tanlang'**
  String get finishNeedFinish;

  /// Seller tile form: label above the tile size chips.
  ///
  /// In uz, this message translates to:
  /// **'O\'lchami'**
  String get finishSize;

  /// Seller tile form: size chip that opens two centimetre fields.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get finishSizeOther;

  /// Seller tile form: custom tile width field.
  ///
  /// In uz, this message translates to:
  /// **'Eni, sm'**
  String get finishSizeW;

  /// Seller tile form: custom tile length field.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'yi, sm'**
  String get finishSizeH;

  /// Seller tile form: error when no size is chosen.
  ///
  /// In uz, this message translates to:
  /// **'O\'lchamini tanlang'**
  String get finishNeedSize;

  /// Seller tile form: error under a custom size field out of range.
  ///
  /// In uz, this message translates to:
  /// **'5 dan 200 sm gacha'**
  String get finishSizeInvalid;

  /// Seller tile form: label above the floor/wall/both choice.
  ///
  /// In uz, this message translates to:
  /// **'Qayerga'**
  String get finishWhere;

  /// Seller tile form and product list: tile for the floor.
  ///
  /// In uz, this message translates to:
  /// **'Pol'**
  String get finishPol;

  /// Seller tile form and product list: tile for the wall.
  ///
  /// In uz, this message translates to:
  /// **'Devor'**
  String get finishDevor;

  /// Seller tile form and product list: tile for both floor and wall.
  ///
  /// In uz, this message translates to:
  /// **'Ikkalasiga'**
  String get finishBoth;

  /// Seller tile form: error when floor/wall/both is not chosen.
  ///
  /// In uz, this message translates to:
  /// **'Qayerga ekanini tanlang'**
  String get finishNeedWhere;

  /// Seller tile or parquet form: price per square metre field.
  ///
  /// In uz, this message translates to:
  /// **'Narxi, so\'m/m²'**
  String get finishPrice;

  /// Seller tile or parquet form: error when the price is empty.
  ///
  /// In uz, this message translates to:
  /// **'Narxini kiriting'**
  String get finishNeedPrice;

  /// Seller tile or parquet form: error when the price is out of range.
  ///
  /// In uz, this message translates to:
  /// **'1 000 dan 20 000 000 so\'mgacha'**
  String get finishPriceInvalid;

  /// Seller parquet form: label above the parquet/laminate choice.
  ///
  /// In uz, this message translates to:
  /// **'Turi'**
  String get finishBoardType;

  /// Seller parquet form and product list: parquet.
  ///
  /// In uz, this message translates to:
  /// **'Parket'**
  String get finishParket;

  /// Seller parquet form and product list: laminate.
  ///
  /// In uz, this message translates to:
  /// **'Laminat'**
  String get finishLaminat;

  /// Seller parquet form: error when parquet/laminate is not chosen.
  ///
  /// In uz, this message translates to:
  /// **'Turini tanlang'**
  String get finishNeedBoardType;

  /// Seller parquet form: optional thickness field.
  ///
  /// In uz, this message translates to:
  /// **'Qalinligi, mm (ixtiyoriy)'**
  String get finishThickness;

  /// Seller parquet form: error when the thickness is out of range.
  ///
  /// In uz, this message translates to:
  /// **'2 dan 30 mm gacha'**
  String get finishThicknessInvalid;

  /// Seller forms: the photo picker could not open.
  ///
  /// In uz, this message translates to:
  /// **'Rasmni ochib bo\'lmadi. Yana bir bor bosing.'**
  String get photoPickFailed;

  /// Seller parquet form: label of the optional floor size the board photo shows.
  ///
  /// In uz, this message translates to:
  /// **'Rasmdagi pol o\'lchami (ixtiyoriy)'**
  String get finishFaceSize;

  /// Seller parquet form: helper under the face size fields.
  ///
  /// In uz, this message translates to:
  /// **'Rasm polning qancha joyini ko\'rsatadi, mm. Studiya rasmni shu o\'lchamda yotqizadi.'**
  String get finishFaceHint;

  /// Seller parquet form: face width field.
  ///
  /// In uz, this message translates to:
  /// **'Eni, mm'**
  String get finishFaceW;

  /// Seller parquet form: face length field.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'yi, mm'**
  String get finishFaceH;

  /// Seller parquet form: error when only one face side is given or it is out of 50–5000 mm.
  ///
  /// In uz, this message translates to:
  /// **'Eni va bo\'yi birga, 50–5000 mm'**
  String get finishFaceInvalid;

  /// Snackbar after a tile or parquet is added or sent back to review.
  ///
  /// In uz, this message translates to:
  /// **'Tekshiruvga yuborildi'**
  String get finishSentForReview;

  /// Snackbar after a tile or parquet edit that needs no review.
  ///
  /// In uz, this message translates to:
  /// **'Saqlandi'**
  String get finishUpdated;

  /// Seller tile or parquet form: note on an approved product whose photo is locked.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlangan mahsulot rasmini almashtirib bo\'lmaydi — yangisini qo\'shing.'**
  String get finishPhotoLocked;

  /// Seller tile or parquet form: note on a rejected product.
  ///
  /// In uz, this message translates to:
  /// **'Rad etilgan. Saqlasangiz, qayta tekshiruvga yuboriladi.'**
  String get finishRejectedResubmit;

  /// Seller tile or parquet form: title of the dialog before an approved product's price or property changes.
  ///
  /// In uz, this message translates to:
  /// **'Qayta tekshiruv'**
  String get finishRecheckTitle;

  /// Seller tile or parquet form: dialog body before an approved product's price or property changes.
  ///
  /// In uz, this message translates to:
  /// **'Narx yoki xususiyat o\'zgarsa, mahsulot qayta tekshiruvga tushadi'**
  String get finishRecheckBody;

  /// Seller tile or parquet form: confirm button in the review-again dialog.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get finishRecheckConfirm;

  /// Seller tile or parquet form: generic save failure.
  ///
  /// In uz, this message translates to:
  /// **'Saqlab bo\'lmadi. Qayta urinib ko\'ring.'**
  String get finishFailed;

  /// Add-product sheet: tile card title.
  ///
  /// In uz, this message translates to:
  /// **'Kafel'**
  String get addTypeTile;

  /// Add-product sheet: tile card hint.
  ///
  /// In uz, this message translates to:
  /// **'Glyanets yoki mat, o\'lcham, m² narx'**
  String get addTypeTileHint;

  /// Add-product sheet: parquet/laminate card title.
  ///
  /// In uz, this message translates to:
  /// **'Parket / laminat'**
  String get addTypeBoard;

  /// Add-product sheet: parquet/laminate card hint.
  ///
  /// In uz, this message translates to:
  /// **'Parket yoki laminat, m² narx'**
  String get addTypeBoardHint;

  /// Seller «My products»: third tab with the shop's tiles, parquet and laminate.
  ///
  /// In uz, this message translates to:
  /// **'Kafel, parket, bo\'yoq'**
  String get shopTabFinishes;

  /// Seller «My products», tile/parquet tab: empty list.
  ///
  /// In uz, this message translates to:
  /// **'Hali kafel, parket yoki bo\'yoq yo\'q'**
  String get shopFinishesEmpty;

  /// Seller product list: a tile's size in centimetres.
  ///
  /// In uz, this message translates to:
  /// **'{w}×{h} sm'**
  String shopFinishSize(String w, String h);

  /// Seller product list: a board's thickness.
  ///
  /// In uz, this message translates to:
  /// **'{mm} mm'**
  String shopFinishThickness(String mm);

  /// Seller product list: confirm before deleting a tile or parquet.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotni o\'chirasizmi?'**
  String get shopFinishDeleteTitle;

  /// Seller «My products», tile/parquet tab: the add button (opens a choice of tile or parquet/laminate).
  ///
  /// In uz, this message translates to:
  /// **'Kafel, parket, bo\'yoq'**
  String get shopFinishAdd;

  /// Add-product sheet: wall paint card title (2026-12-14).
  ///
  /// In uz, this message translates to:
  /// **'Bo\'yoq'**
  String get addTypePaint;

  /// Add-product sheet: wall paint card hint.
  ///
  /// In uz, this message translates to:
  /// **'Devor bo\'yog\'i: rang, banka, narx'**
  String get addTypePaintHint;

  /// Paint form title when adding.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'yoq qo\'shish'**
  String get paintAddTitle;

  /// Paint form title when editing.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'yoqni tahrirlash'**
  String get paintEditTitle;

  /// Paint form: the photo is optional.
  ///
  /// In uz, this message translates to:
  /// **'Banka rasmi — ixtiyoriy'**
  String get paintPhotoHint;

  /// Paint form: colour section label.
  ///
  /// In uz, this message translates to:
  /// **'Rang'**
  String get paintColor;

  /// Paint form: hex colour field label.
  ///
  /// In uz, this message translates to:
  /// **'Rang kodi (#RRGGBB)'**
  String get paintColorHex;

  /// Paint form: no colour picked.
  ///
  /// In uz, this message translates to:
  /// **'Rangini tanlang'**
  String get paintNeedColor;

  /// Paint form: the hex code is malformed.
  ///
  /// In uz, this message translates to:
  /// **'Faqat 0–9 va A–F, #RRGGBB ko\'rinishida, masalan #F5F0E8'**
  String get paintHexInvalid;

  /// Colour code field helper: which characters are allowed.
  ///
  /// In uz, this message translates to:
  /// **'6 belgi: 0–9 va A–F'**
  String get paintHexHint;

  /// Paint form: finish (sheen) label.
  ///
  /// In uz, this message translates to:
  /// **'Yuzasi'**
  String get paintFinish;

  /// Paint finish: satin (semi-matte).
  ///
  /// In uz, this message translates to:
  /// **'Yarim mat'**
  String get paintSatin;

  /// Paint form: can size field label.
  ///
  /// In uz, this message translates to:
  /// **'Banka hajmi'**
  String get paintPack;

  /// Paint form: no can size.
  ///
  /// In uz, this message translates to:
  /// **'Banka hajmini kiriting'**
  String get paintNeedPack;

  /// Paint form: can size out of bounds.
  ///
  /// In uz, this message translates to:
  /// **'0.1 dan 100 gacha bo\'lsin'**
  String get paintPackInvalid;

  /// Paint can unit: litre.
  ///
  /// In uz, this message translates to:
  /// **'litr'**
  String get paintLitre;

  /// Paint can unit: kilogram.
  ///
  /// In uz, this message translates to:
  /// **'kg'**
  String get paintKg;

  /// Paint form: price per can field label.
  ///
  /// In uz, this message translates to:
  /// **'Bir banka narxi, so\'m'**
  String get paintPrice;

  /// Paint form: brand field label.
  ///
  /// In uz, this message translates to:
  /// **'Brend (ixtiyoriy)'**
  String get paintBrand;

  /// Paint form: coverage per litre, one coat, optional.
  ///
  /// In uz, this message translates to:
  /// **'1 litr necha m² bo\'yaydi (ixtiyoriy)'**
  String get paintCoverageLitre;

  /// Paint form: coverage per kg, one coat, required for kg cans.
  ///
  /// In uz, this message translates to:
  /// **'1 kg necha m² bo\'yaydi'**
  String get paintCoverageKg;

  /// Paint form: coverage helper text.
  ///
  /// In uz, this message translates to:
  /// **'Banka yorlig\'ida yozilgan, bir qatlam uchun. Smeta shu bilan hisoblanadi'**
  String get paintCoverageHint;

  /// Paint form: a kg can needs its coverage.
  ///
  /// In uz, this message translates to:
  /// **'Kg bankada 1 kg necha m² bo\'yashini kiriting'**
  String get paintNeedCoverage;

  /// Paint form: coverage out of bounds.
  ///
  /// In uz, this message translates to:
  /// **'1 dan 30 m² gacha bo\'lsin'**
  String get paintCoverageInvalid;

  /// Add-product sheet: door card title.
  ///
  /// In uz, this message translates to:
  /// **'Eshik'**
  String get addTypeDoor;

  /// Add-product sheet: door card hint.
  ///
  /// In uz, this message translates to:
  /// **'Rasm, o\'lcham, turi, narx'**
  String get addTypeDoorHint;

  /// Add-product sheet: window card title.
  ///
  /// In uz, this message translates to:
  /// **'Deraza'**
  String get addTypeWindow;

  /// Add-product sheet: window card hint.
  ///
  /// In uz, this message translates to:
  /// **'Rasm, o\'lcham, rom, narx'**
  String get addTypeWindowHint;

  /// Door form title (new).
  ///
  /// In uz, this message translates to:
  /// **'Eshik qo\'shish'**
  String get openingDoorAddTitle;

  /// Door form title (edit).
  ///
  /// In uz, this message translates to:
  /// **'Eshikni tahrirlash'**
  String get openingDoorEditTitle;

  /// Window form title (new).
  ///
  /// In uz, this message translates to:
  /// **'Deraza qo\'shish'**
  String get openingWindowAddTitle;

  /// Window form title (edit).
  ///
  /// In uz, this message translates to:
  /// **'Derazani tahrirlash'**
  String get openingWindowEditTitle;

  /// Door form: photo hint.
  ///
  /// In uz, this message translates to:
  /// **'Eshikni old tomondan, to\'liq ko\'rinadigan qilib suratga oling: Studio shu rasmni eshik tabaqasiga qo\'yadi'**
  String get openingDoorPhotoHint;

  /// Window form: photo hint.
  ///
  /// In uz, this message translates to:
  /// **'Derazani old tomondan, to\'liq ko\'rinadigan qilib suratga oling: Studio shu rasmni derazaga qo\'yadi'**
  String get openingWindowPhotoHint;

  /// Door/window form: size helper.
  ///
  /// In uz, this message translates to:
  /// **'Studio buni shu o\'lchamga (±10 sm) yaqin teshiklarga taklif qiladi'**
  String get openingSizeHint;

  /// Door/window form: width field.
  ///
  /// In uz, this message translates to:
  /// **'Eni, mm'**
  String get openingWidth;

  /// Door/window form: height field.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'yi, mm'**
  String get openingHeight;

  /// Door/window form: width missing.
  ///
  /// In uz, this message translates to:
  /// **'Enini kiriting'**
  String get openingNeedWidth;

  /// Door/window form: height missing.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'yini kiriting'**
  String get openingNeedHeight;

  /// Door/window form: size out of bounds.
  ///
  /// In uz, this message translates to:
  /// **'{min} dan {max} mm gacha bo\'lsin'**
  String openingSizeInvalid(int min, int max);

  /// Door form: door kind label.
  ///
  /// In uz, this message translates to:
  /// **'Ochilishi'**
  String get openingDoorKind;

  /// Door kind: one hinged leaf.
  ///
  /// In uz, this message translates to:
  /// **'Bir tabaqali'**
  String get doorKindHinged;

  /// Door kind: two hinged leaves.
  ///
  /// In uz, this message translates to:
  /// **'Ikki tabaqali'**
  String get doorKindDoubleHinged;

  /// Door kind: one sliding panel.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'chma'**
  String get doorKindSliding;

  /// Door kind: two sliding panels.
  ///
  /// In uz, this message translates to:
  /// **'Ikki tabaqali ko\'chma'**
  String get doorKindDoubleSliding;

  /// Door form: kind missing.
  ///
  /// In uz, this message translates to:
  /// **'Ochilishini tanlang'**
  String get openingNeedDoorKind;

  /// Door form: interior/entrance label.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi eshik'**
  String get openingDoorUse;

  /// Door use: interior.
  ///
  /// In uz, this message translates to:
  /// **'Ichki'**
  String get doorUseInterior;

  /// Door use: entrance.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get doorUseEntrance;

  /// Door form: use missing.
  ///
  /// In uz, this message translates to:
  /// **'Ichki yoki kirish eshik ekanini tanlang'**
  String get openingNeedDoorUse;

  /// Window form: scheme label.
  ///
  /// In uz, this message translates to:
  /// **'Ochilish sxemasi'**
  String get openingWindowScheme;

  /// Window scheme: fixed.
  ///
  /// In uz, this message translates to:
  /// **'Ochilmaydigan'**
  String get windowSchemeFixed;

  /// Window scheme: casement.
  ///
  /// In uz, this message translates to:
  /// **'Ochiladigan'**
  String get windowSchemeCasement;

  /// Window scheme: tilt and turn.
  ///
  /// In uz, this message translates to:
  /// **'Burilib-qayriladigan'**
  String get windowSchemeTiltTurn;

  /// Window scheme: sliding.
  ///
  /// In uz, this message translates to:
  /// **'Surma'**
  String get windowSchemeSliding;

  /// Window form: scheme missing.
  ///
  /// In uz, this message translates to:
  /// **'Ochilish sxemasini tanlang'**
  String get openingNeedScheme;

  /// Window form: frame material label.
  ///
  /// In uz, this message translates to:
  /// **'Rom'**
  String get openingFrame;

  /// Window frame: PVC.
  ///
  /// In uz, this message translates to:
  /// **'PVX'**
  String get frameMaterialPvc;

  /// Window frame: aluminium.
  ///
  /// In uz, this message translates to:
  /// **'Alyuminiy'**
  String get frameMaterialAluminum;

  /// Window frame: wood.
  ///
  /// In uz, this message translates to:
  /// **'Yog\'och'**
  String get frameMaterialWood;

  /// Window form: frame missing.
  ///
  /// In uz, this message translates to:
  /// **'Romini tanlang'**
  String get openingNeedFrame;

  /// Window form: panes label.
  ///
  /// In uz, this message translates to:
  /// **'Oyna qavati'**
  String get openingGlazing;

  /// Window form: panes chip.
  ///
  /// In uz, this message translates to:
  /// **'{n} qavat'**
  String openingGlazingN(int n);

  /// Window form: panes missing.
  ///
  /// In uz, this message translates to:
  /// **'Oyna qavatini tanlang'**
  String get openingNeedGlazing;

  /// Door/window form: colour label.
  ///
  /// In uz, this message translates to:
  /// **'Rang (ixtiyoriy)'**
  String get openingColor;

  /// Door/window form: price field.
  ///
  /// In uz, this message translates to:
  /// **'Bir dona narxi, so\'m'**
  String get openingPrice;

  /// «Nima qo'shasiz?» card: ceiling materials.
  ///
  /// In uz, this message translates to:
  /// **'Shift'**
  String get addTypeCeiling;

  /// Ceiling card hint.
  ///
  /// In uz, this message translates to:
  /// **'Plyonka, gipsokarton, profil, lenta, galtel'**
  String get addTypeCeilingHint;

  /// Second sheet after the Shift card.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi shift materiali?'**
  String get ceilingTypeTitle;

  /// Ceiling kind: stretch film.
  ///
  /// In uz, this message translates to:
  /// **'Natyajnoy plyonka'**
  String get ceilingFilm;

  /// Stretch film card hint.
  ///
  /// In uz, this message translates to:
  /// **'m² narxi, yuza, rang'**
  String get ceilingFilmHint;

  /// Ceiling kind: gypsum board.
  ///
  /// In uz, this message translates to:
  /// **'Gipsokarton'**
  String get ceilingBoard;

  /// Gypsum board card hint.
  ///
  /// In uz, this message translates to:
  /// **'List o\'lchami, list narxi'**
  String get ceilingBoardHint;

  /// Ceiling kind: frame profile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get ceilingProfile;

  /// Profile card hint.
  ///
  /// In uz, this message translates to:
  /// **'Uzunligi, dona narxi'**
  String get ceilingProfileHint;

  /// Ceiling kind: LED strip.
  ///
  /// In uz, this message translates to:
  /// **'LED lenta'**
  String get ceilingStrip;

  /// LED strip card hint.
  ///
  /// In uz, this message translates to:
  /// **'O\'ram uzunligi, narxi'**
  String get ceilingStripHint;

  /// Ceiling kind: cornice.
  ///
  /// In uz, this message translates to:
  /// **'Galtel'**
  String get ceilingCornice;

  /// Cornice card hint.
  ///
  /// In uz, this message translates to:
  /// **'Polosa uzunligi, rang, narx'**
  String get ceilingCorniceHint;

  /// Film form: matte or glossy.
  ///
  /// In uz, this message translates to:
  /// **'Yuzasi'**
  String get ceilingFinish;

  /// Film finish chip.
  ///
  /// In uz, this message translates to:
  /// **'Mat'**
  String get ceilingFilmMatte;

  /// Film finish chip.
  ///
  /// In uz, this message translates to:
  /// **'Yaltiroq'**
  String get ceilingFilmGlossy;

  /// Film form error.
  ///
  /// In uz, this message translates to:
  /// **'Yuzasini tanlang'**
  String get ceilingNeedFinish;

  /// Film form: colour.
  ///
  /// In uz, this message translates to:
  /// **'Rangi'**
  String get ceilingColor;

  /// Cornice form: colour.
  ///
  /// In uz, this message translates to:
  /// **'Rangi (ixtiyoriy)'**
  String get ceilingColorOptional;

  /// Film form error.
  ///
  /// In uz, this message translates to:
  /// **'Rangini tanlang'**
  String get ceilingNeedColor;

  /// Board form: size hint.
  ///
  /// In uz, this message translates to:
  /// **'Bitta list o\'lchami, mm. Odatda 1200×2500.'**
  String get ceilingSheetHint;

  /// Board form: thickness.
  ///
  /// In uz, this message translates to:
  /// **'Qalinligi, mm (ixtiyoriy)'**
  String get ceilingThickness;

  /// Board form: thickness out of bounds.
  ///
  /// In uz, this message translates to:
  /// **'6 dan 25 mm gacha bo\'lsin'**
  String get ceilingThicknessInvalid;

  /// Profile/strip/cornice form: length of one piece.
  ///
  /// In uz, this message translates to:
  /// **'Uzunligi, m'**
  String get ceilingLength;

  /// Length hint.
  ///
  /// In uz, this message translates to:
  /// **'Bitta dona (o\'ram, polosa) uzunligi. Metrlab sotsangiz 1 yozing.'**
  String get ceilingLengthHint;

  /// Length error.
  ///
  /// In uz, this message translates to:
  /// **'Uzunligini kiriting'**
  String get ceilingNeedLength;

  /// Film price label.
  ///
  /// In uz, this message translates to:
  /// **'Narxi, so\'m/m²'**
  String get ceilingPricePerM2;

  /// Board price label.
  ///
  /// In uz, this message translates to:
  /// **'Narxi, so\'m/list'**
  String get ceilingPricePerSheet;

  /// Profile/strip/cornice price label.
  ///
  /// In uz, this message translates to:
  /// **'Narxi, so\'m/dona'**
  String get ceilingPricePerPiece;

  /// Ceiling form photo hint.
  ///
  /// In uz, this message translates to:
  /// **'Rasm ixtiyoriy: Studioda nomi, narxi va rangi ko\'rinadi.'**
  String get ceilingPhotoHint;

  /// Ceiling form title (new).
  ///
  /// In uz, this message translates to:
  /// **'{kind} qo\'shish'**
  String ceilingAddTitle(String kind);

  /// Ceiling form title (edit).
  ///
  /// In uz, this message translates to:
  /// **'{kind}ni tahrirlash'**
  String ceilingEditTitle(String kind);

  /// Length out of bounds.
  ///
  /// In uz, this message translates to:
  /// **'{min} dan {max} m gacha bo\'lsin'**
  String ceilingLengthInvalid(String min, String max);

  /// Seller «what are you adding» sheet: card for sockets, switches, cable, panels and light fixtures.
  ///
  /// In uz, this message translates to:
  /// **'Elektr'**
  String get addTypeElectrical;

  /// Electrical card hint.
  ///
  /// In uz, this message translates to:
  /// **'Rozetka, kalit, kabel, shchit, chiroq'**
  String get addTypeElectricalHint;

  /// Second sheet after «Elektr»: which kind.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi elektr mahsuloti?'**
  String get elecTypeTitle;

  /// Socket kind name.
  ///
  /// In uz, this message translates to:
  /// **'Rozetka'**
  String get elecSocket;

  /// Socket card hint.
  ///
  /// In uz, this message translates to:
  /// **'Turi, rangi, narxi'**
  String get elecSocketHint;

  /// Switch kind name.
  ///
  /// In uz, this message translates to:
  /// **'Kalit (vyklyuchatel)'**
  String get elecSwitch;

  /// Switch card hint.
  ///
  /// In uz, this message translates to:
  /// **'1 yoki 2 tugmali, narxi'**
  String get elecSwitchHint;

  /// Cable kind name.
  ///
  /// In uz, this message translates to:
  /// **'Kabel'**
  String get elecCable;

  /// Cable card hint.
  ///
  /// In uz, this message translates to:
  /// **'Kesimi, 1 metr narxi'**
  String get elecCableHint;

  /// Panel kind name.
  ///
  /// In uz, this message translates to:
  /// **'Elektr shchiti'**
  String get elecPanel;

  /// Panel card hint.
  ///
  /// In uz, this message translates to:
  /// **'Modullar soni, narxi'**
  String get elecPanelHint;

  /// Light fixture kind name (the Studio's light layer types, not 3D lamp models).
  ///
  /// In uz, this message translates to:
  /// **'Chiroq'**
  String get elecLight;

  /// Light card hint.
  ///
  /// In uz, this message translates to:
  /// **'Studiodagi chiroq turi, narxi'**
  String get elecLightHint;

  /// Electrical form: which variant (single/double socket, 1/2-key switch).
  ///
  /// In uz, this message translates to:
  /// **'Turi'**
  String get elecVariant;

  /// Electrical form: no variant chosen.
  ///
  /// In uz, this message translates to:
  /// **'Turini tanlang'**
  String get elecNeedVariant;

  /// Socket variant: single (smeta rozetka).
  ///
  /// In uz, this message translates to:
  /// **'Bitta'**
  String get elecSocketSingle;

  /// Socket variant: double (smeta rozetka_2).
  ///
  /// In uz, this message translates to:
  /// **'Ikkitalik (qo\'sh)'**
  String get elecSocketDouble;

  /// Socket variant: TV/internet (smeta rozetka_media).
  ///
  /// In uz, this message translates to:
  /// **'Media (TV, internet)'**
  String get elecSocketMedia;

  /// Socket variant: cooker power socket (smeta rozetka_kuch).
  ///
  /// In uz, this message translates to:
  /// **'Plita uchun (32 A)'**
  String get elecSocketPower;

  /// Socket variant: IP44 (smeta rozetka_ip44).
  ///
  /// In uz, this message translates to:
  /// **'Namga chidamli (IP44)'**
  String get elecSocketIp44;

  /// Switch variant (smeta vyklyuchatel).
  ///
  /// In uz, this message translates to:
  /// **'1 tugmali'**
  String get elecSwitchOne;

  /// Switch variant (smeta vyklyuchatel_2).
  ///
  /// In uz, this message translates to:
  /// **'2 tugmali'**
  String get elecSwitchTwo;

  /// Cable form: core cross-section chips.
  ///
  /// In uz, this message translates to:
  /// **'Kesimi (3 tomirli kabel)'**
  String get elecCableSection;

  /// Cable form: none chosen.
  ///
  /// In uz, this message translates to:
  /// **'Kesimini tanlang'**
  String get elecNeedSection;

  /// Cable form: which estimate line each section prices.
  ///
  /// In uz, this message translates to:
  /// **'3×6 mm² plita liniyasiga, qolganlari xonadagi oddiy simlarga hisoblanadi.'**
  String get elecCableSectionHint;

  /// Panel form: module count field.
  ///
  /// In uz, this message translates to:
  /// **'Modullar soni'**
  String get elecPanelModules;

  /// Panel form: empty.
  ///
  /// In uz, this message translates to:
  /// **'Modullar sonini kiriting'**
  String get elecNeedModules;

  /// Panel form: out of bounds.
  ///
  /// In uz, this message translates to:
  /// **'2 dan 72 gacha bo\'lsin'**
  String get elecModulesInvalid;

  /// Light form: which of the Studio's 13 light types.
  ///
  /// In uz, this message translates to:
  /// **'Chiroq turi'**
  String get elecLightType;

  /// Light form: hint under the type chips.
  ///
  /// In uz, this message translates to:
  /// **'Studioda shu turdagi chiroq qo\'yilganda xaridor sizning chirog\'ingizni tanlay oladi.'**
  String get elecLightTypeHint;

  /// Cable form: price label.
  ///
  /// In uz, this message translates to:
  /// **'Narxi, so\'m/metr'**
  String get elecPricePerMetre;

  /// Electrical form: photo hint.
  ///
  /// In uz, this message translates to:
  /// **'Rasm ixtiyoriy: Studioda nomi, narxi va do\'koningiz ko\'rinadi.'**
  String get elecPhotoHint;

  /// Product list: a panel's module count.
  ///
  /// In uz, this message translates to:
  /// **'{n} modul'**
  String elecModulesN(int n);

  /// Studio light type pendant.
  ///
  /// In uz, this message translates to:
  /// **'Osma chiroq'**
  String get lightPendant;

  /// Studio light type chandelier.
  ///
  /// In uz, this message translates to:
  /// **'Qandil'**
  String get lightChandelier;

  /// Studio light type ceiling.
  ///
  /// In uz, this message translates to:
  /// **'Shift chirog\'i'**
  String get lightCeiling;

  /// Studio light type downlight.
  ///
  /// In uz, this message translates to:
  /// **'Downlight'**
  String get lightDownlight;

  /// Studio light type spotlight.
  ///
  /// In uz, this message translates to:
  /// **'Spot chiroq'**
  String get lightSpotlight;

  /// Studio light type ies.
  ///
  /// In uz, this message translates to:
  /// **'IES spot'**
  String get lightIes;

  /// Studio light type led_panel.
  ///
  /// In uz, this message translates to:
  /// **'LED panel'**
  String get lightLedPanel;

  /// Studio light type led_linear.
  ///
  /// In uz, this message translates to:
  /// **'LED chiziqli'**
  String get lightLedLinear;

  /// Studio light type track.
  ///
  /// In uz, this message translates to:
  /// **'Trek (shina)'**
  String get lightTrack;

  /// Studio light type led_track.
  ///
  /// In uz, this message translates to:
  /// **'LED trek chirog\'i'**
  String get lightLedTrack;

  /// Studio light type bra.
  ///
  /// In uz, this message translates to:
  /// **'Bra'**
  String get lightBra;

  /// Studio light type bath.
  ///
  /// In uz, this message translates to:
  /// **'Vanna chirog\'i'**
  String get lightBath;

  /// Studio light type floor_lamp.
  ///
  /// In uz, this message translates to:
  /// **'Torsher'**
  String get lightFloorLamp;

  /// Product type card: plumbing parts (mixers, traps, rails, heaters...).
  ///
  /// In uz, this message translates to:
  /// **'Santexnika'**
  String get addTypePlumbing;

  /// Hint under the plumbing card.
  ///
  /// In uz, this message translates to:
  /// **'Smesitel, sifon, boyler, sochiq quritgich'**
  String get addTypePlumbingHint;

  /// Second sheet title: which plumbing part the shop adds.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi santexnika qismi?'**
  String get plumbTypeTitle;

  /// Plumbing kind: mixer tap.
  ///
  /// In uz, this message translates to:
  /// **'Smesitel'**
  String get plumbMixer;

  /// Hint under the mixer card.
  ///
  /// In uz, this message translates to:
  /// **'Rakovina, oshxona, vanna, dush, bide'**
  String get plumbMixerHint;

  /// Plumbing kind: traps, floor drain, toilet connector.
  ///
  /// In uz, this message translates to:
  /// **'Sifon va trap'**
  String get plumbTrap;

  /// Hint under the trap card.
  ///
  /// In uz, this message translates to:
  /// **'Sifon, pol trapi, unitaz gofrasi'**
  String get plumbTrapHint;

  /// Plumbing kind: heated towel rail.
  ///
  /// In uz, this message translates to:
  /// **'Sochiq quritgich'**
  String get plumbRail;

  /// Hint under the towel rail card.
  ///
  /// In uz, this message translates to:
  /// **'Suvli yoki elektr, o\'lchami bilan'**
  String get plumbRailHint;

  /// Plumbing kind: water heater.
  ///
  /// In uz, this message translates to:
  /// **'Boyler'**
  String get plumbHeater;

  /// Hint under the water heater card.
  ///
  /// In uz, this message translates to:
  /// **'Suv isitgich, hajmi litrda'**
  String get plumbHeaterHint;

  /// Plumbing kind: frame for a wall-hung toilet.
  ///
  /// In uz, this message translates to:
  /// **'Installyatsiya'**
  String get plumbFrame;

  /// Hint under the WC frame card.
  ///
  /// In uz, this message translates to:
  /// **'Osma unitaz uchun rama'**
  String get plumbFrameHint;

  /// Plumbing kind: taps, hoses, collector, inlet parts.
  ///
  /// In uz, this message translates to:
  /// **'Kran va boshqa qismlar'**
  String get plumbPart;

  /// Hint under the other parts card.
  ///
  /// In uz, this message translates to:
  /// **'Kran, shlang, kollektor, hisoblagich, filtr'**
  String get plumbPartHint;

  /// Plumbing form: label over the variant chips.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi biri uchun'**
  String get plumbVariant;

  /// Plumbing form: hint under the variant chips.
  ///
  /// In uz, this message translates to:
  /// **'Smetada aynan shu qator narxini beradi'**
  String get plumbVariantHint;

  /// Mixer variant: basin.
  ///
  /// In uz, this message translates to:
  /// **'Rakovina'**
  String get plumbMixerBasin;

  /// Mixer variant: kitchen sink.
  ///
  /// In uz, this message translates to:
  /// **'Oshxona (moyka)'**
  String get plumbMixerKitchen;

  /// Mixer variant: bath with shower.
  ///
  /// In uz, this message translates to:
  /// **'Vanna va dush'**
  String get plumbMixerBath;

  /// Mixer variant: shower.
  ///
  /// In uz, this message translates to:
  /// **'Dush'**
  String get plumbMixerShower;

  /// Mixer variant: bidet / hygienic shower.
  ///
  /// In uz, this message translates to:
  /// **'Gigiyenik (bide)'**
  String get plumbMixerBidet;

  /// Trap variant.
  ///
  /// In uz, this message translates to:
  /// **'Rakovina sifoni'**
  String get plumbTrapBasin;

  /// Trap variant.
  ///
  /// In uz, this message translates to:
  /// **'Oshxona sifoni'**
  String get plumbTrapKitchen;

  /// Trap variant.
  ///
  /// In uz, this message translates to:
  /// **'Vanna sifoni'**
  String get plumbTrapBath;

  /// Trap variant.
  ///
  /// In uz, this message translates to:
  /// **'Dush poddoni sifoni'**
  String get plumbTrapShower;

  /// Trap variant: floor drain for a tray-less shower.
  ///
  /// In uz, this message translates to:
  /// **'Pol trapi'**
  String get plumbTrapFloor;

  /// Trap variant.
  ///
  /// In uz, this message translates to:
  /// **'Unitaz gofrasi'**
  String get plumbTrapToilet;

  /// Trap variant.
  ///
  /// In uz, this message translates to:
  /// **'Kir yuvish mashinasi sifoni'**
  String get plumbTrapWasher;

  /// Trap variant.
  ///
  /// In uz, this message translates to:
  /// **'Idish yuvish mashinasi sifoni'**
  String get plumbTrapDish;

  /// Towel rail variant: heated by water.
  ///
  /// In uz, this message translates to:
  /// **'Suvli'**
  String get plumbRailWater;

  /// Towel rail variant: electric.
  ///
  /// In uz, this message translates to:
  /// **'Elektr'**
  String get plumbRailElectric;

  /// Part variant.
  ///
  /// In uz, this message translates to:
  /// **'Kir yuvish mashinasi krani'**
  String get plumbPartTapWasher;

  /// Part variant.
  ///
  /// In uz, this message translates to:
  /// **'Idish yuvish mashinasi krani'**
  String get plumbPartTapDish;

  /// Part variant.
  ///
  /// In uz, this message translates to:
  /// **'Ulash shlangi (podvodka)'**
  String get plumbPartHose;

  /// Part variant.
  ///
  /// In uz, this message translates to:
  /// **'Suv kollektori'**
  String get plumbPartCollector;

  /// Part variant.
  ///
  /// In uz, this message translates to:
  /// **'Suv hisoblagichi'**
  String get plumbPartMeter;

  /// Part variant.
  ///
  /// In uz, this message translates to:
  /// **'Dag\'al filtr'**
  String get plumbPartFilter;

  /// Part variant.
  ///
  /// In uz, this message translates to:
  /// **'Bosim reduktori'**
  String get plumbPartReducer;

  /// Part variant.
  ///
  /// In uz, this message translates to:
  /// **'Teskari klapan'**
  String get plumbPartCheckValve;

  /// Towel rail form: label over the size chips.
  ///
  /// In uz, this message translates to:
  /// **'O\'lchami (eni × bo\'yi, mm)'**
  String get plumbRailSize;

  /// Towel rail form: hint under the size chips.
  ///
  /// In uz, this message translates to:
  /// **'Studiodagi sochiq quritgich o\'lchamlari'**
  String get plumbRailSizeHint;

  /// Towel rail form: error when no size picked.
  ///
  /// In uz, this message translates to:
  /// **'O\'lchamni tanlang'**
  String get plumbNeedSize;

  /// Water heater form: tank field label.
  ///
  /// In uz, this message translates to:
  /// **'Hajmi, litr'**
  String get plumbVolume;

  /// Water heater form: error when empty.
  ///
  /// In uz, this message translates to:
  /// **'Hajmini yozing'**
  String get plumbNeedVolume;

  /// Water heater form: error when out of range.
  ///
  /// In uz, this message translates to:
  /// **'10–300 litr bo\'lishi kerak'**
  String get plumbVolumeInvalid;

  /// Plumbing form: hint under the photo.
  ///
  /// In uz, this message translates to:
  /// **'Rasm ixtiyoriy: Studioda nomi, narxi va do\'koningiz ko\'rinadi'**
  String get plumbPhotoHint;

  /// Plumbing colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Xrom'**
  String get plumbColorChrome;

  /// Plumbing colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Qora'**
  String get plumbColorBlack;

  /// Plumbing colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Oltin'**
  String get plumbColorGold;

  /// Plumbing colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Oq'**
  String get plumbColorWhite;

  /// Plumbing colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Bronza'**
  String get plumbColorBronze;

  /// Plumbing colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Grafit'**
  String get plumbColorGraphite;

  /// Shop list: a water heater's tank in litres.
  ///
  /// In uz, this message translates to:
  /// **'{n} l'**
  String plumbVolumeN(int n);

  /// Product type card: skirting board.
  ///
  /// In uz, this message translates to:
  /// **'Plintus'**
  String get addTypePlinth;

  /// Hint under the skirting card.
  ///
  /// In uz, this message translates to:
  /// **'MDF, PVX, yog\'och, alyuminiy'**
  String get addTypePlinthHint;

  /// Product type card: radiator.
  ///
  /// In uz, this message translates to:
  /// **'Radiator'**
  String get addTypeRadiator;

  /// Hint under the radiator card.
  ///
  /// In uz, this message translates to:
  /// **'Alyuminiy, bimetall, po\'lat panel'**
  String get addTypeRadiatorHint;

  /// Plinth/radiator form: the body material chips' label.
  ///
  /// In uz, this message translates to:
  /// **'Materiali'**
  String get prMaterial;

  /// Plinth/radiator form: no material chosen.
  ///
  /// In uz, this message translates to:
  /// **'Materialini tanlang'**
  String get prNeedMaterial;

  /// Plinth material.
  ///
  /// In uz, this message translates to:
  /// **'MDF'**
  String get prBodyMdf;

  /// Plinth material.
  ///
  /// In uz, this message translates to:
  /// **'PVX'**
  String get prBodyPvc;

  /// Plinth material.
  ///
  /// In uz, this message translates to:
  /// **'Yog\'och'**
  String get prBodyWood;

  /// Plinth or radiator material.
  ///
  /// In uz, this message translates to:
  /// **'Alyuminiy'**
  String get prBodyAluminum;

  /// Plinth material.
  ///
  /// In uz, this message translates to:
  /// **'Poliuretan'**
  String get prBodyPolyurethane;

  /// Radiator material.
  ///
  /// In uz, this message translates to:
  /// **'Bimetall'**
  String get prBodyBimetal;

  /// Radiator material: a steel panel radiator.
  ///
  /// In uz, this message translates to:
  /// **'Po\'lat panel'**
  String get prBodySteel;

  /// Plinth/panel form: height field.
  ///
  /// In uz, this message translates to:
  /// **'Balandligi, mm'**
  String get prHeight;

  /// Plinth form: thickness field.
  ///
  /// In uz, this message translates to:
  /// **'Qalinligi, mm'**
  String get prThickness;

  /// Panel radiator form: width field.
  ///
  /// In uz, this message translates to:
  /// **'Eni, mm'**
  String get prWidth;

  /// Plinth form: a piece's length.
  ///
  /// In uz, this message translates to:
  /// **'Bir dona uzunligi, m'**
  String get prLength;

  /// Plinth form: hint under the sizes.
  ///
  /// In uz, this message translates to:
  /// **'Studioda plintus shu o\'lchamda chiziladi. Metrlab sotsangiz uzunlikka 1 yozing.'**
  String get prPlinthHint;

  /// Plinth/panel form: no height.
  ///
  /// In uz, this message translates to:
  /// **'Balandligini yozing'**
  String get prNeedHeight;

  /// Plinth form: no thickness.
  ///
  /// In uz, this message translates to:
  /// **'Qalinligini yozing'**
  String get prNeedThickness;

  /// Panel form: no width.
  ///
  /// In uz, this message translates to:
  /// **'Enini yozing'**
  String get prNeedWidth;

  /// Plinth form: no length.
  ///
  /// In uz, this message translates to:
  /// **'Uzunligini yozing'**
  String get prNeedLength;

  /// Plinth/panel form: a size out of range.
  ///
  /// In uz, this message translates to:
  /// **'{min}–{max} mm bo\'lishi kerak'**
  String prRangeMm(int min, int max);

  /// Plinth form: length out of range.
  ///
  /// In uz, this message translates to:
  /// **'0.5–4 m bo\'lishi kerak'**
  String get prLengthInvalid;

  /// Radiator form: sections field.
  ///
  /// In uz, this message translates to:
  /// **'Seksiyalar soni'**
  String get prSections;

  /// Radiator form: hint under the sections.
  ///
  /// In uz, this message translates to:
  /// **'Bir dona necha seksiyadan iborat. Seksiyalab sotsangiz 1 yozing — smeta seksiya bo\'yicha hisoblanadi.'**
  String get prSectionsHint;

  /// Radiator form: no sections.
  ///
  /// In uz, this message translates to:
  /// **'Seksiyalar sonini yozing'**
  String get prNeedSections;

  /// Radiator form: sections out of range.
  ///
  /// In uz, this message translates to:
  /// **'1–40 bo\'lishi kerak'**
  String get prSectionsInvalid;

  /// Panel radiator form: hint under the size.
  ///
  /// In uz, this message translates to:
  /// **'Studioda radiator shu enida chiziladi.'**
  String get prPanelHint;

  /// Radiator form: heat output field.
  ///
  /// In uz, this message translates to:
  /// **'Issiqlik quvvati, Vt (ixtiyoriy)'**
  String get prHeat;

  /// Radiator form: heat output out of range.
  ///
  /// In uz, this message translates to:
  /// **'50–10000 Vt bo\'lishi kerak'**
  String get prHeatInvalid;

  /// Plinth/radiator colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Oq'**
  String get prColorWhite;

  /// Plinth colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Krem'**
  String get prColorCream;

  /// Plinth colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Yong\'oq'**
  String get prColorWalnut;

  /// Plinth colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Venge'**
  String get prColorWenge;

  /// Plinth colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Kulrang'**
  String get prColorGrey;

  /// Plinth/radiator colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Qora'**
  String get prColorBlack;

  /// Radiator colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Antrasit'**
  String get prColorAnthracite;

  /// Shop list: a radiator's sections.
  ///
  /// In uz, this message translates to:
  /// **'{n} seksiya'**
  String prSectionsN(int n);

  /// Shop list: a radiator's heat output.
  ///
  /// In uz, this message translates to:
  /// **'{n} Vt'**
  String prHeatN(int n);

  /// Product type card: plaster, putty, primer, tile adhesive, grout, waterproofing, skinali, screed, silicone.
  ///
  /// In uz, this message translates to:
  /// **'Qurilish materiallari'**
  String get addTypeBuilding;

  /// Hint under the building materials card.
  ///
  /// In uz, this message translates to:
  /// **'Suvoq, shpaklyovka, grunt, kafel yelimi, zatirka, gidroizolyatsiya…'**
  String get addTypeBuildingHint;

  /// Building materials sheet title: which kind to add.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi material?'**
  String get bmTypeTitle;

  /// Building material kind: plaster.
  ///
  /// In uz, this message translates to:
  /// **'Suvoq (shtukaturka)'**
  String get bmPlaster;

  /// Hint under the plaster card.
  ///
  /// In uz, this message translates to:
  /// **'Qop, kg'**
  String get bmPlasterHint;

  /// Building material kind: putty.
  ///
  /// In uz, this message translates to:
  /// **'Shpaklyovka'**
  String get bmPutty;

  /// Hint under the putty card.
  ///
  /// In uz, this message translates to:
  /// **'Qop, kg'**
  String get bmPuttyHint;

  /// Building material kind: primer.
  ///
  /// In uz, this message translates to:
  /// **'Grunt'**
  String get bmPrimer;

  /// Hint under the primer card.
  ///
  /// In uz, this message translates to:
  /// **'Kanistra yoki qop, l yoki kg'**
  String get bmPrimerHint;

  /// Building material kind: tile adhesive.
  ///
  /// In uz, this message translates to:
  /// **'Kafel yelimi'**
  String get bmTileGlue;

  /// Hint under the tile adhesive card.
  ///
  /// In uz, this message translates to:
  /// **'Qop, kg'**
  String get bmTileGlueHint;

  /// Building material kind: grout.
  ///
  /// In uz, this message translates to:
  /// **'Zatirka'**
  String get bmGrout;

  /// Hint under the grout card.
  ///
  /// In uz, this message translates to:
  /// **'Qadoq, kg, rangi bilan'**
  String get bmGroutHint;

  /// Building material kind: waterproofing mastic.
  ///
  /// In uz, this message translates to:
  /// **'Gidroizolyatsiya mastikasi'**
  String get bmMastic;

  /// Hint under the mastic card.
  ///
  /// In uz, this message translates to:
  /// **'Chelak, kg'**
  String get bmMasticHint;

  /// Building material kind: waterproofing tape.
  ///
  /// In uz, this message translates to:
  /// **'Gidroizolyatsiya lentasi'**
  String get bmTape;

  /// Hint under the tape card.
  ///
  /// In uz, this message translates to:
  /// **'Rulon, m'**
  String get bmTapeHint;

  /// Building material kind: kitchen glass backsplash.
  ///
  /// In uz, this message translates to:
  /// **'Skinali (shisha fartuk)'**
  String get bmSkinali;

  /// Hint under the skinali card.
  ///
  /// In uz, this message translates to:
  /// **'1 m² narxi'**
  String get bmSkinaliHint;

  /// Building material kind: dry screed mix.
  ///
  /// In uz, this message translates to:
  /// **'Styajka aralashmasi'**
  String get bmScreed;

  /// Hint under the screed mix card.
  ///
  /// In uz, this message translates to:
  /// **'Qop, kg'**
  String get bmScreedHint;

  /// Building material kind: sanitary silicone.
  ///
  /// In uz, this message translates to:
  /// **'Sanitariya silikoni'**
  String get bmSilicone;

  /// Hint under the silicone card.
  ///
  /// In uz, this message translates to:
  /// **'Tyubik'**
  String get bmSiliconeHint;

  /// Building material form: under the photo.
  ///
  /// In uz, this message translates to:
  /// **'Rasm ixtiyoriy: Studio ro\'yxatida nomi, qadog\'i, do\'kon va narx ko\'rinadi.'**
  String get bmPhotoHint;

  /// Building material form: pack size field in kg.
  ///
  /// In uz, this message translates to:
  /// **'Qadoq hajmi, kg'**
  String get bmPackKg;

  /// Building material form (primer): pack size field, its unit chosen by chips.
  ///
  /// In uz, this message translates to:
  /// **'Qadoq hajmi'**
  String get bmPackSize;

  /// Building material form: tape roll length.
  ///
  /// In uz, this message translates to:
  /// **'Rulon uzunligi, m'**
  String get bmTapeLength;

  /// Building material form: pack size missing.
  ///
  /// In uz, this message translates to:
  /// **'Qadoq hajmini kiriting'**
  String get bmNeedPack;

  /// Building material form: pack size or consumption out of range.
  ///
  /// In uz, this message translates to:
  /// **'{min}–{max} {unit} bo\'lishi kerak'**
  String bmPackInvalid(String min, String max, String unit);

  /// Building material form: consumption per m², optional.
  ///
  /// In uz, this message translates to:
  /// **'1 m² ga sarf, {unit} (ixtiyoriy)'**
  String bmConsumption(String unit);

  /// Seller plaster form: hint under the consumption field (the norm is for a 10 mm layer).
  ///
  /// In uz, this message translates to:
  /// **'10 mm qatlam uchun. Qadoqda yoziladi. Bo\'sh qolsa, smeta o\'z me\'yorini oladi.'**
  String get bmConsumptionPlasterHint;

  /// Seller primer form, litre pack: hint under the consumption field, which is required then.
  ///
  /// In uz, this message translates to:
  /// **'Qadoqda yoziladi. Litrli grunt uchun majburiy.'**
  String get bmConsumptionLitreHint;

  /// Primer form: litres per m², required for a litre can.
  ///
  /// In uz, this message translates to:
  /// **'1 m² ga sarf, l'**
  String get bmConsumptionLitre;

  /// Building material form: under the consumption field.
  ///
  /// In uz, this message translates to:
  /// **'Qadoqda yoziladi. Bo\'sh qolsa, smeta o\'z me\'yorini oladi.'**
  String get bmConsumptionHint;

  /// Primer form: litre can without consumption.
  ///
  /// In uz, this message translates to:
  /// **'Litrli grunt uchun 1 m² ga necha litr ketishini yozing'**
  String get bmNeedConsumptionLitre;

  /// Building material form: price of one bag.
  ///
  /// In uz, this message translates to:
  /// **'Qop narxi'**
  String get bmPricePerBag;

  /// Building material form: price of one pack (can, bucket, pack).
  ///
  /// In uz, this message translates to:
  /// **'Qadoq narxi'**
  String get bmPricePerPack;

  /// Building material form: price of one roll.
  ///
  /// In uz, this message translates to:
  /// **'Rulon narxi'**
  String get bmPricePerRoll;

  /// Building material form: price per square metre (skinali).
  ///
  /// In uz, this message translates to:
  /// **'1 m² narxi'**
  String get bmPricePerM2;

  /// Building material form: price of one silicone tube.
  ///
  /// In uz, this message translates to:
  /// **'Tyubik narxi'**
  String get bmPricePerTube;

  /// Grout/skinali/silicone colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Oq'**
  String get bmColorWhite;

  /// Grout/skinali/silicone colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Och kulrang'**
  String get bmColorLightGrey;

  /// Grout/skinali/silicone colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Kulrang'**
  String get bmColorGrey;

  /// Grout/skinali/silicone colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Antratsit'**
  String get bmColorAnthracite;

  /// Grout/skinali/silicone colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Bej'**
  String get bmColorBeige;

  /// Grout/skinali/silicone colour preset.
  ///
  /// In uz, this message translates to:
  /// **'Qora'**
  String get bmColorBlack;

  /// Shop list: a building material's consumption per m².
  ///
  /// In uz, this message translates to:
  /// **'{n} {unit}/m²'**
  String bmConsumptionN(String n, String unit);

  /// Paint form: shown when the name looks like an enamel, which the Studio hides from wall paints.
  ///
  /// In uz, this message translates to:
  /// **'Nomida «emal» yoki «ПФ-115» bor: bunday emal metall va yog\'och uchun, Studio uni devor bo\'yoqlari ro\'yxatida ko\'rsatmaydi.'**
  String get paintEnamelNote;

  /// Seller tour (seller panel, first open or the ? button): title of the step on the «Mahsulot qo'shish» button
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot qo\'shish'**
  String get sellerTourAddTitle;

  /// Seller tour: body of the add-product step; lists the kinds in the add-product sheet
  ///
  /// In uz, this message translates to:
  /// **'Avval turini tanlang: mebel, oboy, kafel va pol, bo\'yoq, eshik-deraza, ship, elektr, santexnika, plintus, radiator yoki qurilish materiali. Keyin rasm, narx va o\'lchamni kiriting'**
  String get sellerTourAddBody;

  /// Seller tour: title of the step on the stat tiles (moderation)
  ///
  /// In uz, this message translates to:
  /// **'Tekshiruv'**
  String get sellerTourModerationTitle;

  /// Seller tour: body of the moderation step; new products wait for review before buyers see them
  ///
  /// In uz, this message translates to:
  /// **'Yangi mahsulot avval tekshiruvdan o\'tadi. Tasdiqlangach xaridorlar uni Do\'konda va 3D Studio\'da ko\'radi'**
  String get sellerTourModerationBody;

  /// Seller tour: title of the step on the «Mahsulotlarim» row (moderation status)
  ///
  /// In uz, this message translates to:
  /// **'Holati'**
  String get sellerTourStatusTitle;

  /// Seller tour: body of the status step; names the three status chips (Tekshiruvda, Tasdiqlangan, Rad etilgan)
  ///
  /// In uz, this message translates to:
  /// **'Har bir mahsulotda holati yozilgan: Tekshiruvda, Tasdiqlangan yoki Rad etilgan. «Hammasini ko\'rish»da holat bo\'yicha saralaysiz'**
  String get sellerTourStatusBody;

  /// Heading over the role video cards on the demo screen, and the profile menu row that opens that screen.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'llanma videolari'**
  String get demoVideoSectionTitle;

  /// Profile menu: subtitle under 'Guide videos' (one video per role).
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi, do\'kon egasi va usta uchun'**
  String get demoVideoProfileHint;

  /// Demo video card: the video for an ordinary user (homeowner/buyer).
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi'**
  String get demoVideoRoleUser;

  /// Demo video card: the video for a shop owner who sells materials.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon egasi (sotuvchi)'**
  String get demoVideoRoleSeller;

  /// Demo video card: the video for an usta (craftsman/repair master).
  ///
  /// In uz, this message translates to:
  /// **'Usta'**
  String get demoVideoRoleUsta;

  /// Demo video player: shown when the video fails to load.
  ///
  /// In uz, this message translates to:
  /// **'Videoni yuklab bo\'lmadi. Internetni tekshirib, qayta urinib ko\'ring.'**
  String get demoVideoError;

  /// Demo video player: play button tooltip.
  ///
  /// In uz, this message translates to:
  /// **'Ijro etish'**
  String get demoVideoPlay;

  /// Demo video player: pause button tooltip.
  ///
  /// In uz, this message translates to:
  /// **'Pauza'**
  String get demoVideoPause;

  /// Seller/usta panel header: tooltip of the button that plays that role's guide video.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'llanma videosi'**
  String get demoVideoPanelTooltip;

  /// Forced-update screen (blocks the whole app): title. Shown when the installed version is below the server's minimum.
  ///
  /// In uz, this message translates to:
  /// **'Yangi versiyani o\'rnating'**
  String get updateForcedTitle;

  /// Forced-update screen: body text under the title.
  ///
  /// In uz, this message translates to:
  /// **'Ilovaning bu versiyasi endi ishlamaydi. Davom etish uchun yangilang.'**
  String get updateForcedBody;

  /// Update prompts (forced screen and the iPhone dialog): button that opens the App Store / Google Play update.
  ///
  /// In uz, this message translates to:
  /// **'Yangilash'**
  String get updateButton;

  /// iPhone 'new version' dialog: title.
  ///
  /// In uz, this message translates to:
  /// **'Yangi versiya bor'**
  String get updateAvailableTitle;

  /// iPhone 'new version' dialog: body. {version} is the App Store version, e.g. 1.0.10.
  ///
  /// In uz, this message translates to:
  /// **'Andoza AI {version} chiqdi: tuzatishlar va yangi imkoniyatlar. Yangilab oling.'**
  String updateAvailableBody(String version);

  /// iPhone 'new version' dialog: dismiss button (the dialog then waits for the next version).
  ///
  /// In uz, this message translates to:
  /// **'Keyinroq'**
  String get updateLater;

  /// Android snackbar after Google Play downloaded the update in the background.
  ///
  /// In uz, this message translates to:
  /// **'Yangilanish yuklandi'**
  String get updateDownloaded;

  /// Android snackbar action: installs the downloaded update and restarts the app.
  ///
  /// In uz, this message translates to:
  /// **'Qayta ishga tushirish'**
  String get updateRestart;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
