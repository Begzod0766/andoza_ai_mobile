import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/masters_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/masters_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/masters/u4_review_rating_screen.dart';

// QA 2026-12-08 #5: the list said «★ 4.5 · 56 работ», the profile said
// «56 отзывов / 200 работ». The backend sends only jobs_count (no reviews
// count), so both screens must show that one number as jobs.
void main() {
  testWidgets('profile shows the same jobs count as the list, no made-up numbers',
      (tester) async {
    const m = MockMaster(
      master: Master(id: 'u1', name: 'Aziz', rating: 4.5),
      trade: Trade.elektrik,
      areaName: '',
      experienceYears: 5,
      isOnline: true,
      isVerified: false,
      jobsCount: 56,
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        ustaPortfolioProvider('u1').overrideWith((ref) async => const []),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('ru'),
        home: U4ReviewRatingScreen(master: m),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('56'), findsOneWidget);
    expect(find.text('работ'), findsOneWidget);
    expect(find.text('200'), findsNothing, reason: 'experienceYears × 40 is not data');
    expect(find.text('отзывов'), findsNothing, reason: 'no reviews count on the backend');
  });
}
