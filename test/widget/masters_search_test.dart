import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/features/masters/master_search.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/api/usta.dart';
import 'package:tamir_uy_mobile_flutter/providers/catalog_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/masters/u3_masters_search_screen.dart';

const _ustalar = [
  Usta(
    id: '1',
    name: 'Aziz',
    phone: '',
    category: 'elektrik',
    district: 'Yunusobod',
    rating: 4.8,
    jobsCount: 37,
    priceMin: 150000,
    priceMax: 400000,
    verified: true,
  ),
  Usta(
    id: '2',
    name: 'Bobur',
    phone: '',
    category: 'santexnik',
    district: 'Chilonzor',
    rating: 4.9,
  ),
  Usta(
    id: '3',
    name: 'Dilshod',
    phone: '',
    category: 'plitkachi',
    district: 'Yunusobod',
    rating: 3.5,
  ),
];

var _loads = 0;
MastersSearchResult? _popped;

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  _popped = null;
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => TextButton(
          onPressed: () async => _popped =
              await context.push<MastersSearchResult>('/masters/u3'),
          child: const Text('open'),
        ),
      ),
      GoRoute(
        path: '/masters/u3',
        builder: (_, _) => const U3MastersSearchScreen(),
      ),
    ],
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [
      ustalarProvider.overrideWith((ref, filter) async {
        _loads++;
        return _ustalar;
      }),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
    ),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('empty: popular trades and the top-rated craftsmen, '
      'verified first', (tester) async {
    await _pump(tester);
    expect(find.text("Ko'p qidiriladi"), findsOneWidget);
    expect(find.text('Eng yuqori reytingli ustalar'), findsOneWidget);
    final aziz = tester.getTopLeft(find.text('Aziz')).dy;
    final bobur = tester.getTopLeft(find.text('Bobur')).dy;
    final dilshod = tester.getTopLeft(find.text('Dilshod')).dy;
    expect(aziz, lessThan(bobur));
    expect(bobur, lessThan(dilshod));
    // Real data only: jobs and price, no reviews count.
    expect(find.textContaining('37 ta ish'), findsOneWidget);
    expect(find.textContaining('400 000'), findsOneWidget);
    expect(find.textContaining('sharh'), findsNothing);
  });

  testWidgets('typing a trade finds it and offers its chip', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'elek');
    await tester.pumpAndSettle();
    expect(find.text('Aziz'), findsOneWidget);
    expect(find.text('Bobur'), findsNothing);
    expect(find.text('Eng yuqori reytingli ustalar'), findsNothing);
    expect(find.widgetWithText(ActionChip, '⚡ Elektrik'), findsOneWidget);
  });

  testWidgets('a district search finds everyone there', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'yunus');
    await tester.pumpAndSettle();
    expect(find.text('Aziz'), findsOneWidget);
    expect(find.text('Dilshod'), findsOneWidget);
    expect(find.text('Bobur'), findsNothing);
  });

  testWidgets('«Xaritada» goes back to the map with the search',
      (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'yunus');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xaritada'));
    await tester.pumpAndSettle();
    expect(_popped, isNotNull);
    expect(_popped!.query, 'yunus');
    expect(_popped!.trade, isNull);
  });

  testWidgets('the list pulls to refresh', (tester) async {
    await _pump(tester);
    final before = _loads;
    final list = find.descendant(
      of: find.byType(RefreshIndicator),
      matching: find.byType(Scrollable),
    );
    await tester.fling(list, const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(_loads, greaterThan(before));
  });

  // QA 2026-12-08 #7: after a «Ko'p qidiriladi» chip the keyboard stayed up
  // and hid half the results.
  testWidgets('tapping a popular-trade chip closes the keyboard', (tester) async {
    await _pump(tester);
    expect(tester.testTextInput.isVisible, isTrue, reason: 'search autofocuses');
    await tester.tap(find.widgetWithText(ActionChip, '⚡ Elektrik'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('Aziz'), findsOneWidget);
  });
}
