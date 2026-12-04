import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/studio_stage.dart';

void main() {
  group('studioStagesFor (web Studio frontend/src/lib/phases.ts visibleStages)', () {
    test('an ordinary room has the Studio\'s 7 stages', () {
      expect(studioStagesFor('mehmonxona'), [
        StudioStage.suvoq,
        StudioStage.shpaklovka,
        StudioStage.boyoq,
        StudioStage.pol,
        StudioStage.montaj,
        StudioStage.chiroq,
        StudioStage.mebel,
      ]);
      expect(studioStagesFor(null), hasLength(7));
      expect(studioStagesFor('yotoqxona'), hasLength(7));
      expect(studioStagesFor('balkon'), hasLength(7));
    });

    test('a bathroom and a kitchen have 9: Quvurlar first, Jihozlar after Montaj', () {
      final wet = [
        StudioStage.quvurlar,
        StudioStage.suvoq,
        StudioStage.shpaklovka,
        StudioStage.boyoq,
        StudioStage.pol,
        StudioStage.montaj,
        StudioStage.jihozlar,
        StudioStage.chiroq,
        StudioStage.mebel,
      ];
      expect(studioStagesFor('hammom'), wet);
      expect(studioStagesFor('oshxona'), wet);
    });
  });

  group('effectiveRoomType (web roomType.ts effectiveRoomType)', () {
    test('a known room_type wins over the name', () {
      expect(effectiveRoomType('yotoqxona', 'Hammom'), 'yotoqxona');
    });

    test('no or unknown type: guessed from the name, first rule wins', () {
      expect(effectiveRoomType(null, 'Vanna xonasi'), 'hammom');
      expect(effectiveRoomType(null, 'Санузел'), 'hammom');
      expect(effectiveRoomType(null, 'Кухня'), 'oshxona');
      expect(effectiveRoomType('xyz', 'Oshxona'), 'oshxona');
      expect(effectiveRoomType(null, 'Bolalar yotoqxonasi'), 'bolalar');
      expect(effectiveRoomType(null, 'Xona'), isNull);
      expect(effectiveRoomType(null, null), isNull);
    });
  });

  group('studioStagePosition: stored apartment.renovation_stage → Studio position', () {
    test('old 8-stage values 1..8 on a 7-stage room: same position, 8 clamps to 7', () {
      // Old enum: 1 suvoq, 2 shpaklovka, 3 bo'yoq/oboi, 4 pol, 5 mebel,
      // 6 elektr, 7 yorug'lik, 8 santexnika (= finished).
      expect([for (var v = 1; v <= 8; v++) studioStagePosition(v, 7)],
          [1, 2, 3, 4, 5, 6, 7, 7]);
      // 1–4 keep their meaning exactly; old 8 «finished» stays finished (Mebel).
      final stages = studioStagesFor(null);
      expect(stages[studioStagePosition(1, 7) - 1], StudioStage.suvoq);
      expect(stages[studioStagePosition(4, 7) - 1], StudioStage.pol);
      expect(stages[studioStagePosition(8, 7) - 1], StudioStage.mebel);
    });

    test('a 9-stage room keeps 1..9 as they are', () {
      expect([for (var v = 1; v <= 9; v++) studioStagePosition(v, 9)],
          [1, 2, 3, 4, 5, 6, 7, 8, 9]);
    });

    test('out-of-range values clamp into 1..count', () {
      expect(studioStagePosition(0, 7), 1);
      expect(studioStagePosition(-3, 9), 1);
      expect(studioStagePosition(9, 7), 7);
      expect(studioStagePosition(42, 9), 9);
    });
  });
}
