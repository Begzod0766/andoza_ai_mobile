import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_service.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_en.dart';

void main() {
  test('every text the native scanner shows is sent, in the app language', () {
    final labels = roomScanLabels(AppLocalizationsEn());
    // The keys RoomScanLabels (ios/Runner/RoomScan) reads.
    expect(labels.keys, unorderedEquals([
      'nextRoom', 'finish', 'cancel', 'done', 'roomN', 'start', 'moveCloser',
      'moveAway', 'slowDown', 'turnOnLight', 'lowTexture', 'good', 'keepGoing',
      'finishHint', 'coverage', 'guideTitle', 'guideLeft', 'guideRight',
      'guideBehind', 'guideAhead', 'guideSkip', 'guideFloorTitle', 'guideFloor',
      'guideCeilingTitle', 'guideCeiling',
    ]));
    expect(labels['guideFloor'], contains('floor'));
    expect(labels['guideCeiling'], contains('ceiling'));
    expect(labels['coverage'], allOf(contains('{done}'), contains('{total}')));
    expect(labels['good'], 'Going well — keep walking around the room at this pace');
    expect(labels['roomN'], contains('{n}'));
    expect(labels.values.every((v) => v.isNotEmpty), isTrue);
  });
}
