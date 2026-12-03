import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/config/app_config.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/user_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/auth_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/auth_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/auth/forgot_password_sheet.dart';
import 'package:tamir_uy_mobile_flutter/screens/auth/login_screen.dart';
import 'package:tamir_uy_mobile_flutter/services/google_sign_in_service.dart';

import '../support/localized_pump.dart';

class _FakeGoogle implements GoogleSignInService {
  int calls = 0;
  @override
  Future<String?> getIdToken() async {
    calls++;
    return null; // picker dismissed: nothing else happens
  }
}

class _FakeRepo implements AuthRepository {
  @override
  Future<AuthResponse> login(String u, String p) async =>
      const AuthResponse(token: 'acc', user: User(id: 'u1'));

  @override
  dynamic noSuchMethod(Invocation i) => null;
}

const _forgot = 'Parolni unutdingizmi?';

void main() {
  group('login screen', () {
    Future<_FakeGoogle> pump(WidgetTester tester) async {
      final google = _FakeGoogle();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          googleSignInServiceProvider.overrideWithValue(google),
          authRepositoryProvider.overrideWithValue(_FakeRepo()),
        ],
        child: wrapLocalized(const LoginScreen(), withProviderScope: false),
      ));
      await tester.pumpAndSettle();
      return google;
    }

    Future<void> openSheet(WidgetTester tester) async {
      final link = find.widgetWithText(TextButton, _forgot);
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
    }

    testWidgets('"Parolni unutdingizmi?" is a ≥44 pt button under the password',
        (tester) async {
      await pump(tester);
      final link = find.widgetWithText(TextButton, _forgot);
      expect(link, findsOneWidget);
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      expect(tester.getSize(link).height, greaterThanOrEqualTo(44));
      final password = find.widgetWithText(TextField, 'Parol');
      expect(tester.getTopLeft(link).dy, greaterThan(tester.getTopLeft(password).dy));
    });

    testWidgets('the link is not on the register view', (tester) async {
      await pump(tester);
      final register = find.widgetWithText(TextButton, "Ro'yxatdan o'tish");
      await tester.ensureVisible(register);
      await tester.pumpAndSettle();
      await tester.tap(register);
      await tester.pumpAndSettle();
      expect(find.text(_forgot), findsNothing);
    });

    testWidgets('opens a sheet that explains and offers Google sign-in',
        (tester) async {
      final google = await pump(tester);
      await openSheet(tester);

      final sheet = find.byType(ForgotPasswordSheet);
      expect(sheet, findsOneWidget);
      expect(
          find.descendant(
              of: sheet,
              matching: find.textContaining("ilovaning o'zida tiklab bo'lmaydi")),
          findsOneWidget);
      // The default support address (the owner's support Telegram) is wired in.
      final supportButton = find.descendant(
          of: sheet, matching: find.widgetWithText(OutlinedButton, 'Yordamga yozish'));
      expect(supportButton, findsOneWidget);
      expect(tester.getSize(supportButton).height, greaterThanOrEqualTo(44));
      expect(tester.widget<ForgotPasswordSheet>(sheet).supportUri,
          Uri.parse('https://t.me/begzod_jumaniyozov'));

      final googleInSheet = find.descendant(
          of: sheet, matching: find.widgetWithText(OutlinedButton, 'Google bilan kirish'));
      expect(googleInSheet, findsOneWidget);
      await tester.tap(googleInSheet);
      await tester.pumpAndSettle();
      expect(google.calls, 1);
      expect(find.byType(ForgotPasswordSheet), findsNothing);
    });
  });

  group('ForgotPasswordSheet', () {
    Future<List<Uri>> pumpSheet(WidgetTester tester, {Uri? support}) async {
      final opened = <Uri>[];
      await pumpLocalized(
        tester,
        Scaffold(
          body: ForgotPasswordSheet(
            signInButtons: const [],
            supportUri: support,
            launcher: (uri) async {
              opened.add(uri);
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('with a support address: a button that opens it', (tester) async {
      final uri = Uri.parse('https://example.com/help');
      final opened = await pumpSheet(tester, support: uri);
      final button = find.widgetWithText(OutlinedButton, 'Yordamga yozish');
      expect(button, findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(opened, [uri]);
    });

    testWidgets('without sign-in buttons the Google/Apple hint is not shown',
        (tester) async {
      await pumpSheet(tester);
      expect(find.textContaining("ilovaning o'zida tiklab bo'lmaydi"), findsOneWidget);
      expect(find.textContaining('Google yoki Apple'), findsNothing);
    });
  });

  test('support address defaults to the support Telegram', () {
    expect(AppConfig.supportUrl, 'https://t.me/begzod_jumaniyozov');
  });

  testWidgets('without a support address the button is hidden', (tester) async {
    await pumpLocalized(
      tester,
      const Scaffold(body: ForgotPasswordSheet(signInButtons: [])),
    );
    await tester.pumpAndSettle();
    expect(find.text('Yordamga yozish'), findsNothing);
  });

  test('l10n: forgot-password texts exist in all three languages', () async {
    for (final code in ['uz', 'ru', 'en']) {
      final l = await AppLocalizations.delegate.load(Locale(code));
      for (final s in [
        l.loginForgotPassword,
        l.forgotPasswordUnavailable,
        l.forgotPasswordUseSocial,
        l.forgotPasswordContactSupport,
      ]) {
        expect(s.trim(), isNotEmpty, reason: code);
      }
    }
    final ru = await AppLocalizations.delegate.load(const Locale('ru'));
    expect(ru.loginForgotPassword, 'Забыли пароль?');
  });
}
