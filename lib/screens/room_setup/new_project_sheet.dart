import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../features/new_project/new_project_sheet_state.dart';
import '../../l10n/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/new_project/scan_device.dart';
import '../../providers/room_persistence_provider.dart';
import '../../widgets/new_project/new_project_animations.dart';

/// Opens the A3 "+" sheet — the one entry point for every caller.
///
/// Inside the shell the sheet lives in `AppShell`'s body above the menu
/// (`NewProjectSheetLayer`) and the menu's circle moves to "+". A caller
/// outside it (a root-navigator screen such as `/setup/summary` or
/// `/onboarding/e8`) gets the same content as a modal over itself, so closing
/// it — or Back from the flow a card opens — returns there.
void showNewProjectSheet(BuildContext context) {
  if (AppShellScope.isInside(context)) {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(newProjectSheetOpenProvider.notifier).state = true;
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x801E2439),
    builder: (sheetContext) =>
        NewProjectSheet(onChosen: () => Navigator.of(sheetContext).pop()),
  );
}

/// Closes the in-shell sheet before a card's flow is pushed over the shell.
void _closeSheet(BuildContext context) => ProviderScope.containerOf(
  context,
  listen: false,
).read(newProjectSheetOpenProvider.notifier).state = false;

/// A3: "+" sheet — the three entry paths into a new project's measurement
/// flow, full height above the bottom menu.
bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

class NewProjectSheet extends StatelessWidget {
  const NewProjectSheet({
    this.onHeaderDragUpdate,
    this.onHeaderDragEnd,
    this.onChosen,
    super.key,
  });

  /// Dismisses the sheet when a card is chosen, before its flow is pushed.
  /// Null: close the in-shell sheet ([newProjectSheetOpenProvider]).
  final VoidCallback? onChosen;

  /// Vertical drags on the header (handle + title) — the host uses them to
  /// swipe the sheet down.
  final GestureDragUpdateCallback? onHeaderDragUpdate;
  final GestureDragEndCallback? onHeaderDragEnd;

  /// The drag handle at the top of the sheet.
  static const handleKey = Key('newProjectSheetHandle');

  void _dismiss(BuildContext context) =>
      onChosen != null ? onChosen!() : _closeSheet(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        DesignTokens.screenPaddingHorizontal,
        DesignTokens.spacingMd,
        DesignTokens.screenPaddingHorizontal,
        DesignTokens.spacingXl,
      ),
      decoration: const BoxDecoration(
        color: DesignTokens.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(DesignTokens.radiusSheet),
          topRight: Radius.circular(DesignTokens.radiusSheet),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragUpdate: onHeaderDragUpdate,
            onVerticalDragEnd: onHeaderDragEnd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    key: handleKey,
                    width: 44,
                    height: 5,
                    margin: const EdgeInsets.only(
                      bottom: DesignTokens.spacingLg,
                    ),
                    decoration: BoxDecoration(
                      color: DesignTokens.borderGray,
                      borderRadius: BorderRadius.circular(
                        DesignTokens.radiusFull,
                      ),
                    ),
                  ),
                ),
                Text(l10n.newProjectTitle, style: DesignTokens.heading3),
                const SizedBox(height: DesignTokens.spacingXs),
                Text(
                  l10n.newProjectTaskSubtitle,
                  style: DesignTokens.body2.copyWith(
                    color: DesignTokens.textGray,
                  ),
                ),
                const SizedBox(height: DesignTokens.spacingLg),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Consumer(
                builder: (context, ref, _) {
                  final device = ref.watch(scanDeviceProvider);
                  final noLidar = device.valueOrNull == ScanDevice.noLidar;
                  // Every card starts a project of its own: the camera card
                  // used to continue the newest one, so a room scanned from
                  // "Yangi loyiha" landed in an older project.
                  void open(String route) {
                    ref
                        .read(roomPersistenceProvider.notifier)
                        .startNewProject();
                    _dismiss(context);
                    context.push(route);
                  }

                  return Column(
                    children: [
                      _AnimatedCard(
                        animation: const WizardBoxAnimation(),
                        tint: DesignTokens.primaryBlue,
                        title: l10n.newProjectSelfTitle,
                        caption: l10n.newProjectSelfCaption,
                        time: l10n.newProjectSelfTime,
                        device: l10n.newProjectAnyPhone,
                        result: l10n.newProjectSelfResult,
                        onTap: () => open('/setup/quick'),
                      ),
                      const SizedBox(height: DesignTokens.spacingMd),
                      _AnimatedCard(
                        animation: const LidarScanAnimation(),
                        tint: DesignTokens.primaryBlue,
                        title: l10n.newProjectCameraTitle,
                        caption: l10n.newProjectCameraCaption,
                        time: l10n.newProjectCameraTime,
                        device: switch (device.valueOrNull) {
                          ScanDevice.lidar => l10n.newProjectCameraDeviceOk,
                          ScanDevice.noLidar =>
                            l10n.newProjectCameraDeviceNoLidar,
                          ScanDevice.android =>
                            l10n.newProjectCameraDeviceAndroid,
                          null =>
                            _isAndroid
                                ? l10n.newProjectCameraDeviceAndroid
                                : l10n.newProjectCameraDeviceIphone,
                        },
                        deviceWarning: noLidar,
                        dimmed: noLidar,
                        result: l10n.newProjectCameraResult,
                        onTap: () => open('/scanning/roomplan'),
                      ),
                      const SizedBox(height: DesignTokens.spacingMd),
                      _AnimatedCard(
                        animation: const TemplatePlanAnimation(),
                        tint: DesignTokens.successGreen,
                        title: l10n.newProjectTemplateTitle,
                        caption: l10n.newProjectTemplateCaption,
                        time: l10n.newProjectTemplateTime,
                        device: l10n.newProjectAnyPhone,
                        result: l10n.newProjectTemplateResult,
                        onTap: () => open('/setup/templates'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One entry path: the looping illustration on top, then the title, a short
/// caption and three lines — how long it takes, which phone it needs, what
/// comes out (testers, item 5). Read as one button; the illustration and the
/// line icons are decoration and carry no semantics.
class _AnimatedCard extends StatelessWidget {
  const _AnimatedCard({
    required this.animation,
    required this.tint,
    required this.title,
    required this.caption,
    required this.time,
    required this.device,
    required this.result,
    required this.onTap,
    this.deviceWarning = false,
    this.dimmed = false,
  });

  final Widget animation;
  final Color tint;
  final String title;
  final String caption;
  final String time;
  final String device;
  final String result;
  final VoidCallback onTap;

  /// The device line is a requirement this phone does not meet.
  final bool deviceWarning;

  /// Greyed out (still tappable: the next screen offers another way).
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(DesignTokens.radiusXl);
    final l10n = AppLocalizations.of(context)!;
    return Opacity(
      opacity: dimmed ? 0.6 : 1,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: Material(
            color: DesignTokens.white,
            borderRadius: radius,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: DesignTokens.borderGray),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        height: 118,
                        margin: const EdgeInsets.all(DesignTokens.spacingSm),
                        decoration: BoxDecoration(
                          color: tint.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusLg,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusLg,
                          ),
                          child: animation,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        DesignTokens.spacingMd,
                        DesignTokens.spacingXs,
                        DesignTokens.spacingMd,
                        DesignTokens.spacingMd,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: DesignTokens.subtitle2),
                                const SizedBox(height: 2),
                                Text(
                                  caption,
                                  style: DesignTokens.caption.copyWith(
                                    color: DesignTokens.textGray,
                                  ),
                                ),
                                const SizedBox(height: DesignTokens.spacingSm),
                                _MetaLine(
                                  icon: Icons.schedule,
                                  label: l10n.newProjectTimeLabel,
                                  text: time,
                                ),
                                _MetaLine(
                                  icon: deviceWarning
                                      ? Icons.error_outline
                                      : Icons.smartphone,
                                  label: l10n.newProjectDeviceLabel,
                                  text: device,
                                  warning: deviceWarning,
                                ),
                                _MetaLine(
                                  icon: Icons.check_circle_outline,
                                  label: l10n.newProjectResultLabel,
                                  text: result,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: DesignTokens.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({
    required this.icon,
    required this.label,
    required this.text,
    this.warning = false,
  });

  final IconData icon;
  final String label;
  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final color = warning ? DesignTokens.errorText : DesignTokens.textDark;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          ExcludeSemantics(child: Icon(icon, size: 14, color: color)),
          const SizedBox(width: DesignTokens.spacingXs),
          Expanded(
            child: Semantics(
              label: '$label: ',
              child: Text(
                text,
                style: DesignTokens.caption.copyWith(color: color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
