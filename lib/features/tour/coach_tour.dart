import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';

/// One step of a coach-mark tour: the widget to highlight and its card text.
class CoachStep {
  const CoachStep({
    required this.id,
    required this.key,
    required this.title,
    required this.body,
  });

  final String id;
  final GlobalKey key;
  final String title, body;
}

/// True when [key]'s widget is mounted, laid out and fully on screen.
///
/// A scroll view lays out every child, so "laid out" is not enough: a target
/// below the fold (e.g. landscape) would put the card off screen and trap the
/// user under the blur. Rule: the target's global rect must lie inside the
/// view bounds (1px tolerance). Targets hidden behind the bottom nav bar are
/// not detected separately; nav-bar targets themselves live in that area.
bool isFullyOnScreen(GlobalKey key) {
  final ctx = key.currentContext;
  if (ctx == null) return false;
  final ro = ctx.findRenderObject();
  if (ro is! RenderBox || !ro.attached || !ro.hasSize) return false;
  final view = View.maybeOf(ctx);
  if (view == null) return true;
  final screen = view.physicalSize / view.devicePixelRatio;
  final rect = ro.localToGlobal(Offset.zero) & ro.size;
  const eps = 1.0;
  return rect.left >= -eps &&
      rect.top >= -eps &&
      rect.right <= screen.width + eps &&
      rect.bottom <= screen.height + eps;
}

/// Shows the blurred coach-mark tour over [steps] (pass only targets that are
/// on screen, see [isFullyOnScreen]). [onFinish] runs
/// exactly once, whether the tour is completed or skipped. Returns right after
/// the overlay is shown, not when the tour ends; use [onFinish] for that.
///
/// The package's overlay sits above the app and absorbs taps, so tapping the
/// highlighted target advances the tour and never reaches the widget below.
void showCoachTour(
  BuildContext context,
  List<CoachStep> steps, {
  required VoidCallback onFinish,
}) {
  final l = AppLocalizations.of(context)!;
  if (steps.isEmpty) {
    onFinish();
    return;
  }

  late final TutorialCoachMark tour;
  // Android's system Back would otherwise reach the router, which has nothing
  // to pop on Home, and close the app. While the tour shows, Back = Skip.
  final back = _BackSkips(
    // The overlay can vanish without onFinish (the app tree replaced, e.g.
    // on logout); then Back must go back to the app.
    isActive: () => tour.isShowing && tour.widgetKey.currentContext != null,
    onBack: () => tour.skip(),
  );
  WidgetsBinding.instance.addObserver(back);

  var finished = false;
  void finishOnce() {
    if (finished) return;
    finished = true;
    WidgetsBinding.instance.removeObserver(back);
    onFinish();
  }

  final targets = <TargetFocus>[
    for (var i = 0; i < steps.length; i++)
      TargetFocus(
        identify: steps[i].id,
        keyTarget: steps[i].key,
        shape: ShapeLightFocus.RRect,
        radius: 16,
        enableOverlayTab: false,
        enableTargetTab: true,
        contents: [
          TargetContent(
            // Targets in the lower half of the screen get the card above.
            align: _inLowerHalf(steps[i].key)
                ? ContentAlign.top
                : ContentAlign.bottom,
            builder: (ctx, controller) {
              return _TourCard(
                title: steps[i].title,
                body: steps[i].body,
                counter: l.tourStepOf(i + 1, steps.length),
                skipLabel: l.tourSkip,
                nextLabel: i == steps.length - 1 ? l.tourDone : l.tourNext,
                onSkip: tour.skip,
                onNext: i == steps.length - 1 ? tour.finish : tour.next,
              );
            },
          ),
        ],
      ),
  ];

  tour = TutorialCoachMark(
    targets: targets,
    imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
    colorShadow: DesignTokens.shadowGray,
    opacityShadow: 0.6,
    hideSkip: true,
    pulseEnable: false,
    onFinish: finishOnce,
    onSkip: () {
      finishOnce();
      return true;
    },
  );
  // Root overlay: the nav-bar targets live outside the shell navigator.
  tour.show(context: context, rootOverlay: true);
}

class _BackSkips with WidgetsBindingObserver {
  _BackSkips({required this.isActive, required this.onBack});
  final bool Function() isActive;
  final VoidCallback onBack;

  @override
  Future<bool> didPopRoute() async {
    if (!isActive()) {
      WidgetsBinding.instance.removeObserver(this);
      return false;
    }
    onBack();
    return true;
  }
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    required this.title,
    required this.body,
    required this.counter,
    required this.skipLabel,
    required this.nextLabel,
    required this.onSkip,
    required this.onNext,
  });

  final String title, body, counter, skipLabel, nextLabel;
  final VoidCallback onSkip, onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: DesignTokens.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: DesignTokens.textGray,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                counter,
                style: const TextStyle(
                  fontSize: 13,
                  color: DesignTokens.textMuted,
                ),
              ),
              const SizedBox(width: 8),
              // Wraps on a narrow phone or at a large text size instead of
              // overflowing («O'tkazib yuborish» is long).
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    TextButton(onPressed: onSkip, child: Text(skipLabel)),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: DesignTokens.primaryBlue,
                      ),
                      onPressed: onNext,
                      child: Text(nextLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

bool _inLowerHalf(GlobalKey key) {
  final ro = key.currentContext?.findRenderObject();
  if (ro is! RenderBox || !ro.attached || !ro.hasSize) return false;
  final centre = ro.localToGlobal(ro.size.center(Offset.zero));
  final view = View.of(key.currentContext!);
  final screenHeight = view.physicalSize.height / view.devicePixelRatio;
  return centre.dy > screenHeight / 2;
}
