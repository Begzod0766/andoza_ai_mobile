// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Andoza AI';

  @override
  String get actionRetry => 'Повторить попытку';

  @override
  String get actionBack => 'Назад';

  @override
  String get actionNext => 'Далее';

  @override
  String get actionContinue => 'Продолжить';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get actionSave => 'Сохранить';

  @override
  String get actionClose => 'Закрыть';

  @override
  String get actionDone => 'Готово';

  @override
  String get navHome => 'Главная';

  @override
  String get navShop => 'Магазин';

  @override
  String get navMasters => 'Мастера';

  @override
  String get navProfile => 'Профиль';

  @override
  String get loginEmailHint => 'Email';

  @override
  String get loginPasswordHint => 'Пароль';

  @override
  String get loginShowPassword => 'Показать пароль';

  @override
  String get loginHidePassword => 'Скрыть пароль';

  @override
  String get loginButton => 'Войти';

  @override
  String get loginEmptyFields => 'Пожалуйста, заполните все поля';

  @override
  String get brandName => 'AndozaAI';

  @override
  String get navAddProject => 'Добавить новый проект';

  @override
  String get loginPhoneLabel => 'Номер телефона';

  @override
  String get loginPhoneSubtitle => 'Для входа требуется номер телефона';

  @override
  String get loginPhoneHint => '90 123 45 67';

  @override
  String get loginPhoneSmsHint => 'SMS-код будет отправлен на этот номер';

  @override
  String get loginSendOtp => 'Отправить код';

  @override
  String get loginOtpInfoBox =>
      'На указанный номер будет отправлен 6-значный код. Если SMS не приходит, повторите попытку через 2-3 минуты.';

  @override
  String get loginWithUsername => 'Войти по имени пользователя';

  @override
  String get loginCodeSentTitle => '✓ Код отправлен';

  @override
  String get loginCodeSentSuffix => ' — отправим 6-значный код на этот номер';

  @override
  String get loginVerify => 'Подтвердить';

  @override
  String get loginResend => 'Отправить повторно';

  @override
  String loginResendCountdown(int seconds) {
    return 'Отправить повторно ($seconds с)';
  }

  @override
  String get loginBackArrow => '← Назад';

  @override
  String get loginSignIn => 'Вход';

  @override
  String get loginUsernameHint => 'Имя пользователя';

  @override
  String get loginPasswordLabel => 'Пароль';

  @override
  String get loginNoAccount => 'Нет аккаунта? ';

  @override
  String get loginRegister => 'Регистрация';

  @override
  String get loginNameHint => 'Имя (необязательно)';

  @override
  String get loginConfirmPasswordHint => 'Подтвердите пароль';

  @override
  String get loginHaveAccount => 'Уже есть аккаунт? ';

  @override
  String get loginWithGoogle => 'Войти через Google';

  @override
  String get loginGoogleFailed =>
      'Не удалось войти через Google. Попробуйте ещё раз.';

  @override
  String get loginOr => 'или';

  @override
  String get loginTagline => 'Проекты ремонта и интерьера в одном месте';

  @override
  String loginVersion(String version) {
    return 'AndozaAI v$version';
  }

  @override
  String get loginErrorInvalidPhone =>
      'Неверный номер телефона. Например: 90 123 45 67';

  @override
  String get loginErrorServer => 'Ошибка сервера. Попробуйте снова.';

  @override
  String get loginErrorInvalidCode => 'Код неверный или устарел.';

  @override
  String get loginErrorCredentialsRequired =>
      'Имя пользователя и пароль обязательны.';

  @override
  String get loginErrorWrongCredentials =>
      'Неверное имя пользователя или пароль.';

  @override
  String get loginErrorUsernameShort =>
      'Имя пользователя должно содержать не менее 3 символов.';

  @override
  String get loginErrorUsernameLong =>
      'Имя пользователя должно быть не длиннее 50 символов.';

  @override
  String get loginErrorPasswordShort =>
      'Пароль должен содержать не менее 6 символов.';

  @override
  String get loginErrorPasswordMismatch => 'Пароли не совпадают.';

  @override
  String get loginErrorUsernameTaken => 'Это имя пользователя уже занято.';

  @override
  String get loginErrorRegisterFailed => 'Ошибка при регистрации.';

  @override
  String get homeWelcome => 'Добро пожаловать';

  @override
  String homeGreetingNamed(String name) {
    return 'Привет, $name! 👋';
  }

  @override
  String get homeGreeting => 'Привет! 👋';

  @override
  String get homeEmptyTitle => 'Добавьте свою первую комнату';

  @override
  String get homeEmptyMessage => 'Проектов пока нет — начните новый проект';

  @override
  String get homeEmptyAction => '+ Добавить проект';

  @override
  String get homeQuickActions => 'Быстрые действия';

  @override
  String get homeQuickScan => 'Сканировать комнату';

  @override
  String get homeQuickEstimate => 'Смета';

  @override
  String get homeQuickDealers => 'Дилеры';

  @override
  String get homeProjectsLoadError => 'Не удалось загрузить проекты';

  @override
  String get homeLoadMore => 'Показать ещё';

  @override
  String get homeLegendExisting => 'Имеется (не учитывается)';

  @override
  String get homeLegendNeeded => 'Нужно (дельта)';

  @override
  String get homeResume => 'Продолжить';

  @override
  String get homeNoRoomYet => 'В этом проекте пока нет комнаты';

  @override
  String homeStageProgress(int current, int total) {
    return 'Этап $current/$total';
  }

  @override
  String get studioStageDemontaj => 'Демонтаж';

  @override
  String get studioStageQuvurlar => 'Трубы';

  @override
  String get studioStageSuvoq => 'Штукатурка';

  @override
  String get studioStageShpaklovka => 'Шпаклёвка';

  @override
  String get studioStageBoyoq => 'Краска/Обои';

  @override
  String get studioStagePol => 'Пол';

  @override
  String get studioStageMontaj => 'Монтаж';

  @override
  String get studioStageJihozlar => 'Сантехприборы';

  @override
  String get studioStageChiroq => 'Светильники';

  @override
  String get studioStageMebel => 'Мебель';

  @override
  String get homeStagePickerTitle => 'Выберите этап';

  @override
  String homeStageOption(int index, int total, String label) {
    return 'Этап $index/$total · $label';
  }

  @override
  String get homeStageSaveError => 'Не удалось сохранить этап';

  @override
  String homeRoomCount(int count) {
    return '$count комн.';
  }

  @override
  String get homeStatAreaLabel => 'Площадь';

  @override
  String get homeStatModelsLabel => '3D модель';

  @override
  String get homeStatEstimateLabel => 'Смета';

  @override
  String homeAreaValue(String area) {
    return '$area м²';
  }

  @override
  String homeEstimateMln(String amount) {
    return '$amount млн';
  }

  @override
  String get homeStatDash => '—';

  @override
  String get stageSuvoq => 'штукатурка';

  @override
  String get stageShpaklovka => 'шпаклёвка';

  @override
  String get stageBoyoqOboi => 'краска/обои';

  @override
  String get stagePol => 'пол';

  @override
  String get stageMebel => 'мебель';

  @override
  String get stageElektr => 'электрика';

  @override
  String get stageYoruglik => 'освещение';

  @override
  String get stageSantexnika => 'сантехника';

  @override
  String get commonYes => 'Да';

  @override
  String get commonNo => 'Нет';

  @override
  String get shopCartTooltip => 'Корзина';

  @override
  String get shopSearchHint => 'Поиск материалов...';

  @override
  String get shopFilterAll => 'Все';

  @override
  String get shopInProjectTag => 'В проекте';

  @override
  String get shopMaterialsTitle => 'Материалы проекта';

  @override
  String shopMaterialsAutoCalc(String area, int count) {
    return 'Приложение автоматически рассчитало на основе вашего проекта — $area м², $count этапов';
  }

  @override
  String get shopSelectedRoomNotLoaded =>
      'Размеры выбранной комнаты ещё не загружены';

  @override
  String get shopAddAllToCart => 'Выбранное в корзину';

  @override
  String get shopSelectRoomLabel => 'Для какой комнаты?';

  @override
  String shopSelectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get shopOfficialDealer => '✓ Официальный дилер';

  @override
  String shopProjectNeed(String quantity, String unit) {
    return 'Для вашего проекта нужно ~$quantity $unit';
  }

  @override
  String get shopQuantityLabel => 'Количество:';

  @override
  String shopQuantityTotal(String price) {
    return 'Итого: $price';
  }

  @override
  String get shopQuantityEnterTitle => 'Введите количество';

  @override
  String get shopQuantityEditHint => 'Нажмите, чтобы ввести количество';

  @override
  String get shopUnitM2 => 'м²';

  @override
  String get shopUnitM => 'м';

  @override
  String get shopUnitRoll => 'рулон';

  @override
  String get shopUnitBag => 'мешок';

  @override
  String get shopUnitPiece => 'шт.';

  @override
  String get shopUnitSheet => 'лист';

  @override
  String get shopUnitLitre => 'л';

  @override
  String get shopUnitSet => 'компл.';

  @override
  String get shopUnitKg => 'кг';

  @override
  String get currencySom => 'сум';

  @override
  String get shopSpecCoverage => 'Покрытие';

  @override
  String get shopSpecDryingTime => 'Время высыхания';

  @override
  String get shopSpecWashable => 'Моющийся';

  @override
  String shopWhereToBuy(String name) {
    return 'Где купить — $name';
  }

  @override
  String shopPriceFromDealer(String dealer) {
    return 'Цена от $dealer';
  }

  @override
  String get shopAddedToCart => 'Добавлено в корзину';

  @override
  String shopAddToCartPrice(String price) {
    return 'Добавить в корзину · $price';
  }

  @override
  String get shopDealerCompareTitle => 'Сравнение дилеров';

  @override
  String get shopFilterCheapest => 'Самый дешёвый';

  @override
  String get shopFilterOfficial => 'Официальный дилер';

  @override
  String get shopFilterFastest => 'Самый быстрый';

  @override
  String get shopBestRibbon => 'ЛУЧШЕЕ';

  @override
  String shopDeliveryDays(String district, int days) {
    return '$district · доставка за $days дн.';
  }

  @override
  String get shopSelect => 'Выбрать';

  @override
  String get shopCartTitle => 'Корзина';

  @override
  String get shopCartEmpty => 'Корзина пуста';

  @override
  String get shopMaterials => 'Материалы';

  @override
  String get shopDelivery => 'Доставка';

  @override
  String get shopDeliveryByAgreement => 'По договорённости с магазином';

  @override
  String get shopGrandTotal => 'Итоговая сумма';

  @override
  String get shopCheckout => 'Оформить заказ';

  @override
  String get shopCheckoutTitle => 'Оформление заказа';

  @override
  String get shopDeliveryAddress => 'Адрес доставки';

  @override
  String get shopAddressHint => 'Город, район, улица, дом';

  @override
  String get shopPhoneHint => 'Номер телефона';

  @override
  String get shopPaymentMethod => 'Способ оплаты';

  @override
  String get shopPaymentCashTitle => 'Наличными (при доставке)';

  @override
  String get shopPaymentCashHint =>
      'В приложении деньги не списываются. Вы оплачиваете курьеру при доставке.';

  @override
  String get shopPlaceOrder => 'Оформить заказ';

  @override
  String get shopOrderSummary => 'Сводка заказа';

  @override
  String shopOrderSaveError(String error) {
    return 'Ошибка сохранения заказа на сервере: $error';
  }

  @override
  String get shopOrderStatusTitle => 'Статус заказа';

  @override
  String get shopOrderContents => 'Состав заказа';

  @override
  String get shopTotal => 'Итого';

  @override
  String get shopMasterNotified => 'Мастер уведомлён';

  @override
  String get shopHandToMaster => 'Передать мастеру';

  @override
  String get shopBackToShop => 'Вернуться в магазин';

  @override
  String get mastersNotFound => 'Мастер не найден';

  @override
  String get unsavedChangesTitle => 'Несохранённые изменения';

  @override
  String get unsavedChangesBody => 'Если выйти, введённые данные пропадут.';

  @override
  String get unsavedChangesLeave => 'Выйти';

  @override
  String get unsavedChangesStay => 'Остаться';

  @override
  String get roomSaveFailed =>
      'Комната не сохранилась на сервере. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get newProjectArScanTitle => 'Измерить камерой';

  @override
  String get newProjectArScanCaption => 'Отметьте углы пола камерой';

  @override
  String get arScanFindFloor =>
      'Наведите телефон на пол и медленно поводите им';

  @override
  String get arScanCornersHint =>
      'Наведите прицел на следующий угол и добавьте его';

  @override
  String get arScanAddCorner => 'Добавить угол';

  @override
  String get arScanUndo => 'Отменить';

  @override
  String get arScanSnapToFirst => 'Подойдите к первому углу — контур замкнётся';

  @override
  String get arScanAimCeiling =>
      'Наклоните телефон вверх и дотяните линию до потолка';

  @override
  String get arScanConfirm => 'Подтвердить';

  @override
  String get arScanExit => 'Выйти';

  @override
  String get arScanExitConfirm =>
      'Прервать измерение? Отмеченные углы пропадут.';

  @override
  String get arScanTrackingLost =>
      'Мало света или телефон двигался слишком быстро';

  @override
  String get arScanFloorHint =>
      'Попробуйте при лучшем свете, наведите на ковёр или пол с узором';

  @override
  String get arScanCornersLost =>
      'Некоторые углы потерялись — отметьте их снова';

  @override
  String get arScanNoFloorHere => 'Прицел не на полу — наклоните телефон ниже';

  @override
  String get arScanKeepMeasuring => 'Продолжить измерение';

  @override
  String get arScanBaseHint =>
      'Наведите прицел на угол, где стена встречается с полом';

  @override
  String get arScanStart => 'Начать';

  @override
  String get arScanCloseRoom => 'Замкнуть комнату';

  @override
  String get arScanCreatePlan => 'Создать план';

  @override
  String get arScanDoneHint =>
      'Комната готова. Если есть ошибка, вернитесь кнопкой ↶';

  @override
  String get arScanPerimeter => 'Периметр';

  @override
  String get arScanArea => 'Площадь';

  @override
  String get arScanVolume => 'Объём';

  @override
  String get arScanUnitCm => 'см';

  @override
  String get arScanUnitM => 'м';

  @override
  String get arScanRescan => 'Измерить заново';

  @override
  String get arScanNotInstalled =>
      'Для измерения камерой нужны «Сервисы Google Play для AR»';

  @override
  String get arScanInstall => 'Установить';

  @override
  String get arScanCameraDenied =>
      'Разрешите доступ к камере, чтобы измерить комнату';

  @override
  String get arScanOpenSettings => 'Открыть настройки';

  @override
  String get arScanUnsupported =>
      'На этом телефоне измерение камерой недоступно. Нарисуйте комнату или введите размеры.';

  @override
  String get arScanFailed => 'Не удалось измерить. Попробуйте ещё раз.';

  @override
  String get arScanRejected_too_few_corners => 'Нужно минимум 3 угла';

  @override
  String get arScanRejected_self_intersecting =>
      'Стены пересекаются — отмечайте углы по порядку';

  @override
  String get arScanRejected_wall_too_long =>
      'Одна стена длиннее 30 м — угол отмечен не там';

  @override
  String get scanReviewArcoreAccuracy =>
      'Измерение камерой: возможна погрешность ±3–5%, важные стены проверьте рулеткой';

  @override
  String get shopNoResults => 'Ничего не найдено';

  @override
  String get shopSearchResultsTitle => 'Результаты поиска';

  @override
  String get shopFilterForProject => 'Подходит проекту';

  @override
  String get shopFilterRating => 'Рейтинг';

  @override
  String get shopRecentSearches => 'Недавние запросы';

  @override
  String get shopRecentClear => 'Очистить';

  @override
  String get shopSearchForProject => 'Для вашего проекта';

  @override
  String get shopSearchCategories => 'Категории';

  @override
  String get mastersPopularTrades => 'Часто ищут';

  @override
  String get mastersTopRated => 'Мастера с лучшим рейтингом';

  @override
  String get mastersOnMap => 'На карте';

  @override
  String mastersJobsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count работ',
      few: '$count работы',
      one: '$count работа',
    );
    return '$_temp0';
  }

  @override
  String mastersPriceFrom(String price) {
    return 'от $price';
  }

  @override
  String shopResultCount(int count) {
    return '$count результатов';
  }

  @override
  String get commonVerifiedBadge => '✓ Подтверждён';

  @override
  String get mastersSearchHint => 'Какой мастер нужен?';

  @override
  String mastersAreaDistance(String area, String distance) {
    return '$area · ~$distance км';
  }

  @override
  String get mastersViewProfile => 'Смотреть профиль';

  @override
  String get mastersStatRating => 'рейтинг';

  @override
  String get mastersStatJobs => 'работ';

  @override
  String get mastersPortfolio => 'Портфолио';

  @override
  String get mastersPortfolioEmpty => 'Пока нет фотографий портфолио';

  @override
  String get mastersServices => 'Услуги';

  @override
  String mastersServiceTrade(String trade) {
    return 'Работы: $trade';
  }

  @override
  String get mastersServiceConsultation => 'Консультация';

  @override
  String get mastersLocation => 'Расположение';

  @override
  String get mastersSendEstimate => 'Отправить смету';

  @override
  String get mastersSendMessage => 'Написать сообщение';

  @override
  String mastersSendConfirmTitle(String name) {
    return 'Отправить ваш проект мастеру $name?';
  }

  @override
  String get mastersProjectPickTitle => 'По какому проекту?';

  @override
  String get mastersNoProjects =>
      'У вас пока нет проектов. Заявка уйдёт без проекта: мастер договорится с вами по телефону.';

  @override
  String get mastersProjectsLoadFailed => 'Не удалось загрузить проекты';

  @override
  String mastersProjectSummaryValue(String area, String price) {
    return '$area м² · $price';
  }

  @override
  String get mastersCommentHint => 'Комментарий (необязательно)';

  @override
  String get phoneErrorInvalid =>
      'Неверный номер телефона. Пример: +998 90 123 45 67';

  @override
  String get mastersPhoneLabel => 'Ваш номер телефона';

  @override
  String get mastersEstimateNote =>
      'Мастер рассмотрит смету и предложит свою цену';

  @override
  String get mastersEstimateSent => 'Смета отправлена';

  @override
  String get mastersSend => 'Отправить';

  @override
  String get profileDefaultName => 'Пользователь';

  @override
  String get profileComingSoon => 'Скоро';

  @override
  String get profileStatProjects => 'проектов';

  @override
  String get profileStatOrders => 'заказов';

  @override
  String get profileStatSaved => 'сэкономлено';

  @override
  String profileSavedMln(String amount) {
    return '$amount млн';
  }

  @override
  String get profileMenuProjects => 'Мои проекты';

  @override
  String get profileMenuOrders => 'Мои заказы';

  @override
  String get profileMenuSavedDesigns => 'Сохранённые дизайны';

  @override
  String get profileMenuAddresses => 'Мои адреса';

  @override
  String get profileMenuPaymentMethods => 'Способы оплаты';

  @override
  String get profileMenuLanguage => 'Язык';

  @override
  String get profileMenuSettings => 'Настройки';

  @override
  String get profileMenuHelp => 'Помощь';

  @override
  String get profileMenuLogout => 'Выйти';

  @override
  String get profileLanguageUzbek => 'Узбекский';

  @override
  String get profileFilterOngoing => 'В процессе';

  @override
  String get profileFilterFinished => 'Завершён';

  @override
  String get profileProjectsEmptyTitle => 'Проектов пока нет';

  @override
  String get profileProjectsEmptyMessage => 'Начните свой первый проект';

  @override
  String get profileProjectsEmptyAction => '+ Новый проект';

  @override
  String profileProjectMeta(int count, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count комнат',
      many: '$count комнат',
      few: '$count комнаты',
      one: '$count комната',
    );
    return '$_temp0 · $details';
  }

  @override
  String get profileOrdersEmptyTitle => 'Заказов нет';

  @override
  String get profileOrdersEmptyMessage =>
      'Здесь появятся ваши покупки из магазина';

  @override
  String get orderStepAccepted => 'Принят';

  @override
  String get orderStepGathering => 'Собирается';

  @override
  String get orderStepOnTheWay => 'В пути';

  @override
  String get orderStepDelivered => 'Доставлен';

  @override
  String get orderStepCancelled => 'Отменён';

  @override
  String get orderStepUnknown => 'Статус не определён';

  @override
  String orderCancelReason(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get orderCancelledMessage => 'Этот заказ отменён.';

  @override
  String get orderUnknownStatusMessage =>
      'Не удалось показать статус заказа. Обновите приложение.';

  @override
  String get profileSavedDesignsEmptyTitle => 'Сохранённых дизайнов нет';

  @override
  String get profileSavedDesignsEmptyMessage =>
      'Сохраняйте понравившиеся дизайны здесь';

  @override
  String get onboardingDemoTitle => 'Демо-гид';

  @override
  String get onboardingDemoStep1 =>
      'Добавьте комнату: отсканируйте LiDAR, введите размеры или нарисуйте её форму';

  @override
  String get onboardingDemoStep2 =>
      'В сканере выберите режим: «Простой» (размеры, двери, окна) или «Реальный» (настоящие цвета и предметы); в конце подтвердите тип комнаты';

  @override
  String get onboardingDemoStep3 =>
      'В 3D Студии отметьте текущее состояние комнаты: в смету войдёт только то, что меняется';

  @override
  String get onboardingDemoStep4 =>
      'Нажмите на стену или пол и выберите материал и мебель; розетки, свет и сантехника тоже в Студии';

  @override
  String get onboardingDemoStep5 =>
      'Посмотрите смету и купите материалы в магазине';

  @override
  String get onboardingDemoWatchVideo => 'Смотреть видео';

  @override
  String get onboardingDemoTryMyself => 'Попробую сам';

  @override
  String get interiorWallpaperAdded => '✓ Обои добавлены в библиотеку';

  @override
  String interiorUploadFailed(String error) {
    return 'Не удалось загрузить: $error';
  }

  @override
  String get interiorWallpaperLibrary => 'Библиотека обоев';

  @override
  String get interiorUploading => 'Загружается…';

  @override
  String get interiorUploadImage => 'Загрузить изображение';

  @override
  String get interiorNoWallpapers =>
      'Обоев пока нет — загрузите первое изображение';

  @override
  String get estimateTitlePrefix => 'Смета ремонта';

  @override
  String get estimateDefaultRoomName => 'Гостиная';

  @override
  String estimatePdfFailed(String error) {
    return 'Не удалось загрузить PDF: $error';
  }

  @override
  String get estimateSomeWork => 'Часть работ';

  @override
  String get estimateStageFallback => 'Этап';

  @override
  String get estimateFloorUnpriced =>
      'Тип пола выбран, но товар не выбран — пол не вошёл в смету.';

  @override
  String get estimateFloorPick => 'Выбрать пол';

  @override
  String get estimateAdjust => 'Настройка сметы';

  @override
  String get estimateApproxTotal => 'Приблизительная общая стоимость';

  @override
  String get estimateLabor => 'Рабочая сила';

  @override
  String estimateSavingsBanner(String label, String amount) {
    return '$label уже было — вы сэкономили $amount';
  }

  @override
  String get estimateExcludedNote => 'у вас уже есть — не учтено';

  @override
  String get estimateZeroSom => '0 сум';

  @override
  String get estimatePreparingPdf => 'Подготавливается…';

  @override
  String get estimateBuyFromShops => 'Купить в магазинах';

  @override
  String get estimateSendToMaster => 'Отправить мастеру';

  @override
  String get estimateMaterialsTotal => 'Итого материалы';

  @override
  String get estimateStageTotal => 'Итого по этапу';

  @override
  String get estimateAddMaterialsToCart => 'Материалы в корзину';

  @override
  String get estimateQualityLevel => 'Уровень качества';

  @override
  String get estimateExcludeLabor => 'Не включать рабочую силу';

  @override
  String get estimateDiySubtitle => 'Сделаю сам — учитываются только материалы';

  @override
  String estimateDeltaSavings(String stage) {
    return 'Экономия дельты ($stage)';
  }

  @override
  String get estimateNewTotal => 'Новый итог';

  @override
  String get estimateSaveEstimate => 'Сохранить смету';

  @override
  String get studioAiDesignerInStudio => 'AI-дизайнер (3D Студия)';

  @override
  String get studioAiDesigner => 'AI-дизайнер';

  @override
  String get studioAiApplied => '✓ Изменения AI применены';

  @override
  String studioApplyFailed(String error) {
    return 'Не удалось применить: $error';
  }

  @override
  String get studioAiHint =>
      'Например: \"Покрась стены в тёплый бежевый и добавь диван\"';

  @override
  String get studioAiStyleLabel => 'Стиль (необязательно)';

  @override
  String get studioGenerating => 'Обрабатывается…';

  @override
  String get studioGenerate => 'Создать';

  @override
  String studioActionLabel(String name) {
    return 'Действие: $name';
  }

  @override
  String studioDoneLabel(String name) {
    return 'Выполнено: $name';
  }

  @override
  String studioAiNoResponse(String message) {
    return 'AI пока не смог ответить.\n$message';
  }

  @override
  String studioChangeCeiling(String height) {
    return 'Высота потолка: $height м';
  }

  @override
  String studioChangeSurfaces(int count) {
    return '$count материалов поверхности';
  }

  @override
  String studioChangeWalls(int count) {
    return '$count размеров стен';
  }

  @override
  String studioChangeFurniture(int count) {
    return '$count предметов мебели';
  }

  @override
  String studioChangeLights(int count) {
    return '$count светильников';
  }

  @override
  String get studioApply => 'Применить';

  @override
  String get studioLoginRequired => 'Войдите в систему, чтобы открыть студию.';

  @override
  String get studioLoading => 'Студия загружается…';

  @override
  String studioLoadFailed(String error) {
    return 'Студия не загрузилась: $error';
  }

  @override
  String get studioWebViewTitle => '3D Студия';

  @override
  String get actionPrev => 'Назад';

  @override
  String get roomDefaultName => 'Комната';

  @override
  String get myRoomDefaultName => 'Моя комната';

  @override
  String get ceilingHeightLabel => 'Высота потолка';

  @override
  String get measureLength => 'Длина';

  @override
  String get openingAddSpaced => 'Дверь / Окно добавить';

  @override
  String get openingTypeDoor => 'Дверь';

  @override
  String get openingTypeWindow => 'Окно';

  @override
  String get openingTypeBalcony => 'Балконная дверь';

  @override
  String get openingSizeLabel => 'Размер (см)';

  @override
  String get openingSizeOther => 'Другой размер…';

  @override
  String get openingPositionLabel => 'Положение вдоль стены';

  @override
  String get openingAddToWall => 'Добавить к стене';

  @override
  String get newProjectTitle => 'Новый проект';

  @override
  String get newProjectSubtitle => 'Как хотите добавить комнату?';

  @override
  String get newProjectWizardTitle => '3D Мастер';

  @override
  String get newProjectWizardCaption => 'Введите размеры комнаты';

  @override
  String get newProjectLidarTitle => 'LiDAR сканер';

  @override
  String get newProjectLidarCaption => 'Отсканируйте комнату с LiDAR';

  @override
  String get newProjectDrawTitle => 'Нарисуйте сами';

  @override
  String get newProjectDrawCaption => 'Нарисуйте комнату пальцем';

  @override
  String summaryOpeningsCount(int count) {
    return '$count шт.';
  }

  @override
  String get roomSetupDefaultProjectName => 'Ремонт гостиной';

  @override
  String get roomSetupWallLabelA => 'Стена A';

  @override
  String get roomSetupWallLabelB => 'Стена B';

  @override
  String get roomSetupWallLabelC => 'Стена C';

  @override
  String get roomSetupWallLabelD => 'Стена D';

  @override
  String get roomSetupWallLabelFallback => 'Стена';

  @override
  String get wizardTitle => 'Новая комната';

  @override
  String get wizardCeilingQuestion => 'Высота потолка?';

  @override
  String get wizardCeilingHint => 'Обычно в диапазоне 2.5–3.2 метра';

  @override
  String get wizardExactValue => 'Точное значение (м)';

  @override
  String wizardCeilingOutOfRange(String min, String max) {
    return 'Высота потолка должна быть от $min до $max м';
  }

  @override
  String wizardWallTitle(String letter) {
    return 'Стена $letter';
  }

  @override
  String get wizardWallSubtitle => 'Введите длину';

  @override
  String get wizardSummaryTitle => 'Размеры готовы';

  @override
  String get wizardSummarySubtitle =>
      'Выберите смету или оформление — тогда комната сохранится';

  @override
  String get wizardStatFloor => 'ПЛОЩАДЬ ПОЛА';

  @override
  String get wizardStatWallNet => 'ПЛОЩАДЬ СТЕН (НЕТТО)';

  @override
  String get wizardStatPerimeter => 'ПЕРИМЕТР';

  @override
  String get wizardStatOpenings => 'ДВЕРИ/ОКНА';

  @override
  String get wizardViewSmeta => 'Смотреть смету';

  @override
  String get wizardOpening => 'Открывается…';

  @override
  String get wizardStartDesign => 'Начать оформление';

  @override
  String get lidarScanning => 'Сканирование...';

  @override
  String get lidarMoveHint => 'Медленно перемещайте телефон';

  @override
  String get lidarLabelWall => 'стена';

  @override
  String get lidarLabelDoor => 'дверь';

  @override
  String get lidarLabelWindow => 'окно';

  @override
  String get scanReviewTitle => 'Результат сканирования';

  @override
  String scanReviewDetected(String value) {
    return 'Обнаружено: $value';
  }

  @override
  String scanReviewWalls(int count) {
    return 'Стены ($count)';
  }

  @override
  String scanReviewWall(int number) {
    return 'Стена $number';
  }

  @override
  String scanReviewObjects(int count) {
    return 'Найденные предметы ($count)';
  }

  @override
  String get scanReviewNoObjects => 'Предметы не найдены';

  @override
  String scanReviewObjectsDetectedNotice(int count) {
    return 'Обнаружено предметов: $count — увидите их в студии во «Вид скана»';
  }

  @override
  String get scanReviewRescan => 'Пересканировать';

  @override
  String get scanReviewSummaryTitle => 'Что было обнаружено';

  @override
  String get scanReviewSummaryWalls => 'Стены';

  @override
  String get scanReviewSummaryDoors => 'Двери';

  @override
  String get scanReviewSummaryWindows => 'Окна';

  @override
  String get scanReviewSummaryObjects => 'Предметы';

  @override
  String scanReviewSummaryLowConfidence(int count) {
    return '$count элементов измерено с низкой точностью — проверьте размеры.';
  }

  @override
  String get scanReviewSummaryNoOpenings =>
      'Двери или окна не найдены. Стекло и открытые двери часто не распознаются.';

  @override
  String get scanReviewSummaryRescanHint => 'Пересканируйте ближе и медленнее.';

  @override
  String get scanReviewMissedOpeningTitle => 'Пропущена дверь или окно?';

  @override
  String get scanReviewMissedOpeningTap =>
      'Нажмите на стену на плане — добавите дверь или окно в этом месте.';

  @override
  String get flatReviewMissedOpeningHint =>
      'Нажмите «Двери и окна» под комнатой и добавьте.';

  @override
  String flatReviewRoomOpenings(int count) {
    return 'Двери и окна: $count';
  }

  @override
  String get flatReviewRoomOpeningsDone => 'Готово';

  @override
  String get scanReviewEditsNotSaved =>
      'Правки скана (двери, окна, высота потолка) не сохранились — исправьте в Студии.';

  @override
  String get scanReviewSaveFailed =>
      'Не удалось сохранить комнату. Проверьте интернет.';

  @override
  String get scanReviewSaveRejected =>
      'Сервер не принял комнату. Скан сохранён на телефоне — попробуйте ещё раз.';

  @override
  String get scanReviewSaveServerError =>
      'Ошибка при сохранении комнаты. Скан сохранён на телефоне — попробуйте ещё раз чуть позже.';

  @override
  String scanReviewUploadFailed(String error) {
    return 'Файлы скана не загружены: $error Комната сохранена, вы можете пересканировать позже.';
  }

  @override
  String scanReviewThumbnailFailed(String error) {
    return 'Превью комнаты не загружено: $error Карточка проекта будет без изображения.';
  }

  @override
  String scanReviewError(String error) {
    return 'Ошибка: $error';
  }

  @override
  String scanReviewCeilingHeightValue(String h) {
    return '$h m';
  }

  @override
  String get pendingScanTitle => 'Найдено незавершённое сканирование';

  @override
  String get pendingScanBody =>
      'Вы ранее сканировали комнату, но вышли, не нажав \"Продолжить\". Продолжить сейчас?';

  @override
  String get pendingScanResume => 'Продолжить';

  @override
  String get pendingScanDiscard => 'Отменить';

  @override
  String get scanCategoryTable => 'Стол';

  @override
  String get scanCategoryChair => 'Стул';

  @override
  String get scanCategorySofa => 'Диван';

  @override
  String get scanCategoryBed => 'Кровать';

  @override
  String get scanCategoryStorage => 'Шкаф';

  @override
  String get scanCategoryRefrigerator => 'Холодильник';

  @override
  String get scanCategoryStove => 'Плита';

  @override
  String get scanCategorySink => 'Раковина';

  @override
  String get scanCategoryToilet => 'Унитаз';

  @override
  String get scanCategoryBathtub => 'Ванна';

  @override
  String get scanCategoryWasher => 'Стиральная машина';

  @override
  String get scanCategoryTelevision => 'Телевизор';

  @override
  String get scanCategoryFireplace => 'Камин';

  @override
  String get scanCategoryStairs => 'Лестница';

  @override
  String get scanCategoryOther => 'Другое';

  @override
  String get scanBusy => 'Сканер уже работает.';

  @override
  String get scanFailedRetry => 'Ошибка сканирования. Попробуйте снова.';

  @override
  String scanErrorPrefixed(String message) {
    return 'Ошибка: $message';
  }

  @override
  String get scanNotDetected => 'Комната не обнаружена. Попробуйте снова.';

  @override
  String get scanLidarUnavailableTitle => 'LiDAR недоступен';

  @override
  String get scanLidarUnavailableBody =>
      'LiDAR сканер работает только на устройствах с LiDAR: iPhone Pro (12 Pro и новее) или iPad Pro. Добавьте комнату другим способом:';

  @override
  String get scanInProgress => 'Комната сканируется…';

  @override
  String get a11yQuantityDecrease => 'Уменьшить количество';

  @override
  String get a11yQuantityIncrease => 'Увеличить количество';

  @override
  String get a11yRemoveFromCart => 'Убрать из корзины';

  @override
  String get a11yAddToCart => 'Добавить в корзину';

  @override
  String get a11yCallDealer => 'Позвонить';

  @override
  String get a11yMessageDealer => 'Отправить сообщение';

  @override
  String shopDealerPhoneUnavailable(String dealer) {
    return '$dealer: номер телефона пока недоступен';
  }

  @override
  String shopDealerMessageUnavailable(String dealer) {
    return 'Обмен сообщениями с $dealer пока недоступен';
  }

  @override
  String get a11yEditProfile => 'Редактировать профиль';

  @override
  String get a11yMastersListView => 'Вид списком';

  @override
  String get settingsScreenTitle => 'Настройки';

  @override
  String get settingsNotificationsSectionTitle => 'Уведомления';

  @override
  String get settingsPushNotificationsTitle => 'Push-уведомления';

  @override
  String get settingsPushNotificationsSubtitle =>
      'Получайте обновления о проектах и подрядчиках';

  @override
  String get settingsEmailDigestTitle => 'Email-рассылка';

  @override
  String get settingsEmailDigestSubtitle =>
      'Еженедельная сводка по вашим проектам';

  @override
  String get settingsMarketingEmailsTitle => 'Рекламные письма';

  @override
  String get settingsMarketingEmailsSubtitle =>
      'Новости о новых функциях и предложениях';

  @override
  String get settingsUnitsDisplaySectionTitle => 'Единицы измерения и экран';

  @override
  String get settingsMeasurementUnitsTitle => 'Единицы измерения';

  @override
  String get settingsUnitMetric => 'Метрическая (м²)';

  @override
  String get settingsUnitImperial => 'Имперская (фут²)';

  @override
  String get settingsThemeTitle => 'Тема';

  @override
  String get settingsThemeLight => 'Светлая';

  @override
  String get settingsThemeDark => 'Тёмная';

  @override
  String get settingsThemeSystem => 'Системная';

  @override
  String get settingsLargeTextTitle => 'Крупный текст';

  @override
  String get settingsLargeTextSubtitle =>
      'Увеличить размер текста для удобства чтения';

  @override
  String get settingsProjectSettingsSectionTitle => 'Настройки проекта';

  @override
  String get settingsAutoSaveTitle => 'Автосохранение проектов';

  @override
  String get settingsAutoSaveSubtitle =>
      'Автоматически сохранять вашу работу по мере продвижения';

  @override
  String get settingsCloudSyncTitle => 'Облачная синхронизация';

  @override
  String get settingsCloudSyncSubtitle =>
      'Синхронизируйте проекты на всех ваших устройствах';

  @override
  String get settingsCloudSyncEnabledMessage =>
      'Облачная синхронизация включена';

  @override
  String get settingsCloudSyncDisabledMessage =>
      'Облачная синхронизация отключена';

  @override
  String get settingsClearCacheTitle => 'Очистить кэш';

  @override
  String get settingsClearCacheSubtitle => 'Освободить место в хранилище';

  @override
  String get settingsClearingCacheInProgress => 'Очистка...';

  @override
  String get settingsCacheClearedMessage => 'Кэш очищен';

  @override
  String settingsCacheClearFailedMessage(String error) {
    return 'Не удалось очистить кэш: $error';
  }

  @override
  String get settingsPrivacySecuritySectionTitle =>
      'Конфиденциальность и безопасность';

  @override
  String get settingsPrivacyPolicyTitle => 'Политика конфиденциальности';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'Ознакомьтесь с нашей политикой конфиденциальности';

  @override
  String get settingsTermsOfServiceTitle => 'Условия использования';

  @override
  String get settingsTermsOfServiceSubtitle =>
      'Ознакомьтесь с условиями и положениями';

  @override
  String settingsLinkOpenFailedMessage(String url) {
    return 'Не удалось открыть ссылку: $url';
  }

  @override
  String get settingsAboutSectionTitle => 'О приложении';

  @override
  String get settingsAppVersionLabel => 'Версия приложения';

  @override
  String get settingsBuildNumberLabel => 'Номер сборки';

  @override
  String get settingsCheckForUpdatesButton => 'Проверить обновления';

  @override
  String get settingsUpdatesDialogTitle => 'Обновления';

  @override
  String get settingsUpdatesDialogBody =>
      'У вас установлена последняя версия приложения.';

  @override
  String get settingsUpdatesDialogOk => 'ОК';

  @override
  String get registerRoleTitle => 'Кто вы?';

  @override
  String get roleUser => 'Пользователь';

  @override
  String get roleUserDesc => 'Для моих проектов ремонта и дизайна';

  @override
  String get roleShop => 'Владелец магазина';

  @override
  String get roleShopDesc => 'Продаю мебель и материалы';

  @override
  String get roleUsta => 'Мастер';

  @override
  String get roleUstaDesc => 'Предлагаю услуги по ремонту';

  @override
  String get businessApplyShopTitle => 'Заявка магазина';

  @override
  String get businessApplyUstaTitle => 'Заявка мастера';

  @override
  String get businessApplyIntro =>
      'Укажите данные. После проверки администраторами вы появитесь в списке.';

  @override
  String get businessFieldShopName => 'Название магазина';

  @override
  String get businessFieldUstaName => 'Ваше имя или название бригады';

  @override
  String get businessFieldTrade => 'Ваша специальность';

  @override
  String get businessFieldDistrict => 'Район';

  @override
  String get businessFieldPhone => 'Телефон (+998...)';

  @override
  String get businessFieldTelegram => 'Telegram (необязательно)';

  @override
  String get businessFieldAddress => 'Адрес (улица, дом)';

  @override
  String get businessFieldLandmark => 'Ориентир (необязательно)';

  @override
  String get businessErrorAddress => 'Укажите адрес магазина';

  @override
  String get shopLocationTitle => 'Магазин на карте';

  @override
  String get shopLocationPick => 'Отметить на карте (необязательно)';

  @override
  String get shopLocationChange => 'Изменить';

  @override
  String get shopLocationClear => 'Убрать';

  @override
  String get shopLocationHint =>
      'Двигайте карту, чтобы булавка встала на магазин';

  @override
  String get shopLocationConfirm => 'Это место';

  @override
  String get shopLocationSet => 'Место отмечено';

  @override
  String get businessFieldPriceMin => 'От';

  @override
  String get businessFieldPriceMax => 'До';

  @override
  String get businessFieldPriceTitle => 'Цена (сум)';

  @override
  String get businessSubmit => 'Отправить заявку';

  @override
  String get businessSkip => 'Позже';

  @override
  String get businessErrorName => 'Укажите название';

  @override
  String get businessErrorPhone => 'Введите телефон полностью, с +998';

  @override
  String get businessErrorPrice =>
      'Максимальная цена не может быть меньше минимальной';

  @override
  String get businessErrorExists => 'У вас уже есть такая заявка';

  @override
  String get businessErrorFailed =>
      'Не удалось отправить заявку. Попробуйте ещё раз.';

  @override
  String get businessTitle => 'Мой бизнес';

  @override
  String get businessShopSection => 'Магазин';

  @override
  String get businessUstaSection => 'Профиль мастера';

  @override
  String get businessStatusPending => 'На проверке';

  @override
  String get businessStatusApproved => 'Подтверждено';

  @override
  String get businessStatusRejected => 'Отклонено';

  @override
  String get businessPendingHint =>
      'Заявка на проверке у администраторов. После подтверждения вы появитесь в списке.';

  @override
  String get businessApprovedHint => 'Ваш профиль виден в списке.';

  @override
  String get businessResubmit => 'Отправить повторно';

  @override
  String get businessComingProducts => 'Управление товарами скоро';

  @override
  String get businessComingRequests => 'Заявки клиентов скоро';

  @override
  String get businessLoadFailed => 'Не удалось загрузить данные';

  @override
  String get profileMenuBusiness => 'Мой бизнес';

  @override
  String get profileMenuBecomePartner =>
      'Присоединиться как магазин или мастер';

  @override
  String get tradeElektrik => 'Электрик';

  @override
  String get tradeElektrikLoyihachi => 'Проектировщик электрики';

  @override
  String get tradeSantexnik => 'Сантехник';

  @override
  String get tradeMalyar => 'Маляр';

  @override
  String get tradeOboy => 'Мастер по обоям';

  @override
  String get tradeLaminat => 'Мастер по ламинату';

  @override
  String get tradeBrigada => 'Бригада';

  @override
  String businessRejectedReason(String note) {
    return 'Причина: $note';
  }

  @override
  String get shopProductsTitle => 'Мои товары';

  @override
  String get shopProductsEmpty =>
      'Товаров пока нет. Сфотографируйте и добавьте первый товар.';

  @override
  String get shopProductsOpen => 'Управление товарами';

  @override
  String get shopProductVisible => 'Виден в каталоге';

  @override
  String get shopProductEdit => 'Изменить';

  @override
  String get shopProductName => 'Название';

  @override
  String get shopProductPrice => 'Цена (сум)';

  @override
  String get shopProductSave => 'Сохранить';

  @override
  String get shopProductDelete => 'Удалить';

  @override
  String get shopProductDeleteConfirm => 'Удалить товар? Это нельзя отменить.';

  @override
  String get shopProductCancel => 'Отмена';

  @override
  String get shopProductFailed =>
      'Не удалось выполнить действие. Попробуйте ещё раз.';

  @override
  String get shopProductNoPrice => 'Цена не указана';

  @override
  String get wallpaperTabFurniture => '3D-модели';

  @override
  String get wallpaperTabWallpapers => 'Обои';

  @override
  String get wallpapersEmpty =>
      'Обоев пока нет. Сфотографируйте и добавьте первые.';

  @override
  String get wallpaperAddTitle => 'Добавить обои';

  @override
  String get wallpaperEditTitle => 'Изменить обои';

  @override
  String get wallpaperPhotoHint =>
      'Ровное фото обоев, на котором хорошо виден узор. Оно будет наклеено на стену в Студии.';

  @override
  String get wallpaperCleaning => 'Улучшаем фото…';

  @override
  String get wallpaperCleaned => 'Улучшенное';

  @override
  String get wallpaperOriginal => 'Исходное';

  @override
  String get wallpaperCleanedHint =>
      'Свет выровнен, блики убраны, края стыкуются на стене. Узор не меняется.';

  @override
  String get wallpaperBrightness => 'Яркость';

  @override
  String get wallpaperRapport => 'Раппорт (см)';

  @override
  String get wallpaperRapportHint =>
      'Укажите расстояние по вертикали между повторениями узора. Если оно неизвестно, оставьте поле пустым.';

  @override
  String get wallpaperRapportInvalid => 'Укажите от 1 до 200 см.';

  @override
  String get wallpaperWidthHint =>
      'Укажите фактическую ширину рулона. Она задаёт ширину рисунка на стене.';

  @override
  String get wallpaperPreserveTone => 'Яркость фото (100%)';

  @override
  String get wallpaperHighGain =>
      'Автокоррекция может осветлить серые и серебристые обои. Если узор побледнел, выберите 100%.';

  @override
  String get wallpaperBrightnessHint =>
      'Сравните с реальными обоями. При 100% сохраняется яркость фото.';

  @override
  String get wallpaperBrightnessReset => 'Сбросить';

  @override
  String get wallpaperBrightnessAuto => 'Авто';

  @override
  String get wallpaperCleanFailed =>
      'Не удалось улучшить — будет исходное фото';

  @override
  String get wallpaperSavedPending =>
      'Появится в Студии после одобрения администратором.';

  @override
  String get wallpaperUpdated => 'Сохранено';

  @override
  String get wallpaperWidth => 'Ширина (см)';

  @override
  String get wallpaperLength => 'Длина рулона (м)';

  @override
  String get wallpaperWidthInvalid => 'Ширина должна быть от 30 до 150 см';

  @override
  String get wallpaperLengthInvalid => 'Длина должна быть от 1 до 50 м';

  @override
  String get wallpaperPriceInvalid => 'Цена должна быть больше 0';

  @override
  String get wallpaperNeedPhoto => 'Выберите фото обоев';

  @override
  String get wallpaperRemoved => 'Удалено';

  @override
  String get wallpaperRestore => 'Вернуть';

  @override
  String get wallpaperDeleteConfirm => 'Убрать обои из Студии?';

  @override
  String get wallpaperFailed =>
      'Не удалось сохранить обои. Попробуйте ещё раз.';

  @override
  String wallpaperSize(String width, String length) {
    return '$width см × $length м';
  }

  @override
  String get doorModelType => '3D-двери';

  @override
  String get doorModelHint =>
      'Выберите .glb одной створки без коробки. При взгляде спереди ручка должна быть справа. После одобрения удерживайте дверь в Студии и выберите модель.';

  @override
  String get doorModelPick => 'Выбрать файл .glb';

  @override
  String get doorModelInvalid => 'Выберите модель двери в формате GLB 2.0.';

  @override
  String get doorModelWidth => 'Ширина (см)';

  @override
  String get doorModelHeight => 'Высота (см)';

  @override
  String get doorModelDepth => 'Толщина (см)';

  @override
  String get doorModelYaw => 'Поворот модели';

  @override
  String get doorModelSizeError =>
      'Укажите ширину, высоту и толщину двери в сантиметрах.';

  @override
  String get doorModelSubmit => 'Отправить дверь на проверку';

  @override
  String get doorModelFailed =>
      'Не удалось загрузить дверь. Проверьте файл и размеры.';

  @override
  String get doorModelPhoto => 'Фото для каталога (необязательно)';

  @override
  String get addProductTitle => 'Новая модель';

  @override
  String get addProductPhotoHint =>
      'Сфотографируйте мебель чётко (лучше на чистом фоне). 3D-модель мы создадим сами.';

  @override
  String get addProductGallery => 'Из галереи';

  @override
  String get addProductCamera => 'С камеры';

  @override
  String get addProductCategory => 'Тип';

  @override
  String get addProductRoom => 'Комната';

  @override
  String get addProductRoomAll => 'Все комнаты';

  @override
  String get addProductPlacement => 'Размещение';

  @override
  String get addProductSubmit => 'Создать 3D-модель и добавить';

  @override
  String get addProductBuilding =>
      'Создаём 3D-модель… около 1–2 минут, не закрывайте приложение';

  @override
  String get addProductUploading => 'Товар добавляется в магазин…';

  @override
  String get addProductDone =>
      'Товар добавлен. Появится в каталоге после одобрения админом.';

  @override
  String get addProductNeedPhoto => 'Сначала выберите фото';

  @override
  String get addProductNeedName => 'Введите название';

  @override
  String get addProductFailed =>
      'Не удалось создать 3D-модель. Попробуйте другое фото.';

  @override
  String get addProductUnavailable => 'Сервис 3D-моделей сейчас недоступен';

  @override
  String get addProductLimit => 'Лимит на сегодня исчерпан. Попробуйте завтра.';

  @override
  String get addProductTooMany =>
      'Много неодобренных товаров. Дождитесь проверки.';

  @override
  String get categoryDivan => 'Диван';

  @override
  String get categoryStol => 'Стол';

  @override
  String get categoryStul => 'Стул';

  @override
  String get categoryKaravot => 'Кровать';

  @override
  String get categoryShkaf => 'Шкаф';

  @override
  String get categoryLampa => 'Лампа';

  @override
  String get categoryBoshqa => 'Другое';

  @override
  String get roomMehmonxona => 'Гостиная';

  @override
  String get roomOshxona => 'Кухня';

  @override
  String get roomYotoqxona => 'Спальня';

  @override
  String get roomHammom => 'Ванная';

  @override
  String get roomBalkon => 'Балкон';

  @override
  String get roomBolalar => 'Детская';

  @override
  String get roomKabinet => 'Домашний кабинет';

  @override
  String get wizardRoomTypeQuestion => 'Какая комната?';

  @override
  String get wizardRoomTypeHint =>
      'Если выбрать тип, стены начнутся с обычного размера такой комнаты';

  @override
  String get scanReviewRoomType => 'Тип комнаты';

  @override
  String get scanReviewRoomTypeChange => 'Изменить';

  @override
  String get roomDahliz => 'Прихожая';

  @override
  String get roomOfis => 'Офис';

  @override
  String get roomSinf => 'Учебный класс';

  @override
  String get scanReviewRoomTypeUnknown =>
      'Сканер не определил тип комнаты. Выберите, что это за комната.';

  @override
  String get scanReviewRoomTypeRequired => 'Сначала выберите тип комнаты';

  @override
  String get placementPol => 'На полу';

  @override
  String get placementDevor => 'На стене';

  @override
  String get placementShift => 'На потолке';

  @override
  String get ustaLeadsTitle => 'Заявки клиентов';

  @override
  String get ustaLeadsOpen => 'Заявки клиентов';

  @override
  String get ustaLeadsEmpty =>
      'Заявок пока нет. Когда клиенты обратятся к вам со сметой, они появятся здесь.';

  @override
  String get ustaLeadCall => 'Позвонить';

  @override
  String get ustaLeadNoPhone => 'Телефон не указан';

  @override
  String get ustaLeadClient => 'Клиент';

  @override
  String ustaLeadEstimate(String total, int lines) {
    return 'Смета: $total (строк: $lines)';
  }

  @override
  String get leadStatusNew => 'Новая';

  @override
  String get leadStatusViewed => 'Просмотрена';

  @override
  String get leadStatusContacted => 'Связались';

  @override
  String get leadStatusClosed => 'Закрыта';

  @override
  String get ustaLeadMarkViewed => 'Просмотрено';

  @override
  String get ustaLeadMarkContacted => 'Связались';

  @override
  String get ustaLeadMarkClosed => 'Закрыть';

  @override
  String get ustaEditOpen => 'Изменить профиль';

  @override
  String get ustaEditTitle => 'Мой профиль мастера';

  @override
  String get ustaEditSave => 'Сохранить';

  @override
  String get ustaEditFailed => 'Не удалось сохранить. Попробуйте ещё раз.';

  @override
  String get ustaLocationTitle => 'Местоположение на карте';

  @override
  String get ustaLocationNone => 'Место на карте не выбрано';

  @override
  String get ustaLocationPrivacy =>
      'Клиентам показывается примерный район, а не точный адрес.';

  @override
  String get ustaLocationPick => 'Выбрать на карте';

  @override
  String get ustaLocationChange => 'Изменить';

  @override
  String get locationPickerTitle => 'Выберите место';

  @override
  String get locationPickerHint => 'Нажмите на карте, где вы работаете';

  @override
  String get locationPickerConfirm => 'Выбрать это место';

  @override
  String get shopEditTitle => 'Профиль магазина';

  @override
  String get addProductMoreAngles => 'Другие ракурсы (необязательно)';

  @override
  String get addProductMoreAnglesHint =>
      'Фото слева, сзади и справа делают 3D-модель точнее.';

  @override
  String get addProductAngleLeft => 'Слева';

  @override
  String get addProductAngleBack => 'Сзади';

  @override
  String get addProductAngleRight => 'Справа';

  @override
  String get addProductAngleRemove => 'Убрать';

  @override
  String get shopInquiriesTitle => 'Обращения клиентов';

  @override
  String get shopInquiriesOpen => 'Обращения';

  @override
  String shopInquiriesOpenWithNew(int count) {
    return 'Обращения ($count новых)';
  }

  @override
  String get shopInquiriesEmpty =>
      'Обращений пока нет. Когда клиенты спросят о вашем товаре, они появятся здесь.';

  @override
  String shopInquiryProduct(String name) {
    return 'Товар: $name';
  }

  @override
  String get shopStatsOpen => 'Статистика';

  @override
  String get shopStatsTitle => 'Статистика магазина';

  @override
  String get shopStatsProducts => 'Товары';

  @override
  String get shopStatsApproved => 'Одобрено';

  @override
  String get shopStatsPending => 'На проверке';

  @override
  String get shopStatsRejected => 'Отклонено';

  @override
  String get shopStatsVisible => 'Видно в каталоге';

  @override
  String get shopStatsInquiries => 'Обращения';

  @override
  String get shopStatsNewInquiries => 'Новые обращения';

  @override
  String get shopStatsPlacements => 'Размещено в комнатах';

  @override
  String get shopStatsTop => 'Самые выбираемые товары';

  @override
  String get shopStatsTopEmpty => 'Данных пока нет.';

  @override
  String get mastersSendFailed => 'Не удалось отправить. Попробуйте ещё раз.';

  @override
  String shopCheckoutUnlinkedLines(String names) {
    return 'Некоторые товары в корзине не связаны с каталогом магазина, поэтому заказ оформить нельзя: $names. Удалите их из корзины.';
  }

  @override
  String get shopPriceChangedTitle => 'Цена изменилась';

  @override
  String shopPriceChangedLine(String name, String oldPrice, String newPrice) {
    return '$name: $oldPrice → $newPrice';
  }

  @override
  String shopPriceChangedNewTotal(String total) {
    return 'Новая сумма: $total';
  }

  @override
  String get shopPriceChangedConfirm => 'Заказать по новой цене';

  @override
  String shopOrderOutOfStock(String dealer, String items) {
    return '$dealer: сейчас нет в наличии — $items. Они остались в корзине.';
  }

  @override
  String shopOrderPartial(String dealer, String error) {
    return 'Заказ $dealer не принят: $error Остальные заказы отправлены.';
  }

  @override
  String get shopOrdersTitle => 'Заказы';

  @override
  String get shopOrdersOpen => 'Заказы';

  @override
  String get shopOrdersEmpty =>
      'Заказов пока нет. Когда клиенты закажут, они появятся здесь.';

  @override
  String get shopOrderMarkGathering => 'Отметить: собирается';

  @override
  String get shopOrderMarkOnTheWay => 'Отметить: в пути';

  @override
  String get shopOrderMarkDelivered => 'Отметить: доставлен';

  @override
  String shopOrderAddressLine(String value) {
    return 'Адрес: $value';
  }

  @override
  String shopOrderPaymentLine(String value) {
    return 'Оплата: $value';
  }

  @override
  String get shopOrderPayCash => 'Наличными (при доставке)';

  @override
  String get shopOrderPayCard => 'Картой (курьеру при доставке)';

  @override
  String get tradePlitkachi => 'Плиточник';

  @override
  String get tradeShtukatur => 'Штукатур';

  @override
  String get tradeGipsokartonchi => 'Гипсокартонщик';

  @override
  String get tradeEshikOyna => 'Мастер по дверям и окнам';

  @override
  String get tradeIsitishKonditsioner => 'Мастер по отоплению и кондиционерам';

  @override
  String get tradeDemontaj => 'Мастер по демонтажу';

  @override
  String get ustaPortfolioOpen => 'Портфолио';

  @override
  String get ustaPortfolioTitle => 'Моё портфолио';

  @override
  String get ustaPortfolioEmpty =>
      'Фотографий работ пока нет. Добавьте выполненные работы.';

  @override
  String get ustaPortfolioAdd => 'Добавить фото';

  @override
  String get ustaPortfolioCaption => 'Подпись (необязательно)';

  @override
  String get ustaPortfolioUpload => 'Загрузить';

  @override
  String get ustaPortfolioDeleteConfirm => 'Удалить фото? Это нельзя отменить.';

  @override
  String get ustaPortfolioLoadFailed => 'Не удалось загрузить портфолио.';

  @override
  String ustaLeadMessage(String message) {
    return 'Сообщение клиента: $message';
  }

  @override
  String get profileMenuDeleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountBody =>
      'Вместе с аккаунтом будут удалены все ваши проекты, фотографии, заказы, а также профиль магазина или мастера. Это необратимо, отменить удаление нельзя.';

  @override
  String get deleteAccountPasswordLabel => 'Пароль';

  @override
  String get deleteAccountPasswordHint =>
      'Если входили по коду из SMS, через Google или Apple, оставьте пустым';

  @override
  String get deleteAccountDone => 'Ваш аккаунт удалён';

  @override
  String scanFailedReason(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get shopCategoryBoyoq => 'Краска';

  @override
  String get shopCategoryOboy => 'Обои';

  @override
  String get shopCategoryLaminat => 'Ламинат';

  @override
  String get shopCategoryKafel => 'Плитка';

  @override
  String get shopCategoryParket => 'Паркет';

  @override
  String get shopCategoryGips => 'Гипс';

  @override
  String get shopCategorySement => 'Цемент';

  @override
  String get shopCategorySantexnika => 'Сантехника';

  @override
  String get shopCategoryElektr => 'Электрика';

  @override
  String get shopCategoryEshik => 'Двери';

  @override
  String get shopCategoryDeraza => 'Окна';

  @override
  String get tradeBoshqa => 'Другой мастер';

  @override
  String get qualityTierEkonom => 'Эконом';

  @override
  String get qualityTierStandart => 'Стандарт';

  @override
  String get qualityTierPremium => 'Премиум';

  @override
  String get estimateOpen3dStudio => '3D-студия';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get mapAttribution => '© участники OpenStreetMap';

  @override
  String get pushPromptTitle => 'Сообщать вам?';

  @override
  String get pushPromptBody =>
      'Сообщим, когда дизайн будет готов или изменится статус заказа.';

  @override
  String get pushPromptYes => 'Да';

  @override
  String get pushPromptLater => 'Позже';

  @override
  String get settingsNotificationsTitle => 'Уведомления';

  @override
  String get settingsNotificationsOn => 'Включены';

  @override
  String get settingsNotificationsOff => 'Выключены';

  @override
  String get pushChannelName => 'Новости Andoza';

  @override
  String get sharePinTitle => 'Пин из Pinterest';

  @override
  String get sharePinChooseRoom => 'К какой комнате применить?';

  @override
  String get sharePinHint => 'AI-дизайнер в Студии откроется с этим пином.';

  @override
  String get sharePinNoRooms =>
      'Комнат пока нет. Сначала добавьте комнату через «+».';

  @override
  String get sharePinNotPin => 'Это не ссылка на пин Pinterest';

  @override
  String get sharePinNotPinHint =>
      'Откройте пин в приложении Pinterest и выберите «Поделиться» → Andoza AI.';

  @override
  String get furnitureStylesLabel => 'Стили';

  @override
  String get furnitureStylesAll => 'Подходит ко всем стилям';

  @override
  String get furnitureStyleNeoklassika => 'Неоклассика';

  @override
  String get furnitureStyleKlassik => 'Классика';

  @override
  String get furnitureStyleZamonaviy => 'Современный';

  @override
  String get furnitureStyleHitech => 'Хай-тек';

  @override
  String get furnitureStyleMinimalist => 'Минимализм';

  @override
  String get furnitureStyleSkandinav => 'Скандинавский';

  @override
  String get furnitureStyleLoft => 'Лофт';

  @override
  String get furnitureStyleMilliy => 'Национальный';

  @override
  String get estimateFloorStandIn =>
      'Товар для пола не выбран — цена взята по средней в магазинах (примерно).';

  @override
  String get scanChoiceOneRoom => 'Одну комнату';

  @override
  String get scanChoiceFlat => 'Несколько комнат (квартира)';

  @override
  String get scanChoiceFlatHint =>
      'Сканируйте комнаты подряд — они встанут на свои места в плане';

  @override
  String get scanModeTitle => 'Тип сканирования';

  @override
  String get scanModeSimpleTitle => 'Простой';

  @override
  String get scanModeSimpleBody => 'Размеры комнаты, окна и двери';

  @override
  String get scanModeSimpleNote => 'Быстрее: без фото';

  @override
  String get scanModeRealTitle => 'Реальный';

  @override
  String get scanModeRealBody =>
      'Настоящие цвета и оборудование комнаты, реальный вид в 3D';

  @override
  String get scanModeRealNote => 'Также фотографирует стены, пол и потолок';

  @override
  String get scanModeStart => 'Начать сканирование';

  @override
  String get scanNextRoom => 'Следующая комната';

  @override
  String get scanFinish => 'Готово';

  @override
  String scanRoomN(int n) {
    return 'Комната $n';
  }

  @override
  String get flatReviewTitle => 'Отсканированные комнаты';

  @override
  String get flatReviewRoomName => 'Название комнаты';

  @override
  String get flatReviewContinue => 'Открыть в студии';

  @override
  String flatReviewPartial(int n) {
    return 'Сканирование прервалось — сохранено комнат: $n';
  }

  @override
  String flatReviewDropped(int n) {
    return 'Не удалось распознать комнат: $n, они не добавлены';
  }

  @override
  String flatReviewSavedSome(int saved, int total) {
    return 'Сохранено комнат: $saved из $total — остальные отсканируйте заново';
  }

  @override
  String get loginWithApple => 'Войти через Apple';

  @override
  String get loginAppleFailed =>
      'Не удалось войти через Apple. Попробуйте ещё раз.';

  @override
  String get reportAction => 'Пожаловаться';

  @override
  String get reportTitle => 'Жалоба';

  @override
  String get reportHint => 'Что не так? Модераторы рассмотрят жалобу.';

  @override
  String get reportReasonSpam => 'Спам или реклама';

  @override
  String get reportReasonInappropriate => 'Неприемлемый контент';

  @override
  String get reportReasonFraud => 'Мошенничество';

  @override
  String get reportReasonOther => 'Другое';

  @override
  String get reportDetails => 'Комментарий (необязательно)';

  @override
  String get reportSend => 'Отправить';

  @override
  String get reportSent => 'Спасибо! Жалоба отправлена.';

  @override
  String get blockUstaAction => 'Заблокировать';

  @override
  String get blockUstaTitle => 'Заблокировать мастера?';

  @override
  String get blockUstaBody =>
      'Он больше не будет виден вам на карте и в списке.';

  @override
  String get blockUstaConfirm => 'Заблокировать';

  @override
  String get blockUstaDone => 'Мастер заблокирован';

  @override
  String get shopFurnitureSection => 'Мебель';

  @override
  String get shopFurnitureEstimatedPrice => 'Примерная цена';

  @override
  String get shopFurnitureNoPrice => 'Цена по договорённости';

  @override
  String storePageOpen(String name) {
    return 'Магазин «$name»';
  }

  @override
  String get storeLoadFailed => 'Не удалось открыть магазин';

  @override
  String get storeCall => 'Позвонить';

  @override
  String get storeTelegram => 'Telegram';

  @override
  String get storeNoProducts => 'В этом магазине пока нет товаров';

  @override
  String get storeReport => 'Пожаловаться на магазин';

  @override
  String get furnitureSize => 'Размер';

  @override
  String furnitureSizeValue(String size) {
    return '$size см';
  }

  @override
  String get furniturePlaceInRoom => 'Поставить в мою комнату';

  @override
  String get furniturePickRoom => 'В какую комнату поставить?';

  @override
  String get furnitureNoRooms => 'Сначала создайте или отсканируйте комнату';

  @override
  String get furnitureNoModel =>
      'У этого товара нет 3D-модели, его нельзя поставить в комнату';

  @override
  String get furnitureLoadFailed => 'Не удалось открыть товар';

  @override
  String get profileMenuMebel => 'Производство мебели';

  @override
  String get profileMenuMebelHint => 'Для цехов: детали шкафа, кромка и цена';

  @override
  String get mebelExportFailed => 'Не удалось открыть файл';

  @override
  String get scanHintStart => 'Медленно обойдите комнату, сканируя её';

  @override
  String get scanCoachMoveCloser => 'Поднесите телефон ближе к стене';

  @override
  String get scanCoachMoveAway => 'Отодвиньте телефон немного от стены';

  @override
  String get scanCoachSlowDown => 'Вы двигаетесь слишком быстро — помедленнее';

  @override
  String get scanCoachTurnOnLight => 'В комнате темно — включите свет';

  @override
  String get scanCoachLowTexture =>
      'Поверхность слишком однородная — направьте камеру в другую сторону';

  @override
  String get scanCoachGood =>
      'Отлично — продолжайте обходить комнату в том же темпе';

  @override
  String get scanCoachKeepGoing => 'Продолжайте сканирование';

  @override
  String get scanFinishHint => 'Заодно определяем цвет стен';

  @override
  String scanWallCoverage(String done, String total) {
    return 'Цвет стен: $done/$total';
  }

  @override
  String get scanGuideTitle => 'Наведите камеру на эти стены на 2 секунды';

  @override
  String get scanGuideLeft => '← Повернитесь влево';

  @override
  String get scanGuideRight => 'Повернитесь вправо →';

  @override
  String get scanGuideBehind => '↻ Повернитесь назад';

  @override
  String get scanGuideAhead =>
      'Смотрите прямо на стену с 1–3 м и не двигайтесь';

  @override
  String get scanGuideSkip => 'Пропустить';

  @override
  String get scanGuideFloorTitle => 'Посмотрите на пол 2 секунды';

  @override
  String get scanGuideFloor => '↓ Наклоните телефон вниз, на пол';

  @override
  String get scanGuideCeilingTitle => 'Посмотрите на потолок 2 секунды';

  @override
  String get scanGuideCeiling => '↑ Наклоните телефон вверх, на потолок';

  @override
  String get errorNoInternet =>
      'Нет подключения к интернету. Проверьте соединение.';

  @override
  String get errorTimeout => 'Сервер не ответил. Попробуйте ещё раз.';

  @override
  String get errorValidation =>
      'Введены неверные данные. Проверьте и введите заново.';

  @override
  String get errorSession => 'Сессия истекла. Войдите снова.';

  @override
  String get errorForbidden => 'У вас нет прав на это действие.';

  @override
  String get errorNotFound => 'Данные не найдены.';

  @override
  String get errorConflict => 'Конфликт данных. Попробуйте ещё раз.';

  @override
  String get errorServer => 'Ошибка на сервере. Попробуйте чуть позже.';

  @override
  String get errorGeneric => 'Произошла ошибка. Попробуйте ещё раз.';

  @override
  String get projectMenuTooltip => 'Действия с проектом';

  @override
  String get projectRename => 'Переименовать';

  @override
  String get projectRooms => 'Комнаты';

  @override
  String get projectDelete => 'Удалить проект';

  @override
  String get projectDefaultName => 'Мой дом';

  @override
  String get projectRenameTitle => 'Название проекта';

  @override
  String get roomRenameTitle => 'Название комнаты';

  @override
  String get projectDeleteTitle => 'Удалить проект?';

  @override
  String projectDeleteBody(String name, int rooms) {
    return 'Проект «$name» и его комнаты ($rooms) будут удалены навсегда. Это нельзя отменить.';
  }

  @override
  String get roomDeleteTitle => 'Удалить комнату?';

  @override
  String roomDeleteBody(String name) {
    return 'Комната «$name» и её дизайн будут удалены навсегда. Это нельзя отменить.';
  }

  @override
  String roomMenuTooltip(String name) {
    return 'Действия: «$name»';
  }

  @override
  String get openingWidthCm => 'Ширина (см)';

  @override
  String get openingHeightCm => 'Высота (см)';

  @override
  String get openingSillCm => 'Высота подоконника (см)';

  @override
  String get openingSave => 'Сохранить';

  @override
  String get openingDelete => 'Удалить';

  @override
  String openingSizeCm(String width, String height) {
    return '$width×$height см';
  }

  @override
  String get openingOffsetCm => 'Слева (см)';

  @override
  String get scanReviewOpeningsTitle => 'Двери и окна';

  @override
  String get scanReviewOpeningAdd => '+ Добавить';

  @override
  String get scanReviewPickWall => 'На какую стену?';

  @override
  String get scanReviewOpeningsEmpty => 'Пока нет дверей и окон';

  @override
  String get roomThumbnailScanBadge => 'СКАН';

  @override
  String get homeTourNewProjectTitle => 'Новый проект';

  @override
  String get homeTourNewProjectBody =>
      'Отсканируйте комнату LiDAR, введите размеры или нарисуйте её форму';

  @override
  String get homeTourResumeTitle => 'Продолжить';

  @override
  String get homeTourResumeBody =>
      'Открывает 3D Studio: здесь вы выбираете пол, стены, мебель, сантехнику и многое другое';

  @override
  String get homeTourEstimateTitle => 'Смета';

  @override
  String get homeTourEstimateBody =>
      'Примерная стоимость ремонта. Подробная смета в Studio';

  @override
  String get homeTourShopTitle => 'Магазин';

  @override
  String get homeTourShopBody => 'Материалы и мебель из магазинов';

  @override
  String get homeTourMastersTitle => 'Мастера';

  @override
  String get homeTourMastersBody =>
      'Электрики, сантехники, плиточники и другие мастера, на карте и в списке';

  @override
  String get homeTourHelpTitle => 'Руководство';

  @override
  String get homeTourHelpBody =>
      'Пересматривайте это руководство в любое время здесь';

  @override
  String get tourNext => 'Далее';

  @override
  String get tourSkip => 'Пропустить';

  @override
  String get tourDone => 'Понятно';

  @override
  String get tourHelpTooltip => 'Руководство';

  @override
  String tourStepOf(int current, int total) {
    return '$current/$total';
  }

  @override
  String get loginContinueAsGuest => 'Продолжить без регистрации';

  @override
  String get loginContinueAsGuestHint =>
      'Ваши комнаты сохранятся на этом устройстве как у гостя.';

  @override
  String get guestSessionFailed =>
      'Сейчас не удалось подключиться. Попробуйте ещё раз или войдите.';

  @override
  String get guestSheetTitle => 'Для этой функции нужна регистрация';

  @override
  String get guestSheetBody =>
      'Ваши комнаты сохранятся и перейдут в ваш аккаунт.';

  @override
  String get guestSheetSignUp => 'Зарегистрироваться';

  @override
  String get guestSheetLater => 'Позже';

  @override
  String get guestFeatureAiDesign => 'AI-дизайнер';

  @override
  String get guestFeatureAiBuild => 'AI-строитель';

  @override
  String get guestFeatureRender => 'Фотореалистичный рендер';

  @override
  String get guestFeatureSmetaAsk => 'Вопрос по смете';

  @override
  String get guestFeatureMebelAi => 'Мебель AI';

  @override
  String get guestFeaturePhotoModel => '3D-модель по фото';

  @override
  String get guestFeatureContact => 'Связь с мастером или магазином';

  @override
  String get guestFeatureOrder => 'Заказ';

  @override
  String get guestFeatureWorkshopLink => 'Ссылка для мастерской';

  @override
  String get guestFeatureBusiness => 'Раздел продавца и мастера';

  @override
  String get guestFeatureMarketPrices => 'Цены из каталога магазинов';

  @override
  String get profileGuestTitle => 'Гость';

  @override
  String get profileGuestBody =>
      'Вы не зарегистрированы. Если удалить приложение, ваши комнаты пропадут.';

  @override
  String get profileGuestCta => 'Регистрация или вход';

  @override
  String get profileGuestDelete => 'Удалить данные гостя';

  @override
  String get guestDeleteConfirm =>
      'Все ваши комнаты будут удалены. Это нельзя отменить.';

  @override
  String guestMergedRooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count комнат добавлено в ваш аккаунт',
      few: '$count комнаты добавлены в ваш аккаунт',
      one: '$count комната добавлена в ваш аккаунт',
    );
    return '$_temp0';
  }

  @override
  String get estimateGuestPricesNote =>
      'Цены ориентировочные. После регистрации они будут уточнены.';

  @override
  String get loginForgotPassword => 'Забыли пароль?';

  @override
  String get forgotPasswordUnavailable =>
      'Пока восстановить пароль в приложении нельзя.';

  @override
  String get forgotPasswordUseSocial =>
      'Если вы создали аккаунт через Google или Apple, войдите той же кнопкой.';

  @override
  String get forgotPasswordContactSupport => 'Написать в поддержку';

  @override
  String get arScanDoor => 'Дверь';

  @override
  String get arScanWindow => 'Окно';

  @override
  String get arScanOpeningTooNarrow => 'Слишком узко — растяните шире';

  @override
  String get arScanOpeningOverlap => 'Здесь уже есть дверь или окно';

  @override
  String get arScanAimWallBase => 'Наведите прицел на пол у стены, под дверью';

  @override
  String get arScanAddOpenings => 'Добавить двери и окна';

  @override
  String get arScanOpeningsDone => 'Готово';

  @override
  String get arScanPlacePoint => 'Поставить точку';

  @override
  String get arScanDoorStartHint =>
      'Наведите прицел на пол у одного края двери, вплотную к стене';

  @override
  String get arScanWindowStartHint => 'Наведите прицел на один угол окна';

  @override
  String get arScanStretchHint =>
      'Поверните телефон к противоположному углу и нажмите «Подтвердить»';

  @override
  String get arScanAimWall => 'Наведите прицел на стену';

  @override
  String get arScanOpeningTooShort => 'Слишком низко — растяните выше';

  @override
  String get arScanChooseDoorType => 'Выберите тип двери';

  @override
  String get arScanDoorTypeTitle => 'Тип двери';

  @override
  String get arScanDoorOrientationTitle => 'Куда открывается дверь';

  @override
  String get arScanDoorPictureHint => 'Как вы видите дверь изнутри комнаты';

  @override
  String get arScanDoorKindOpening => 'Проём без двери';

  @override
  String get arScanDoorKindHinged => 'Распашная';

  @override
  String get arScanDoorKindDoubleHinged => 'Распашная двустворчатая';

  @override
  String get arScanDoorKindSliding => 'Раздвижная';

  @override
  String get arScanDoorKindDoubleSliding => 'Раздвижная двустворчатая';

  @override
  String get arScanDoorLeftIn => 'Петли слева, внутрь комнаты';

  @override
  String get arScanDoorRightIn => 'Петли справа, внутрь комнаты';

  @override
  String get arScanDoorLeftOut => 'Петли слева, наружу';

  @override
  String get arScanDoorRightOut => 'Петли справа, наружу';

  @override
  String get arScanDoorRotationLeft => 'Петли слева, в обе стороны';

  @override
  String get arScanDoorRotationRight => 'Петли справа, в обе стороны';

  @override
  String get arScanDoorInside => 'Внутрь комнаты';

  @override
  String get arScanDoorOutside => 'Наружу';

  @override
  String get arScanDoorBothWays => 'В обе стороны';

  @override
  String get arScanDoorSlideLeft => 'Сдвигается влево';

  @override
  String get arScanDoorSlideRight => 'Сдвигается вправо';

  @override
  String get newProjectTaskSubtitle => 'Как добавим вашу комнату?';

  @override
  String get newProjectSelfTitle => 'Введу размеры сам';

  @override
  String get newProjectSelfCaption => 'Вы вводите ширину, длину и высоту';

  @override
  String get newProjectSelfTime => 'Примерно 1–2 минуты';

  @override
  String get newProjectAnyPhone => 'Любой телефон';

  @override
  String get newProjectSelfResult => '3D-комната и примерная смета';

  @override
  String get newProjectCameraTitle => 'Измерю комнату камерой';

  @override
  String get newProjectCameraCaption => 'Вы обводите комнату телефоном';

  @override
  String get newProjectCameraTime => 'Примерно 2–5 минут';

  @override
  String get newProjectCameraDeviceIphone => 'iPhone Pro (LiDAR)';

  @override
  String get newProjectCameraDeviceOk => 'Ваш телефон подходит';

  @override
  String get newProjectCameraDeviceNoLidar => 'Нужен iPhone 12 Pro или новее';

  @override
  String get newProjectCameraDeviceAndroid => 'Телефон с поддержкой ARCore';

  @override
  String get newProjectCameraResult => 'Точная форма, двери и окна';

  @override
  String get newProjectTemplateTitle => 'Начну с готового шаблона';

  @override
  String get newProjectTemplateCaption =>
      'Выберите типовой размер, потом измените';

  @override
  String get newProjectTemplateTime => 'Примерно 30 секунд';

  @override
  String get newProjectTemplateResult => 'Сразу примерная смета';

  @override
  String get newProjectTimeLabel => 'Время';

  @override
  String get newProjectDeviceLabel => 'Устройство';

  @override
  String get newProjectResultLabel => 'Результат';

  @override
  String get quickRoomTitle => 'Размеры комнаты';

  @override
  String get quickRoomType => 'Тип комнаты';

  @override
  String get quickRoomWidth => 'Ширина (м)';

  @override
  String get quickRoomLength => 'Длина (м)';

  @override
  String get quickRoomHeight => 'Высота (м)';

  @override
  String quickRoomOutOfRange(String min, String max) {
    return 'Введите от $min до $max м';
  }

  @override
  String get quickRoomFloorArea => 'площадь пола';

  @override
  String get quickRoomOpenings => 'Добавить двери и окна';

  @override
  String get quickRoomOpeningsHint =>
      'Необязательно: уточнит смету по каждой стене';

  @override
  String get quickRoomDrawShape => 'Комната не прямоугольная? Нарисуйте форму';

  @override
  String get quickRoomStartDesign => 'Начать дизайн (3D)';

  @override
  String get templatesTitle => 'Готовый шаблон';

  @override
  String get templatesFlatHeader => 'Вся квартира (коробка)';

  @override
  String templatesFlatName(int count) {
    return '$count-комнатная квартира';
  }

  @override
  String templatesFlatArea(String area, int rooms) {
    return '~$area м² · помещений: $rooms';
  }

  @override
  String get templatesRoomHeader => 'Одна комната';

  @override
  String get templatesApproxNote =>
      'Всё примерно — потом измените. Коридор не учтён.';

  @override
  String get templatesCreating => 'Создаём квартиру…';

  @override
  String get templatesCreateFailed =>
      'Не удалось создать квартиру. Попробуйте ещё раз.';

  @override
  String get templateEstimateTitle => 'Смета квартиры';

  @override
  String get templateEstimateTotal => 'Примерно всего';

  @override
  String get templateEstimateNote =>
      'Примерный расчёт по размерам шаблона. Измените комнату в Студии — смета обновится.';

  @override
  String get templateEstimateFailed => 'Не удалось рассчитать смету';

  @override
  String get templateEstimateHome => 'На главную';

  @override
  String get addTypeTitle => 'Что добавить?';

  @override
  String get addTypeFurniture => 'Мебель';

  @override
  String get addTypeFurnitureHint => 'Загрузите фото мебели или файл 3D-двери';

  @override
  String get addTypeWallpaper => 'Обои';

  @override
  String get addTypeWallpaperHint => 'Фото, цена, размер рулона';

  @override
  String get sellerHomeTitle => 'Мой магазин';

  @override
  String get sellerHomeSeeAll => 'Смотреть все';

  @override
  String get sellerHomeAdd => 'Добавить';

  @override
  String get wallpaperApprovedPhotoLocked =>
      'Фото одобренных обоев заменить нельзя — добавьте новые обои.';

  @override
  String get wallpaperRejectedResubmit =>
      'После сохранения обои снова уйдут на проверку.';

  @override
  String get wizardWallLengthField => 'Точная длина';

  @override
  String get quickRoomProjectName => 'Название проекта';

  @override
  String get guestStudioNudge =>
      'Вы работаете как гость. Зарегистрируйтесь — комнаты сохранятся в аккаунте и откроются на другом устройстве.';

  @override
  String get navAddProduct => 'Добавить товар';

  @override
  String get sellerModeToBuyer => 'Перейти в режим покупателя';

  @override
  String get sellerModeToBuyerHint => 'Студия и ваши проекты';

  @override
  String get sellerModeToSeller => 'Вернуться в режим продавца';

  @override
  String get sellerModeToSellerHint => 'Ваш магазин, товары и заказы';

  @override
  String get ustaModeToUsta => 'Вернуться в режим мастера';

  @override
  String get ustaModeToUstaHint => 'Заявки, портфолио и ваши проекты';

  @override
  String get sellerPanelStats => 'Статистика';

  @override
  String get sellerPanelOrdersEmpty => 'Заказов пока нет';

  @override
  String sellerPanelOrderItems(int count) {
    return 'Товаров: $count';
  }

  @override
  String get sellerStatCatalog => 'В каталоге';

  @override
  String get sellerStatReview => 'На проверке';

  @override
  String get sellerStatInquiries => 'Обращения';

  @override
  String get sellerStatPlacements => 'В комнатах';

  @override
  String sellerAttentionRejected(int count) {
    return 'Отклонено товаров: $count — проверьте';
  }

  @override
  String get sellerProductsFilterAll => 'Все';

  @override
  String get sellerProductsFilterEmpty => 'Нет товаров с этим статусом';

  @override
  String get sellerProductNoPrice => 'Без цены';

  @override
  String navBadgeSemantic(String label, int count) {
    return '$label, новых: $count';
  }

  @override
  String get navOrders => 'Заказы';

  @override
  String get navInquiries => 'Обращения';

  @override
  String get navAddWork => 'Добавить работу';

  @override
  String get navAddWorkSemantic => 'Добавить работу в портфолио';

  @override
  String get navAddWorkShort => 'Работа';

  @override
  String get navNewProjectShort => 'Проект';

  @override
  String get ustaPanelStatNew => 'Новые';

  @override
  String get ustaPanelStatTotal => 'Всего заявок';

  @override
  String get ustaPanelStatPortfolio => 'Портфолио';

  @override
  String get ustaPanelRecent => 'Последние заявки';

  @override
  String get ustaPanelNoLeads => 'Заявок пока нет';

  @override
  String get ustaPanelNoLeadsHint =>
      'Если портфолио заполнено, клиенты пишут быстрее';

  @override
  String get ustaPanelPortfolioEmpty =>
      'Добавьте фото своих работ — клиенты выбирают по ним';

  @override
  String get ustaPanelProjects => 'Мои проекты';

  @override
  String get ustaPanelRejectedFix => 'Исправить и отправить снова';

  @override
  String get portfolioUploading => 'Загрузка…';

  @override
  String get portfolioUploaded => 'Работа добавлена в портфолио';

  @override
  String get appModeHintSeller =>
      'Теперь у вас меню продавца. В режим покупателя можно перейти в Профиле или через значок вверху';

  @override
  String get appModeHintUsta =>
      'Теперь у вас меню мастера. В режим покупателя можно перейти в Профиле или через значок вверху';

  @override
  String get appModeBuyer => 'Покупатель';

  @override
  String get appModeSeller => 'Продавец';

  @override
  String get appModeUsta => 'Мастер';

  @override
  String get appModeSheetTitle => 'Выберите режим';

  @override
  String get appModeSwitcherTooltip => 'Сменить режим';

  @override
  String get scanReviewScreenSetAside => 'Похоже на телевизор, не добавлено';

  @override
  String scanReviewScreensNote(int count) {
    return 'Окна, похожие на телевизор ($count), не добавлены в план. Если это настоящее окно, нажмите «Это окно».';
  }

  @override
  String get scanReviewKeepWindow => 'Это окно';

  @override
  String scanReviewCeilingScanned(String value) {
    return 'Скан: $value';
  }

  @override
  String scanReviewArea(String area) {
    return '$area м²';
  }

  @override
  String get furnitureTypeOshxona => 'Кухонная мебель';

  @override
  String get furnitureTypeKaravot => 'Мебель для спальни';

  @override
  String get furnitureTypeDivan => 'Диван / кресло';

  @override
  String get furnitureTypeStol => 'Стол';

  @override
  String get furnitureTypeStul => 'Стул';

  @override
  String get furnitureTypeShkaf => 'Шкаф / стеллаж';

  @override
  String get furnitureTypeBolalar => 'Детская мебель';

  @override
  String get furnitureTypeOfis => 'Офисная мебель';

  @override
  String get furnitureTypeHammom => 'Мебель для ванной';

  @override
  String get furnitureTypeLampa => 'Люстры и светильники';

  @override
  String get furnitureTypeBoshqa => 'Другое';

  @override
  String get addProductType => 'Тип';

  @override
  String get addProductNeedType => 'Выберите тип модели';

  @override
  String get finishAddTileTitle => 'Добавить плитку';

  @override
  String get finishAddBoardTitle => 'Добавить паркет / ламинат';

  @override
  String get finishEditTitle => 'Изменить товар';

  @override
  String get finishPhotoHint => 'Снимите поверхность крупно, при ровном свете';

  @override
  String get finishNeedPhoto => 'Добавьте фото';

  @override
  String get finishFinish => 'Поверхность';

  @override
  String get finishGlossy => 'Глянцевая';

  @override
  String get finishMatte => 'Матовая';

  @override
  String get finishNeedFinish => 'Выберите поверхность';

  @override
  String get finishSize => 'Размер';

  @override
  String get finishSizeOther => 'Другой';

  @override
  String get finishSizeW => 'Ширина, см';

  @override
  String get finishSizeH => 'Длина, см';

  @override
  String get finishNeedSize => 'Выберите размер';

  @override
  String get finishSizeInvalid => 'От 5 до 200 см';

  @override
  String get finishWhere => 'Куда';

  @override
  String get finishPol => 'Пол';

  @override
  String get finishDevor => 'Стена';

  @override
  String get finishBoth => 'Пол и стена';

  @override
  String get finishNeedWhere => 'Выберите, куда';

  @override
  String get finishPrice => 'Цена, сум/м²';

  @override
  String get finishNeedPrice => 'Укажите цену';

  @override
  String get finishPriceInvalid => 'От 1 000 до 20 000 000 сум';

  @override
  String get finishBoardType => 'Тип';

  @override
  String get finishParket => 'Паркет';

  @override
  String get finishLaminat => 'Ламинат';

  @override
  String get finishNeedBoardType => 'Выберите тип';

  @override
  String get finishThickness => 'Толщина, мм (необязательно)';

  @override
  String get finishThicknessInvalid => 'От 2 до 30 мм';

  @override
  String get photoPickFailed => 'Не удалось открыть фото. Нажмите ещё раз.';

  @override
  String get finishFaceSize => 'Размер пола на фото (необязательно)';

  @override
  String get finishFaceHint =>
      'Какую площадь пола показывает фото, мм. Студия уложит фото в этом размере.';

  @override
  String get finishFaceW => 'Ширина, мм';

  @override
  String get finishFaceH => 'Длина, мм';

  @override
  String get finishFaceInvalid => 'Ширина и длина вместе, 50–5000 мм';

  @override
  String get finishSentForReview => 'Отправлено на проверку';

  @override
  String get finishUpdated => 'Сохранено';

  @override
  String get finishPhotoLocked =>
      'Фото одобренного товара заменить нельзя — добавьте новый.';

  @override
  String get finishRejectedResubmit =>
      'Отклонено. После сохранения уйдёт на повторную проверку.';

  @override
  String get finishRecheckTitle => 'Повторная проверка';

  @override
  String get finishRecheckBody =>
      'При изменении цены или свойств товар снова уйдёт на проверку';

  @override
  String get finishRecheckConfirm => 'Продолжить';

  @override
  String get finishFailed => 'Не удалось сохранить. Попробуйте ещё раз.';

  @override
  String get addTypeTile => 'Плитка';

  @override
  String get addTypeTileHint => 'Глянец или мат, размер, цена за м²';

  @override
  String get addTypeBoard => 'Паркет / ламинат';

  @override
  String get addTypeBoardHint => 'Паркет или ламинат, цена за м²';

  @override
  String get shopTabFinishes => 'Плитка, паркет, краска';

  @override
  String get shopFinishesEmpty => 'Пока нет плитки, паркета или краски';

  @override
  String shopFinishSize(String w, String h) {
    return '$w×$h см';
  }

  @override
  String shopFinishThickness(String mm) {
    return '$mm мм';
  }

  @override
  String get shopFinishDeleteTitle => 'Удалить товар?';

  @override
  String get shopFinishAdd => 'Плитка, паркет, краска';

  @override
  String get addTypePaint => 'Краска';

  @override
  String get addTypePaintHint => 'Для стен: цвет, банка, цена';

  @override
  String get paintAddTitle => 'Добавить краску';

  @override
  String get paintEditTitle => 'Изменить краску';

  @override
  String get paintPhotoHint => 'Фото банки — по желанию';

  @override
  String get paintColor => 'Цвет';

  @override
  String get paintColorHex => 'Код цвета (#RRGGBB)';

  @override
  String get paintNeedColor => 'Выберите цвет';

  @override
  String get paintHexInvalid =>
      'Только 0–9 и A–F, в виде #RRGGBB, например #F5F0E8';

  @override
  String get paintHexHint => '6 знаков: 0–9 и A–F';

  @override
  String get paintFinish => 'Поверхность';

  @override
  String get paintSatin => 'Полуматовая';

  @override
  String get paintPack => 'Объём банки';

  @override
  String get paintNeedPack => 'Укажите объём банки';

  @override
  String get paintPackInvalid => 'От 0,1 до 100';

  @override
  String get paintLitre => 'литр';

  @override
  String get paintKg => 'кг';

  @override
  String get paintPrice => 'Цена за банку, сум';

  @override
  String get paintBrand => 'Бренд (по желанию)';

  @override
  String get paintCoverageLitre => 'Сколько м² на 1 литр (по желанию)';

  @override
  String get paintCoverageKg => 'Сколько м² на 1 кг';

  @override
  String get paintCoverageHint =>
      'Указано на этикетке, на один слой. По нему считается смета';

  @override
  String get paintNeedCoverage => 'Для банки в кг укажите, сколько м² на 1 кг';

  @override
  String get paintCoverageInvalid => 'От 1 до 30 м²';

  @override
  String get addTypeDoor => 'Дверь';

  @override
  String get addTypeDoorHint => 'Фото, размер, тип, цена';

  @override
  String get addTypeWindow => 'Окно';

  @override
  String get addTypeWindowHint => 'Фото, размер, рама, цена';

  @override
  String get openingDoorAddTitle => 'Добавить дверь';

  @override
  String get openingDoorEditTitle => 'Изменить дверь';

  @override
  String get openingWindowAddTitle => 'Добавить окно';

  @override
  String get openingWindowEditTitle => 'Изменить окно';

  @override
  String get openingDoorPhotoHint =>
      'Снимите дверь спереди целиком: Studio положит это фото на полотно двери';

  @override
  String get openingWindowPhotoHint =>
      'Снимите окно спереди целиком: Studio положит это фото в оконный проём';

  @override
  String get openingSizeHint =>
      'Studio предложит товар для проёмов близкого размера (±10 см)';

  @override
  String get openingWidth => 'Ширина, мм';

  @override
  String get openingHeight => 'Высота, мм';

  @override
  String get openingNeedWidth => 'Введите ширину';

  @override
  String get openingNeedHeight => 'Введите высоту';

  @override
  String openingSizeInvalid(int min, int max) {
    return 'От $min до $max мм';
  }

  @override
  String get openingDoorKind => 'Открывание';

  @override
  String get doorKindHinged => 'Распашная';

  @override
  String get doorKindDoubleHinged => 'Двустворчатая';

  @override
  String get doorKindSliding => 'Раздвижная';

  @override
  String get doorKindDoubleSliding => 'Двойная раздвижная';

  @override
  String get openingNeedDoorKind => 'Выберите тип открывания';

  @override
  String get openingDoorUse => 'Назначение';

  @override
  String get doorUseInterior => 'Межкомнатная';

  @override
  String get doorUseEntrance => 'Входная';

  @override
  String get openingNeedDoorUse => 'Выберите: межкомнатная или входная';

  @override
  String get openingWindowScheme => 'Схема открывания';

  @override
  String get windowSchemeFixed => 'Глухое';

  @override
  String get windowSchemeCasement => 'Поворотное';

  @override
  String get windowSchemeTiltTurn => 'Поворотно-откидное';

  @override
  String get windowSchemeSliding => 'Раздвижное';

  @override
  String get openingNeedScheme => 'Выберите схему открывания';

  @override
  String get openingFrame => 'Рама';

  @override
  String get frameMaterialPvc => 'ПВХ';

  @override
  String get frameMaterialAluminum => 'Алюминий';

  @override
  String get frameMaterialWood => 'Дерево';

  @override
  String get openingNeedFrame => 'Выберите раму';

  @override
  String get openingGlazing => 'Стеклопакет';

  @override
  String openingGlazingN(int n) {
    return '$n-камерный';
  }

  @override
  String get openingNeedGlazing => 'Выберите стеклопакет';

  @override
  String get openingColor => 'Цвет (необязательно)';

  @override
  String get openingPrice => 'Цена за штуку, сум';

  @override
  String get addTypeCeiling => 'Потолок';

  @override
  String get addTypeCeilingHint =>
      'Плёнка, гипсокартон, профиль, лента, галтель';

  @override
  String get ceilingTypeTitle => 'Какой материал для потолка?';

  @override
  String get ceilingFilm => 'Натяжная плёнка';

  @override
  String get ceilingFilmHint => 'Цена за м², фактура, цвет';

  @override
  String get ceilingBoard => 'Гипсокартон';

  @override
  String get ceilingBoardHint => 'Размер листа, цена листа';

  @override
  String get ceilingProfile => 'Профиль';

  @override
  String get ceilingProfileHint => 'Длина, цена за штуку';

  @override
  String get ceilingStrip => 'LED-лента';

  @override
  String get ceilingStripHint => 'Длина катушки, цена';

  @override
  String get ceilingCornice => 'Галтель';

  @override
  String get ceilingCorniceHint => 'Длина планки, цвет, цена';

  @override
  String get ceilingFinish => 'Фактура';

  @override
  String get ceilingFilmMatte => 'Матовая';

  @override
  String get ceilingFilmGlossy => 'Глянцевая';

  @override
  String get ceilingNeedFinish => 'Выберите фактуру';

  @override
  String get ceilingColor => 'Цвет';

  @override
  String get ceilingColorOptional => 'Цвет (необязательно)';

  @override
  String get ceilingNeedColor => 'Выберите цвет';

  @override
  String get ceilingSheetHint => 'Размер одного листа, мм. Обычно 1200×2500.';

  @override
  String get ceilingThickness => 'Толщина, мм (необязательно)';

  @override
  String get ceilingThicknessInvalid => 'От 6 до 25 мм';

  @override
  String get ceilingLength => 'Длина, м';

  @override
  String get ceilingLengthHint =>
      'Длина одной штуки (катушки, планки). Если продаёте метрами, укажите 1.';

  @override
  String get ceilingNeedLength => 'Укажите длину';

  @override
  String get ceilingPricePerM2 => 'Цена, сум/м²';

  @override
  String get ceilingPricePerSheet => 'Цена, сум/лист';

  @override
  String get ceilingPricePerPiece => 'Цена, сум/шт.';

  @override
  String get ceilingPhotoHint =>
      'Фото необязательно: в Студии видны название, цена и цвет.';

  @override
  String ceilingAddTitle(String kind) {
    return 'Добавить: $kind';
  }

  @override
  String ceilingEditTitle(String kind) {
    return 'Изменить: $kind';
  }

  @override
  String ceilingLengthInvalid(String min, String max) {
    return 'От $min до $max м';
  }

  @override
  String get addTypeElectrical => 'Электрика';

  @override
  String get addTypeElectricalHint =>
      'Розетки, выключатели, кабель, щит, светильники';

  @override
  String get elecTypeTitle => 'Какой электротовар?';

  @override
  String get elecSocket => 'Розетка';

  @override
  String get elecSocketHint => 'Тип, цвет, цена';

  @override
  String get elecSwitch => 'Выключатель';

  @override
  String get elecSwitchHint => '1 или 2 клавиши, цена';

  @override
  String get elecCable => 'Кабель';

  @override
  String get elecCableHint => 'Сечение, цена за метр';

  @override
  String get elecPanel => 'Электрощит';

  @override
  String get elecPanelHint => 'Число модулей, цена';

  @override
  String get elecLight => 'Светильник';

  @override
  String get elecLightHint => 'Тип светильника в Студии, цена';

  @override
  String get elecVariant => 'Тип';

  @override
  String get elecNeedVariant => 'Выберите тип';

  @override
  String get elecSocketSingle => 'Одинарная';

  @override
  String get elecSocketDouble => 'Двойная';

  @override
  String get elecSocketMedia => 'Медиа (TV, интернет)';

  @override
  String get elecSocketPower => 'Для плиты (32 А)';

  @override
  String get elecSocketIp44 => 'Влагозащищённая (IP44)';

  @override
  String get elecSwitchOne => '1 клавиша';

  @override
  String get elecSwitchTwo => '2 клавиши';

  @override
  String get elecCableSection => 'Сечение (3-жильный кабель)';

  @override
  String get elecNeedSection => 'Выберите сечение';

  @override
  String get elecCableSectionHint =>
      '3×6 мм² идёт в линию плиты, остальные — в обычную проводку комнаты.';

  @override
  String get elecPanelModules => 'Число модулей';

  @override
  String get elecNeedModules => 'Укажите число модулей';

  @override
  String get elecModulesInvalid => 'От 2 до 72';

  @override
  String get elecLightType => 'Тип светильника';

  @override
  String get elecLightTypeHint =>
      'Когда в Студии ставят светильник этого типа, покупатель сможет выбрать ваш.';

  @override
  String get elecPricePerMetre => 'Цена, сум/м';

  @override
  String get elecPhotoHint =>
      'Фото необязательно: в Студии видны название, цена и ваш магазин.';

  @override
  String elecModulesN(int n) {
    return '$n мод.';
  }

  @override
  String get lightPendant => 'Подвесной';

  @override
  String get lightChandelier => 'Люстра';

  @override
  String get lightCeiling => 'Потолочный';

  @override
  String get lightDownlight => 'Даунлайт';

  @override
  String get lightSpotlight => 'Спот';

  @override
  String get lightIes => 'IES спот';

  @override
  String get lightLedPanel => 'LED панель';

  @override
  String get lightLedLinear => 'LED линейный';

  @override
  String get lightTrack => 'Трековый (шина)';

  @override
  String get lightLedTrack => 'LED трековый';

  @override
  String get lightBra => 'Бра';

  @override
  String get lightBath => 'Для ванной';

  @override
  String get lightFloorLamp => 'Торшер';

  @override
  String get addTypePlumbing => 'Сантехника';

  @override
  String get addTypePlumbingHint =>
      'Смеситель, сифон, бойлер, полотенцесушитель';

  @override
  String get plumbTypeTitle => 'Какая сантехническая деталь?';

  @override
  String get plumbMixer => 'Смеситель';

  @override
  String get plumbMixerHint => 'Раковина, кухня, ванна, душ, биде';

  @override
  String get plumbTrap => 'Сифон и трап';

  @override
  String get plumbTrapHint => 'Сифон, трап, гофра унитаза';

  @override
  String get plumbRail => 'Полотенцесушитель';

  @override
  String get plumbRailHint => 'Водяной или электрический, с размером';

  @override
  String get plumbHeater => 'Бойлер';

  @override
  String get plumbHeaterHint => 'Водонагреватель, объём в литрах';

  @override
  String get plumbFrame => 'Инсталляция';

  @override
  String get plumbFrameHint => 'Рама для подвесного унитаза';

  @override
  String get plumbPart => 'Краны и другие детали';

  @override
  String get plumbPartHint => 'Кран, шланг, коллектор, счётчик, фильтр';

  @override
  String get plumbVariant => 'Для чего';

  @override
  String get plumbVariantHint => 'В смете даёт цену именно этой строки';

  @override
  String get plumbMixerBasin => 'Раковина';

  @override
  String get plumbMixerKitchen => 'Кухня (мойка)';

  @override
  String get plumbMixerBath => 'Ванна и душ';

  @override
  String get plumbMixerShower => 'Душ';

  @override
  String get plumbMixerBidet => 'Гигиенический (биде)';

  @override
  String get plumbTrapBasin => 'Сифон раковины';

  @override
  String get plumbTrapKitchen => 'Сифон мойки';

  @override
  String get plumbTrapBath => 'Сифон ванны';

  @override
  String get plumbTrapShower => 'Сифон поддона';

  @override
  String get plumbTrapFloor => 'Трап в пол';

  @override
  String get plumbTrapToilet => 'Гофра унитаза';

  @override
  String get plumbTrapWasher => 'Сифон стиральной машины';

  @override
  String get plumbTrapDish => 'Сифон посудомойки';

  @override
  String get plumbRailWater => 'Водяной';

  @override
  String get plumbRailElectric => 'Электрический';

  @override
  String get plumbPartTapWasher => 'Кран стиральной машины';

  @override
  String get plumbPartTapDish => 'Кран посудомойки';

  @override
  String get plumbPartHose => 'Подводка';

  @override
  String get plumbPartCollector => 'Коллектор';

  @override
  String get plumbPartMeter => 'Счётчик воды';

  @override
  String get plumbPartFilter => 'Фильтр грубой очистки';

  @override
  String get plumbPartReducer => 'Редуктор давления';

  @override
  String get plumbPartCheckValve => 'Обратный клапан';

  @override
  String get plumbRailSize => 'Размер (ширина × высота, мм)';

  @override
  String get plumbRailSizeHint => 'Размеры полотенцесушителя в Студии';

  @override
  String get plumbNeedSize => 'Выберите размер';

  @override
  String get plumbVolume => 'Объём, л';

  @override
  String get plumbNeedVolume => 'Укажите объём';

  @override
  String get plumbVolumeInvalid => 'Должно быть 10–300 л';

  @override
  String get plumbPhotoHint =>
      'Фото по желанию: в Студии видны название, цена и ваш магазин';

  @override
  String get plumbColorChrome => 'Хром';

  @override
  String get plumbColorBlack => 'Чёрный';

  @override
  String get plumbColorGold => 'Золото';

  @override
  String get plumbColorWhite => 'Белый';

  @override
  String get plumbColorBronze => 'Бронза';

  @override
  String get plumbColorGraphite => 'Графит';

  @override
  String plumbVolumeN(int n) {
    return '$n л';
  }

  @override
  String get addTypePlinth => 'Плинтус';

  @override
  String get addTypePlinthHint => 'МДФ, ПВХ, дерево, алюминий';

  @override
  String get addTypeRadiator => 'Радиатор';

  @override
  String get addTypeRadiatorHint => 'Алюминий, биметалл, стальной панельный';

  @override
  String get prMaterial => 'Материал';

  @override
  String get prNeedMaterial => 'Выберите материал';

  @override
  String get prBodyMdf => 'МДФ';

  @override
  String get prBodyPvc => 'ПВХ';

  @override
  String get prBodyWood => 'Дерево';

  @override
  String get prBodyAluminum => 'Алюминий';

  @override
  String get prBodyPolyurethane => 'Полиуретан';

  @override
  String get prBodyBimetal => 'Биметалл';

  @override
  String get prBodySteel => 'Стальной панельный';

  @override
  String get prHeight => 'Высота, мм';

  @override
  String get prThickness => 'Толщина, мм';

  @override
  String get prWidth => 'Ширина, мм';

  @override
  String get prLength => 'Длина одной штуки, м';

  @override
  String get prPlinthHint =>
      'В Студии плинтус рисуется этого размера. Продаёте на метры — укажите длину 1.';

  @override
  String get prNeedHeight => 'Укажите высоту';

  @override
  String get prNeedThickness => 'Укажите толщину';

  @override
  String get prNeedWidth => 'Укажите ширину';

  @override
  String get prNeedLength => 'Укажите длину';

  @override
  String prRangeMm(int min, int max) {
    return 'Должно быть $min–$max мм';
  }

  @override
  String get prLengthInvalid => 'Должно быть 0,5–4 м';

  @override
  String get prSections => 'Количество секций';

  @override
  String get prSectionsHint =>
      'Сколько секций в одной штуке. Продаёте по секциям — укажите 1: смета считает по секциям.';

  @override
  String get prNeedSections => 'Укажите количество секций';

  @override
  String get prSectionsInvalid => 'Должно быть 1–40';

  @override
  String get prPanelHint => 'В Студии радиатор рисуется этой ширины.';

  @override
  String get prHeat => 'Теплоотдача, Вт (необязательно)';

  @override
  String get prHeatInvalid => 'Должно быть 50–10000 Вт';

  @override
  String get prColorWhite => 'Белый';

  @override
  String get prColorCream => 'Кремовый';

  @override
  String get prColorWalnut => 'Орех';

  @override
  String get prColorWenge => 'Венге';

  @override
  String get prColorGrey => 'Серый';

  @override
  String get prColorBlack => 'Чёрный';

  @override
  String get prColorAnthracite => 'Антрацит';

  @override
  String prSectionsN(int n) {
    return '$n секц.';
  }

  @override
  String prHeatN(int n) {
    return '$n Вт';
  }

  @override
  String get addTypeBuilding => 'Стройматериалы';

  @override
  String get addTypeBuildingHint =>
      'Штукатурка, шпаклёвка, грунт, плиточный клей, затирка, гидроизоляция…';

  @override
  String get bmTypeTitle => 'Какой материал?';

  @override
  String get bmPlaster => 'Штукатурка';

  @override
  String get bmPlasterHint => 'Мешок, кг';

  @override
  String get bmPutty => 'Шпаклёвка';

  @override
  String get bmPuttyHint => 'Мешок, кг';

  @override
  String get bmPrimer => 'Грунтовка';

  @override
  String get bmPrimerHint => 'Канистра или мешок, л или кг';

  @override
  String get bmTileGlue => 'Плиточный клей';

  @override
  String get bmTileGlueHint => 'Мешок, кг';

  @override
  String get bmGrout => 'Затирка';

  @override
  String get bmGroutHint => 'Упаковка, кг, с цветом';

  @override
  String get bmMastic => 'Гидроизоляционная мастика';

  @override
  String get bmMasticHint => 'Ведро, кг';

  @override
  String get bmTape => 'Гидроизоляционная лента';

  @override
  String get bmTapeHint => 'Рулон, м';

  @override
  String get bmSkinali => 'Скинали (стеклянный фартук)';

  @override
  String get bmSkinaliHint => 'Цена за 1 м²';

  @override
  String get bmScreed => 'Смесь для стяжки';

  @override
  String get bmScreedHint => 'Мешок, кг';

  @override
  String get bmSilicone => 'Санитарный силикон';

  @override
  String get bmSiliconeHint => 'Тюбик';

  @override
  String get bmPhotoHint =>
      'Фото по желанию: в списке Студии видны название, упаковка, магазин и цена.';

  @override
  String get bmPackKg => 'Объём упаковки, кг';

  @override
  String get bmPackSize => 'Объём упаковки';

  @override
  String get bmTapeLength => 'Длина рулона, м';

  @override
  String get bmNeedPack => 'Укажите объём упаковки';

  @override
  String bmPackInvalid(String min, String max, String unit) {
    return 'Должно быть $min–$max $unit';
  }

  @override
  String bmConsumption(String unit) {
    return 'Расход на 1 м², $unit (необязательно)';
  }

  @override
  String get bmConsumptionPlasterHint =>
      'Для слоя 10 мм. Указан на упаковке. Если пусто, смета берёт свою норму.';

  @override
  String get bmConsumptionLitreHint =>
      'Указан на упаковке. Для грунта в литрах обязателен.';

  @override
  String get bmConsumptionLitre => 'Расход на 1 м², л';

  @override
  String get bmConsumptionHint =>
      'Указан на упаковке. Если пусто, смета берёт свою норму.';

  @override
  String get bmNeedConsumptionLitre =>
      'Для грунта в литрах укажите расход на 1 м²';

  @override
  String get bmPricePerBag => 'Цена за мешок';

  @override
  String get bmPricePerPack => 'Цена за упаковку';

  @override
  String get bmPricePerRoll => 'Цена за рулон';

  @override
  String get bmPricePerM2 => 'Цена за 1 м²';

  @override
  String get bmPricePerTube => 'Цена за тюбик';

  @override
  String get bmColorWhite => 'Белый';

  @override
  String get bmColorLightGrey => 'Светло-серый';

  @override
  String get bmColorGrey => 'Серый';

  @override
  String get bmColorAnthracite => 'Антрацит';

  @override
  String get bmColorBeige => 'Бежевый';

  @override
  String get bmColorBlack => 'Чёрный';

  @override
  String bmConsumptionN(String n, String unit) {
    return '$n $unit/м²';
  }

  @override
  String get paintEnamelNote =>
      'В названии есть «эмаль» или «ПФ-115»: такая эмаль для металла и дерева, Студия не покажет её в списке красок для стен.';

  @override
  String get sellerTourAddTitle => 'Добавить товар';

  @override
  String get sellerTourAddBody =>
      'Сначала выберите тип: мебель, обои, плитка и пол, краска, двери и окна, потолок, электрика, сантехника, плинтус, радиатор или стройматериал. Затем добавьте фото, цену и размеры';

  @override
  String get sellerTourModerationTitle => 'Проверка';

  @override
  String get sellerTourModerationBody =>
      'Новый товар сначала проходит проверку. После подтверждения покупатели видят его в Магазине и в 3D Студии';

  @override
  String get sellerTourStatusTitle => 'Статус';

  @override
  String get sellerTourStatusBody =>
      'У каждого товара указан статус: На проверке, Подтверждено или Отклонено. В «Смотреть все» можно отфильтровать по статусу';

  @override
  String get demoVideoSectionTitle => 'Видеоинструкции';

  @override
  String get demoVideoProfileHint =>
      'Для пользователя, владельца магазина и мастера';

  @override
  String get demoVideoRoleUser => 'Пользователь';

  @override
  String get demoVideoRoleSeller => 'Владелец магазина (продавец)';

  @override
  String get demoVideoRoleUsta => 'Мастер';

  @override
  String get demoVideoError =>
      'Не удалось загрузить видео. Проверьте интернет и попробуйте снова.';

  @override
  String get demoVideoPlay => 'Воспроизвести';

  @override
  String get demoVideoPause => 'Пауза';

  @override
  String get demoVideoPanelTooltip => 'Видеоинструкция';

  @override
  String get updateForcedTitle => 'Установите новую версию';

  @override
  String get updateForcedBody =>
      'Эта версия приложения больше не работает. Обновите его, чтобы продолжить.';

  @override
  String get updateButton => 'Обновить';

  @override
  String get updateAvailableTitle => 'Доступна новая версия';

  @override
  String updateAvailableBody(String version) {
    return 'Вышла Andoza AI $version: исправления и новые возможности. Обновите приложение.';
  }

  @override
  String get updateLater => 'Позже';

  @override
  String get updateDownloaded => 'Обновление загружено';

  @override
  String get updateRestart => 'Перезапустить';
}
