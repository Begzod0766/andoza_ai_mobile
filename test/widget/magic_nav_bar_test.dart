import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/widgets/nav/magic_nav_bar.dart';

Widget _bar(int badge) => MaterialApp(
  locale: const Locale('uz'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    bottomNavigationBar: MagicNavBar(
      selectedIndex: 0,
      onTap: (_) {},
      items: [
        const MagicNavItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home,
          label: 'Bosh',
        ),
        MagicNavItem(
          icon: Icons.chat_outlined,
          activeIcon: Icons.chat,
          label: 'Murojaatlar',
          badgeCount: badge,
        ),
      ],
    ),
  ),
);

void main() {
  testWidgets('badge shows count and semantic label', (tester) async {
    await tester.pumpWidget(_bar(3));
    expect(find.text('3'), findsOneWidget);
    expect(find.bySemanticsLabel('Murojaatlar, 3 ta yangi'), findsOneWidget);
  });

  testWidgets('badge over 9 shows 9+', (tester) async {
    await tester.pumpWidget(_bar(12));
    expect(find.text('9+'), findsOneWidget);
  });

  testWidgets('no badge when 0', (tester) async {
    await tester.pumpWidget(_bar(0));
    expect(find.text('0'), findsNothing);
    expect(find.bySemanticsLabel('Murojaatlar'), findsOneWidget);
  });
}
