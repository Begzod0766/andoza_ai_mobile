import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'coach_tour_launcher.dart';
import 'home_tour_keys.dart';
import 'home_tour_steps.dart';
import 'home_tour_store.dart';
import 'show_home_tour.dart';

/// Each increment restarts the tour from step 1, ignoring the "done" flag.
/// The "?" button on the home screen increments it.
final homeTourRequestProvider = StateProvider<int>((ref) => 0);

/// Starts the home tour on the first open of the home screen and whenever
/// [homeTourRequestProvider] changes; see [CoachTourLauncher] for the checks.
class HomeTourLauncher extends ConsumerWidget {
  const HomeTourLauncher({
    required this.hasProjects,
    required this.child,
    super.key,
  });

  final bool hasProjects;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keys = ref.watch(homeTourKeysProvider);
    return CoachTourLauncher(
      doneKey: homeTourDoneKey,
      request: homeTourRequestProvider,
      targetsPresent: () => presentTargets(
        homeTourSteps(hasProjects: hasProjects),
        keys,
      ).isNotEmpty,
      show: (ctx, onFinish) =>
          showHomeTour(ctx, keys, hasProjects: hasProjects, onFinish: onFinish),
      child: child,
    );
  }
}
