import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/config/router.dart';
import 'package:tamir_uy_mobile_flutter/models/user_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/auth_provider.dart';

GoRoute? _find(List<RouteBase> routes, String path) {
  for (final r in routes) {
    if (r is GoRoute && r.path == path) return r;
    final hit = _find(r.routes, path);
    if (hit != null) return hit;
  }
  return null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Flows the bottom bar must not cover: one tap on it abandons them.
  const fullScreen = [
    '/shop/s6',
    '/shop/s7',
    '/masters/u3',
    // The profile is pushed from U3, which sits on the root navigator: a
    // shell-navigator U4 landed underneath it and the tap did nothing.
    '/masters/u4',
    '/masters/u5',
    // «Yangi loyiha» paths: the size form, templates and the flat estimate.
    '/setup/quick',
    '/setup/templates',
    '/setup/template-estimate',
    // Sign-up over whatever a guest was doing (the Studio included).
    '/signup',
    // Demo videos: the guide list and the full-screen player.
    '/onboarding/e8',
    '/demo-video/:role',
  ];

  test('checkout, booking and room setup open on the root navigator', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    final GlobalKey<NavigatorState> root = router.configuration.navigatorKey;
    for (final path in fullScreen) {
      final route = _find(router.configuration.routes, path);
      expect(route, isNotNull, reason: path);
      expect(route!.parentNavigatorKey, same(root), reason: path);
    }
  });

  test('/signup is for guests only', () {
    const guest = AuthAuthenticated(
      user: User(id: 'g', isGuest: true),
      token: 'g',
    );
    const registered = AuthAuthenticated(user: User(id: 'u'), token: 'u');
    expect(signupRedirect(guest), isNull);
    expect(signupRedirect(registered), '/');
    expect(signupRedirect(const AuthInitial()), '/login');
  });
}
