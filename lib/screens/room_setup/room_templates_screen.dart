import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../features/new_project/room_templates.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/apartment_provider.dart';
import '../../providers/estimate_api_provider.dart';
import '../../providers/room_persistence_provider.dart';
import '../../utils/currency.dart';
import '../../utils/room_type_size.dart';
import '../studio/studio_webview_screen.dart';

String _m(double v) => v.toStringAsFixed(1);

/// «Tayyor xona namunasi orqali boshlayman»: a whole bare flat in one tap
/// (its rooms are created and priced straight away), or one room at its
/// usual size, opened in the size form to adjust. Everything here is
/// approximate and the screen says so.
class RoomTemplatesScreen extends ConsumerStatefulWidget {
  const RoomTemplatesScreen({super.key});

  @override
  ConsumerState<RoomTemplatesScreen> createState() =>
      _RoomTemplatesScreenState();
}

class _RoomTemplatesScreenState extends ConsumerState<RoomTemplatesScreen> {
  /// The flat being created, or null.
  String? _creating;

  Future<void> _createFlat(ApartmentTemplate t) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => _creating = t.id);
    try {
      final name = l10n.templatesFlatName(t.bedrooms);
      final result = await createApartmentFromTemplate(
        ref.read(apartmentRepositoryProvider),
        t,
        name: name,
        roomName: (type) => roomTypeLabel(l10n, type),
      );
      // The flat made its own project: the "new project" the sheet set up
      // must not send the user's next room into yet another one.
      ref.read(roomPersistenceProvider.notifier).continueCurrentProject();
      ref.invalidate(apartmentsProvider);
      if (!mounted) return;
      router.pushReplacement(
        '/setup/template-estimate',
        extra: TemplateEstimateArgs(
          name: name,
          roomIds: result.roomIds,
          roomNames: [
            for (var i = 0; i < t.rooms.length; i++)
              roomTypeLabel(l10n, t.rooms[i].type),
          ],
          sizes: [for (final r in t.rooms) '${_m(r.width)} × ${_m(r.length)} m'],
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _creating = null);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.templatesCreateFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final busy = _creating != null;
    return Scaffold(
      backgroundColor: DesignTokens.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: DesignTokens.white,
        title: Text(l10n.templatesTitle, style: DesignTokens.heading3),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(DesignTokens.screenPaddingHorizontal),
        children: [
          Text(l10n.templatesFlatHeader, style: DesignTokens.subtitle1),
          const SizedBox(height: DesignTokens.spacingSm),
          for (final t in kApartmentTemplates)
            Padding(
              padding: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
              child: _TemplateTile(
                key: ValueKey('flatTemplate_${t.id}'),
                icon: Icons.apartment_outlined,
                title: l10n.templatesFlatName(t.bedrooms),
                subtitle: _creating == t.id
                    ? l10n.templatesCreating
                    : l10n.templatesFlatArea(
                        t.floorAreaM2.round().toString(),
                        t.rooms.length,
                      ),
                busy: _creating == t.id,
                onTap: busy ? null : () => _createFlat(t),
              ),
            ),
          const SizedBox(height: DesignTokens.spacingMd),
          Text(l10n.templatesRoomHeader, style: DesignTokens.subtitle1),
          const SizedBox(height: DesignTokens.spacingSm),
          for (final type in kRoomTypes)
            Padding(
              padding: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
              child: _TemplateTile(
                key: ValueKey('roomTemplate_$type'),
                icon: Icons.crop_square,
                title: roomTypeLabel(l10n, type),
                subtitle: '${_m(kRoomTypeSizeM[type]!.width)} × '
                    '${_m(kRoomTypeSizeM[type]!.length)} m',
                onTap: busy
                    ? null
                    : () => context.push(
                          '/setup/quick?type=$type&h=$kTemplateCeilingM',
                        ),
              ),
            ),
          const SizedBox(height: DesignTokens.spacingSm),
          Text(
            l10n.templatesApproxNote,
            style: DesignTokens.caption.copyWith(color: DesignTokens.textGray),
          ),
        ],
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.busy = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(DesignTokens.radiusLg);
    return Material(
      color: DesignTokens.white,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: DesignTokens.borderGray),
          ),
          padding: const EdgeInsets.all(DesignTokens.spacingMd),
          child: Row(
            children: [
              Icon(icon, color: DesignTokens.primaryBlue),
              const SizedBox(width: DesignTokens.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: DesignTokens.subtitle2),
                    Text(
                      subtitle,
                      style: DesignTokens.caption.copyWith(
                        color: DesignTokens.textGray,
                      ),
                    ),
                  ],
                ),
              ),
              busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(
                      Icons.chevron_right,
                      color: DesignTokens.textMuted,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the flat estimate shows: the project's name and its rooms, in order.
class TemplateEstimateArgs {
  const TemplateEstimateArgs({
    required this.name,
    required this.roomIds,
    required this.roomNames,
    required this.sizes,
  });

  final String name;
  final List<String> roomIds;
  final List<String> roomNames;
  final List<String> sizes;
}

/// The whole flat's estimate right after a template made it: the server
/// preview of every room (the figure the Studio and the Home card show) and
/// their sum. A room opens in the Studio to change it.
class TemplateEstimateScreen extends ConsumerWidget {
  const TemplateEstimateScreen({required this.args, super.key});

  final TemplateEstimateArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // The same live previews the room rows below show (one request a room).
    final total = sumEstimates([
      for (final id in args.roomIds) ref.watch(estimatePreviewProvider(id)),
    ]);
    return Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: DesignTokens.backgroundLight,
        title: Text(l10n.templateEstimateTitle, style: DesignTokens.heading3),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(DesignTokens.screenPaddingHorizontal),
        children: [
          Container(
            padding: const EdgeInsets.all(DesignTokens.spacingLg),
            decoration: BoxDecoration(
              color: DesignTokens.primaryBlue,
              borderRadius: BorderRadius.circular(DesignTokens.radiusXl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  args.name,
                  style: DesignTokens.subtitle1.copyWith(
                    color: DesignTokens.white,
                  ),
                ),
                const SizedBox(height: DesignTokens.spacingSm),
                Text(
                  l10n.templateEstimateTotal,
                  style: DesignTokens.caption.copyWith(
                    color: DesignTokens.white.withValues(alpha: 0.85),
                  ),
                ),
                total.when(
                  data: (sum) => Text(
                    formatSom(sum, l10n),
                    style: DesignTokens.heading2.copyWith(
                      color: DesignTokens.white,
                    ),
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.all(DesignTokens.spacingSm),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: DesignTokens.white,
                      ),
                    ),
                  ),
                  error: (_, _) => Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.templateEstimateFailed,
                          style: DesignTokens.body2.copyWith(
                            color: DesignTokens.white,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          for (final id in args.roomIds) {
                            ref.invalidate(estimatePreviewProvider(id));
                          }
                        },
                        child: Text(
                          l10n.actionRetry,
                          style: const TextStyle(color: DesignTokens.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.spacingMd),
          for (var i = 0; i < args.roomIds.length; i++)
            _RoomRow(
              roomId: args.roomIds[i],
              name: args.roomNames[i],
              size: args.sizes[i],
            ),
          const SizedBox(height: DesignTokens.spacingSm),
          Text(
            l10n.templateEstimateNote,
            style: DesignTokens.caption.copyWith(color: DesignTokens.textGray),
          ),
          const SizedBox(height: DesignTokens.spacingLg),
          SizedBox(
            width: double.infinity,
            height: DesignTokens.buttonHeightLarge,
            child: ElevatedButton(
              onPressed: () => context.go('/'),
              child: Text(l10n.templateEstimateHome),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomRow extends ConsumerWidget {
  const _RoomRow({required this.roomId, required this.name, required this.size});

  final String roomId;
  final String name;
  final String size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final estimate = ref.watch(estimatePreviewProvider(roomId));
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        side: const BorderSide(color: DesignTokens.borderGray),
      ),
      child: ListTile(
        title: Text(name, style: DesignTokens.subtitle2),
        subtitle: Text(
          size,
          style: DesignTokens.caption.copyWith(color: DesignTokens.textGray),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            estimate.when(
              data: (e) => Text(formatSom(e.totalUzs, l10n),
                  style: DesignTokens.body2),
              loading: () => const Text('…'),
              error: (_, _) => const Text('—'),
            ),
            const Icon(Icons.chevron_right, color: DesignTokens.textMuted),
          ],
        ),
        onTap: () => context.push(studioRoomPath(roomId)),
      ),
    );
  }
}
