import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/estimate_api_provider.dart';
import 'guest_signup_nudge.dart';

/// Fetches the project list again once [child] (the Studio) leaves the tree.
///
/// Rooms are added, renamed and measured in the web Studio, behind the app's
/// back; Home and «Loyihalarim» keep the list they fetched before. Every way
/// out of the Studio — its back button, system back, a web navigation that
/// leaves the Studio — ends with the screen being removed, so this is the one
/// place that covers them all. A guest is also offered, now and then, to sign
/// up ([GuestSignupNudge]).
class ProjectsRefreshOnLeave extends StatefulWidget {
  const ProjectsRefreshOnLeave({super.key, required this.child, this.roomId});

  final Widget child;

  /// The room open in the Studio: its Home card smeta is made fresh once the
  /// list is back ([refreshAfterStudio]).
  final String? roomId;

  @override
  State<ProjectsRefreshOnLeave> createState() => _ProjectsRefreshOnLeaveState();
}

class _ProjectsRefreshOnLeaveState extends State<ProjectsRefreshOnLeave> {
  ProviderContainer? _container;
  // Kept from the Studio's context: the app-wide messenger and router outlive
  // the Studio route, its context does not.
  ScaffoldMessengerState? _messenger;
  GoRouter? _router;
  AppLocalizations? _l10n;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _container = ProviderScope.containerOf(context, listen: false);
    _messenger = ScaffoldMessenger.maybeOf(context);
    _router = GoRouter.maybeOf(context);
    _l10n = AppLocalizations.of(context);
  }

  @override
  void dispose() {
    final container = _container;
    // Not while the tree is being torn down: the listeners it wakes rebuild.
    if (container != null) {
      final roomId = widget.roomId;
      Future.microtask(() => refreshAfterStudio(container, roomId));
      _offerSignup(container);
    }
    super.dispose();
  }

  void _offerSignup(ProviderContainer container) {
    final messenger = _messenger, router = _router, l10n = _l10n;
    if (messenger == null || router == null || l10n == null) return;
    if (!container.read(authStateProvider).isGuest) return;
    Future(() async {
      final prefs = await SharedPreferences.getInstance();
      if (!messenger.mounted) return;
      await GuestSignupNudge.maybeShow(
        isGuest: container.read(authStateProvider).isGuest,
        prefs: prefs,
        now: DateTime.now(),
        messenger: messenger,
        l10n: l10n,
        onSignUp: () => router.push('/signup'),
      );
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
