import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_tokens.dart';
import '../../features/app_mode/app_mode.dart';
import '../../features/app_mode/mode_hint.dart';
import '../../features/tour/seller_tour.dart';
import '../../providers/auth_provider.dart';
import '../../providers/business_provider.dart';
import '../studio/studio_prewarm.dart';
import 'home_with_projects_screen.dart';
import 'mode_switcher.dart';
import 'seller_panel_screen.dart';
import 'usta_panel_screen.dart';

/// What the Uy tab (`/`) shows: the seller panel in «Sotuvchi rejimi», the
/// usta panel in the usta mode, otherwise the ordinary projects Home. Until
/// the account's roles arrive everyone gets the ordinary Home, so an ordinary
/// user sees no change.
///
/// An account with more than one mode also gets, above whichever Home it is
/// on, the mode chip ([ModeSwitcherChip]) and, once per device in a business
/// mode, the hint that says how to get back to the buyer mode.
class HomeRoute extends ConsumerWidget {
  const HomeRoute({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rooms open into the Studio WebView from here: warm it up once.
    if (!StudioPrewarm.started && ref.read(authStateProvider) is AuthAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) => StudioPrewarm.run());
    }
    final mode = ref.watch(appModeProvider);
    final screen = switch (mode) {
      AppMode.seller => const SellerTourLauncher(child: SellerPanelScreen()),
      AppMode.usta => const UstaPanelScreen(),
      AppMode.buyer => const HomeWithProjectsScreen(),
    };
    final roles = ref.watch(accountRolesProvider).valueOrNull;
    final modes = roles == null ? const <AppMode>[] : availableModes(roles);
    if (modes.length < 2) return screen;

    final hint = ref.watch(modeHintProvider);
    final showHint = mode != AppMode.buyer &&
        (hint == ModeHintState.due || hint == ModeHintState.showing);
    if (showHint && hint == ModeHintState.due) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(modeHintProvider.notifier).markShown(),
      );
    }

    return ColoredBox(
      color: mode == AppMode.buyer
          ? Theme.of(context).scaffoldBackgroundColor
          : DesignTokens.backgroundLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                DesignTokens.screenPaddingHorizontal,
                DesignTokens.spacingSm,
                DesignTokens.screenPaddingHorizontal,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: ModeSwitcherChip(modes: modes),
                  ),
                  if (showHint) ...[
                    const SizedBox(height: DesignTokens.spacingSm),
                    ModeHintBanner(
                      mode: mode,
                      onClose: () => ref.read(modeHintProvider.notifier).dismiss(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // The strip above already took the status-bar inset.
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: screen,
            ),
          ),
        ],
      ),
    );
  }
}
