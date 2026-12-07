import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/design_tokens.dart';
import '../../features/app_mode/mode_nav.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../providers/business_provider.dart';

String _leadStatusLabel(AppLocalizations l, LeadStatus s) => switch (s) {
  LeadStatus.fresh => l.leadStatusNew,
  LeadStatus.viewed => l.leadStatusViewed,
  LeadStatus.contacted => l.leadStatusContacted,
  LeadStatus.closed => l.leadStatusClosed,
};

/// The shop's inbox: customers who asked about a product, newest first, with a call
/// button and a way to move each request along (viewed → contacted → closed).
class ShopInquiriesScreen extends ConsumerWidget {
  const ShopInquiriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      appBar: AppBar(
        backgroundColor: DesignTokens.backgroundLight,
        elevation: 0,
        leading: isTabRoot(ref, context)
            ? null
            : IconButton(
                tooltip: l10n.actionBack,
                icon: const Icon(Icons.arrow_back),
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/business'),
              ),
        automaticallyImplyLeading: false,
        title: Text(l10n.shopInquiriesTitle, style: DesignTokens.heading3),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(myInquiriesProvider),
        child: ref
            .watch(myInquiriesProvider)
            .when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(DesignTokens.spacingLg),
                    child: Text(
                      l10n.businessLoadFailed,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              data: (items) => items.isEmpty
                  ? ListView(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(DesignTokens.spacingLg),
                          child: Text(
                            l10n.shopInquiriesEmpty,
                            textAlign: TextAlign.center,
                            style: DesignTokens.body2.copyWith(
                              color: DesignTokens.textGray,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(
                        DesignTokens.screenPaddingHorizontal,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: DesignTokens.spacingSm),
                      itemBuilder: (_, i) => _InquiryTile(lead: items[i]),
                    ),
            ),
      ),
    );
  }
}

class _InquiryTile extends ConsumerWidget {
  const _InquiryTile({required this.lead});

  final ShopInquiry lead;

  Future<void> _set(
    BuildContext context,
    WidgetRef ref,
    LeadStatus status,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(businessRepositoryProvider)
          .setInquiryStatus(lead.id, status);
      ref.invalidate(myInquiriesProvider);
      ref.invalidate(myStatsProvider); // the «Murojaatlar» badge
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.ustaEditFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isNew = lead.status == LeadStatus.fresh;
    final phone = lead.clientPhone;
    final d = lead.createdAt.toLocal();
    final date =
        '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
    return Container(
      padding: const EdgeInsets.all(DesignTokens.spacingMd),
      decoration: BoxDecoration(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(
          color: isNew ? DesignTokens.accentOrange : const Color(0xFFF0F1F4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  lead.clientName ?? l10n.ustaLeadClient,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DesignTokens.subtitle2,
                ),
              ),
              Text(
                _leadStatusLabel(l10n, lead.status),
                style: DesignTokens.caption.copyWith(
                  color: isNew
                      ? DesignTokens.accentOrange
                      : DesignTokens.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            [if (lead.roomName != null) lead.roomName!, date].join(' · '),
            style: DesignTokens.caption.copyWith(color: DesignTokens.textMuted),
          ),
          if (lead.productName != null) ...[
            const SizedBox(height: DesignTokens.spacingXs),
            Text(
              l10n.shopInquiryProduct(lead.productName!),
              style: DesignTokens.body2,
            ),
          ],
          if (lead.message != null && lead.message!.isNotEmpty) ...[
            const SizedBox(height: DesignTokens.spacingXs),
            Text(
              lead.message!,
              style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
            ),
          ],
          const SizedBox(height: DesignTokens.spacingSm),
          Wrap(
            spacing: DesignTokens.spacingSm,
            children: [
              FilledButton.tonalIcon(
                onPressed: phone == null
                    ? null
                    : () async {
                        await launchUrl(Uri(scheme: 'tel', path: phone));
                        if (context.mounted &&
                            lead.status == LeadStatus.fresh) {
                          await _set(context, ref, LeadStatus.contacted);
                        }
                      },
                icon: const Icon(Icons.call_outlined),
                label: Text(phone ?? l10n.ustaLeadNoPhone),
              ),
              if (lead.status == LeadStatus.fresh)
                OutlinedButton(
                  onPressed: () => _set(context, ref, LeadStatus.viewed),
                  child: Text(l10n.ustaLeadMarkViewed),
                ),
              if (lead.status != LeadStatus.closed)
                OutlinedButton(
                  onPressed: () => _set(context, ref, LeadStatus.closed),
                  child: Text(l10n.ustaLeadMarkClosed),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
