import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'startup_dialogs.dart';

/// How long the first-open tour waits so the push prompt and the
/// interrupted-scan dialog can finish their own checks first.
const kTourAutoStartDelay = Duration(milliseconds: 1500);

/// Starts a coach-mark tour on the first open of a screen and whenever
/// [request] changes (its "?" button increments it).
///
/// Auto-start (and the "done" flag it writes) only happens when every check
/// passes at the moment of starting: the widget is mounted, its route is the
/// current one (no dialog, sheet or pushed page on top), no startup dialog
/// was shown, the tour was not seen yet ([doneKey]) and at least one target
/// is on screen. If a check fails nothing is marked done, so the tour is
/// offered again on the next launch.
class CoachTourLauncher extends ConsumerStatefulWidget {
  const CoachTourLauncher({
    required this.doneKey,
    required this.request,
    required this.targetsPresent,
    required this.show,
    required this.child,
    super.key,
  });

  /// SharedPreferences flag set once the tour is finished or skipped.
  final String doneKey;

  /// Each increment restarts the tour from step 1, ignoring the "done" flag.
  final StateProvider<int> request;

  /// True when at least one of the tour's targets is on screen.
  final bool Function() targetsPresent;

  /// Shows the tour; must call `onFinish` exactly once when it ends.
  final void Function(BuildContext context, VoidCallback onFinish) show;

  final Widget child;

  @override
  ConsumerState<CoachTourLauncher> createState() => _CoachTourLauncherState();
}

class _CoachTourLauncherState extends ConsumerState<CoachTourLauncher> {
  Timer? _timer;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _timer = Timer(kTourAutoStartDelay, _autoStart);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// True when nothing covers this screen: neither its own navigator nor
  /// the root one (dialogs and full-screen routes go to the root).
  bool _isCurrent() {
    if (ModalRoute.of(context)?.isCurrent != true) return false;
    return !Navigator.of(context, rootNavigator: true).canPop();
  }

  Future<void> _autoStart() async {
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return;
    }
    if (!mounted || _running) return;
    if (prefs.getBool(widget.doneKey) ?? false) return;
    if (ref.read(startupDialogShownProvider)) return;
    if (!_isCurrent() || !widget.targetsPresent()) return;
    _start();
  }

  void _replay() {
    if (!mounted || _running) return;
    if (!_isCurrent() || !widget.targetsPresent()) return;
    _start();
  }

  void _start() {
    _running = true;
    final running = ref.read(homeTourRunningProvider.notifier);
    running.state = true;
    final doneKey = widget.doneKey;
    try {
      widget.show(context, () async {
        _running = false;
        running.state = false;
        // Finished or skipped, first open or replay: the tour counts as seen.
        try {
          await (await SharedPreferences.getInstance()).setBool(doneKey, true);
        } catch (_) {}
      });
    } catch (_) {
      _running = false;
      running.state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(widget.request, (prev, next) {
      if (prev != next) _replay();
    });
    return widget.child;
  }
}
