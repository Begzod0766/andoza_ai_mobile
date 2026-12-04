import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_uz.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/guest_signup_nudge.dart';

// Room-types QA 2026-12-03 (K13): a guest leaving the Studio was never offered
// an account (only Profile mentions it). A soft, closable offer — not every time.
final l10n = AppLocalizationsUz();

void main() {
  late ScaffoldMessengerState messenger;
  var signUps = 0;

  Future<void> pump(WidgetTester tester) async {
    signUps = 0;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('uz'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (context) {
        messenger = ScaffoldMessenger.of(context);
        return const Scaffold(body: SizedBox());
      }),
    ));
  }

  Future<bool> offer(WidgetTester tester, {required bool guest, required DateTime now}) async {
    final shown = await GuestSignupNudge.maybeShow(
      isGuest: guest,
      prefs: await SharedPreferences.getInstance(),
      now: now,
      messenger: messenger,
      l10n: l10n,
      onSignUp: () => signUps++,
    );
    await tester.pump(const Duration(milliseconds: 750));
    return shown;
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a guest gets a closable offer with a sign-up action', (tester) async {
    await pump(tester);
    expect(await offer(tester, guest: true, now: DateTime(2026, 12, 4)), isTrue);
    expect(find.text(l10n.guestStudioNudge), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.guestSheetSignUp));
    expect(signUps, 1);
  });

  testWidgets('not again for three days, then once more', (tester) async {
    await pump(tester);
    expect(await offer(tester, guest: true, now: DateTime(2026, 12, 4, 10)), isTrue);
    messenger.removeCurrentSnackBar();
    expect(await offer(tester, guest: true, now: DateTime(2026, 12, 6, 10)), isFalse);
    expect(await offer(tester, guest: true, now: DateTime(2026, 12, 7, 10)), isTrue);
  });

  testWidgets('someone signed in is not offered anything', (tester) async {
    await pump(tester);
    expect(await offer(tester, guest: false, now: DateTime(2026, 12, 4)), isFalse);
    expect(find.byType(SnackBar), findsNothing);
  });
}
