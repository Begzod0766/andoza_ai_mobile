import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../models/project_item.dart';
import '../../providers/business_provider.dart';
import '../../providers/projects_provider.dart';
import '../../widgets/common/app_image.dart';
import '../business/portfolio_add_flow.dart';
import '../room_setup/new_project_sheet.dart';

// Sections of the usta panel ([UstaPanelScreen]): stats, latest requests,
// portfolio strip and the usta's own Studio projects.

class UstaStatsRow extends ConsumerWidget {
  const UstaStatsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final leads = ref.watch(myLeadsProvider).valueOrNull;
    final portfolio = ref.watch(myPortfolioProvider).valueOrNull;
    String n(int? v) => v == null ? '–' : '$v';
    final fresh = leads?.where((l) => l.status == LeadStatus.fresh).length;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatTile(
            value: n(fresh),
            label: l10n.ustaPanelStatNew,
            onTap: () => context.go('/business/leads'),
          ),
          const SizedBox(width: DesignTokens.spacingSm),
          _StatTile(
            value: n(leads?.length),
            label: l10n.ustaPanelStatTotal,
            onTap: () => context.go('/business/leads'),
          ),
          const SizedBox(width: DesignTokens.spacingSm),
          _StatTile(
            value: n(portfolio?.length),
            label: l10n.ustaPanelStatPortfolio,
            onTap: () => context.push('/business/portfolio'),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              border: Border.all(color: DesignTokens.borderGrayAlt),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(value, style: DesignTokens.heading3),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: DesignTokens.caption.copyWith(
                      color: DesignTokens.textGray,
                    ),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: DesignTokens.subtitle1)),
        if (actionLabel != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed();

  @override
  Widget build(BuildContext context) => Text(
    AppLocalizations.of(context)!.businessLoadFailed,
    style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
  );
}

class UstaRecentLeads extends ConsumerWidget {
  const UstaRecentLeads({super.key});

  /// The panel lists this many; the rest are on the leads tab.
  static const _shown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final leads = ref.watch(myLeadsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: l10n.ustaPanelRecent),
        const SizedBox(height: DesignTokens.spacingSm),
        leads.when(
          loading: () => const SizedBox(
            height: 56,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => const _LoadFailed(),
          data: (list) {
            if (list.isEmpty) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.ustaPanelNoLeads, style: DesignTokens.subtitle2),
                  const SizedBox(height: 2),
                  Text(
                    l10n.ustaPanelNoLeadsHint,
                    style: DesignTokens.body2.copyWith(
                      color: DesignTokens.textGray,
                    ),
                  ),
                ],
              );
            }
            final newest = [...list]
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
            return Column(
              children: [
                for (final lead in newest.take(_shown)) _LeadRow(lead: lead),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _LeadRow extends StatelessWidget {
  const _LeadRow({required this.lead});

  final UstaLead lead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isNew = lead.status == LeadStatus.fresh;
    final message = (lead.message ?? '').trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
      child: Material(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          onTap: () => context.go('/business/leads'),
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.spacingMd),
            child: Row(
              children: [
                Icon(
                  Icons.person_outline,
                  color: isNew
                      ? DesignTokens.accentOrange
                      : DesignTokens.textMuted,
                ),
                const SizedBox(width: DesignTokens.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lead.clientName ?? l10n.ustaLeadClient,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DesignTokens.subtitle2,
                      ),
                      if (message.isNotEmpty)
                        Text(
                          message,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DesignTokens.caption.copyWith(
                            color: DesignTokens.textGray,
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: DesignTokens.textGray),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class UstaPortfolioSection extends ConsumerWidget {
  const UstaPortfolioSection({super.key});

  static const _shown = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final portfolio = ref.watch(myPortfolioProvider);

    // The flow invalidates the portfolio itself.
    Future<void> add() => addPortfolioWork(context, ref);

    final addButton = SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: add,
        icon: const Icon(Icons.add),
        label: Text(l10n.navAddWork),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        portfolio.when(
          loading: () => const SizedBox(
            height: 96,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => Column(
            children: [
              const _LoadFailed(),
              const SizedBox(height: DesignTokens.spacingMd),
              addButton,
            ],
          ),
          data: (items) {
            if (items.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(DesignTokens.spacingLg),
                decoration: BoxDecoration(
                  color: DesignTokens.white,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  border: Border.all(color: DesignTokens.borderGrayAlt),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.photo_library_outlined,
                      size: 40,
                      color: DesignTokens.textMuted,
                    ),
                    const SizedBox(height: DesignTokens.spacingSm),
                    Text(
                      l10n.ustaPanelPortfolioEmpty,
                      textAlign: TextAlign.center,
                      style: DesignTokens.body2.copyWith(
                        color: DesignTokens.textGray,
                      ),
                    ),
                    const SizedBox(height: DesignTokens.spacingMd),
                    addButton,
                  ],
                ),
              );
            }
            return Column(
              children: [
                SizedBox(
                  height: 96,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length < _shown ? items.length : _shown,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: DesignTokens.spacingSm),
                    itemBuilder: (_, i) => GestureDetector(
                      onTap: () => context.push('/business/portfolio'),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          DesignTokens.radiusMd,
                        ),
                        child: SizedBox(
                          width: 96,
                          height: 96,
                          child: AppImage(
                            url: items[i].imageUrl,
                            placeholder: const ColoredBox(
                              color: DesignTokens.white,
                            ),
                            errorWidget: const ColoredBox(
                              color: DesignTokens.white,
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: DesignTokens.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: DesignTokens.spacingMd),
                addButton,
              ],
            );
          },
        ),
      ],
    );
  }
}

class UstaProjectsSection extends ConsumerWidget {
  const UstaProjectsSection({super.key});

  static const _shown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final projects = ref.watch(projectsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          title: l10n.ustaPanelProjects,
          actionLabel: l10n.sellerHomeSeeAll,
          onAction: () => context.push('/profile/e5'),
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        projects.when(
          loading: () => const SizedBox(
            height: 56,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => const _LoadFailed(),
          data: (list) {
            final newest = [...list]
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
            return Column(
              children: [
                for (final p in newest.take(_shown)) _ProjectRow(project: p),
              ],
            );
          },
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => showNewProjectSheet(context),
            icon: const Icon(Icons.add),
            label: Text(l10n.newProjectTitle),
          ),
        ),
      ],
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({required this.project});

  final ProjectItem project;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
      child: Material(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          // Same route as «Davom etish» on the buyer Home card.
          onTap: () {
            final path = project.studioResumePath;
            if (path != null) {
              context.push(path);
            } else {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l10n.homeNoRoomYet)));
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.spacingMd),
            child: Row(
              children: [
                const Icon(
                  Icons.home_work_outlined,
                  color: DesignTokens.primaryBlue,
                ),
                const SizedBox(width: DesignTokens.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DesignTokens.subtitle2,
                      ),
                      if (project.location.isNotEmpty)
                        Text(
                          project.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DesignTokens.caption.copyWith(
                            color: DesignTokens.textGray,
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: DesignTokens.textGray),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
