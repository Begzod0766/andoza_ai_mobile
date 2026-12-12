import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_en.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_ru.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_uz.dart';
import 'package:tamir_uy_mobile_flutter/models/studio_stage.dart';
import 'package:tamir_uy_mobile_flutter/utils/room_type_size.dart';

/// Kinds RoomPlan cannot name (2026-12-12): a scanned computer classroom came
/// back `unidentified`. The backend's `ROOM_TYPES` has the same ids, in order.
void main() {
  const added = ['dahliz', 'ofis', 'sinf'];

  test('the new kinds follow the old seven, as in the backend', () {
    expect(kRoomTypes, [
      'mehmonxona', 'yotoqxona', 'bolalar', 'oshxona', 'kabinet', 'hammom', 'balkon', ...added,
    ]);
  });

  test('each has a label in every language and a usual size', () {
    for (final l10n in [AppLocalizationsUz(), AppLocalizationsRu(), AppLocalizationsEn()]) {
      for (final t in added) {
        expect(roomTypeLabel(l10n, t), isNot(t));
      }
    }
    expect(roomTypeLabel(AppLocalizationsUz(), 'sinf'), "O'quv xonasi");
    for (final t in added) {
      expect(kRoomTypeSizeM[t], isNotNull);
    }
  });

  test('the Studio keeps them as the room type and gives them no plumbing stages', () {
    for (final t in added) {
      expect(effectiveRoomType(t, 'Xona'), t);
      expect(studioStagesFor(t), isNot(contains(StudioStage.quvurlar)));
    }
  });

  test('a room named like one is guessed as one, as the web guesses it', () {
    expect(effectiveRoomType(null, 'Kompyuter sinfi'), 'sinf');
    expect(effectiveRoomType(null, 'Компьютерный класс'), 'sinf');
    expect(effectiveRoomType(null, 'Ofis'), 'ofis');
    expect(effectiveRoomType(null, 'Koridor'), 'dahliz');
    expect(effectiveRoomType(null, 'Кабинет информатики'), 'kabinet');
  });
}
