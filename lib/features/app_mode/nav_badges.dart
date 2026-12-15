import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/business_profile.dart';
import '../../providers/business_provider.dart';
import 'mode_nav.dart';

/// The count shown on a bottom-menu slot. Each badge reads only its own
/// source, and a slot only asks for its badge in the current mode, so a buyer
/// never triggers a business request. Loading or failed = no badge.
/// autoDispose: a badge that left the screen (logout, another mode) must not
/// keep its source alive, or the next account is asked for it at sign-in.
final navBadgeCountProvider = Provider.autoDispose.family<int, NavBadge>((ref, badge) {
  switch (badge) {
    case NavBadge.none:
      return 0;
    case NavBadge.sellerOrders:
      return ref.watch(mySellerOrdersProvider).maybeWhen(
            data: (orders) => orders.where((o) => o.status == SellerOrderStage.accepted).length,
            orElse: () => 0,
          );
    case NavBadge.sellerInquiries:
      return ref.watch(myStatsProvider).maybeWhen(
            data: (s) => s.inquiriesNew,
            orElse: () => 0,
          );
    case NavBadge.ustaLeads:
      return ref.watch(myLeadsProvider).maybeWhen(
            data: (leads) => leads.where((l) => l.status == LeadStatus.fresh).length,
            orElse: () => 0,
          );
  }
});

/// Re-fetches the badge sources of [badges] (app resumed from background).
void refreshNavBadges(WidgetRef ref, Iterable<NavBadge> badges) {
  for (final b in badges) {
    switch (b) {
      case NavBadge.none:
        break;
      case NavBadge.sellerOrders:
        ref.invalidate(mySellerOrdersProvider);
      case NavBadge.sellerInquiries:
        ref.invalidate(myStatsProvider);
      case NavBadge.ustaLeads:
        ref.invalidate(myLeadsProvider);
    }
  }
}
