import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/features/app_mode/app_mode.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';

const _plain = AccountRoles(roles: ['user']);
const _shop = AccountRoles(roles: ['user', 'shop_owner']);
const _usta = AccountRoles(roles: ['user', 'usta']);
const _both = AccountRoles(roles: ['user', 'shop_owner', 'usta']);

/// Reads [appModeProvider] after the roles and the stored preference loaded.
Future<(ProviderContainer, AppMode)> _resolve(
  AccountRoles roles, {
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final c = ProviderContainer(overrides: [
    accountRolesProvider.overrideWith((ref) async => roles),
  ]);
  addTearDown(c.dispose);
  c.listen(appModeProvider, (_, _) {});
  await c.read(accountRolesProvider.future);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  return (c, c.read(appModeProvider));
}

void main() {
  group('availableModes', () {
    test('lists the default first', () {
      expect(availableModes(_plain), [AppMode.buyer]);
      expect(availableModes(_shop), [AppMode.seller, AppMode.buyer]);
      expect(availableModes(_usta), [AppMode.usta, AppMode.buyer]);
      expect(availableModes(_both), [AppMode.seller, AppMode.usta, AppMode.buyer]);
    });
  });

  group('appModeProvider', () {
    test('roles still loading -> buyer', () {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer(overrides: [
        accountRolesProvider.overrideWith((ref) => Completer<AccountRoles>().future),
      ]);
      addTearDown(c.dispose);
      expect(c.read(appModeProvider), AppMode.buyer);
    });

    test('roles error -> buyer', () async {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer(overrides: [
        accountRolesProvider.overrideWith((ref) async => throw Exception('x')),
      ]);
      addTearDown(c.dispose);
      c.listen(accountRolesProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);
      expect(c.read(appModeProvider), AppMode.buyer);
    });

    test('usta only, nothing saved -> usta', () async {
      expect((await _resolve(_usta)).$2, AppMode.usta);
    });

    test('usta only, saved seller is invalid -> usta', () async {
      final r = await _resolve(_usta, prefs: {appModePrefKey: 'seller'});
      expect(r.$2, AppMode.usta);
    });

    test('shop + usta, saved usta -> usta', () async {
      final r = await _resolve(_both, prefs: {appModePrefKey: 'usta'});
      expect(r.$2, AppMode.usta);
    });

    test('legacy buyer flag migrates to the new key', () async {
      final r = await _resolve(_shop, prefs: {legacyBuyerPrefKey: true});
      expect(r.$2, AppMode.buyer);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(appModePrefKey), 'buyer');
      expect(prefs.containsKey(legacyBuyerPrefKey), isFalse);
    });

    test('set stores the mode name', () async {
      final r = await _resolve(_both);
      await r.$1.read(appModePreferenceProvider.notifier).set(AppMode.usta);
      expect(r.$1.read(appModeProvider), AppMode.usta);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(appModePrefKey), 'usta');
    });

    test('set before the load drops the legacy flag', () async {
      final r = await _resolve(_both, prefs: {legacyBuyerPrefKey: true});
      await r.$1.read(appModePreferenceProvider.notifier).set(AppMode.usta);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(legacyBuyerPrefKey), isFalse);
      expect(prefs.getString(appModePrefKey), 'usta');
    });
  });
}
