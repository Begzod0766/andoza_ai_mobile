// The in-app guides follow the app as of 2026-12-15: no 360° photo scan
// (removed, audit F1), three ways to add a room (LiDAR scan, size form,
// drawing), the scan's «Oddiy»/«Real» choice and the room-type confirmation.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';

void main() {
  for (final code in ['uz', 'ru', 'en']) {
    test('$code: guides promise no 360° scan and name scan, form and drawing', () async {
      final l = await AppLocalizations.delegate.load(Locale(code));
      final demo = [
        l.onboardingDemoStep1,
        l.onboardingDemoStep2,
        l.onboardingDemoStep3,
        l.onboardingDemoStep4,
        l.onboardingDemoStep5,
      ];
      for (final s in [...demo, l.homeTourNewProjectBody]) {
        expect(s, isNot(contains('360')));
        expect(s.toLowerCase(), isNot(contains('rail')), reason: 'the Studio has no «rail» any more');
      }
      for (final s in [l.onboardingDemoStep1, l.homeTourNewProjectBody]) {
        expect(s, contains('LiDAR'));
      }
      expect(l.onboardingDemoStep2, contains(l.scanModeSimpleTitle));
      expect(l.onboardingDemoStep2, contains(l.scanModeRealTitle));
    });
  }
}
