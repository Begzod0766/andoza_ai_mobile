import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/masters_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/masters_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/masters/u4_review_rating_screen.dart';

/// Demo QA 2026-12-15 #2: an usta with no point showed on the profile map at
/// one fixed Tashkent point, whatever their district.
MockMaster _master({double? lat, double? lng}) => MockMaster(
      master: Master(id: 'u1', name: 'Aziz', latitude: lat, longitude: lng),
      trade: Trade.elektrik,
      areaName: 'Samarqand',
      experienceYears: 5,
      isOnline: true,
      isVerified: false,
    );

Future<void> _pump(WidgetTester tester, MockMaster m) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [ustaPortfolioProvider('u1').overrideWith((ref) async => const [])],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
      home: U4ReviewRatingScreen(master: m),
    ),
  ));
  await tester.pump();
}

void main() {
  testWidgets('no point, no map: never a made-up spot', (tester) async {
    await _pump(tester, _master());
    expect(find.byType(FlutterMap), findsNothing);
  });

  testWidgets('the map circles the usta\'s own point', (tester) async {
    await _pump(tester, _master(lat: 41.36, lng: 69.29));
    expect(find.byType(FlutterMap), findsOneWidget);
    final circles = tester.widget<CircleLayer>(find.byType(CircleLayer)).circles;
    expect(circles.single.point, const LatLng(41.36, 69.29));
  });
}
