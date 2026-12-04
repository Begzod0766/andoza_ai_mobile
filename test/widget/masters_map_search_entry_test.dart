import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/features/masters/master_search.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/providers/catalog_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/masters/u1_masters_intro_screen.dart';

void main() {
  testWidgets('the map search box opens the list, and «Xaritada» brings the '
      'search back', (tester) async {
    MastersSearchResult? opened;
    final router = GoRouter(
      initialLocation: '/masters/u1',
      routes: [
        GoRoute(
          path: '/masters/u1',
          builder: (_, _) => const U1MastersIntroScreen(),
        ),
        GoRoute(
          path: '/masters/u3',
          builder: (context, state) {
            opened = state.extra as MastersSearchResult?;
            return Scaffold(
              body: TextButton(
                onPressed: () => context.pop(
                  const MastersSearchResult(query: 'yunusobod'),
                ),
                child: const Text('back'),
              ),
            );
          },
        ),
      ],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        ustalarProvider.overrideWith((ref, filter) async => const []),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('uz'),
      ),
    ));
    await tester.pump();
    await tester.tap(find.text('Qanday usta kerak?'));
    await tester.pumpAndSettle();
    expect(opened, isNotNull);
    expect(opened!.query, '');

    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    // The map shows the search it came back with, and can clear it.
    expect(find.text('yunusobod'), findsOneWidget);
    await tester.tap(find.byTooltip('Yopish'));
    await tester.pump();
    expect(find.text('Qanday usta kerak?'), findsOneWidget);
  });
}
