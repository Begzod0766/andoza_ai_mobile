import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../utils/currency.dart';

String tradeLabel(AppLocalizations l10n, UstaTrade t) => switch (t) {
      UstaTrade.elektrik => l10n.tradeElektrik,
      UstaTrade.elektrikLoyihachi => l10n.tradeElektrikLoyihachi,
      UstaTrade.santexnik => l10n.tradeSantexnik,
      UstaTrade.malyar => l10n.tradeMalyar,
      UstaTrade.oboy => l10n.tradeOboy,
      UstaTrade.laminat => l10n.tradeLaminat,
      UstaTrade.brigada => l10n.tradeBrigada,
      UstaTrade.plitkachi => l10n.tradePlitkachi,
      UstaTrade.shtukatur => l10n.tradeShtukatur,
      UstaTrade.gipsokartonchi => l10n.tradeGipsokartonchi,
      UstaTrade.eshikOyna => l10n.tradeEshikOyna,
      UstaTrade.isitishKonditsioner => l10n.tradeIsitishKonditsioner,
      UstaTrade.demontaj => l10n.tradeDemontaj,
    };

String statusLabel(AppLocalizations l10n, ModerationStatus s) => switch (s) {
      ModerationStatus.pending => l10n.businessStatusPending,
      ModerationStatus.approved => l10n.businessStatusApproved,
      ModerationStatus.rejected => l10n.businessStatusRejected,
    };

/// A shop order's stage, as the shop sees it.
String sellerOrderStageLabel(AppLocalizations l, SellerOrderStage s) => switch (s) {
  SellerOrderStage.accepted => l.orderStepAccepted,
  SellerOrderStage.gathering => l.orderStepGathering,
  SellerOrderStage.onTheWay => l.orderStepOnTheWay,
  SellerOrderStage.delivered => l.orderStepDelivered,
  SellerOrderStage.unknown => '',
};

/// A price as the seller types it: digits only, grouped by thousands
/// ("1 250 000"), at most 12 digits (under a trillion so'm). Without the cap a
/// longer number did not fit an int and the price was saved as "not given"
/// without a word. Read the value back with `parseAmount`.
final priceInputFormatters = <TextInputFormatter>[ThousandsInputFormatter()];
