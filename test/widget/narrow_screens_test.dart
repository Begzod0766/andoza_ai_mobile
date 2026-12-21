import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/config/design_tokens.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/screens/estimation/e3_labor_costs_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/onboarding/e8_tutorial_tour_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/profile/e5_projects_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/shop/s6_checkout_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Flutter's default test font does not match the translated labels' widths.
  setUpAll(() async {
    final inter = FontLoader('Inter');
    for (final weight in [400, 500, 600, 700, 800]) {
      inter.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
    }
    await inter.load();
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final size in const [Size(320, 568), Size(375, 667)]) {
      for (final screen in const [
        E3LaborCostsScreen(),
        E5ProjectsScreen(),
        E8TutorialTourScreen(),
        S6CheckoutScreen(),
      ]) {
        testWidgets('${screen.runtimeType} fits $locale at ${size.width}', (
          t,
        ) async {
          SharedPreferences.setMockInitialValues({});
          await t.binding.setSurfaceSize(size);
          addTearDown(() => t.binding.setSurfaceSize(null));
          await t.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AndozaTheme.lightTheme(),
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: screen,
              ),
            ),
          );
          await t.pump();
          if (screen is S6CheckoutScreen) {
            await t.scrollUntilVisible(
              find.text(
                (await AppLocalizations.delegate.load(locale))
                    .shopDeliveryByAgreement,
              ),
              180,
              scrollable: find.byType(Scrollable).first,
            );
          }
          expect(find.byType(screen.runtimeType), findsOneWidget);
          await t.pumpWidget(const SizedBox());
          await t.pump();
        });
      }
    }
  }
}
