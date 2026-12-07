import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app_mode.dart';

/// What the middle "+" slot does in each mode.
enum PlusAction { newProject, addProduct, addPortfolioWork }

/// Which counter, if any, a menu slot shows.
enum NavBadge { none, sellerOrders, sellerInquiries, ustaLeads }

/// One bottom-menu slot. A null [route] is the "+" slot.
class ModeNavSlot {
  const ModeNavSlot(this.route, [this.badge = NavBadge.none]);

  final String? route;
  final NavBadge badge;
}

const _buyerSlots = [
  ModeNavSlot('/'),
  ModeNavSlot('/shop/s1'),
  ModeNavSlot(null),
  ModeNavSlot('/masters/u1'),
  ModeNavSlot('/profile'),
];

const _sellerSlots = [
  ModeNavSlot('/'),
  ModeNavSlot('/business/orders', NavBadge.sellerOrders),
  ModeNavSlot(null),
  ModeNavSlot('/business/inquiries', NavBadge.sellerInquiries),
  ModeNavSlot('/profile'),
];

const _ustaSlots = [
  ModeNavSlot('/'),
  ModeNavSlot('/shop/s1'),
  ModeNavSlot(null),
  ModeNavSlot('/business/leads', NavBadge.ustaLeads),
  ModeNavSlot('/profile'),
];

/// The five bottom-menu slots of [mode]; slot 2 is always the "+".
List<ModeNavSlot> modeNavSlots(AppMode mode) => switch (mode) {
      AppMode.buyer => _buyerSlots,
      AppMode.seller => _sellerSlots,
      AppMode.usta => _ustaSlots,
    };

PlusAction plusActionFor(AppMode mode) => switch (mode) {
      AppMode.buyer => PlusAction.newProject,
      AppMode.seller => PlusAction.addProduct,
      AppMode.usta => PlusAction.addPortfolioWork,
    };

/// The part of a path that identifies a tab: `/shop/s1/p/4` -> `/shop`, but
/// the business tabs share `/business`, so they keep their second segment
/// (`/business/orders/o1` -> `/business/orders`).
String _head(String path) {
  final segs = path.split('/');
  final n = segs.length > 1 && segs[1] == 'business' ? 3 : 2;
  return segs.take(n).join('/');
}

/// The menu slot a shell [location] belongs to in [mode]; null when no slot
/// of that mode matches (a deep link to another mode's tab highlights none).
int? tabIndexFor(AppMode mode, String location) {
  if (location == '/') return 0;
  final head = _head(location);
  final slots = modeNavSlots(mode);
  for (var i = 1; i < slots.length; i++) {
    final route = slots[i].route;
    if (route != null && _head(route) == head) return i;
  }
  return null;
}

/// True when the current route is a bottom-menu tab of the active mode, so
/// its screen is a root and shows no back arrow. A tab page that was pushed
/// (the router can pop) is not a root.
bool isTabRoot(WidgetRef ref, BuildContext context) {
  final mode = ref.watch(appModeProvider);
  // A screen mounted outside a router (widget tests) is never a tab root.
  final router = GoRouter.maybeOf(context);
  if (router == null) return false;
  // A tab page pushed on top of another page (Profile → Biznes → Buyurtmalar)
  // can go back, so it keeps its arrow.
  if (router.canPop()) return false;
  return tabIndexFor(mode, GoRouterState.of(context).matchedLocation) != null;
}
