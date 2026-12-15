import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'coach_tour.dart';
import 'coach_tour_launcher.dart';

/// The seller panel's first-time tour (2026-12-15): how to add a product,
/// that it waits for moderation, where its status shows, and the "?" that
/// replays it. Same coach-mark card as the home tour.
enum SellerTourTarget { addProduct, moderation, status, help }

/// Set once the shop owner finishes or skips the seller tour.
const sellerTourDoneKey = 'tour.seller.v1.done';

/// One [GlobalKey] per seller tour target, shared by the panel's widgets.
class SellerTourKeys {
  SellerTourKeys()
    : keys = {
        for (final t in SellerTourTarget.values)
          t: GlobalKey(debugLabel: 'seller_tour_${t.name}'),
      };

  final Map<SellerTourTarget, GlobalKey> keys;

  GlobalKey of(SellerTourTarget t) => keys[t]!;
}

final sellerTourKeysProvider = Provider<SellerTourKeys>(
  (ref) => SellerTourKeys(),
);

/// Each increment restarts the seller tour from step 1; the "?" increments it.
final sellerTourRequestProvider = StateProvider<int>((ref) => 0);

/// The steps whose target is on screen, in tour order.
List<SellerTourTarget> presentSellerTargets(SellerTourKeys keys) =>
    SellerTourTarget.values.where((t) => isFullyOnScreen(keys.of(t))).toList();

(String, String) _texts(AppLocalizations l, SellerTourTarget t) => switch (t) {
  SellerTourTarget.addProduct => (l.sellerTourAddTitle, l.sellerTourAddBody),
  SellerTourTarget.moderation => (
    l.sellerTourModerationTitle,
    l.sellerTourModerationBody,
  ),
  SellerTourTarget.status => (l.sellerTourStatusTitle, l.sellerTourStatusBody),
  SellerTourTarget.help => (l.homeTourHelpTitle, l.homeTourHelpBody),
};

/// Shows the seller tour over the targets that are on screen. [onFinish] runs
/// exactly once, whether the tour is completed or skipped.
void showSellerTour(
  BuildContext context,
  SellerTourKeys keys, {
  required VoidCallback onFinish,
}) {
  final l = AppLocalizations.of(context)!;
  showCoachTour(context, [
    for (final t in presentSellerTargets(keys))
      CoachStep(
        id: t.name,
        key: keys.of(t),
        title: _texts(l, t).$1,
        body: _texts(l, t).$2,
      ),
  ], onFinish: onFinish);
}

/// Starts the seller tour on the panel's first open and on every "?" tap.
class SellerTourLauncher extends ConsumerWidget {
  const SellerTourLauncher({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keys = ref.watch(sellerTourKeysProvider);
    return CoachTourLauncher(
      doneKey: sellerTourDoneKey,
      request: sellerTourRequestProvider,
      targetsPresent: () => presentSellerTargets(keys).isNotEmpty,
      show: (ctx, onFinish) => showSellerTour(ctx, keys, onFinish: onFinish),
      child: child,
    );
  }
}

/// "?" on the seller panel that replays the seller tour. It carries the
/// tour's `help` key, so only one may be in the tree at a time.
class SellerTourHelpButton extends ConsumerWidget {
  const SellerTourHelpButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keys = ref.watch(sellerTourKeysProvider);
    return IconButton(
      key: keys.of(SellerTourTarget.help),
      tooltip: AppLocalizations.of(context)!.tourHelpTooltip,
      icon: const Icon(Icons.help_outline, color: DesignTokens.primaryBlue),
      onPressed: () => ref.read(sellerTourRequestProvider.notifier).state++,
    );
  }
}
