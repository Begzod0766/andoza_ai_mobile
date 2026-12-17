import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../tour/startup_dialogs.dart';
import 'app_update.dart';

/// Covers the whole app with [ForcedUpdateScreen] while the installed version
/// is below the server's minimum. Sits in `MaterialApp.builder`, so splash and
/// login are covered too. A failed check leaves the app as it is.
class ForcedUpdateGate extends ConsumerStatefulWidget {
  const ForcedUpdateGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ForcedUpdateGate> createState() => _ForcedUpdateGateState();
}

class _ForcedUpdateGateState extends ConsumerState<ForcedUpdateGate> {
  bool _immediateTried = false;

  /// Android: Play can run its full-screen update right now.
  bool _playReady = false;

  Future<void> _tryPlayImmediate() async {
    final play = ref.read(playUpdaterProvider);
    try {
      final info = await play.check();
      _playReady = info.available && info.immediateAllowed;
      if (_playReady) await play.performImmediate();
    } catch (_) {
      _playReady = false;
    }
  }

  Future<void> _update(UpdatePlatform platform) async {
    if (platform == UpdatePlatform.android && _playReady) {
      try {
        await ref.read(playUpdaterProvider).performImmediate();
        return;
      } catch (_) {
        // Fall back to the store page.
      }
    }
    await ref.read(storeOpenerProvider)(platform);
  }

  @override
  Widget build(BuildContext context) {
    final platform = ref.watch(updatePlatformProvider);
    final forced = ref.watch(forcedUpdateProvider).valueOrNull ?? false;
    if (platform == null || !forced) return widget.child;

    if (platform == UpdatePlatform.android && !_immediateTried) {
      _immediateTried = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryPlayImmediate());
    }
    return Stack(
      children: [
        // The app stays mounted underneath, but cannot be used.
        ExcludeFocus(
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: TickerMode(enabled: false, child: widget.child),
            ),
          ),
        ),
        Positioned.fill(
          child: ForcedUpdateScreen(onUpdate: () => _update(platform)),
        ),
      ],
    );
  }
}

class ForcedUpdateScreen extends StatelessWidget {
  const ForcedUpdateScreen({super.key, required this.onUpdate});

  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Icon(
                Icons.system_update_rounded,
                size: 72,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.updateForcedTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.updateForcedBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onUpdate,
                  child: Text(l10n.updateButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Once per app launch, after Home appears: the iPhone "new version" dialog
/// or the Android Play flexible update. Silent on any failure, skipped while
/// a forced update applies or the home tour / another startup dialog is up.
class SoftUpdatePrompt extends ConsumerStatefulWidget {
  const SoftUpdatePrompt({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SoftUpdatePrompt> createState() => _SoftUpdatePromptState();
}

class _SoftUpdatePromptState extends ConsumerState<SoftUpdatePrompt> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  bool get _blocked =>
      !mounted ||
      ref.read(homeTourRunningProvider) ||
      ref.read(startupDialogShownProvider);

  Future<void> _run() async {
    if (!mounted || ref.read(softUpdateCheckedProvider)) return;
    ref.read(softUpdateCheckedProvider.notifier).state = true;
    final platform = ref.read(updatePlatformProvider);
    if (platform == null) return;
    try {
      if (await ref.read(forcedUpdateProvider.future)) return;
      final prefs = await SharedPreferences.getInstance();
      switch (platform) {
        case UpdatePlatform.ios:
          await _ios(prefs);
        case UpdatePlatform.android:
          await _android(prefs);
      }
    } catch (_) {
      // Never in the user's way: a failed check just shows nothing.
    }
  }

  Future<void> _ios(SharedPreferences prefs) async {
    final installed = await ref.read(installedVersionProvider.future);
    if (installed == null) return;
    final policy = await ref.read(updatePolicyProvider.future);
    final latest =
        policy?.latestVersion ??
        await ref
            .read(appStoreVersionFetcherProvider)()
            .timeout(updateCheckTimeout);
    final version = softPromptVersion(
      installed: installed,
      latest: latest,
      alreadyPrompted: prefs.getString(promptedVersionKey),
    );
    if (!mounted || version == null || _blocked) return;

    ref.read(startupDialogShownProvider.notifier).state = true;
    final l10n = AppLocalizations.of(context)!;
    final update = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.updateAvailableTitle),
        content: Text(l10n.updateAvailableBody(version)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.updateLater),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.updateButton),
          ),
        ],
      ),
    );
    await prefs.setString(promptedVersionKey, version);
    if (update == true) {
      await ref.read(storeOpenerProvider)(UpdatePlatform.ios);
    }
  }

  Future<void> _android(SharedPreferences prefs) async {
    final play = ref.read(playUpdaterProvider);
    final info = await play.check();
    if (info.downloaded) {
      _showRestart(play);
      return;
    }
    if (!shouldStartFlexible(
      info,
      promptedCode: prefs.getInt(promptedCodeKey),
    )) {
      return;
    }
    if (_blocked) return;
    ref.read(startupDialogShownProvider.notifier).state = true;
    final code = info.versionCode;
    if (code != null) await prefs.setInt(promptedCodeKey, code);
    if (await play.startFlexible()) _showRestart(play);
  }

  void _showRestart(PlayUpdater play) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.updateDownloaded),
        duration: const Duration(minutes: 10),
        action: SnackBarAction(
          label: l10n.updateRestart,
          onPressed: () => play.completeFlexible(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
