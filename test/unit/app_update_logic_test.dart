import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/app_update/app_update.dart';

void main() {
  test('store links use the published identifier for each platform', () {
    expect(storeUrls(UpdatePlatform.android).map((uri) => uri.toString()), [
      'market://details?id=andozaai.com',
      'https://play.google.com/store/apps/details?id=andozaai.com',
    ]);
    expect(iosBundleId, 'uz.andozaai.app');
    expect(storeUrls(UpdatePlatform.ios).map((uri) => uri.toString()), [
      'itms-apps://apps.apple.com/app/id6833439406',
      'https://apps.apple.com/app/id6833439406',
    ]);
  });

  group('compareVersions', () {
    test('compares numerically, not as text', () {
      expect(compareVersions('1.0.10', '1.0.9'), greaterThan(0));
      expect(compareVersions('1.0.9', '1.0.10'), lessThan(0));
      expect(compareVersions('2.0.0', '1.9.9'), greaterThan(0));
    });

    test('missing parts count as zero', () {
      expect(compareVersions('1.0', '1.0.0'), 0);
      expect(compareVersions('1.1', '1.0.9'), greaterThan(0));
    });

    test('ignores the build number', () {
      expect(compareVersions('1.0.10+44', '1.0.10'), 0);
    });
  });

  group('isOlderThan', () {
    test('true only when strictly older', () {
      expect(isOlderThan('1.0.9', '1.0.10'), isTrue);
      expect(isOlderThan('1.0.10', '1.0.10'), isFalse);
      expect(isOlderThan('1.0.11', '1.0.10'), isFalse);
    });

    test('an unreadable version never counts as older', () {
      expect(isOlderThan('1.0.9', 'latest'), isFalse);
      expect(isOlderThan('', '1.0.10'), isFalse);
      expect(isOlderThan('1.0.9', null), isFalse);
    });
  });

  group('UpdatePolicy.fromJson', () {
    final json = {
      'ios': {'min_version': '1.0.9', 'latest_version': '1.0.10'},
      'android': {'min_version': null, 'latest_version': null},
    };

    test('reads the platform part', () {
      final ios = UpdatePolicy.fromJson(json, UpdatePlatform.ios);
      expect(ios.minVersion, '1.0.9');
      expect(ios.latestVersion, '1.0.10');
      final android = UpdatePolicy.fromJson(json, UpdatePlatform.android);
      expect(android.minVersion, isNull);
      expect(android.latestVersion, isNull);
    });

    test('a missing platform means no policy', () {
      final p = UpdatePolicy.fromJson(const {}, UpdatePlatform.ios);
      expect(p.minVersion, isNull);
      expect(p.latestVersion, isNull);
    });
  });

  group('softPromptVersion (iPhone, once per version)', () {
    test('offers a newer store version', () {
      expect(softPromptVersion(installed: '1.0.9', latest: '1.0.10'), '1.0.10');
    });

    test('nothing when up to date or the store is unknown', () {
      expect(softPromptVersion(installed: '1.0.10', latest: '1.0.10'), isNull);
      expect(softPromptVersion(installed: '1.0.11', latest: '1.0.10'), isNull);
      expect(softPromptVersion(installed: '1.0.9', latest: null), isNull);
    });

    test('not again for a version already offered', () {
      expect(
        softPromptVersion(
          installed: '1.0.9',
          latest: '1.0.10',
          alreadyPrompted: '1.0.10',
        ),
        isNull,
      );
    });

    test('again once a newer version than the offered one is out', () {
      expect(
        softPromptVersion(
          installed: '1.0.9',
          latest: '1.0.11',
          alreadyPrompted: '1.0.10',
        ),
        '1.0.11',
      );
    });
  });

  group('shouldStartFlexible (Android, once per version code)', () {
    const available = PlayUpdateInfo(
      available: true,
      flexibleAllowed: true,
      immediateAllowed: true,
      versionCode: 45,
    );

    test('starts for an available update not offered yet', () {
      expect(shouldStartFlexible(available, promptedCode: null), isTrue);
      expect(shouldStartFlexible(available, promptedCode: 44), isTrue);
    });

    test('not again for the same version code', () {
      expect(shouldStartFlexible(available, promptedCode: 45), isFalse);
    });

    test('not when Play has no update or disallows flexible', () {
      expect(
        shouldStartFlexible(
          const PlayUpdateInfo(available: false),
          promptedCode: null,
        ),
        isFalse,
      );
      expect(
        shouldStartFlexible(
          const PlayUpdateInfo(
            available: true,
            flexibleAllowed: false,
            versionCode: 45,
          ),
          promptedCode: null,
        ),
        isFalse,
      );
    });
  });
}
