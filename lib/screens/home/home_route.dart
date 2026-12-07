import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/app_mode/app_mode.dart';
import 'home_with_projects_screen.dart';
import 'seller_panel_screen.dart';
import 'usta_panel_screen.dart';

/// What the Uy tab (`/`) shows: the seller panel in «Sotuvchi rejimi», the
/// usta panel in the usta mode, otherwise the ordinary projects Home. Until
/// the account's roles arrive everyone gets the ordinary Home, so an ordinary
/// user sees no change.
class HomeRoute extends ConsumerWidget {
  const HomeRoute({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(appModeProvider)) {
      AppMode.seller => const SellerPanelScreen(),
      AppMode.usta => const UstaPanelScreen(),
      AppMode.buyer => const HomeWithProjectsScreen(),
    };
  }
}
