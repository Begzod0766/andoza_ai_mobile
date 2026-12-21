import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../features/app_mode/app_mode.dart';
import '../../features/app_mode/mode_hint.dart';
import '../../l10n/app_localizations.dart';

IconData modeIcon(AppMode m) => switch (m) {
      AppMode.buyer => Icons.home_outlined,
      AppMode.seller => Icons.storefront,
      AppMode.usta => Icons.handyman_outlined,
    };

String modeName(AppLocalizations l10n, AppMode m) => switch (m) {
      AppMode.buyer => l10n.appModeBuyer,
      AppMode.seller => l10n.appModeSeller,
      AppMode.usta => l10n.appModeUsta,
    };

/// Switches to [m] (the chip and the Profil tiles): the new mode and the
/// move to Home land in the same frame, so the bottom menu and Home are
/// rebuilt once; the device flags are written after that, off the way.
Future<void> switchAppMode(BuildContext context, WidgetRef ref, AppMode m) {
  final saved = Future.wait([
    ref.read(modeHintProvider.notifier).dismiss(),
    ref.read(appModePreferenceProvider.notifier).set(m),
  ]);
  context.go('/');
  return saved;
}

/// «Sotuvchi ▾»: the current mode at the top of Home, for accounts with more
/// than one mode. Opens [ModeSwitcherSheet].
class ModeSwitcherChip extends ConsumerStatefulWidget {
  const ModeSwitcherChip({super.key, required this.modes});

  final List<AppMode> modes;

  @override
  ConsumerState<ModeSwitcherChip> createState() => _ModeSwitcherChipState();
}

class _ModeSwitcherChipState extends ConsumerState<ModeSwitcherChip> {
  /// The mode just picked, shown at once while the sheet slides away and Home
  /// is rebuilt (simulator QA 2026-12-21: the old mode stayed on the chip for
  /// a second or more, so the tap looked lost).
  AppMode? _pending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(appModeProvider);
    final pending = _pending == current ? null : _pending;
    final mode = pending ?? current;
    return Semantics(
      button: true,
      label: '${l10n.appModeSwitcherTooltip}: ${modeName(l10n, mode)}',
      excludeSemantics: true,
      child: Material(
        color: DesignTokens.primaryTint,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: pending != null ? null : _open,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(modeIcon(mode), size: 18, color: DesignTokens.primaryBlue),
                  const SizedBox(width: 6),
                  Text(
                    modeName(l10n, mode),
                    style: DesignTokens.body2.copyWith(
                      color: DesignTokens.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (pending != null)
                    const Padding(
                      padding: EdgeInsets.all(3),
                      child: SizedBox.square(
                        dimension: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: DesignTokens.primaryBlue,
                        ),
                      ),
                    )
                  else
                    const Icon(Icons.expand_more, size: 20, color: DesignTokens.primaryBlue),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open() async {
    // Above the shell's bottom bar, so it cannot swallow the sheet's taps.
    final navigator = Navigator.of(context, rootNavigator: true);
    // showModalBottomSheet, but keeping the route: its `completed` future is
    // what tells when the sheet has finished sliding away.
    final route = ModalBottomSheetRoute<AppMode>(
      builder: (_) => ModeSwitcherSheet(modes: widget.modes, current: ref.read(appModeProvider)),
      capturedThemes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierLabel: MaterialLocalizations.of(context).scrimLabel,
      showDragHandle: true,
      isScrollControlled: false,
    );
    final picked = await navigator.push(route);
    if (picked == null || picked == ref.read(appModeProvider)) return;
    if (mounted) setState(() => _pending = picked);
    // The pop only starts the sheet's exit animation. Swapping the whole Home
    // and bottom menu during it took the frames of that animation, so the
    // sheet froze half-way (mode-switch jank, 2026-12-09): switch after it.
    try {
      await route.completed;
      if (!mounted) return;
      await switchAppMode(context, ref, picked);
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }
}

/// The list of modes the account may use; pops the one picked.
class ModeSwitcherSheet extends StatelessWidget {
  const ModeSwitcherSheet({super.key, required this.modes, required this.current});

  final List<AppMode> modes;
  final AppMode current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: DesignTokens.spacingMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DesignTokens.screenPaddingHorizontal,
                0,
                DesignTokens.screenPaddingHorizontal,
                DesignTokens.spacingSm,
              ),
              child: Text(l10n.appModeSheetTitle, style: DesignTokens.heading3),
            ),
            for (final m in modes)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: DesignTokens.screenPaddingHorizontal,
                ),
                leading: Icon(modeIcon(m), color: DesignTokens.primaryBlue),
                title: Text(modeName(l10n, m), style: DesignTokens.body1),
                subtitle: Text(
                  switch (m) {
                    AppMode.buyer => l10n.sellerModeToBuyerHint,
                    AppMode.seller => l10n.sellerModeToSellerHint,
                    AppMode.usta => l10n.ustaModeToUstaHint,
                  },
                  style: DesignTokens.caption.copyWith(color: DesignTokens.textGray),
                ),
                trailing: m == current
                    ? const Icon(Icons.check, color: DesignTokens.primaryBlue)
                    : null,
                selected: m == current,
                onTap: () => Navigator.of(context).pop(m),
              ),
          ],
        ),
      ),
    );
  }
}

/// One-time «Endi sizda sotuvchi menyusi…» card under the chip.
class ModeHintBanner extends StatelessWidget {
  const ModeHintBanner({super.key, required this.mode, required this.onClose});

  final AppMode mode;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(DesignTokens.spacingMd, 4, 4, DesignTokens.spacingSm),
      decoration: BoxDecoration(
        color: DesignTokens.primaryTint,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: DesignTokens.spacingSm, right: DesignTokens.spacingSm),
            child: Icon(Icons.info_outline, size: 20, color: DesignTokens.primaryBlue),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: DesignTokens.spacingSm),
              child: Text(
                mode == AppMode.usta ? l10n.appModeHintUsta : l10n.appModeHintSeller,
                style: DesignTokens.body2,
              ),
            ),
          ),
          IconButton(
            key: const Key('mode-hint-close'),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close, size: 20),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
