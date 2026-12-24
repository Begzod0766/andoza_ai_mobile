// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Andoza AI';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionBack => 'Back';

  @override
  String get actionNext => 'Next';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionClose => 'Close';

  @override
  String get actionDone => 'Done';

  @override
  String get navHome => 'Home';

  @override
  String get navShop => 'Shop';

  @override
  String get navMasters => 'Masters';

  @override
  String get navProfile => 'Profile';

  @override
  String get loginEmailHint => 'Email';

  @override
  String get loginPasswordHint => 'Password';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginEmptyFields => 'Please fill in all fields';

  @override
  String get brandName => 'AndozaAI';

  @override
  String get navAddProject => 'Add new project';

  @override
  String get loginPhoneLabel => 'Phone number';

  @override
  String get loginPhoneSubtitle => 'A phone number is required to log in';

  @override
  String get loginPhoneHint => '90 123 45 67';

  @override
  String get loginPhoneSmsHint => 'An SMS code will be sent to this number';

  @override
  String get loginSendOtp => 'Send OTP';

  @override
  String get loginOtpInfoBox =>
      'A 6-digit code will be sent to the number you entered. If the SMS doesn\'t arrive, try again in 2-3 minutes.';

  @override
  String get loginWithUsername => 'Sign in with username';

  @override
  String get loginCodeSentTitle => '✓ Code sent';

  @override
  String get loginCodeSentSuffix =>
      ' — we\'ll send a 6-digit code to this number';

  @override
  String get loginVerify => 'Verify';

  @override
  String get loginResend => 'Resend';

  @override
  String loginResendCountdown(int seconds) {
    return 'Resend (${seconds}s)';
  }

  @override
  String get loginBackArrow => '← Back';

  @override
  String get loginSignIn => 'Sign in';

  @override
  String get loginUsernameHint => 'Username';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginNoAccount => 'Don\'t have an account? ';

  @override
  String get loginRegister => 'Sign up';

  @override
  String get loginNameHint => 'Name (optional)';

  @override
  String get loginConfirmPasswordHint => 'Confirm password';

  @override
  String get loginHaveAccount => 'Already have an account? ';

  @override
  String get loginWithGoogle => 'Continue with Google';

  @override
  String get loginGoogleFailed =>
      'Couldn\'t sign in with Google. Please try again.';

  @override
  String get loginOr => 'or';

  @override
  String get loginTagline =>
      'Your renovation and interior projects in one place';

  @override
  String loginVersion(String version) {
    return 'AndozaAI v$version';
  }

  @override
  String get loginErrorInvalidPhone =>
      'Invalid phone number. Example: 90 123 45 67';

  @override
  String get loginErrorServer => 'Server error. Please try again.';

  @override
  String get loginErrorInvalidCode => 'The code is incorrect or expired.';

  @override
  String get loginErrorCredentialsRequired =>
      'Username and password are required.';

  @override
  String get loginErrorWrongCredentials => 'Incorrect username or password.';

  @override
  String get loginErrorUsernameShort =>
      'Username must be at least 3 characters.';

  @override
  String get loginErrorUsernameLong =>
      'Username must be at most 50 characters.';

  @override
  String get loginErrorPasswordShort =>
      'Password must be at least 6 characters.';

  @override
  String get loginErrorPasswordMismatch => 'Passwords do not match.';

  @override
  String get loginErrorUsernameTaken => 'This username is already taken.';

  @override
  String get loginErrorRegisterFailed => 'Registration failed.';

  @override
  String get homeWelcome => 'Welcome';

  @override
  String homeGreetingNamed(String name) {
    return 'Hi, $name! 👋';
  }

  @override
  String get homeGreeting => 'Hi! 👋';

  @override
  String get homeEmptyTitle => 'Add your first room';

  @override
  String get homeEmptyMessage => 'No projects yet — start a new project';

  @override
  String get homeEmptyAction => '+ Add project';

  @override
  String get homeQuickActions => 'Quick actions';

  @override
  String get homeQuickScan => 'Scan room';

  @override
  String get homeQuickEstimate => 'Estimate';

  @override
  String get homeQuickDealers => 'Dealers';

  @override
  String get homeProjectsLoadError => 'Couldn\'t load projects';

  @override
  String get homeLoadMore => 'Show more';

  @override
  String get homeLegendExisting => 'Existing (not counted)';

  @override
  String get homeLegendNeeded => 'Needed (delta)';

  @override
  String get homeResume => 'Continue';

  @override
  String get homeNoRoomYet => 'This project has no room yet';

  @override
  String homeStageProgress(int current, int total) {
    return 'Stage $current/$total';
  }

  @override
  String get studioStageDemontaj => 'Demolition';

  @override
  String get studioStageQuvurlar => 'Pipes';

  @override
  String get studioStageSuvoq => 'Plaster';

  @override
  String get studioStageShpaklovka => 'Putty';

  @override
  String get studioStageBoyoq => 'Paint/Wallpaper';

  @override
  String get studioStagePol => 'Floor';

  @override
  String get studioStageMontaj => 'Installation';

  @override
  String get studioStageJihozlar => 'Fixtures';

  @override
  String get studioStageChiroq => 'Light fixtures';

  @override
  String get studioStageMebel => 'Furniture';

  @override
  String get homeStagePickerTitle => 'Choose a stage';

  @override
  String homeStageOption(int index, int total, String label) {
    return 'Stage $index/$total · $label';
  }

  @override
  String get homeStageSaveError => 'Couldn\'t save the stage';

  @override
  String homeRoomCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rooms',
      one: '$count room',
    );
    return '$_temp0';
  }

  @override
  String get homeStatAreaLabel => 'Area';

  @override
  String get homeStatModelsLabel => '3D models';

  @override
  String get homeStatEstimateLabel => 'Estimate';

  @override
  String homeAreaValue(String area) {
    return '$area m²';
  }

  @override
  String homeEstimateMln(String amount) {
    return '${amount}M';
  }

  @override
  String get homeStatDash => '—';

  @override
  String get stageSuvoq => 'plastering';

  @override
  String get stageShpaklovka => 'putty';

  @override
  String get stageBoyoqOboi => 'paint/wallpaper';

  @override
  String get stagePol => 'flooring';

  @override
  String get stageMebel => 'furniture';

  @override
  String get stageElektr => 'electrical';

  @override
  String get stageYoruglik => 'lighting';

  @override
  String get stageSantexnika => 'plumbing';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get shopCartTooltip => 'Cart';

  @override
  String get shopSearchHint => 'Search materials...';

  @override
  String get shopFilterAll => 'All';

  @override
  String get shopInProjectTag => 'In project';

  @override
  String get shopMaterialsTitle => 'Project materials';

  @override
  String shopMaterialsAutoCalc(String area, int count) {
    return 'The app auto-calculated based on your project — $area m², $count stages';
  }

  @override
  String get shopSelectedRoomNotLoaded =>
      'The selected room\'s sizes haven\'t loaded yet';

  @override
  String get shopAddAllToCart => 'Add selected to cart';

  @override
  String get shopSelectRoomLabel => 'For which room?';

  @override
  String shopSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get shopOfficialDealer => '✓ Official dealer';

  @override
  String shopProjectNeed(String quantity, String unit) {
    return 'Your project needs ~$quantity $unit';
  }

  @override
  String get shopQuantityLabel => 'Quantity:';

  @override
  String shopQuantityTotal(String price) {
    return 'Total: $price';
  }

  @override
  String get shopQuantityEnterTitle => 'Enter quantity';

  @override
  String get shopQuantityEditHint => 'Tap to type the quantity';

  @override
  String get shopUnitM2 => 'm²';

  @override
  String get shopUnitM => 'm';

  @override
  String get shopUnitRoll => 'roll';

  @override
  String get shopUnitBag => 'bag';

  @override
  String get shopUnitPiece => 'pc';

  @override
  String get shopUnitSheet => 'sheet';

  @override
  String get shopUnitLitre => 'L';

  @override
  String get shopUnitSet => 'set';

  @override
  String get shopUnitKg => 'kg';

  @override
  String get currencySom => 'UZS';

  @override
  String get shopSpecCoverage => 'Coverage';

  @override
  String get shopSpecDryingTime => 'Drying time';

  @override
  String get shopSpecWashable => 'Washable';

  @override
  String shopWhereToBuy(String name) {
    return 'Where to buy — $name';
  }

  @override
  String shopPriceFromDealer(String dealer) {
    return 'Price from $dealer';
  }

  @override
  String get shopAddedToCart => 'Added to cart';

  @override
  String shopAddToCartPrice(String price) {
    return 'Add to cart · $price';
  }

  @override
  String get shopDealerCompareTitle => 'Compare dealers';

  @override
  String get shopFilterCheapest => 'Cheapest';

  @override
  String get shopFilterOfficial => 'Official dealer';

  @override
  String get shopFilterFastest => 'Fastest';

  @override
  String get shopBestRibbon => 'BEST';

  @override
  String shopDeliveryDays(String district, int days) {
    return '$district · delivery in $days days';
  }

  @override
  String get shopSelect => 'Select';

  @override
  String get shopCartTitle => 'Cart';

  @override
  String get shopCartEmpty => 'Cart is empty';

  @override
  String get shopMaterials => 'Materials';

  @override
  String get shopDelivery => 'Delivery';

  @override
  String get shopDeliveryByAgreement => 'Agreed with the shop';

  @override
  String get shopGrandTotal => 'Grand total';

  @override
  String get shopCheckout => 'Place order';

  @override
  String get shopCheckoutTitle => 'Checkout';

  @override
  String get shopDeliveryAddress => 'Delivery address';

  @override
  String get shopAddressHint => 'City, district, street, building';

  @override
  String get shopPhoneHint => 'Phone number';

  @override
  String get shopPaymentMethod => 'Payment method';

  @override
  String get shopPaymentCashTitle => 'Cash (on delivery)';

  @override
  String get shopPaymentCashHint =>
      'Nothing is charged in the app. You pay the courier on delivery.';

  @override
  String get shopPlaceOrder => 'Place order';

  @override
  String get shopOrderSummary => 'Order summary';

  @override
  String shopOrderSaveError(String error) {
    return 'Error saving order to server: $error';
  }

  @override
  String get shopOrderStatusTitle => 'Order status';

  @override
  String get shopOrderContents => 'Order contents';

  @override
  String get shopTotal => 'Total';

  @override
  String get shopMasterNotified => 'Master notified';

  @override
  String get shopHandToMaster => 'Hand to master';

  @override
  String get shopBackToShop => 'Back to shop';

  @override
  String get mastersNotFound => 'Craftsman not found';

  @override
  String get unsavedChangesTitle => 'Unsaved changes';

  @override
  String get unsavedChangesBody =>
      'If you leave now, what you entered will be lost.';

  @override
  String get unsavedChangesLeave => 'Leave';

  @override
  String get unsavedChangesStay => 'Stay';

  @override
  String get roomSaveFailed =>
      'The room wasn\'t saved to the server. Check your connection and try again.';

  @override
  String get newProjectArScanTitle => 'Measure with camera';

  @override
  String get newProjectArScanCaption => 'Mark floor corners with the camera';

  @override
  String get arScanFindFloor =>
      'Point the phone at the floor and move it slowly';

  @override
  String get arScanCornersHint => 'Aim at the next corner and add it';

  @override
  String get arScanAddCorner => 'Add corner';

  @override
  String get arScanUndo => 'Undo';

  @override
  String get arScanSnapToFirst =>
      'Go back to the first corner to close the outline';

  @override
  String get arScanAimCeiling =>
      'Tilt the phone up to pull the line to the ceiling';

  @override
  String get arScanConfirm => 'Confirm';

  @override
  String get arScanExit => 'Exit';

  @override
  String get arScanExitConfirm =>
      'Stop measuring? The corners you marked will be lost.';

  @override
  String get arScanTrackingLost =>
      'Too little light, or the phone moved too fast';

  @override
  String get arScanFloorHint =>
      'Try brighter light, and aim at a rug or a patterned floor';

  @override
  String get arScanCornersLost => 'Some corners were lost — mark them again';

  @override
  String get arScanNoFloorHere =>
      'The aim is off the floor — tilt the phone down';

  @override
  String get arScanKeepMeasuring => 'Keep measuring';

  @override
  String get arScanBaseHint => 'Aim at a corner where the wall meets the floor';

  @override
  String get arScanStart => 'Start';

  @override
  String get arScanCloseRoom => 'Close the room';

  @override
  String get arScanCreatePlan => 'Create plan';

  @override
  String get arScanDoneHint => 'Room is ready. Use ↶ to fix a mistake';

  @override
  String get arScanPerimeter => 'Perimeter';

  @override
  String get arScanArea => 'Area';

  @override
  String get arScanVolume => 'Volume';

  @override
  String get arScanUnitCm => 'cm';

  @override
  String get arScanUnitM => 'm';

  @override
  String get arScanRescan => 'Measure again';

  @override
  String get arScanNotInstalled =>
      'Measuring with the camera needs \"Google Play Services for AR\"';

  @override
  String get arScanInstall => 'Install';

  @override
  String get arScanCameraDenied => 'Allow camera access to measure the room';

  @override
  String get arScanOpenSettings => 'Open settings';

  @override
  String get arScanUnsupported =>
      'This phone can\'t measure with the camera. Draw the room or enter its size instead.';

  @override
  String get arScanFailed => 'Couldn\'t measure. Please try again.';

  @override
  String get arScanRejected_too_few_corners => 'At least 3 corners are needed';

  @override
  String get arScanRejected_self_intersecting =>
      'The walls cross each other — mark the corners in order';

  @override
  String get arScanRejected_wall_too_long =>
      'One wall came out longer than 30 m — a corner landed in the wrong place';

  @override
  String get scanReviewArcoreAccuracy =>
      'Camera measurement: expect ±3–5% error, check important walls with a tape';

  @override
  String get shopNoResults => 'Nothing found';

  @override
  String get shopSearchResultsTitle => 'Search results';

  @override
  String get shopFilterForProject => 'Matches my project';

  @override
  String get shopFilterRating => 'Rating';

  @override
  String get shopRecentSearches => 'Recent searches';

  @override
  String get shopRecentClear => 'Clear';

  @override
  String get shopSearchForProject => 'For your project';

  @override
  String get shopSearchCategories => 'Categories';

  @override
  String get mastersPopularTrades => 'Popular';

  @override
  String get mastersTopRated => 'Top-rated craftsmen';

  @override
  String get mastersOnMap => 'On the map';

  @override
  String mastersJobsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs',
      one: '$count job',
    );
    return '$_temp0';
  }

  @override
  String mastersPriceFrom(String price) {
    return 'from $price';
  }

  @override
  String shopResultCount(int count) {
    return '$count results';
  }

  @override
  String get commonVerifiedBadge => '✓ Verified';

  @override
  String get mastersSearchHint => 'What kind of master do you need?';

  @override
  String mastersAreaDistance(String area, String distance) {
    return '$area · ~$distance km';
  }

  @override
  String get mastersViewProfile => 'View profile';

  @override
  String get mastersStatRating => 'rating';

  @override
  String get mastersStatJobs => 'jobs';

  @override
  String get mastersPortfolio => 'Portfolio';

  @override
  String get mastersPortfolioEmpty => 'No portfolio photos yet';

  @override
  String get mastersServices => 'Services';

  @override
  String mastersServiceTrade(String trade) {
    return '$trade work';
  }

  @override
  String get mastersServiceConsultation => 'Consultation';

  @override
  String get mastersLocation => 'Location';

  @override
  String get mastersSendEstimate => 'Send estimate';

  @override
  String get mastersSendMessage => 'Send message';

  @override
  String mastersSendConfirmTitle(String name) {
    return 'Send your project to $name?';
  }

  @override
  String get mastersProjectPickTitle => 'Which project is it about?';

  @override
  String get mastersNoProjects =>
      'You have no projects yet. The request goes without one: the usta will agree the details with you by phone.';

  @override
  String get mastersProjectsLoadFailed => 'Couldn\'t load your projects';

  @override
  String mastersProjectSummaryValue(String area, String price) {
    return '$area m² · $price';
  }

  @override
  String get mastersCommentHint => 'Comment (optional)';

  @override
  String get phoneErrorInvalid =>
      'Invalid phone number. Example: +998 90 123 45 67';

  @override
  String get mastersPhoneLabel => 'Your phone number';

  @override
  String get mastersEstimateNote =>
      'The master will review the estimate and propose their price';

  @override
  String get mastersEstimateSent => 'Estimate sent';

  @override
  String get mastersSend => 'Send';

  @override
  String get profileDefaultName => 'User';

  @override
  String get profileComingSoon => 'Coming soon';

  @override
  String get profileStatProjects => 'projects';

  @override
  String get profileStatOrders => 'orders';

  @override
  String get profileStatSaved => 'saved';

  @override
  String profileSavedMln(String amount) {
    return '${amount}M';
  }

  @override
  String get profileMenuProjects => 'My projects';

  @override
  String get profileMenuOrders => 'My orders';

  @override
  String get profileMenuSavedDesigns => 'Saved designs';

  @override
  String get profileMenuAddresses => 'My addresses';

  @override
  String get profileMenuPaymentMethods => 'Payment methods';

  @override
  String get profileMenuLanguage => 'Language';

  @override
  String get profileMenuSettings => 'Settings';

  @override
  String get profileMenuHelp => 'Help';

  @override
  String get profileMenuLogout => 'Log out';

  @override
  String get profileLanguageUzbek => 'Uzbek';

  @override
  String get profileFilterOngoing => 'Ongoing';

  @override
  String get profileFilterFinished => 'Finished';

  @override
  String get profileProjectsEmptyTitle => 'No projects yet';

  @override
  String get profileProjectsEmptyMessage => 'Start your first project';

  @override
  String get profileProjectsEmptyAction => '+ New project';

  @override
  String profileProjectMeta(int count, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rooms',
      one: '$count room',
    );
    return '$_temp0 · $details';
  }

  @override
  String get profileOrdersEmptyTitle => 'No orders';

  @override
  String get profileOrdersEmptyMessage =>
      'Your shop purchases will appear here';

  @override
  String get orderStepAccepted => 'Accepted';

  @override
  String get orderStepGathering => 'Gathering';

  @override
  String get orderStepOnTheWay => 'On the way';

  @override
  String get orderStepDelivered => 'Delivered';

  @override
  String get orderStepCancelled => 'Cancelled';

  @override
  String get orderStepUnknown => 'Status unknown';

  @override
  String orderCancelReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get orderCancelledMessage => 'This order was cancelled.';

  @override
  String get orderUnknownStatusMessage =>
      'We couldn\'t show this order\'s status. Please update the app.';

  @override
  String get profileSavedDesignsEmptyTitle => 'No saved designs';

  @override
  String get profileSavedDesignsEmptyMessage => 'Save designs you like here';

  @override
  String get onboardingDemoTitle => 'Demo guide';

  @override
  String get onboardingDemoStep1 =>
      'Add a room: scan it with LiDAR, type its size or draw its shape';

  @override
  String get onboardingDemoStep2 =>
      'In the scanner pick a mode: «Simple» (size, doors, windows) or «Real» (real colours and items); then confirm the room type';

  @override
  String get onboardingDemoStep3 =>
      'In the 3D Studio mark the room\'s current state: the estimate counts only what changes';

  @override
  String get onboardingDemoStep4 =>
      'Tap a wall or the floor to pick materials and furniture; sockets, lights and plumbing are in the Studio too';

  @override
  String get onboardingDemoStep5 =>
      'See the estimate and buy the materials in the shop';

  @override
  String get onboardingDemoWatchVideo => 'Watch the video';

  @override
  String get onboardingDemoTryMyself => 'I\'ll try it myself';

  @override
  String get interiorWallpaperAdded => '✓ Wallpaper added to library';

  @override
  String interiorUploadFailed(String error) {
    return 'Upload failed: $error';
  }

  @override
  String get interiorWallpaperLibrary => 'Wallpaper library';

  @override
  String get interiorUploading => 'Uploading…';

  @override
  String get interiorUploadImage => 'Upload image';

  @override
  String get interiorNoWallpapers =>
      'No wallpaper yet — upload the first image';

  @override
  String get estimateTitlePrefix => 'Renovation estimate';

  @override
  String get estimateDefaultRoomName => 'Living room';

  @override
  String estimatePdfFailed(String error) {
    return 'Couldn\'t download PDF: $error';
  }

  @override
  String get estimateSomeWork => 'Some work';

  @override
  String get estimateStageFallback => 'Stage';

  @override
  String get estimateFloorUnpriced =>
      'A floor type is chosen but no product is, so the floor is not in this estimate.';

  @override
  String get estimateFloorPick => 'Pick a floor';

  @override
  String get estimateAdjust => 'Adjust estimate';

  @override
  String get estimateApproxTotal => 'Approximate total price';

  @override
  String get estimateLabor => 'Labour';

  @override
  String estimateSavingsBanner(String label, String amount) {
    return '$label already existed — you saved $amount';
  }

  @override
  String get estimateExcludedNote => 'you already have it — not counted';

  @override
  String get estimateZeroSom => '0 som';

  @override
  String get estimatePreparingPdf => 'Preparing…';

  @override
  String get estimateBuyFromShops => 'Buy from shops';

  @override
  String get estimateSendToMaster => 'Send to master';

  @override
  String get estimateMaterialsTotal => 'Materials total';

  @override
  String get estimateStageTotal => 'Stage total';

  @override
  String get estimateAddMaterialsToCart => 'Add materials to cart';

  @override
  String get estimateQualityLevel => 'Quality level';

  @override
  String get estimateExcludeLabor => 'Don\'t include labour';

  @override
  String get estimateDiySubtitle =>
      'I\'ll do it myself — only materials are counted';

  @override
  String estimateDeltaSavings(String stage) {
    return 'Delta savings ($stage)';
  }

  @override
  String get estimateNewTotal => 'New total';

  @override
  String get estimateSaveEstimate => 'Save estimate';

  @override
  String get studioAiDesignerInStudio => 'AI designer (3D Studio)';

  @override
  String get studioAiDesigner => 'AI designer';

  @override
  String get studioAiApplied => '✓ AI changes applied';

  @override
  String studioApplyFailed(String error) {
    return 'Couldn\'t apply: $error';
  }

  @override
  String get studioAiHint =>
      'For example: \"Paint the walls warm beige and add a sofa\"';

  @override
  String get studioAiStyleLabel => 'Style (optional)';

  @override
  String get studioGenerating => 'Generating…';

  @override
  String get studioGenerate => 'Generate';

  @override
  String studioActionLabel(String name) {
    return 'Action: $name';
  }

  @override
  String studioDoneLabel(String name) {
    return 'Done: $name';
  }

  @override
  String studioAiNoResponse(String message) {
    return 'The AI couldn\'t respond yet.\n$message';
  }

  @override
  String studioChangeCeiling(String height) {
    return 'Ceiling height: $height m';
  }

  @override
  String studioChangeSurfaces(int count) {
    return '$count surface materials';
  }

  @override
  String studioChangeWalls(int count) {
    return '$count wall dimensions';
  }

  @override
  String studioChangeFurniture(int count) {
    return '$count furniture items';
  }

  @override
  String studioChangeLights(int count) {
    return '$count lights';
  }

  @override
  String get studioApply => 'Apply';

  @override
  String get studioLoginRequired => 'Log in to open the studio.';

  @override
  String get studioLoading => 'Loading the Studio…';

  @override
  String studioLoadFailed(String error) {
    return 'Studio failed to load: $error';
  }

  @override
  String get studioWebViewTitle => '3D Studio';

  @override
  String get actionPrev => 'Previous';

  @override
  String get roomDefaultName => 'Room';

  @override
  String get myRoomDefaultName => 'My room';

  @override
  String get ceilingHeightLabel => 'Ceiling height';

  @override
  String get measureLength => 'Length';

  @override
  String get openingAddSpaced => 'Add Door / Window';

  @override
  String get openingTypeDoor => 'Door';

  @override
  String get openingTypeWindow => 'Window';

  @override
  String get openingTypeBalcony => 'Balcony door';

  @override
  String get openingSizeLabel => 'Size (cm)';

  @override
  String get openingSizeOther => 'Other size…';

  @override
  String get openingPositionLabel => 'Position along the wall';

  @override
  String get openingAddToWall => 'Add to wall';

  @override
  String get newProjectTitle => 'New project';

  @override
  String get newProjectSubtitle => 'How would you like to add a room?';

  @override
  String get newProjectWizardTitle => '3D Wizard';

  @override
  String get newProjectWizardCaption => 'Enter the room size';

  @override
  String get newProjectLidarTitle => 'LiDAR scanner';

  @override
  String get newProjectLidarCaption => 'Scan the room with LiDAR';

  @override
  String get newProjectDrawTitle => 'Draw it yourself';

  @override
  String get newProjectDrawCaption => 'Draw the room with a finger';

  @override
  String summaryOpeningsCount(int count) {
    return '$count';
  }

  @override
  String get roomSetupDefaultProjectName => 'Living room renovation';

  @override
  String get roomSetupWallLabelA => 'Wall A';

  @override
  String get roomSetupWallLabelB => 'Wall B';

  @override
  String get roomSetupWallLabelC => 'Wall C';

  @override
  String get roomSetupWallLabelD => 'Wall D';

  @override
  String get roomSetupWallLabelFallback => 'Wall';

  @override
  String get wizardTitle => 'New room';

  @override
  String get wizardCeilingQuestion => 'Ceiling height?';

  @override
  String get wizardCeilingHint => 'Usually between 2.5–3.2 meters';

  @override
  String get wizardExactValue => 'Exact value (m)';

  @override
  String wizardCeilingOutOfRange(String min, String max) {
    return 'Ceiling height must be between $min m and $max m';
  }

  @override
  String wizardWallTitle(String letter) {
    return 'Wall $letter';
  }

  @override
  String get wizardWallSubtitle => 'Enter the length';

  @override
  String get wizardSummaryTitle => 'Dimensions ready';

  @override
  String get wizardSummarySubtitle =>
      'Pick the estimate or start decorating — that\'s when the room is saved';

  @override
  String get wizardStatFloor => 'FLOOR AREA';

  @override
  String get wizardStatWallNet => 'WALL AREA (NET)';

  @override
  String get wizardStatPerimeter => 'PERIMETER';

  @override
  String get wizardStatOpenings => 'DOORS/WINDOWS';

  @override
  String get wizardViewSmeta => 'View estimate';

  @override
  String get wizardOpening => 'Opening…';

  @override
  String get wizardStartDesign => 'Start decorating';

  @override
  String get lidarScanning => 'Scanning...';

  @override
  String get lidarMoveHint => 'Move your phone slowly';

  @override
  String get lidarLabelWall => 'wall';

  @override
  String get lidarLabelDoor => 'door';

  @override
  String get lidarLabelWindow => 'window';

  @override
  String get scanReviewTitle => 'Scan result';

  @override
  String scanReviewDetected(String value) {
    return 'Detected: $value';
  }

  @override
  String scanReviewWalls(int count) {
    return 'Walls ($count)';
  }

  @override
  String scanReviewWall(int number) {
    return 'Wall $number';
  }

  @override
  String scanReviewObjects(int count) {
    return 'Found objects ($count)';
  }

  @override
  String get scanReviewNoObjects => 'No objects found';

  @override
  String scanReviewObjectsDetectedNotice(int count) {
    return '$count objects detected — you\'ll see them in Studio under \"Scan view\"';
  }

  @override
  String get scanReviewRescan => 'Rescan';

  @override
  String get scanReviewSummaryTitle => 'What was detected';

  @override
  String get scanReviewSummaryWalls => 'Walls';

  @override
  String get scanReviewSummaryDoors => 'Doors';

  @override
  String get scanReviewSummaryWindows => 'Windows';

  @override
  String get scanReviewSummaryObjects => 'Objects';

  @override
  String scanReviewSummaryLowConfidence(int count) {
    return '$count items were measured with low confidence — please check the dimensions.';
  }

  @override
  String get scanReviewSummaryNoOpenings =>
      'No doors or windows found. Glass and open doors are often not detected.';

  @override
  String get scanReviewSummaryRescanHint => 'Rescan closer and slower.';

  @override
  String get scanReviewMissedOpeningTitle => 'Missed a door or window?';

  @override
  String get scanReviewMissedOpeningTap =>
      'Tap a wall on the plan to add a door or window right there.';

  @override
  String get flatReviewMissedOpeningHint =>
      'Tap «Doors and windows» under a room to add one.';

  @override
  String flatReviewRoomOpenings(int count) {
    return 'Doors and windows: $count';
  }

  @override
  String get flatReviewRoomOpeningsDone => 'Done';

  @override
  String get scanReviewEditsNotSaved =>
      'Your scan fixes (doors, windows, ceiling height) were not saved — fix them in the Studio.';

  @override
  String get scanReviewSaveFailed =>
      'Couldn\'t save the room. Check your internet connection.';

  @override
  String get scanReviewSaveRejected =>
      'The server did not accept the room. The scan is kept on your phone — please try again.';

  @override
  String get scanReviewSaveServerError =>
      'Something went wrong saving the room. The scan is kept on your phone — try again in a moment.';

  @override
  String scanReviewUploadFailed(String error) {
    return 'Scan files failed to upload: $error The room was saved; you can rescan later.';
  }

  @override
  String scanReviewThumbnailFailed(String error) {
    return 'Room preview failed to upload: $error The project card will show without an image.';
  }

  @override
  String scanReviewError(String error) {
    return 'Error: $error';
  }

  @override
  String scanReviewCeilingHeightValue(String h) {
    return '$h m';
  }

  @override
  String get pendingScanTitle => 'Unfinished scan found';

  @override
  String get pendingScanBody =>
      'You scanned a room earlier but left before tapping \"Continue\". Resume it now?';

  @override
  String get pendingScanResume => 'Resume';

  @override
  String get pendingScanDiscard => 'Discard';

  @override
  String get scanCategoryTable => 'Table';

  @override
  String get scanCategoryChair => 'Chair';

  @override
  String get scanCategorySofa => 'Sofa';

  @override
  String get scanCategoryBed => 'Bed';

  @override
  String get scanCategoryStorage => 'Storage';

  @override
  String get scanCategoryRefrigerator => 'Refrigerator';

  @override
  String get scanCategoryStove => 'Stove';

  @override
  String get scanCategorySink => 'Sink';

  @override
  String get scanCategoryToilet => 'Toilet';

  @override
  String get scanCategoryBathtub => 'Bathtub';

  @override
  String get scanCategoryWasher => 'Washing machine';

  @override
  String get scanCategoryTelevision => 'Television';

  @override
  String get scanCategoryFireplace => 'Fireplace';

  @override
  String get scanCategoryStairs => 'Stairs';

  @override
  String get scanCategoryOther => 'Other';

  @override
  String get scanBusy => 'The scanner is already running.';

  @override
  String get scanFailedRetry => 'Scanning failed. Please try again.';

  @override
  String scanErrorPrefixed(String message) {
    return 'Error: $message';
  }

  @override
  String get scanNotDetected => 'Room not detected. Please try again.';

  @override
  String get scanLidarUnavailableTitle => 'LiDAR unavailable';

  @override
  String get scanLidarUnavailableBody =>
      'LiDAR scanning only works on devices with LiDAR: iPhone Pro (12 Pro or newer) or iPad Pro. Add the room another way:';

  @override
  String get scanInProgress => 'Scanning room…';

  @override
  String get a11yQuantityDecrease => 'Decrease quantity';

  @override
  String get a11yQuantityIncrease => 'Increase quantity';

  @override
  String get a11yRemoveFromCart => 'Remove from cart';

  @override
  String get a11yAddToCart => 'Add to cart';

  @override
  String get a11yCallDealer => 'Call';

  @override
  String get a11yMessageDealer => 'Send message';

  @override
  String shopDealerPhoneUnavailable(String dealer) {
    return '$dealer: phone number not available yet';
  }

  @override
  String shopDealerMessageUnavailable(String dealer) {
    return 'Messaging with $dealer isn\'t available yet';
  }

  @override
  String get a11yEditProfile => 'Edit profile';

  @override
  String get a11yMastersListView => 'List view';

  @override
  String get settingsScreenTitle => 'Preferences';

  @override
  String get settingsNotificationsSectionTitle => 'Notifications';

  @override
  String get settingsPushNotificationsTitle => 'Push Notifications';

  @override
  String get settingsPushNotificationsSubtitle =>
      'Get updates about projects and contractors';

  @override
  String get settingsEmailDigestTitle => 'Email Digest';

  @override
  String get settingsEmailDigestSubtitle => 'Weekly summary of your projects';

  @override
  String get settingsMarketingEmailsTitle => 'Marketing Emails';

  @override
  String get settingsMarketingEmailsSubtitle =>
      'News about new features and offers';

  @override
  String get settingsUnitsDisplaySectionTitle => 'Units & Display';

  @override
  String get settingsMeasurementUnitsTitle => 'Measurement Units';

  @override
  String get settingsUnitMetric => 'Metric (m²)';

  @override
  String get settingsUnitImperial => 'Imperial (ft²)';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsLargeTextTitle => 'Large Text';

  @override
  String get settingsLargeTextSubtitle =>
      'Increase text size for better readability';

  @override
  String get settingsProjectSettingsSectionTitle => 'Project Settings';

  @override
  String get settingsAutoSaveTitle => 'Auto-Save Projects';

  @override
  String get settingsAutoSaveSubtitle =>
      'Automatically save your work as you progress';

  @override
  String get settingsCloudSyncTitle => 'Cloud Sync';

  @override
  String get settingsCloudSyncSubtitle =>
      'Sync projects across all your devices';

  @override
  String get settingsCloudSyncEnabledMessage => 'Cloud sync turned on';

  @override
  String get settingsCloudSyncDisabledMessage => 'Cloud sync turned off';

  @override
  String get settingsClearCacheTitle => 'Clear Cache';

  @override
  String get settingsClearCacheSubtitle => 'Free up storage space';

  @override
  String get settingsClearingCacheInProgress => 'Clearing...';

  @override
  String get settingsCacheClearedMessage => 'Cache cleared';

  @override
  String settingsCacheClearFailedMessage(String error) {
    return 'Couldn\'t clear cache: $error';
  }

  @override
  String get settingsPrivacySecuritySectionTitle => 'Privacy & Security';

  @override
  String get settingsPrivacyPolicyTitle => 'Privacy Policy';

  @override
  String get settingsPrivacyPolicySubtitle => 'Read our privacy policy';

  @override
  String get settingsTermsOfServiceTitle => 'Terms of Service';

  @override
  String get settingsTermsOfServiceSubtitle => 'Review terms and conditions';

  @override
  String settingsLinkOpenFailedMessage(String url) {
    return 'Couldn\'t open the link: $url';
  }

  @override
  String get settingsAboutSectionTitle => 'About';

  @override
  String get settingsAppVersionLabel => 'App Version';

  @override
  String get settingsBuildNumberLabel => 'Build Number';

  @override
  String get settingsCheckForUpdatesButton => 'Check for Updates';

  @override
  String get settingsUpdatesDialogTitle => 'Updates';

  @override
  String get settingsUpdatesDialogBody =>
      'You\'re on the latest version of the app.';

  @override
  String get settingsUpdatesDialogOk => 'OK';

  @override
  String get registerRoleTitle => 'Who are you?';

  @override
  String get roleUser => 'User';

  @override
  String get roleUserDesc => 'For my own renovation and design projects';

  @override
  String get roleShop => 'Shop owner';

  @override
  String get roleShopDesc => 'I sell furniture and materials';

  @override
  String get roleUsta => 'Craftsman';

  @override
  String get roleUstaDesc => 'I offer renovation services';

  @override
  String get businessApplyShopTitle => 'Shop application';

  @override
  String get businessApplyUstaTitle => 'Craftsman application';

  @override
  String get businessApplyIntro =>
      'Fill in your details. Once the admins review and approve, you will appear in the list.';

  @override
  String get businessFieldShopName => 'Shop name';

  @override
  String get businessFieldUstaName => 'Your name or team name';

  @override
  String get businessFieldTrade => 'Your trade';

  @override
  String get businessFieldDistrict => 'District';

  @override
  String get businessFieldPhone => 'Phone (+998...)';

  @override
  String get businessFieldTelegram => 'Telegram (optional)';

  @override
  String get businessFieldAddress => 'Address (street, building)';

  @override
  String get businessFieldLandmark => 'Landmark (optional)';

  @override
  String get businessErrorAddress => 'Enter the shop\'s address';

  @override
  String get shopLocationTitle => 'Shop on the map';

  @override
  String get shopLocationPick => 'Mark on the map (optional)';

  @override
  String get shopLocationChange => 'Change';

  @override
  String get shopLocationClear => 'Remove';

  @override
  String get shopLocationHint => 'Move the map so the pin sits on your shop';

  @override
  String get shopLocationConfirm => 'This is the place';

  @override
  String get shopLocationSet => 'Location set';

  @override
  String get businessFieldPriceMin => 'From';

  @override
  String get businessFieldPriceMax => 'Up to';

  @override
  String get businessFieldPriceTitle => 'Price (UZS)';

  @override
  String get businessSubmit => 'Submit application';

  @override
  String get businessSkip => 'Later';

  @override
  String get businessErrorName => 'Enter a name';

  @override
  String get businessErrorPhone => 'Enter the full phone number with +998';

  @override
  String get businessErrorPrice =>
      'The maximum price cannot be below the minimum';

  @override
  String get businessErrorExists => 'You already have this application';

  @override
  String get businessErrorFailed =>
      'Could not send the application. Please try again.';

  @override
  String get businessTitle => 'My business';

  @override
  String get businessShopSection => 'Shop';

  @override
  String get businessUstaSection => 'Craftsman profile';

  @override
  String get businessStatusPending => 'Under review';

  @override
  String get businessStatusApproved => 'Approved';

  @override
  String get businessStatusRejected => 'Rejected';

  @override
  String get businessPendingHint =>
      'Your application is with the admins. Once approved you will appear in the list.';

  @override
  String get businessApprovedHint => 'Your profile is visible in the list.';

  @override
  String get businessResubmit => 'Resubmit';

  @override
  String get businessComingProducts => 'Product management coming soon';

  @override
  String get businessComingRequests => 'Customer requests coming soon';

  @override
  String get businessLoadFailed => 'Could not load the data';

  @override
  String get profileMenuBusiness => 'My business';

  @override
  String get profileMenuBecomePartner => 'Join as a shop or craftsman';

  @override
  String get tradeElektrik => 'Electrician';

  @override
  String get tradeElektrikLoyihachi => 'Electrical designer';

  @override
  String get tradeSantexnik => 'Plumber';

  @override
  String get tradeMalyar => 'Painter';

  @override
  String get tradeOboy => 'Wallpaper installer';

  @override
  String get tradeLaminat => 'Laminate installer';

  @override
  String get tradeBrigada => 'Crew';

  @override
  String businessRejectedReason(String note) {
    return 'Reason: $note';
  }

  @override
  String get shopProductsTitle => 'My products';

  @override
  String get shopProductsEmpty =>
      'No products yet. Take a photo and add your first one.';

  @override
  String get shopProductsOpen => 'Manage products';

  @override
  String get shopProductVisible => 'Visible in the catalog';

  @override
  String get shopProductEdit => 'Edit';

  @override
  String get shopProductName => 'Name';

  @override
  String get shopProductPrice => 'Price (UZS)';

  @override
  String get shopProductSave => 'Save';

  @override
  String get shopProductDelete => 'Delete';

  @override
  String get shopProductDeleteConfirm =>
      'Delete this product? This cannot be undone.';

  @override
  String get shopProductCancel => 'Cancel';

  @override
  String get shopProductFailed => 'Could not complete the action. Try again.';

  @override
  String get shopProductNoPrice => 'No price set';

  @override
  String get wallpaperTabFurniture => '3D models';

  @override
  String get wallpaperTabWallpapers => 'Wallpapers';

  @override
  String get wallpapersEmpty =>
      'No wallpapers yet. Take a photo and add your first one.';

  @override
  String get wallpaperAddTitle => 'Add wallpaper';

  @override
  String get wallpaperEditTitle => 'Edit wallpaper';

  @override
  String get wallpaperPhotoHint =>
      'A flat photo where the wallpaper pattern is clearly visible. It is applied to the wall in the Studio.';

  @override
  String get wallpaperCleaning => 'Cleaning up the photo…';

  @override
  String get wallpaperCleaned => 'Cleaned';

  @override
  String get wallpaperOriginal => 'Original';

  @override
  String get wallpaperCleanedHint =>
      'Light evened out, glare reduced, edges meet on the wall. The pattern is unchanged.';

  @override
  String get wallpaperBrightness => 'Brightness';

  @override
  String get wallpaperRapport => 'Pattern repeat (cm)';

  @override
  String get wallpaperRapportHint =>
      'Enter the vertical distance between repeats. Leave blank if unknown.';

  @override
  String get wallpaperRapportInvalid => 'Enter a value from 1 to 200 cm.';

  @override
  String get wallpaperWidthHint =>
      'Enter the actual roll width. It sets the width of the pattern on the wall.';

  @override
  String get wallpaperPreserveTone => 'Photo brightness (100%)';

  @override
  String get wallpaperHighGain =>
      'Auto can wash out grey and silver tones. Choose 100% if the pattern fades.';

  @override
  String get wallpaperBrightnessHint =>
      'Match the actual wallpaper. At 100%, the photo keeps its brightness.';

  @override
  String get wallpaperBrightnessReset => 'Reset';

  @override
  String get wallpaperBrightnessAuto => 'Auto';

  @override
  String get wallpaperCleanFailed =>
      'Couldn\'t clean it up — the original will be used';

  @override
  String get wallpaperSavedPending =>
      'It will appear in the Studio once an admin approves it.';

  @override
  String get wallpaperUpdated => 'Saved';

  @override
  String get wallpaperWidth => 'Width (cm)';

  @override
  String get wallpaperLength => 'Roll length (m)';

  @override
  String get wallpaperWidthInvalid => 'Width must be 30 to 150 cm';

  @override
  String get wallpaperLengthInvalid => 'Length must be 1 to 50 m';

  @override
  String get wallpaperPriceInvalid => 'Price must be greater than 0';

  @override
  String get wallpaperNeedPhoto => 'Choose a wallpaper photo';

  @override
  String get wallpaperRemoved => 'Removed';

  @override
  String get wallpaperRestore => 'Restore';

  @override
  String get wallpaperDeleteConfirm => 'Remove this wallpaper from the Studio?';

  @override
  String get wallpaperFailed =>
      'Could not save the wallpaper. Please try again.';

  @override
  String wallpaperSize(String width, String length) {
    return '$width cm × $length m';
  }

  @override
  String get doorModelType => '3D doors';

  @override
  String get doorModelHint =>
      'Choose a .glb with one door leaf, no frame and the handle on the right when viewed from the front. After approval, press and hold a door in Studio to select the model.';

  @override
  String get doorModelPick => 'Choose .glb file';

  @override
  String get doorModelInvalid => 'Choose a GLB 2.0 door model.';

  @override
  String get doorModelWidth => 'Width (cm)';

  @override
  String get doorModelHeight => 'Height (cm)';

  @override
  String get doorModelDepth => 'Thickness (cm)';

  @override
  String get doorModelYaw => 'Model rotation';

  @override
  String get doorModelSizeError =>
      'Enter door width, height and thickness in centimetres.';

  @override
  String get doorModelSubmit => 'Submit door for review';

  @override
  String get doorModelFailed =>
      'Door upload failed. Check the file and dimensions.';

  @override
  String get doorModelPhoto => 'Catalogue photo (optional)';

  @override
  String get addProductTitle => 'New model';

  @override
  String get addProductPhotoHint =>
      'Take a clear photo of the furniture (a plain background works best). We build the 3D model.';

  @override
  String get addProductGallery => 'From gallery';

  @override
  String get addProductCamera => 'From camera';

  @override
  String get addProductCategory => 'Type';

  @override
  String get addProductRoom => 'Room';

  @override
  String get addProductRoomAll => 'All rooms';

  @override
  String get addProductPlacement => 'Placement';

  @override
  String get addProductSubmit => 'Build 3D model and add';

  @override
  String get addProductBuilding =>
      'Building the 3D model… about 1–2 minutes, keep the app open';

  @override
  String get addProductUploading => 'Adding the product to your shop…';

  @override
  String get addProductDone =>
      'Product added. It appears in the catalog once an admin approves it.';

  @override
  String get addProductNeedPhoto => 'Pick a photo first';

  @override
  String get addProductNeedName => 'Enter a name';

  @override
  String get addProductFailed =>
      'Could not build the 3D model. Try a different photo.';

  @override
  String get addProductUnavailable =>
      'The 3D model service is unavailable right now';

  @override
  String get addProductLimit =>
      'Today\'s limit is used up. Try again tomorrow.';

  @override
  String get addProductTooMany =>
      'Many products await approval. Wait for them to be reviewed.';

  @override
  String get categoryDivan => 'Sofa';

  @override
  String get categoryStol => 'Table';

  @override
  String get categoryStul => 'Chair';

  @override
  String get categoryKaravot => 'Bed';

  @override
  String get categoryShkaf => 'Wardrobe';

  @override
  String get categoryLampa => 'Lamp';

  @override
  String get categoryBoshqa => 'Other';

  @override
  String get roomMehmonxona => 'Living room';

  @override
  String get roomOshxona => 'Kitchen';

  @override
  String get roomYotoqxona => 'Bedroom';

  @override
  String get roomHammom => 'Bathroom';

  @override
  String get roomBalkon => 'Balcony';

  @override
  String get roomBolalar => 'Kids\' room';

  @override
  String get roomKabinet => 'Home study';

  @override
  String get wizardRoomTypeQuestion => 'What room is it?';

  @override
  String get wizardRoomTypeHint =>
      'Pick a type and the walls start at that room\'s usual size';

  @override
  String get scanReviewRoomType => 'Room type';

  @override
  String get scanReviewRoomTypeChange => 'Change';

  @override
  String get roomDahliz => 'Hallway';

  @override
  String get roomOfis => 'Office';

  @override
  String get roomSinf => 'Classroom';

  @override
  String get scanReviewRoomTypeUnknown =>
      'The scan couldn\'t tell the room type. Pick what room this is.';

  @override
  String get scanReviewRoomTypeRequired => 'Pick the room type first';

  @override
  String get placementPol => 'Floor';

  @override
  String get placementDevor => 'Wall';

  @override
  String get placementShift => 'Ceiling';

  @override
  String get ustaLeadsTitle => 'Customer requests';

  @override
  String get ustaLeadsOpen => 'Customer requests';

  @override
  String get ustaLeadsEmpty =>
      'No requests yet. They show up here when customers contact you with an estimate.';

  @override
  String get ustaLeadCall => 'Call';

  @override
  String get ustaLeadNoPhone => 'No phone given';

  @override
  String get ustaLeadClient => 'Customer';

  @override
  String ustaLeadEstimate(String total, int lines) {
    return 'Estimate: $total ($lines lines)';
  }

  @override
  String get leadStatusNew => 'New';

  @override
  String get leadStatusViewed => 'Viewed';

  @override
  String get leadStatusContacted => 'Contacted';

  @override
  String get leadStatusClosed => 'Closed';

  @override
  String get ustaLeadMarkViewed => 'Viewed';

  @override
  String get ustaLeadMarkContacted => 'Contacted';

  @override
  String get ustaLeadMarkClosed => 'Close';

  @override
  String get ustaEditOpen => 'Edit profile';

  @override
  String get ustaEditTitle => 'My craftsman profile';

  @override
  String get ustaEditSave => 'Save';

  @override
  String get ustaEditFailed => 'Could not save. Try again.';

  @override
  String get ustaLocationTitle => 'Location on the map';

  @override
  String get ustaLocationNone => 'No place chosen on the map';

  @override
  String get ustaLocationPrivacy =>
      'Customers see an approximate area, not your exact address.';

  @override
  String get ustaLocationPick => 'Pick on the map';

  @override
  String get ustaLocationChange => 'Change';

  @override
  String get locationPickerTitle => 'Choose the place';

  @override
  String get locationPickerHint => 'Tap the map where you work';

  @override
  String get locationPickerConfirm => 'Use this place';

  @override
  String get shopEditTitle => 'Shop profile';

  @override
  String get addProductMoreAngles => 'More angles (optional)';

  @override
  String get addProductMoreAnglesHint =>
      'Photos from the left, back and right make the 3D model more accurate.';

  @override
  String get addProductAngleLeft => 'Left';

  @override
  String get addProductAngleBack => 'Back';

  @override
  String get addProductAngleRight => 'Right';

  @override
  String get addProductAngleRemove => 'Remove';

  @override
  String get shopInquiriesTitle => 'Customer inquiries';

  @override
  String get shopInquiriesOpen => 'Inquiries';

  @override
  String shopInquiriesOpenWithNew(int count) {
    return 'Inquiries ($count new)';
  }

  @override
  String get shopInquiriesEmpty =>
      'No inquiries yet. When customers ask about your products they will show up here.';

  @override
  String shopInquiryProduct(String name) {
    return 'Product: $name';
  }

  @override
  String get shopStatsOpen => 'Statistics';

  @override
  String get shopStatsTitle => 'Shop statistics';

  @override
  String get shopStatsProducts => 'Products';

  @override
  String get shopStatsApproved => 'Approved';

  @override
  String get shopStatsPending => 'Pending review';

  @override
  String get shopStatsRejected => 'Rejected';

  @override
  String get shopStatsVisible => 'Visible in catalog';

  @override
  String get shopStatsInquiries => 'Inquiries';

  @override
  String get shopStatsNewInquiries => 'New inquiries';

  @override
  String get shopStatsPlacements => 'Times placed in rooms';

  @override
  String get shopStatsTop => 'Most used products';

  @override
  String get shopStatsTopEmpty => 'No data yet.';

  @override
  String get mastersSendFailed => 'Could not send. Try again.';

  @override
  String shopCheckoutUnlinkedLines(String names) {
    return 'Some cart items are not linked to a shop catalog item, so the order cannot be placed: $names. Remove them from the cart.';
  }

  @override
  String get shopPriceChangedTitle => 'Prices changed';

  @override
  String shopPriceChangedLine(String name, String oldPrice, String newPrice) {
    return '$name: $oldPrice → $newPrice';
  }

  @override
  String shopPriceChangedNewTotal(String total) {
    return 'New total: $total';
  }

  @override
  String get shopPriceChangedConfirm => 'Order at the new price';

  @override
  String shopOrderOutOfStock(String dealer, String items) {
    return '$dealer: out of stock now — $items. They stay in your cart.';
  }

  @override
  String shopOrderPartial(String dealer, String error) {
    return 'The order from $dealer was not accepted: $error The other orders were sent.';
  }

  @override
  String get shopOrdersTitle => 'Orders';

  @override
  String get shopOrdersOpen => 'Orders';

  @override
  String get shopOrdersEmpty =>
      'No orders yet. When customers order, they will show up here.';

  @override
  String get shopOrderMarkGathering => 'Mark as gathering';

  @override
  String get shopOrderMarkOnTheWay => 'Mark as on the way';

  @override
  String get shopOrderMarkDelivered => 'Mark as delivered';

  @override
  String shopOrderAddressLine(String value) {
    return 'Address: $value';
  }

  @override
  String shopOrderPaymentLine(String value) {
    return 'Payment: $value';
  }

  @override
  String get shopOrderPayCash => 'Cash (on delivery)';

  @override
  String get shopOrderPayCard => 'Card (to the courier on delivery)';

  @override
  String get tradePlitkachi => 'Tiler';

  @override
  String get tradeShtukatur => 'Plasterer';

  @override
  String get tradeGipsokartonchi => 'Drywall installer';

  @override
  String get tradeEshikOyna => 'Door & window installer';

  @override
  String get tradeIsitishKonditsioner => 'Heating & AC technician';

  @override
  String get tradeDemontaj => 'Demolition worker';

  @override
  String get ustaPortfolioOpen => 'Portfolio';

  @override
  String get ustaPortfolioTitle => 'My portfolio';

  @override
  String get ustaPortfolioEmpty =>
      'No work photos yet. Add the jobs you have done.';

  @override
  String get ustaPortfolioAdd => 'Add photo';

  @override
  String get ustaPortfolioCaption => 'Caption (optional)';

  @override
  String get ustaPortfolioUpload => 'Upload';

  @override
  String get ustaPortfolioDeleteConfirm =>
      'Delete this photo? This cannot be undone.';

  @override
  String get ustaPortfolioLoadFailed => 'Could not load the portfolio.';

  @override
  String ustaLeadMessage(String message) {
    return 'Client\'s message: $message';
  }

  @override
  String get profileMenuDeleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Your projects, photos, orders and any shop or usta profile will be deleted along with your account. This is permanent and cannot be undone.';

  @override
  String get deleteAccountPasswordLabel => 'Password';

  @override
  String get deleteAccountPasswordHint =>
      'If you sign in with a phone code, Google or Apple, leave this empty';

  @override
  String get deleteAccountDone => 'Your account was deleted';

  @override
  String scanFailedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get shopCategoryBoyoq => 'Paint';

  @override
  String get shopCategoryOboy => 'Wallpaper';

  @override
  String get shopCategoryLaminat => 'Laminate';

  @override
  String get shopCategoryKafel => 'Tiles';

  @override
  String get shopCategoryParket => 'Parquet';

  @override
  String get shopCategoryGips => 'Plaster';

  @override
  String get shopCategorySement => 'Cement';

  @override
  String get shopCategorySantexnika => 'Plumbing';

  @override
  String get shopCategoryElektr => 'Electrical';

  @override
  String get shopCategoryEshik => 'Doors';

  @override
  String get shopCategoryDeraza => 'Windows';

  @override
  String get tradeBoshqa => 'Other tradesperson';

  @override
  String get qualityTierEkonom => 'Economy';

  @override
  String get qualityTierStandart => 'Standard';

  @override
  String get qualityTierPremium => 'Premium';

  @override
  String get estimateOpen3dStudio => '3D Studio';

  @override
  String get actionDelete => 'Delete';

  @override
  String get mapAttribution => '© OpenStreetMap contributors';

  @override
  String get pushPromptTitle => 'Shall we notify you?';

  @override
  String get pushPromptBody =>
      'We\'ll tell you when your design is ready or your order status changes.';

  @override
  String get pushPromptYes => 'Yes';

  @override
  String get pushPromptLater => 'Later';

  @override
  String get settingsNotificationsTitle => 'Notifications';

  @override
  String get settingsNotificationsOn => 'On';

  @override
  String get settingsNotificationsOff => 'Off';

  @override
  String get pushChannelName => 'Andoza updates';

  @override
  String get sharePinTitle => 'Pinterest pin';

  @override
  String get sharePinChooseRoom => 'Which room is it for?';

  @override
  String get sharePinHint => 'The Studio\'s AI designer opens with this pin.';

  @override
  String get sharePinNoRooms => 'No rooms yet. Add one with \"+\" first.';

  @override
  String get sharePinNotPin => 'This is not a Pinterest pin link';

  @override
  String get sharePinNotPinHint =>
      'Open the pin in the Pinterest app and choose Share → Andoza AI.';

  @override
  String get furnitureStylesLabel => 'Styles';

  @override
  String get furnitureStylesAll => 'Suits every style';

  @override
  String get furnitureStyleNeoklassika => 'Neoclassical';

  @override
  String get furnitureStyleKlassik => 'Classic';

  @override
  String get furnitureStyleZamonaviy => 'Modern';

  @override
  String get furnitureStyleHitech => 'Hi-Tech';

  @override
  String get furnitureStyleMinimalist => 'Minimalist';

  @override
  String get furnitureStyleSkandinav => 'Scandinavian';

  @override
  String get furnitureStyleLoft => 'Loft';

  @override
  String get furnitureStyleMilliy => 'National';

  @override
  String get estimateFloorStandIn =>
      'No floor product is chosen, so the price is the shops\' median floor (approximate).';

  @override
  String get scanChoiceOneRoom => 'One room';

  @override
  String get scanChoiceFlat => 'Several rooms (apartment)';

  @override
  String get scanChoiceFlatHint =>
      'Scan the rooms one after another — they land in place on the plan';

  @override
  String get scanModeTitle => 'Scan type';

  @override
  String get scanModeSimpleTitle => 'Simple';

  @override
  String get scanModeSimpleBody => 'Room size, windows and doors';

  @override
  String get scanModeSimpleNote => 'Quicker: no photos taken';

  @override
  String get scanModeRealTitle => 'Real';

  @override
  String get scanModeRealBody =>
      'The room\'s real colours and equipment, a true-to-life 3D view';

  @override
  String get scanModeRealNote =>
      'Also photographs the walls, floor and ceiling';

  @override
  String get scanModeStart => 'Start scanning';

  @override
  String get scanNextRoom => 'Next room';

  @override
  String get scanFinish => 'Finish';

  @override
  String scanRoomN(int n) {
    return 'Room $n';
  }

  @override
  String get flatReviewTitle => 'Scanned rooms';

  @override
  String get flatReviewRoomName => 'Room name';

  @override
  String get flatReviewContinue => 'Open in the studio';

  @override
  String flatReviewPartial(int n) {
    return 'The scan stopped — $n rooms kept';
  }

  @override
  String flatReviewDropped(int n) {
    return '$n rooms could not be read and were left out';
  }

  @override
  String flatReviewSavedSome(int saved, int total) {
    return '$saved of $total rooms saved — scan the rest again';
  }

  @override
  String get loginWithApple => 'Sign in with Apple';

  @override
  String get loginAppleFailed =>
      'Couldn\'t sign in with Apple. Please try again.';

  @override
  String get reportAction => 'Report';

  @override
  String get reportTitle => 'Report';

  @override
  String get reportHint =>
      'What\'s wrong? Our moderators will review your report.';

  @override
  String get reportReasonSpam => 'Spam or advertising';

  @override
  String get reportReasonInappropriate => 'Inappropriate content';

  @override
  String get reportReasonFraud => 'Fraud or scam';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportDetails => 'Details (optional)';

  @override
  String get reportSend => 'Send';

  @override
  String get reportSent => 'Thanks! Your report has been sent.';

  @override
  String get blockUstaAction => 'Block';

  @override
  String get blockUstaTitle => 'Block this craftsman?';

  @override
  String get blockUstaBody => 'They will no longer appear on your map or list.';

  @override
  String get blockUstaConfirm => 'Block';

  @override
  String get blockUstaDone => 'Craftsman blocked';

  @override
  String get shopFurnitureSection => 'Furniture';

  @override
  String get shopFurnitureEstimatedPrice => 'Estimated price';

  @override
  String get shopFurnitureNoPrice => 'Price on request';

  @override
  String storePageOpen(String name) {
    return '$name shop';
  }

  @override
  String get storeLoadFailed => 'Couldn\'t open the shop';

  @override
  String get storeCall => 'Call';

  @override
  String get storeTelegram => 'Telegram';

  @override
  String get storeNoProducts => 'This shop has no products yet';

  @override
  String get storeReport => 'Report this shop';

  @override
  String get furnitureSize => 'Size';

  @override
  String furnitureSizeValue(String size) {
    return '$size cm';
  }

  @override
  String get furniturePlaceInRoom => 'Place in my room';

  @override
  String get furniturePickRoom => 'Which room?';

  @override
  String get furnitureNoRooms => 'Create or scan a room first';

  @override
  String get furnitureNoModel =>
      'This product has no 3D model, so it can\'t be placed in a room';

  @override
  String get furnitureLoadFailed => 'Couldn\'t open the product';

  @override
  String get profileMenuMebel => 'Furniture manufacturing';

  @override
  String get profileMenuMebelHint =>
      'For workshops: cabinet parts, edge banding and price';

  @override
  String get mebelExportFailed => 'Couldn\'t open the file';

  @override
  String get scanHintStart => 'Walk slowly around the room to scan it';

  @override
  String get scanCoachMoveCloser => 'Hold the phone closer to the wall';

  @override
  String get scanCoachMoveAway => 'Move the phone a little away from the wall';

  @override
  String get scanCoachSlowDown => 'You\'re moving too fast — slow down';

  @override
  String get scanCoachTurnOnLight => 'The room is dark — turn on the light';

  @override
  String get scanCoachLowTexture =>
      'This surface is too plain — point the camera elsewhere';

  @override
  String get scanCoachGood =>
      'Going well — keep walking around the room at this pace';

  @override
  String get scanCoachKeepGoing => 'Keep scanning';

  @override
  String get scanFinishHint => 'We\'re picking up the wall colours too';

  @override
  String scanWallCoverage(String done, String total) {
    return 'Wall colours: $done/$total';
  }

  @override
  String get scanGuideTitle => 'Point the camera at these walls for 2 seconds';

  @override
  String get scanGuideLeft => '← Turn left';

  @override
  String get scanGuideRight => 'Turn right →';

  @override
  String get scanGuideBehind => '↻ Turn around';

  @override
  String get scanGuideAhead => 'Face the wall from 1–3 m and hold still';

  @override
  String get scanGuideSkip => 'Skip';

  @override
  String get scanGuideFloorTitle => 'Look at the floor for 2 seconds';

  @override
  String get scanGuideFloor => '↓ Tilt the phone down at the floor';

  @override
  String get scanGuideCeilingTitle => 'Look at the ceiling for 2 seconds';

  @override
  String get scanGuideCeiling => '↑ Tilt the phone up at the ceiling';

  @override
  String get errorNoInternet =>
      'No internet connection. Check your connection.';

  @override
  String get errorTimeout => 'The server didn\'t respond. Try again.';

  @override
  String get errorValidation =>
      'Some of the details are invalid. Check them and try again.';

  @override
  String get errorSession => 'Your session has ended. Please sign in again.';

  @override
  String get errorForbidden => 'You aren\'t allowed to do this.';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorConflict =>
      'The data has changed in the meantime. Please try again.';

  @override
  String get errorServer =>
      'Something went wrong on the server. Try again a bit later.';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String get projectMenuTooltip => 'Project actions';

  @override
  String get projectRename => 'Rename';

  @override
  String get projectRooms => 'Rooms';

  @override
  String get projectDelete => 'Delete project';

  @override
  String get projectDefaultName => 'My home';

  @override
  String get projectRenameTitle => 'Project name';

  @override
  String get roomRenameTitle => 'Room name';

  @override
  String get projectDeleteTitle => 'Delete this project?';

  @override
  String projectDeleteBody(String name, int rooms) {
    return '“$name” and its $rooms rooms will be deleted for good. This can\'t be undone.';
  }

  @override
  String get roomDeleteTitle => 'Delete this room?';

  @override
  String roomDeleteBody(String name) {
    return '“$name” and its design will be deleted for good. This can\'t be undone.';
  }

  @override
  String roomMenuTooltip(String name) {
    return 'Actions for “$name”';
  }

  @override
  String get openingWidthCm => 'Width (cm)';

  @override
  String get openingHeightCm => 'Height (cm)';

  @override
  String get openingSillCm => 'Sill height (cm)';

  @override
  String get openingSave => 'Save';

  @override
  String get openingDelete => 'Delete';

  @override
  String openingSizeCm(String width, String height) {
    return '$width×$height cm';
  }

  @override
  String get openingOffsetCm => 'From the left (cm)';

  @override
  String get scanReviewOpeningsTitle => 'Doors and windows';

  @override
  String get scanReviewOpeningAdd => '+ Add';

  @override
  String get scanReviewPickWall => 'Which wall?';

  @override
  String get scanReviewOpeningsEmpty => 'No doors or windows yet';

  @override
  String get roomThumbnailScanBadge => 'SCAN';

  @override
  String get homeTourNewProjectTitle => 'New project';

  @override
  String get homeTourNewProjectBody =>
      'Scan the room with LiDAR, type its size or draw its shape';

  @override
  String get homeTourResumeTitle => 'Continue';

  @override
  String get homeTourResumeBody =>
      'Opens 3D Studio: pick floor, walls, furniture, plumbing and more right there';

  @override
  String get homeTourEstimateTitle => 'Estimate';

  @override
  String get homeTourEstimateBody =>
      'Roughly what the renovation will cost. The detailed estimate is in Studio';

  @override
  String get homeTourShopTitle => 'Shop';

  @override
  String get homeTourShopBody => 'Materials and furniture from stores';

  @override
  String get homeTourMastersTitle => 'Masters';

  @override
  String get homeTourMastersBody =>
      'Electricians, plumbers, tilers and other pros, on the map and in a list';

  @override
  String get homeTourHelpTitle => 'Guide';

  @override
  String get homeTourHelpBody => 'Replay this guide any time from here';

  @override
  String get tourNext => 'Next';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourDone => 'Got it';

  @override
  String get tourHelpTooltip => 'Guide';

  @override
  String tourStepOf(int current, int total) {
    return '$current/$total';
  }

  @override
  String get loginContinueAsGuest => 'Continue without signing up';

  @override
  String get loginContinueAsGuestHint =>
      'Your rooms are kept on this device as a guest.';

  @override
  String get guestSessionFailed =>
      'Couldn\'t connect right now. Try again or sign in.';

  @override
  String get guestSheetTitle => 'Sign up to use this';

  @override
  String get guestSheetBody => 'Your rooms stay and move to your account.';

  @override
  String get guestSheetSignUp => 'Sign up';

  @override
  String get guestSheetLater => 'Later';

  @override
  String get guestFeatureAiDesign => 'AI designer';

  @override
  String get guestFeatureAiBuild => 'AI builder';

  @override
  String get guestFeatureRender => 'Photoreal render';

  @override
  String get guestFeatureSmetaAsk => 'Question about the estimate';

  @override
  String get guestFeatureMebelAi => 'Furniture AI';

  @override
  String get guestFeaturePhotoModel => '3D model from a photo';

  @override
  String get guestFeatureContact => 'Contacting a pro or a shop';

  @override
  String get guestFeatureOrder => 'Ordering';

  @override
  String get guestFeatureWorkshopLink => 'Workshop link';

  @override
  String get guestFeatureBusiness => 'Seller and pro section';

  @override
  String get guestFeatureMarketPrices => 'Shop catalog prices';

  @override
  String get profileGuestTitle => 'Guest';

  @override
  String get profileGuestBody =>
      'You haven\'t signed up. If you delete the app, your rooms are lost.';

  @override
  String get profileGuestCta => 'Sign up or sign in';

  @override
  String get profileGuestDelete => 'Delete guest data';

  @override
  String get guestDeleteConfirm =>
      'All your rooms will be deleted. This can\'t be undone.';

  @override
  String guestMergedRooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rooms were added to your account',
      one: '$count room was added to your account',
    );
    return '$_temp0';
  }

  @override
  String get estimateGuestPricesNote =>
      'Prices are approximate. Sign up to get them refined.';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordUnavailable =>
      'Password reset isn\'t available in the app yet.';

  @override
  String get forgotPasswordUseSocial =>
      'If you created your account with Google or Apple, sign in with that button.';

  @override
  String get forgotPasswordContactSupport => 'Contact support';

  @override
  String get arScanDoor => 'Door';

  @override
  String get arScanWindow => 'Window';

  @override
  String get arScanOpeningTooNarrow => 'Too narrow — stretch it wider';

  @override
  String get arScanOpeningOverlap => 'There is already a door or window here';

  @override
  String get arScanAimWallBase =>
      'Move the target to the floor by the wall, under the door';

  @override
  String get arScanAddOpenings => 'Add doors and windows';

  @override
  String get arScanOpeningsDone => 'Done';

  @override
  String get arScanPlacePoint => 'Place point';

  @override
  String get arScanDoorStartHint =>
      'Put the target on the floor at one edge of the door, right by the wall';

  @override
  String get arScanWindowStartHint =>
      'Put the target on one corner of the window';

  @override
  String get arScanStretchHint =>
      'Turn the phone to the opposite corner, then tap “Confirm”';

  @override
  String get arScanAimWall => 'Aim the target at a wall';

  @override
  String get arScanOpeningTooShort => 'Too low — stretch it higher';

  @override
  String get arScanChooseDoorType => 'Choose the door type';

  @override
  String get arScanDoorTypeTitle => 'Door type';

  @override
  String get arScanDoorOrientationTitle => 'Which way the door opens';

  @override
  String get arScanDoorPictureHint =>
      'As you see the door from inside the room';

  @override
  String get arScanDoorKindOpening => 'Doorway (no door)';

  @override
  String get arScanDoorKindHinged => 'Single door';

  @override
  String get arScanDoorKindDoubleHinged => 'Double door';

  @override
  String get arScanDoorKindSliding => 'Sliding door';

  @override
  String get arScanDoorKindDoubleSliding => 'Double sliding door';

  @override
  String get arScanDoorLeftIn => 'Hinge left, opens into the room';

  @override
  String get arScanDoorRightIn => 'Hinge right, opens into the room';

  @override
  String get arScanDoorLeftOut => 'Hinge left, opens out';

  @override
  String get arScanDoorRightOut => 'Hinge right, opens out';

  @override
  String get arScanDoorRotationLeft => 'Hinge left, swings both ways';

  @override
  String get arScanDoorRotationRight => 'Hinge right, swings both ways';

  @override
  String get arScanDoorInside => 'Opens into the room';

  @override
  String get arScanDoorOutside => 'Opens out';

  @override
  String get arScanDoorBothWays => 'Swings both ways';

  @override
  String get arScanDoorSlideLeft => 'Slides to the left';

  @override
  String get arScanDoorSlideRight => 'Slides to the right';

  @override
  String get newProjectTaskSubtitle => 'How shall we add your room?';

  @override
  String get newProjectSelfTitle => 'I\'ll enter my room myself';

  @override
  String get newProjectSelfCaption => 'You type its width, length and height';

  @override
  String get newProjectSelfTime => 'About 1–2 minutes';

  @override
  String get newProjectAnyPhone => 'Any phone';

  @override
  String get newProjectSelfResult => '3D room and an approximate estimate';

  @override
  String get newProjectCameraTitle => 'I\'ll measure my room with the camera';

  @override
  String get newProjectCameraCaption => 'You move the phone around the room';

  @override
  String get newProjectCameraTime => 'About 2–5 minutes';

  @override
  String get newProjectCameraDeviceIphone => 'iPhone Pro (LiDAR)';

  @override
  String get newProjectCameraDeviceOk => 'Your phone is supported';

  @override
  String get newProjectCameraDeviceNoLidar => 'Needs iPhone 12 Pro or newer';

  @override
  String get newProjectCameraDeviceAndroid => 'A phone with ARCore';

  @override
  String get newProjectCameraResult => 'Exact shape, doors and windows';

  @override
  String get newProjectTemplateTitle =>
      'I\'ll start from a ready-made template';

  @override
  String get newProjectTemplateCaption => 'Pick a usual size, change it later';

  @override
  String get newProjectTemplateTime => 'About 30 seconds';

  @override
  String get newProjectTemplateResult => 'An approximate estimate right away';

  @override
  String get newProjectTimeLabel => 'Time';

  @override
  String get newProjectDeviceLabel => 'Device';

  @override
  String get newProjectResultLabel => 'Result';

  @override
  String get quickRoomTitle => 'Room size';

  @override
  String get quickRoomType => 'Room type';

  @override
  String get quickRoomWidth => 'Width (m)';

  @override
  String get quickRoomLength => 'Length (m)';

  @override
  String get quickRoomHeight => 'Height (m)';

  @override
  String quickRoomOutOfRange(String min, String max) {
    return 'Enter $min–$max m';
  }

  @override
  String get quickRoomFloorArea => 'floor area';

  @override
  String get quickRoomOpenings => 'Add doors and windows';

  @override
  String get quickRoomOpeningsHint =>
      'Optional: refines the estimate wall by wall';

  @override
  String get quickRoomDrawShape => 'Not a rectangle? Draw its shape';

  @override
  String get quickRoomStartDesign => 'Start designing (3D)';

  @override
  String get templatesTitle => 'Ready-made template';

  @override
  String get templatesFlatHeader => 'Whole flat (bare shell)';

  @override
  String templatesFlatName(int count) {
    return '$count-room flat';
  }

  @override
  String templatesFlatArea(String area, int rooms) {
    return '~$area m² · rooms: $rooms';
  }

  @override
  String get templatesRoomHeader => 'One room';

  @override
  String get templatesApproxNote =>
      'All approximate — change it later. The hallway is not included.';

  @override
  String get templatesCreating => 'Creating the flat…';

  @override
  String get templatesCreateFailed => 'Couldn\'t create the flat. Try again.';

  @override
  String get templateEstimateTitle => 'Flat estimate';

  @override
  String get templateEstimateTotal => 'Approximate total';

  @override
  String get templateEstimateNote =>
      'Approximate, from the template sizes. Change a room in the Studio and the estimate updates.';

  @override
  String get templateEstimateFailed => 'Couldn\'t calculate the estimate';

  @override
  String get templateEstimateHome => 'To the home screen';

  @override
  String get addTypeTitle => 'What are you adding?';

  @override
  String get addTypeFurniture => 'Furniture';

  @override
  String get addTypeFurnitureHint =>
      'Upload a furniture photo or a 3D door file';

  @override
  String get addTypeWallpaper => 'Wallpaper';

  @override
  String get addTypeWallpaperHint => 'Photo, price, roll size';

  @override
  String get sellerHomeTitle => 'My shop';

  @override
  String get sellerHomeSeeAll => 'See all';

  @override
  String get sellerHomeAdd => 'Add';

  @override
  String get wallpaperApprovedPhotoLocked =>
      'An approved wallpaper\'s photo can\'t be changed — add a new wallpaper.';

  @override
  String get wallpaperRejectedResubmit => 'Saving sends it back for review.';

  @override
  String get wizardWallLengthField => 'Exact length';

  @override
  String get quickRoomProjectName => 'Project name';

  @override
  String get guestStudioNudge =>
      'You\'re working as a guest. Sign up to keep your rooms in your account and open them on other devices.';

  @override
  String get navAddProduct => 'Add a product';

  @override
  String get sellerModeToBuyer => 'Switch to buyer mode';

  @override
  String get sellerModeToBuyerHint => 'Studio and your projects';

  @override
  String get sellerModeToSeller => 'Back to seller mode';

  @override
  String get sellerModeToSellerHint => 'Your shop, products and orders';

  @override
  String get ustaModeToUsta => 'Back to master mode';

  @override
  String get ustaModeToUstaHint => 'Requests, portfolio and your projects';

  @override
  String get sellerPanelStats => 'Statistics';

  @override
  String get sellerPanelOrdersEmpty => 'No orders yet';

  @override
  String sellerPanelOrderItems(int count) {
    return '$count item(s)';
  }

  @override
  String get sellerStatCatalog => 'In catalog';

  @override
  String get sellerStatReview => 'In review';

  @override
  String get sellerStatInquiries => 'Inquiries';

  @override
  String get sellerStatPlacements => 'In rooms';

  @override
  String sellerAttentionRejected(int count) {
    return '$count product(s) rejected — take a look';
  }

  @override
  String get sellerProductsFilterAll => 'All';

  @override
  String get sellerProductsFilterEmpty => 'No products with this status';

  @override
  String get sellerProductNoPrice => 'No price';

  @override
  String navBadgeSemantic(String label, int count) {
    return '$label, $count new';
  }

  @override
  String get navOrders => 'Orders';

  @override
  String get navInquiries => 'Inquiries';

  @override
  String get navAddWork => 'Add work';

  @override
  String get navAddWorkSemantic => 'Add a work to the portfolio';

  @override
  String get navAddWorkShort => 'Work';

  @override
  String get navNewProjectShort => 'Project';

  @override
  String get ustaPanelStatNew => 'New';

  @override
  String get ustaPanelStatTotal => 'All requests';

  @override
  String get ustaPanelStatPortfolio => 'Portfolio';

  @override
  String get ustaPanelRecent => 'Latest requests';

  @override
  String get ustaPanelNoLeads => 'No requests yet';

  @override
  String get ustaPanelNoLeadsHint =>
      'Customers write sooner when the portfolio is full';

  @override
  String get ustaPanelPortfolioEmpty =>
      'Add photos of your work — customers choose by them';

  @override
  String get ustaPanelProjects => 'My projects';

  @override
  String get ustaPanelRejectedFix => 'Fix and resubmit';

  @override
  String get portfolioUploading => 'Uploading…';

  @override
  String get portfolioUploaded => 'Work added to the portfolio';

  @override
  String get appModeHintSeller =>
      'You now have the seller menu. Switch to buyer mode in Profile or with the badge at the top';

  @override
  String get appModeHintUsta =>
      'You now have the master menu. Switch to buyer mode in Profile or with the badge at the top';

  @override
  String get appModeBuyer => 'Buyer';

  @override
  String get appModeSeller => 'Seller';

  @override
  String get appModeUsta => 'Master';

  @override
  String get appModeSheetTitle => 'Choose a mode';

  @override
  String get appModeSwitcherTooltip => 'Switch mode';

  @override
  String get scanReviewScreenSetAside => 'Looks like a TV, not added';

  @override
  String scanReviewScreensNote(int count) {
    return '$count windows that look like a TV were left out of the plan. If one is a real window, tap «It\'s a window».';
  }

  @override
  String get scanReviewKeepWindow => 'It\'s a window';

  @override
  String scanReviewCeilingScanned(String value) {
    return 'Scan: $value';
  }

  @override
  String scanReviewArea(String area) {
    return '$area m²';
  }

  @override
  String get furnitureTypeOshxona => 'Kitchen';

  @override
  String get furnitureTypeKaravot => 'Bedroom';

  @override
  String get furnitureTypeDivan => 'Sofa / armchair';

  @override
  String get furnitureTypeStol => 'Table';

  @override
  String get furnitureTypeStul => 'Chair';

  @override
  String get furnitureTypeShkaf => 'Wardrobe / shelving';

  @override
  String get furnitureTypeBolalar => 'Kids';

  @override
  String get furnitureTypeOfis => 'Office';

  @override
  String get furnitureTypeHammom => 'Bathroom';

  @override
  String get furnitureTypeLampa => 'Chandeliers & lamps';

  @override
  String get furnitureTypeBoshqa => 'Other';

  @override
  String get addProductType => 'Type';

  @override
  String get addProductNeedType => 'Select a model type';

  @override
  String get finishAddTileTitle => 'Add tile';

  @override
  String get finishAddBoardTitle => 'Add parquet / laminate';

  @override
  String get finishEditTitle => 'Edit product';

  @override
  String get finishPhotoHint =>
      'Photograph the surface up close, in even light';

  @override
  String get finishNeedPhoto => 'Add a photo';

  @override
  String get finishFinish => 'Finish';

  @override
  String get finishGlossy => 'Glossy';

  @override
  String get finishMatte => 'Matte';

  @override
  String get finishNeedFinish => 'Pick the finish';

  @override
  String get finishSize => 'Size';

  @override
  String get finishSizeOther => 'Other';

  @override
  String get finishSizeW => 'Width, cm';

  @override
  String get finishSizeH => 'Length, cm';

  @override
  String get finishNeedSize => 'Pick the size';

  @override
  String get finishSizeInvalid => '5 to 200 cm';

  @override
  String get finishWhere => 'Where';

  @override
  String get finishPol => 'Floor';

  @override
  String get finishDevor => 'Wall';

  @override
  String get finishBoth => 'Floor and wall';

  @override
  String get finishNeedWhere => 'Pick where it goes';

  @override
  String get finishPrice => 'Price, so\'m/m²';

  @override
  String get finishNeedPrice => 'Enter the price';

  @override
  String get finishPriceInvalid => '1,000 to 20,000,000 so\'m';

  @override
  String get finishBoardType => 'Type';

  @override
  String get finishParket => 'Parquet';

  @override
  String get finishLaminat => 'Laminate';

  @override
  String get finishNeedBoardType => 'Pick the type';

  @override
  String get finishThickness => 'Thickness, mm (optional)';

  @override
  String get finishThicknessInvalid => '2 to 30 mm';

  @override
  String get photoPickFailed => 'Could not open the photo. Tap again.';

  @override
  String get finishFaceSize => 'Floor size in the photo (optional)';

  @override
  String get finishFaceHint =>
      'How much floor the photo shows, mm. The Studio lays the photo at this size.';

  @override
  String get finishFaceW => 'Width, mm';

  @override
  String get finishFaceH => 'Length, mm';

  @override
  String get finishFaceInvalid => 'Width and length together, 50–5000 mm';

  @override
  String get finishSentForReview => 'Sent for review';

  @override
  String get finishUpdated => 'Saved';

  @override
  String get finishPhotoLocked =>
      'An approved product\'s photo cannot change — add a new one.';

  @override
  String get finishRejectedResubmit =>
      'Rejected. Saving sends it back for review.';

  @override
  String get finishRecheckTitle => 'Review again';

  @override
  String get finishRecheckBody =>
      'Changing the price or a property sends the product back for review';

  @override
  String get finishRecheckConfirm => 'Continue';

  @override
  String get finishFailed => 'Could not save. Try again.';

  @override
  String get addTypeTile => 'Tile';

  @override
  String get addTypeTileHint => 'Glossy or matte, size, price per m²';

  @override
  String get addTypeBoard => 'Parquet / laminate';

  @override
  String get addTypeBoardHint => 'Parquet or laminate, price per m²';

  @override
  String get shopTabFinishes => 'Tile, parquet, paint';

  @override
  String get shopFinishesEmpty => 'No tile, parquet or paint yet';

  @override
  String shopFinishSize(String w, String h) {
    return '$w×$h cm';
  }

  @override
  String shopFinishThickness(String mm) {
    return '$mm mm';
  }

  @override
  String get shopFinishDeleteTitle => 'Delete this product?';

  @override
  String get shopFinishAdd => 'Tile, parquet, paint';

  @override
  String get addTypePaint => 'Paint';

  @override
  String get addTypePaintHint => 'Wall paint: colour, can, price';

  @override
  String get paintAddTitle => 'Add paint';

  @override
  String get paintEditTitle => 'Edit paint';

  @override
  String get paintPhotoHint => 'A photo of the can — optional';

  @override
  String get paintColor => 'Colour';

  @override
  String get paintColorHex => 'Colour code (#RRGGBB)';

  @override
  String get paintNeedColor => 'Pick the colour';

  @override
  String get paintHexInvalid => 'Only 0–9 and A–F, as #RRGGBB, e.g. #F5F0E8';

  @override
  String get paintHexHint => '6 characters: 0–9 and A–F';

  @override
  String get paintFinish => 'Finish';

  @override
  String get paintSatin => 'Satin';

  @override
  String get paintPack => 'Can size';

  @override
  String get paintNeedPack => 'Enter the can size';

  @override
  String get paintPackInvalid => 'From 0.1 to 100';

  @override
  String get paintLitre => 'litre';

  @override
  String get paintKg => 'kg';

  @override
  String get paintPrice => 'Price per can, so\'m';

  @override
  String get paintBrand => 'Brand (optional)';

  @override
  String get paintCoverageLitre => 'm² per litre (optional)';

  @override
  String get paintCoverageKg => 'm² per kg';

  @override
  String get paintCoverageHint =>
      'From the can\'s label, for one coat. The estimate uses it';

  @override
  String get paintNeedCoverage => 'For a kg can, enter m² per kg';

  @override
  String get paintCoverageInvalid => 'From 1 to 30 m²';

  @override
  String get addTypeDoor => 'Door';

  @override
  String get addTypeDoorHint => 'Photo, size, type, price';

  @override
  String get addTypeWindow => 'Window';

  @override
  String get addTypeWindowHint => 'Photo, size, frame, price';

  @override
  String get openingDoorAddTitle => 'Add a door';

  @override
  String get openingDoorEditTitle => 'Edit door';

  @override
  String get openingWindowAddTitle => 'Add a window';

  @override
  String get openingWindowEditTitle => 'Edit window';

  @override
  String get openingDoorPhotoHint =>
      'Photograph the door straight on, all of it: the Studio lays this photo on the door leaf';

  @override
  String get openingWindowPhotoHint =>
      'Photograph the window straight on, all of it: the Studio lays this photo in the window';

  @override
  String get openingSizeHint =>
      'The Studio offers it on openings of about this size (±10 cm)';

  @override
  String get openingWidth => 'Width, mm';

  @override
  String get openingHeight => 'Height, mm';

  @override
  String get openingNeedWidth => 'Enter the width';

  @override
  String get openingNeedHeight => 'Enter the height';

  @override
  String openingSizeInvalid(int min, int max) {
    return '$min to $max mm';
  }

  @override
  String get openingDoorKind => 'How it opens';

  @override
  String get doorKindHinged => 'Single hinged';

  @override
  String get doorKindDoubleHinged => 'Double hinged';

  @override
  String get doorKindSliding => 'Sliding';

  @override
  String get doorKindDoubleSliding => 'Double sliding';

  @override
  String get openingNeedDoorKind => 'Pick how it opens';

  @override
  String get openingDoorUse => 'Door type';

  @override
  String get doorUseInterior => 'Interior';

  @override
  String get doorUseEntrance => 'Entrance';

  @override
  String get openingNeedDoorUse => 'Pick interior or entrance';

  @override
  String get openingWindowScheme => 'Opening scheme';

  @override
  String get windowSchemeFixed => 'Fixed';

  @override
  String get windowSchemeCasement => 'Casement';

  @override
  String get windowSchemeTiltTurn => 'Tilt and turn';

  @override
  String get windowSchemeSliding => 'Sliding';

  @override
  String get openingNeedScheme => 'Pick the opening scheme';

  @override
  String get openingFrame => 'Frame';

  @override
  String get frameMaterialPvc => 'PVC';

  @override
  String get frameMaterialAluminum => 'Aluminium';

  @override
  String get frameMaterialWood => 'Wood';

  @override
  String get openingNeedFrame => 'Pick the frame';

  @override
  String get openingGlazing => 'Glazing';

  @override
  String openingGlazingN(int n) {
    return '$n panes';
  }

  @override
  String get openingNeedGlazing => 'Pick the glazing';

  @override
  String get openingColor => 'Colour (optional)';

  @override
  String get openingPrice => 'Price per piece, so\'m';

  @override
  String get addTypeCeiling => 'Ceiling';

  @override
  String get addTypeCeilingHint =>
      'Film, plasterboard, profile, strip, cornice';

  @override
  String get ceilingTypeTitle => 'Which ceiling material?';

  @override
  String get ceilingFilm => 'Stretch film';

  @override
  String get ceilingFilmHint => 'Price per m², finish, colour';

  @override
  String get ceilingBoard => 'Plasterboard';

  @override
  String get ceilingBoardHint => 'Sheet size, price per sheet';

  @override
  String get ceilingProfile => 'Profile';

  @override
  String get ceilingProfileHint => 'Length, price per piece';

  @override
  String get ceilingStrip => 'LED strip';

  @override
  String get ceilingStripHint => 'Roll length, price';

  @override
  String get ceilingCornice => 'Cornice';

  @override
  String get ceilingCorniceHint => 'Strip length, colour, price';

  @override
  String get ceilingFinish => 'Finish';

  @override
  String get ceilingFilmMatte => 'Matte';

  @override
  String get ceilingFilmGlossy => 'Glossy';

  @override
  String get ceilingNeedFinish => 'Choose the finish';

  @override
  String get ceilingColor => 'Colour';

  @override
  String get ceilingColorOptional => 'Colour (optional)';

  @override
  String get ceilingNeedColor => 'Choose the colour';

  @override
  String get ceilingSheetHint => 'One sheet\'s size, mm. Usually 1200×2500.';

  @override
  String get ceilingThickness => 'Thickness, mm (optional)';

  @override
  String get ceilingThicknessInvalid => 'Between 6 and 25 mm';

  @override
  String get ceilingLength => 'Length, m';

  @override
  String get ceilingLengthHint =>
      'The length of one piece (roll, strip). If you sell by the metre, enter 1.';

  @override
  String get ceilingNeedLength => 'Enter the length';

  @override
  String get ceilingPricePerM2 => 'Price, so\'m/m²';

  @override
  String get ceilingPricePerSheet => 'Price, so\'m/sheet';

  @override
  String get ceilingPricePerPiece => 'Price, so\'m/piece';

  @override
  String get ceilingPhotoHint =>
      'A photo is optional: the Studio shows the name, price and colour.';

  @override
  String ceilingAddTitle(String kind) {
    return 'Add: $kind';
  }

  @override
  String ceilingEditTitle(String kind) {
    return 'Edit: $kind';
  }

  @override
  String ceilingLengthInvalid(String min, String max) {
    return 'Between $min and $max m';
  }

  @override
  String get addTypeElectrical => 'Electrical';

  @override
  String get addTypeElectricalHint => 'Sockets, switches, cable, panel, lights';

  @override
  String get elecTypeTitle => 'Which electrical product?';

  @override
  String get elecSocket => 'Socket';

  @override
  String get elecSocketHint => 'Type, colour, price';

  @override
  String get elecSwitch => 'Switch';

  @override
  String get elecSwitchHint => '1 or 2 keys, price';

  @override
  String get elecCable => 'Cable';

  @override
  String get elecCableHint => 'Cross-section, price per metre';

  @override
  String get elecPanel => 'Distribution panel';

  @override
  String get elecPanelHint => 'Modules, price';

  @override
  String get elecLight => 'Light fixture';

  @override
  String get elecLightHint => 'Studio light type, price';

  @override
  String get elecVariant => 'Type';

  @override
  String get elecNeedVariant => 'Choose the type';

  @override
  String get elecSocketSingle => 'Single';

  @override
  String get elecSocketDouble => 'Double';

  @override
  String get elecSocketMedia => 'Media (TV, internet)';

  @override
  String get elecSocketPower => 'Cooker (32 A)';

  @override
  String get elecSocketIp44 => 'Moisture-proof (IP44)';

  @override
  String get elecSwitchOne => '1 key';

  @override
  String get elecSwitchTwo => '2 keys';

  @override
  String get elecCableSection => 'Cross-section (3-core cable)';

  @override
  String get elecNeedSection => 'Choose the cross-section';

  @override
  String get elecCableSectionHint =>
      '3×6 mm² prices the cooker line; the others the room\'s ordinary wiring.';

  @override
  String get elecPanelModules => 'Number of modules';

  @override
  String get elecNeedModules => 'Enter the number of modules';

  @override
  String get elecModulesInvalid => 'Between 2 and 72';

  @override
  String get elecLightType => 'Light type';

  @override
  String get elecLightTypeHint =>
      'When someone places this light type in the Studio, they can pick yours.';

  @override
  String get elecPricePerMetre => 'Price, so\'m/metre';

  @override
  String get elecPhotoHint =>
      'A photo is optional: the Studio shows the name, price and your shop.';

  @override
  String elecModulesN(int n) {
    return '$n modules';
  }

  @override
  String get lightPendant => 'Pendant';

  @override
  String get lightChandelier => 'Chandelier';

  @override
  String get lightCeiling => 'Ceiling light';

  @override
  String get lightDownlight => 'Downlight';

  @override
  String get lightSpotlight => 'Spotlight';

  @override
  String get lightIes => 'IES spot';

  @override
  String get lightLedPanel => 'LED panel';

  @override
  String get lightLedLinear => 'LED linear';

  @override
  String get lightTrack => 'Track';

  @override
  String get lightLedTrack => 'LED track light';

  @override
  String get lightBra => 'Wall sconce';

  @override
  String get lightBath => 'Bathroom light';

  @override
  String get lightFloorLamp => 'Floor lamp';

  @override
  String get addTypePlumbing => 'Plumbing';

  @override
  String get addTypePlumbingHint => 'Mixer, trap, water heater, towel rail';

  @override
  String get plumbTypeTitle => 'Which plumbing part?';

  @override
  String get plumbMixer => 'Mixer';

  @override
  String get plumbMixerHint => 'Basin, kitchen, bath, shower, bidet';

  @override
  String get plumbTrap => 'Trap and drain';

  @override
  String get plumbTrapHint => 'Traps, floor drain, toilet connector';

  @override
  String get plumbRail => 'Towel rail';

  @override
  String get plumbRailHint => 'Water or electric, with its size';

  @override
  String get plumbHeater => 'Water heater';

  @override
  String get plumbHeaterHint => 'Its tank in litres';

  @override
  String get plumbFrame => 'WC frame';

  @override
  String get plumbFrameHint => 'For a wall-hung toilet';

  @override
  String get plumbPart => 'Taps and other parts';

  @override
  String get plumbPartHint => 'Tap, hose, collector, meter, filter';

  @override
  String get plumbVariant => 'What it is for';

  @override
  String get plumbVariantHint => 'Prices exactly this line of the estimate';

  @override
  String get plumbMixerBasin => 'Basin';

  @override
  String get plumbMixerKitchen => 'Kitchen sink';

  @override
  String get plumbMixerBath => 'Bath and shower';

  @override
  String get plumbMixerShower => 'Shower';

  @override
  String get plumbMixerBidet => 'Hygienic (bidet)';

  @override
  String get plumbTrapBasin => 'Basin trap';

  @override
  String get plumbTrapKitchen => 'Kitchen sink trap';

  @override
  String get plumbTrapBath => 'Bath trap';

  @override
  String get plumbTrapShower => 'Shower tray trap';

  @override
  String get plumbTrapFloor => 'Floor drain';

  @override
  String get plumbTrapToilet => 'Toilet pan connector';

  @override
  String get plumbTrapWasher => 'Washing machine trap';

  @override
  String get plumbTrapDish => 'Dishwasher trap';

  @override
  String get plumbRailWater => 'Water';

  @override
  String get plumbRailElectric => 'Electric';

  @override
  String get plumbPartTapWasher => 'Washing machine tap';

  @override
  String get plumbPartTapDish => 'Dishwasher tap';

  @override
  String get plumbPartHose => 'Supply hose';

  @override
  String get plumbPartCollector => 'Water collector';

  @override
  String get plumbPartMeter => 'Water meter';

  @override
  String get plumbPartFilter => 'Coarse filter';

  @override
  String get plumbPartReducer => 'Pressure reducer';

  @override
  String get plumbPartCheckValve => 'Check valve';

  @override
  String get plumbRailSize => 'Size (width × height, mm)';

  @override
  String get plumbRailSizeHint => 'The Studio\'s towel rail sizes';

  @override
  String get plumbNeedSize => 'Choose the size';

  @override
  String get plumbVolume => 'Tank, litres';

  @override
  String get plumbNeedVolume => 'Enter the tank size';

  @override
  String get plumbVolumeInvalid => 'Must be 10–300 litres';

  @override
  String get plumbPhotoHint =>
      'Photo optional: the Studio shows the name, price and your shop';

  @override
  String get plumbColorChrome => 'Chrome';

  @override
  String get plumbColorBlack => 'Black';

  @override
  String get plumbColorGold => 'Gold';

  @override
  String get plumbColorWhite => 'White';

  @override
  String get plumbColorBronze => 'Bronze';

  @override
  String get plumbColorGraphite => 'Graphite';

  @override
  String plumbVolumeN(int n) {
    return '$n L';
  }

  @override
  String get addTypePlinth => 'Skirting board';

  @override
  String get addTypePlinthHint => 'MDF, PVC, wood, aluminium';

  @override
  String get addTypeRadiator => 'Radiator';

  @override
  String get addTypeRadiatorHint => 'Aluminium, bimetal, steel panel';

  @override
  String get prMaterial => 'Material';

  @override
  String get prNeedMaterial => 'Choose the material';

  @override
  String get prBodyMdf => 'MDF';

  @override
  String get prBodyPvc => 'PVC';

  @override
  String get prBodyWood => 'Wood';

  @override
  String get prBodyAluminum => 'Aluminium';

  @override
  String get prBodyPolyurethane => 'Polyurethane';

  @override
  String get prBodyBimetal => 'Bimetal';

  @override
  String get prBodySteel => 'Steel panel';

  @override
  String get prHeight => 'Height, mm';

  @override
  String get prThickness => 'Thickness, mm';

  @override
  String get prWidth => 'Width, mm';

  @override
  String get prLength => 'Length of one piece, m';

  @override
  String get prPlinthHint =>
      'The Studio draws the skirting at this size. Selling by the metre? Enter a length of 1.';

  @override
  String get prNeedHeight => 'Enter the height';

  @override
  String get prNeedThickness => 'Enter the thickness';

  @override
  String get prNeedWidth => 'Enter the width';

  @override
  String get prNeedLength => 'Enter the length';

  @override
  String prRangeMm(int min, int max) {
    return 'Must be $min–$max mm';
  }

  @override
  String get prLengthInvalid => 'Must be 0.5–4 m';

  @override
  String get prSections => 'Number of sections';

  @override
  String get prSectionsHint =>
      'How many sections one piece has. Selling per section? Enter 1: the estimate counts sections.';

  @override
  String get prNeedSections => 'Enter the number of sections';

  @override
  String get prSectionsInvalid => 'Must be 1–40';

  @override
  String get prPanelHint => 'The Studio draws the radiator this wide.';

  @override
  String get prHeat => 'Heat output, W (optional)';

  @override
  String get prHeatInvalid => 'Must be 50–10000 W';

  @override
  String get prColorWhite => 'White';

  @override
  String get prColorCream => 'Cream';

  @override
  String get prColorWalnut => 'Walnut';

  @override
  String get prColorWenge => 'Wenge';

  @override
  String get prColorGrey => 'Grey';

  @override
  String get prColorBlack => 'Black';

  @override
  String get prColorAnthracite => 'Anthracite';

  @override
  String prSectionsN(int n) {
    return '$n sections';
  }

  @override
  String prHeatN(int n) {
    return '$n W';
  }

  @override
  String get addTypeBuilding => 'Building materials';

  @override
  String get addTypeBuildingHint =>
      'Plaster, putty, primer, tile adhesive, grout, waterproofing…';

  @override
  String get bmTypeTitle => 'Which material?';

  @override
  String get bmPlaster => 'Plaster';

  @override
  String get bmPlasterHint => 'Bag, kg';

  @override
  String get bmPutty => 'Putty';

  @override
  String get bmPuttyHint => 'Bag, kg';

  @override
  String get bmPrimer => 'Primer';

  @override
  String get bmPrimerHint => 'Can or bag, l or kg';

  @override
  String get bmTileGlue => 'Tile adhesive';

  @override
  String get bmTileGlueHint => 'Bag, kg';

  @override
  String get bmGrout => 'Grout';

  @override
  String get bmGroutHint => 'Pack, kg, with its colour';

  @override
  String get bmMastic => 'Waterproofing mastic';

  @override
  String get bmMasticHint => 'Bucket, kg';

  @override
  String get bmTape => 'Waterproofing tape';

  @override
  String get bmTapeHint => 'Roll, m';

  @override
  String get bmSkinali => 'Glass backsplash (skinali)';

  @override
  String get bmSkinaliHint => 'Price per m²';

  @override
  String get bmScreed => 'Screed mix';

  @override
  String get bmScreedHint => 'Bag, kg';

  @override
  String get bmSilicone => 'Sanitary silicone';

  @override
  String get bmSiliconeHint => 'Tube';

  @override
  String get bmPhotoHint =>
      'A photo is optional: the Studio list shows the name, pack, shop and price.';

  @override
  String get bmPackKg => 'Pack size, kg';

  @override
  String get bmPackSize => 'Pack size';

  @override
  String get bmTapeLength => 'Roll length, m';

  @override
  String get bmNeedPack => 'Enter the pack size';

  @override
  String bmPackInvalid(String min, String max, String unit) {
    return 'Must be $min–$max $unit';
  }

  @override
  String bmConsumption(String unit) {
    return 'Per m², $unit (optional)';
  }

  @override
  String get bmConsumptionPlasterHint =>
      'For a 10 mm layer. It is on the pack. Left empty, the estimate uses its own norm.';

  @override
  String get bmConsumptionLitreHint =>
      'It is on the pack. Required for a primer in litres.';

  @override
  String get bmConsumptionLitre => 'Per m², l';

  @override
  String get bmConsumptionHint =>
      'It is on the pack. Left empty, the estimate uses its own norm.';

  @override
  String get bmNeedConsumptionLitre =>
      'For a primer in litres, enter the litres per m²';

  @override
  String get bmPricePerBag => 'Price per bag';

  @override
  String get bmPricePerPack => 'Price per pack';

  @override
  String get bmPricePerRoll => 'Price per roll';

  @override
  String get bmPricePerM2 => 'Price per m²';

  @override
  String get bmPricePerTube => 'Price per tube';

  @override
  String get bmColorWhite => 'White';

  @override
  String get bmColorLightGrey => 'Light grey';

  @override
  String get bmColorGrey => 'Grey';

  @override
  String get bmColorAnthracite => 'Anthracite';

  @override
  String get bmColorBeige => 'Beige';

  @override
  String get bmColorBlack => 'Black';

  @override
  String bmConsumptionN(String n, String unit) {
    return '$n $unit/m²';
  }

  @override
  String get paintEnamelNote =>
      'The name says «enamel» or «ПФ-115»: such enamel is for metal and wood, and the Studio leaves it out of the wall paint list.';

  @override
  String get sellerTourAddTitle => 'Add a product';

  @override
  String get sellerTourAddBody =>
      'First pick its type: furniture, wallpaper, tile and flooring, paint, doors and windows, ceiling, electrical, plumbing, skirting, radiator or building material. Then add photos, price and size';

  @override
  String get sellerTourModerationTitle => 'Review';

  @override
  String get sellerTourModerationBody =>
      'A new product is reviewed first. Once approved, buyers see it in the Shop and in the 3D Studio';

  @override
  String get sellerTourStatusTitle => 'Status';

  @override
  String get sellerTourStatusBody =>
      'Each product shows its status: In review, Approved or Rejected. «See all» filters them by status';

  @override
  String get demoVideoSectionTitle => 'Guide videos';

  @override
  String get demoVideoProfileHint =>
      'For homeowners, shop owners and craftsmen';

  @override
  String get demoVideoRoleUser => 'Homeowner';

  @override
  String get demoVideoRoleSeller => 'Shop owner (seller)';

  @override
  String get demoVideoRoleUsta => 'Craftsman';

  @override
  String get demoVideoError =>
      'Couldn\'t load the video. Check your connection and try again.';

  @override
  String get demoVideoPlay => 'Play';

  @override
  String get demoVideoPause => 'Pause';

  @override
  String get demoVideoPanelTooltip => 'Guide video';

  @override
  String get updateForcedTitle => 'Install the new version';

  @override
  String get updateForcedBody =>
      'This version of the app no longer works. Update it to continue.';

  @override
  String get updateButton => 'Update';

  @override
  String get updateAvailableTitle => 'New version available';

  @override
  String updateAvailableBody(String version) {
    return 'Andoza AI $version is out, with fixes and new features. Update now.';
  }

  @override
  String get updateLater => 'Later';

  @override
  String get updateDownloaded => 'Update downloaded';

  @override
  String get updateRestart => 'Restart';
}
