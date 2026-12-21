import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../features/app_mode/app_mode.dart';
import '../../features/demo_videos/demo_videos.dart';
import '../../l10n/app_localizations.dart';
import '../room_setup/new_project_sheet.dart';

/// E8: Demo qo'llanma — three role video cards (user, shop owner, usta;
/// each opens `/demo-video/:role`), a 5-step numbered
/// list of how the app works end-to-end, and "O'zim sinab ko'raman"
/// which opens A3 (the new-project entry sheet) directly.
class E8TutorialTourScreen extends ConsumerWidget {
  const E8TutorialTourScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final mode = ref.watch(appModeProvider);
    final steps = [
      l10n.onboardingDemoStep1,
      l10n.onboardingDemoStep2,
      l10n.onboardingDemoStep3,
      l10n.onboardingDemoStep4,
      l10n.onboardingDemoStep5,
    ];
    return Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      appBar: AppBar(
        backgroundColor: DesignTokens.backgroundLight,
        elevation: 0,
        title: Text(l10n.onboardingDemoTitle, style: DesignTokens.heading3),
      ),
      body: ListView(
        padding: const EdgeInsets.all(DesignTokens.screenPaddingHorizontal),
        children: [
          Text(l10n.demoVideoSectionTitle, style: DesignTokens.subtitle1),
          const SizedBox(height: DesignTokens.spacingSm),
          LayoutBuilder(
            builder: (context, constraints) {
              final roles = demoVideoOrder(mode);
              // Keep long role names readable when three columns are too narrow.
              final minWidth = MediaQuery.textScalerOf(context).scale(12) * 9;
              if (constraints.maxWidth <
                  roles.length * minWidth +
                      (roles.length - 1) * DesignTokens.spacingSm) {
                return Column(
                  spacing: DesignTokens.spacingSm,
                  children: [
                    for (final role in roles)
                      DemoVideoCard(role: role, compact: true),
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  spacing: DesignTokens.spacingSm,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final role in roles)
                      Expanded(child: DemoVideoCard(role: role)),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: DesignTokens.spacingXl),
          for (var i = 0; i < steps.length; i++) ...[
            _StepRow(number: i + 1, text: steps[i]),
            if (i != steps.length - 1)
              const SizedBox(height: DesignTokens.spacingMd),
          ],
          const SizedBox(height: DesignTokens.spacingXl),
          SizedBox(
            width: double.infinity,
            height: DesignTokens.buttonHeightLarge,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: DesignTokens.accentOrangeStrong,
              ),
              onPressed: () => showNewProjectSheet(context),
              child: Text(l10n.onboardingDemoTryMyself),
            ),
          ),
        ],
      ),
    );
  }
}

/// A card for one role's demo video.
class DemoVideoCard extends StatelessWidget {
  DemoVideoCard({required this.role, this.compact = false})
    : super(key: ValueKey('demo-video-${role.name}'));

  final DemoVideoRole role;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, title) = switch (role) {
      DemoVideoRole.user => (Icons.home_outlined, l10n.demoVideoRoleUser),
      DemoVideoRole.seller => (Icons.storefront, l10n.demoVideoRoleSeller),
      DemoVideoRole.usta => (Icons.handyman_outlined, l10n.demoVideoRoleUsta),
    };
    return Semantics(
      button: true,
      label: '$title. ${l10n.onboardingDemoWatchVideo}',
      excludeSemantics: true,
      child: Material(
        color: DesignTokens.darkBg,
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/demo-video/${role.name}'),
          child: compact
              ? ListTile(
                  leading: Icon(icon),
                  title: Text(title),
                  subtitle: Text(l10n.onboardingDemoWatchVideo),
                  trailing: const Icon(Icons.play_circle_outline),
                  iconColor: DesignTokens.white,
                  textColor: DesignTokens.white,
                )
              : Padding(
                  padding: const EdgeInsets.all(DesignTokens.spacingSm),
                  child: Column(
                    children: [
                      const SizedBox(height: DesignTokens.spacingSm),
                      Icon(
                        icon,
                        color: DesignTokens.white,
                        size: DesignTokens.iconLg,
                      ),
                      // Fixed gap, not a Spacer: a title that wraps to three lines
                      // must not move this card's play button out of line.
                      const SizedBox(height: DesignTokens.spacingLg),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: DesignTokens.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow,
                          color: DesignTokens.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.spacingMd),
                      const Spacer(),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: DesignTokens.caption.copyWith(
                          color: DesignTokens.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.onboardingDemoWatchVideo,
                        textAlign: TextAlign.center,
                        style: DesignTokens.caption.copyWith(
                          color: DesignTokens.white.withValues(alpha: 0.7),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: DesignTokens.primaryBlue,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$number',
              style: DesignTokens.caption.copyWith(
                color: DesignTokens.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: DesignTokens.spacingMd),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: DesignTokens.spacingXs),
            child: Text(text, style: DesignTokens.body2),
          ),
        ),
      ],
    );
  }
}
