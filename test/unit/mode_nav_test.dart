import 'package:flutter_test/flutter_test.dart';

import 'package:tamir_uy_mobile_flutter/features/app_mode/app_mode.dart';
import 'package:tamir_uy_mobile_flutter/features/app_mode/mode_nav.dart';

void main() {
  List<String?> routes(AppMode m) => modeNavSlots(m).map((s) => s.route).toList();

  test('every mode has 5 slots with "+" in the middle', () {
    for (final m in AppMode.values) {
      expect(modeNavSlots(m).length, 5);
      expect(modeNavSlots(m)[2].route, isNull);
    }
  });

  test('routes per mode', () {
    expect(routes(AppMode.buyer), ['/', '/shop/s1', null, '/masters/u1', '/profile']);
    expect(routes(AppMode.seller),
        ['/', '/business/orders', null, '/business/inquiries', '/profile']);
    expect(routes(AppMode.usta), ['/', '/shop/s1', null, '/business/leads', '/profile']);
  });

  test('badges and plus actions', () {
    expect(modeNavSlots(AppMode.seller)[1].badge, NavBadge.sellerOrders);
    expect(modeNavSlots(AppMode.seller)[3].badge, NavBadge.sellerInquiries);
    expect(modeNavSlots(AppMode.usta)[3].badge, NavBadge.ustaLeads);
    expect(modeNavSlots(AppMode.buyer).every((s) => s.badge == NavBadge.none), isTrue);
    expect(plusActionFor(AppMode.buyer), PlusAction.newProject);
    expect(plusActionFor(AppMode.seller), PlusAction.addProduct);
    expect(plusActionFor(AppMode.usta), PlusAction.addPortfolioWork);
  });

  test('tabIndexFor', () {
    expect(tabIndexFor(AppMode.seller, '/business/orders'), 1);
    expect(tabIndexFor(AppMode.seller, '/business/orders/o1'), 1);
    expect(tabIndexFor(AppMode.seller, '/business/inquiries'), 3);
    expect(tabIndexFor(AppMode.buyer, '/business/orders'), isNull);
    expect(tabIndexFor(AppMode.usta, '/business/leads'), 3);
    expect(tabIndexFor(AppMode.usta, '/shop/s1/p/4'), 1);
    expect(tabIndexFor(AppMode.buyer, '/shop/s9'), 1);
    expect(tabIndexFor(AppMode.seller, '/masters/u1'), isNull);
    expect(tabIndexFor(AppMode.buyer, '/masters/u2'), 3);
    for (final m in AppMode.values) {
      expect(tabIndexFor(m, '/'), 0);
      expect(tabIndexFor(m, '/profile/e5'), 4);
    }
  });
}
