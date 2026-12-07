import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_mode/app_mode.dart';

/// «Sotuvchi rejimi»: true when the app shows the seller UI — Home is the
/// seller panel, the menu "+" adds a product, and the Studio and new-project
/// entries are hidden. Derived from [appModeProvider].
final sellerModeProvider = Provider<bool>(
  (ref) => ref.watch(appModeProvider) == AppMode.seller,
);
