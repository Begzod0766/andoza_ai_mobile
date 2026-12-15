import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'coach_tour.dart';
import 'home_tour_keys.dart';
import 'home_tour_steps.dart';

(String, String) _texts(AppLocalizations l, HomeTourTarget t) => switch (t) {
  HomeTourTarget.newProject => (
    l.homeTourNewProjectTitle,
    l.homeTourNewProjectBody,
  ),
  HomeTourTarget.resume => (l.homeTourResumeTitle, l.homeTourResumeBody),
  HomeTourTarget.estimate => (l.homeTourEstimateTitle, l.homeTourEstimateBody),
  HomeTourTarget.shop => (l.homeTourShopTitle, l.homeTourShopBody),
  HomeTourTarget.masters => (l.homeTourMastersTitle, l.homeTourMastersBody),
  HomeTourTarget.help => (l.homeTourHelpTitle, l.homeTourHelpBody),
};

/// The home tour over the visible targets; see [showCoachTour]. [onFinish]
/// runs exactly once, whether the tour is completed or skipped.
void showHomeTour(
  BuildContext context,
  HomeTourKeys keys, {
  required bool hasProjects,
  required VoidCallback onFinish,
}) {
  final l = AppLocalizations.of(context)!;
  final steps = presentTargets(homeTourSteps(hasProjects: hasProjects), keys);
  showCoachTour(context, [
    for (final s in steps)
      CoachStep(
        id: s.name,
        key: keys.of(s),
        title: _texts(l, s).$1,
        body: _texts(l, s).$2,
      ),
  ], onFinish: onFinish);
}
