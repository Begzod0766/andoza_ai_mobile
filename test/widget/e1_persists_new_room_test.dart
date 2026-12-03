import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/room_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_persistence_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/estimation/e1_estimation_intro_screen.dart';

import '../support/localized_pump.dart';

Room _room(String id) => Room(
      id: id,
      name: 'Xona $id',
      dimensions: const RoomDimensions(width: 4, height: 2.7, length: 3),
      createdAt: DateTime(2026),
    );

void main() {
  // A second wizard → "Smeta ko'rish" while the smeta is already open lands on
  // the same E1 (context.go to the current location keeps its state), so
  // initState does not run again. The new room must still be saved.
  testWidgets('E1 saves a room set while it is already open', (tester) async {
    final saved = <String?>[];
    final container = ProviderContainer(
      overrides: [
        roomPersistenceProvider.overrideWith(
          (ref) => _SpyPersistence(ref, saved),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(activeRoomProvider.notifier).setLocal(_room('a'));

    await tester.binding.setSurfaceSize(const Size(1000, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: wrapLocalized(
          const E1EstimationIntroScreen(),
          withProviderScope: false,
        ),
      ),
    );
    await tester.pump();
    expect(saved, ['a']);

    container.read(activeRoomProvider.notifier).setLocal(_room('b'));
    await tester.pump();
    expect(saved, ['a', 'b']);

    // Rebuilds for the same room do not save again.
    container.read(activeRoomProvider.notifier).setLocal(_room('b'));
    await tester.pump();
    expect(saved, ['a', 'b']);
  });
}

class _SpyPersistence extends RoomPersistenceNotifier {
  _SpyPersistence(this._ref, this.saved) : super(_ref);
  final Ref _ref;
  final List<String?> saved;
  @override
  Future<void> ensurePersisted({RoomCreate? override}) async {
    saved.add(_ref.read(activeRoomProvider)?.id);
  }
}
