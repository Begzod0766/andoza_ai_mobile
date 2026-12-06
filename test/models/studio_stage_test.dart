import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/studio_stage.dart';

void main() {
  group('studioStagesFor (web Studio frontend/src/lib/phases.ts visibleStages)', () {
    test('an ordinary room has the Studio\'s 8 stages, Demontaj first', () {
      expect(studioStagesFor('mehmonxona'), [
        StudioStage.demontaj,
        StudioStage.suvoq,
        StudioStage.shpaklovka,
        StudioStage.boyoq,
        StudioStage.pol,
        StudioStage.montaj,
        StudioStage.chiroq,
        StudioStage.mebel,
      ]);
      expect(studioStagesFor(null), hasLength(8));
      expect(studioStagesFor('yotoqxona'), hasLength(8));
      expect(studioStagesFor('balkon'), hasLength(8));
    });

    test('a bathroom and a kitchen have 10: Demontaj, Quvurlar, …, Jihozlar after Montaj', () {
      final wet = [
        StudioStage.demontaj,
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

    test('every stage\'s phase key is the web PhaseKey (the Studio\'s ?phase=)', () {
      expect(StudioStage.values.map((s) => s.phaseKey), [
        'demontaj',
        'quvurlar',
        'suvoq',
        'shpaklovka',
        'boyoq',
        'pol',
        'montaj',
        'jihozlar',
        'chiroq',
        'mebel',
      ]);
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
    test('the default 1 is the first stage, Demontaj', () {
      expect(studioStagesFor(null)[studioStagePosition(1, 8) - 1], StudioStage.demontaj);
      expect(studioStagesFor('hammom')[studioStagePosition(1, 10) - 1], StudioStage.demontaj);
    });

    test('an 8-stage room keeps 1..8, a 10-stage room 1..10', () {
      expect([for (var v = 1; v <= 8; v++) studioStagePosition(v, 8)],
          [1, 2, 3, 4, 5, 6, 7, 8]);
      expect([for (var v = 1; v <= 10; v++) studioStagePosition(v, 10)],
          [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    });

    test('out-of-range values clamp into 1..count', () {
      expect(studioStagePosition(0, 8), 1);
      expect(studioStagePosition(-3, 10), 1);
      expect(studioStagePosition(9, 8), 8);
      expect(studioStagePosition(42, 10), 10);
    });
  });

  group('studioResumePath: «Davom etish» opens the Studio at the card\'s stage', () {
    test('a stage before the last one goes into ?phase=', () {
      expect(studioResumePath('r1', StudioStage.demontaj), '/studio/r1?phase=demontaj');
      expect(studioResumePath('r1', StudioStage.quvurlar), '/studio/r1?phase=quvurlar');
      expect(studioResumePath('r1', StudioStage.chiroq), '/studio/r1?phase=chiroq');
    });

    test('the last stage, Mebel, opens without ?phase=: the finished room, as the Studio does', () {
      expect(studioResumePath('r1', StudioStage.mebel), '/studio/r1');
    });
  });
}
