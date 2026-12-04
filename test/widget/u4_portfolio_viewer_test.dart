import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/masters_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/masters_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/masters/u4_review_rating_screen.dart';
import 'package:tamir_uy_mobile_flutter/widgets/common/photo_viewer.dart';

import '../support/localized_pump.dart';

void main() {
  testWidgets("a customer taps an usta's portfolio photo and sees it full screen", (tester) async {
    const m = MockMaster(
      master: Master(id: 'u1', name: 'Aziz'),
      trade: Trade.elektrik,
      areaName: 'Chilonzor',
      experienceYears: 3,
      isOnline: true,
      isVerified: true,
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        ustaPortfolioProvider('u1').overrideWith((ref) async => const [
              PortfolioItem(id: 'p1', imageUrl: 'http://x.local/1.jpg'),
              PortfolioItem(id: 'p2', imageUrl: 'http://x.local/2.jpg'),
            ]),
      ],
      child: wrapLocalized(const U4ReviewRatingScreen(master: m), withProviderScope: false),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('u4-portfolio-1')));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewer), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
  });
}
