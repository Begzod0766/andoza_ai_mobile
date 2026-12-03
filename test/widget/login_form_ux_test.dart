import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/config/design_tokens.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/user_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/auth_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/auth_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/auth/login_screen.dart';

import '../support/localized_pump.dart';

/// Records sign-in calls; never touches the network.
class _FakeRepo implements AuthRepository {
  final logins = <(String, String)>[];
  final registrations = <(String, String, String?)>[];

  @override
  Future<AuthResponse> login(String username, String password) async {
    logins.add((username, password));
    return const AuthResponse(token: 'acc', user: User(id: 'u1'));
  }

  @override
  Future<AuthResponse> register(String username, String password, [String? name]) async {
    registrations.add((username, password, name));
    return const AuthResponse(token: 'acc', user: User(id: 'u1'));
  }

  @override
  dynamic noSuchMethod(Invocation i) => null;
}

const _username = 'Foydalanuvchi nomi';
const _password = 'Parol';
const _confirm = 'Parolni tasdiqlang';
const _name = 'Ism (ixtiyoriy)';

TextField _field(WidgetTester tester, String label) =>
    tester.widget<TextField>(find.widgetWithText(TextField, label));

void main() {
  Future<_FakeRepo> pump(WidgetTester tester) async {
    final repo = _FakeRepo();
    await tester.pumpWidget(ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
      child: wrapLocalized(const LoginScreen(), withProviderScope: false),
    ));
    await tester.pumpAndSettle();
    return repo;
  }

  Future<void> openRegister(WidgetTester tester) async {
    final link = find.widgetWithText(TextButton, "Ro'yxatdan o'tish");
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
  }

  group('login view', () {
    testWidgets('username and password sit in one AutofillGroup with the right hints',
        (tester) async {
      await pump(tester);
      final user = _field(tester, _username);
      final pass = _field(tester, _password);

      expect(user.autofillHints, [AutofillHints.username]);
      expect(pass.autofillHints, [AutofillHints.password]);
      expect(user.autocorrect, isFalse);
      expect(user.enableSuggestions, isFalse);

      final group = find.byType(AutofillGroup);
      expect(group, findsOneWidget);
      expect(find.descendant(of: group, matching: find.byWidget(user)), findsOneWidget);
      expect(find.descendant(of: group, matching: find.byWidget(pass)), findsOneWidget);
    });

    testWidgets('username shows "next", password shows "done"', (tester) async {
      await pump(tester);
      expect(_field(tester, _username).textInputAction, TextInputAction.next);
      expect(_field(tester, _password).textInputAction, TextInputAction.done);
    });

    testWidgets('the field name is a floating label, not a vanishing hint',
        (tester) async {
      await pump(tester);
      expect(_field(tester, _username).decoration?.labelText, _username);
      expect(_field(tester, _username).decoration?.hintText, isNull);
      expect(_field(tester, _password).decoration?.labelText, _password);
    });

    testWidgets('"done" on the password field signs in', (tester) async {
      final repo = await pump(tester);
      await tester.enterText(find.widgetWithText(TextField, _username), 'ali');
      await tester.enterText(find.widgetWithText(TextField, _password), 'secret1');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(repo.logins, [('ali', 'secret1')]);
    });

    testWidgets('"Ro\'yxatdan o\'tish" is a button with a ≥44 pt target',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester);
      final link = find.widgetWithText(TextButton, "Ro'yxatdan o'tish");
      expect(link, findsOneWidget);
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      final size = tester.getSize(link);
      expect(size.height, greaterThanOrEqualTo(44));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(
        tester.getSemantics(link),
        matchesSemantics(
          label: "Ro'yxatdan o'tish",
          isButton: true,
          hasTapAction: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('Google button: dark label and the Google "G" image',
        (tester) async {
      await pump(tester);
      final button = find.widgetWithText(OutlinedButton, 'Google bilan kirish');
      final label = tester.widget<Text>(
          find.descendant(of: button, matching: find.text('Google bilan kirish')));
      expect(label.style?.color, DesignTokens.textDark);
      final image = tester.widget<Image>(
          find.descendant(of: button, matching: find.byType(Image)));
      expect((image.image as AssetImage).assetName, 'assets/images/google_g.png');
    });

    testWidgets('muted texts on the light background meet 4.5:1', (tester) async {
      await pump(tester);
      Color colorOf(String text) => tester.widget<Text>(find.text(text)).style!.color!;
      // On the F6F7FB→ECEEF5 page gradient, textMuted (#67728E) is only
      // 4.1–4.5:1; textGray (#5A6785) is ≥4.88:1.
      expect(colorOf("Ta'mir va interyer loyihalaringiz bir joyda"), DesignTokens.textGray);
      expect(colorOf('Xonalaringiz bu qurilmada mehmon sifatida saqlanadi.'),
          DesignTokens.textGray);
      // Inside the white card textMuted is 4.80:1 — fine.
      expect(colorOf('yoki'), DesignTokens.textMuted);
      expect(colorOf("Akkauntingiz yo'qmi? "), DesignTokens.textMuted);
    });
  });

  group('register view', () {
    testWidgets('fields chain with "next", the last one is "done", passwords are new',
        (tester) async {
      await pump(tester);
      await openRegister(tester);

      expect(_field(tester, _name).textInputAction, TextInputAction.next);
      expect(_field(tester, _username).textInputAction, TextInputAction.next);
      expect(_field(tester, _password).textInputAction, TextInputAction.next);
      expect(_field(tester, _confirm).textInputAction, TextInputAction.done);

      expect(_field(tester, _username).autofillHints, [AutofillHints.newUsername]);
      expect(_field(tester, _password).autofillHints, [AutofillHints.newPassword]);
      expect(_field(tester, _confirm).autofillHints, [AutofillHints.newPassword]);
      expect(_field(tester, _name).autofillHints, [AutofillHints.name]);
      expect(find.byType(AutofillGroup), findsOneWidget);
    });

    testWidgets('"done" on the confirm field registers', (tester) async {
      final repo = await pump(tester);
      await openRegister(tester);
      await tester.enterText(find.widgetWithText(TextField, _username), 'vali');
      await tester.enterText(find.widgetWithText(TextField, _password), 'secret1');
      await tester.enterText(find.widgetWithText(TextField, _confirm), 'secret1');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(repo.registrations, [('vali', 'secret1', '')]);
    });

    testWidgets('"Kirish" link back to login is a ≥44 pt button', (tester) async {
      await pump(tester);
      await openRegister(tester);
      final link = find.widgetWithText(TextButton, 'Kirish');
      expect(link, findsOneWidget);
      expect(tester.getSize(link).height, greaterThanOrEqualTo(44));
    });
  });

  test('l10n: the username field is named in all three languages', () async {
    final uz = await AppLocalizations.delegate.load(const Locale('uz'));
    final ru = await AppLocalizations.delegate.load(const Locale('ru'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    expect(uz.loginUsernameHint, 'Foydalanuvchi nomi');
    expect(ru.loginUsernameHint, 'Имя пользователя');
    expect(en.loginUsernameHint, 'Username');
  });
}
