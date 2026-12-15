import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../features/tour/home_tour_help_button.dart';
import '../../l10n/app_localizations.dart';

/// Top-right of the buyer Home, with or without projects: the guide videos
/// (`/onboarding/e8`) next to the «?» that replays the home tour.
class HomeGuideButtons extends StatelessWidget {
  const HomeGuideButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.demoVideoSectionTitle,
          icon: const Icon(Icons.play_circle_outline, color: DesignTokens.primaryBlue),
          onPressed: () => context.push('/onboarding/e8'),
        ),
        const HomeTourHelpButton(),
      ],
    );
  }
}
