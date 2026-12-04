import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/design_selection_model.dart';
import '../../models/room_plan.dart';
import '../../providers/design_provider.dart';
import '../../providers/room_persistence_provider.dart';
import '../../providers/room_provider.dart';
import '../../models/project_item.dart';
import '../../providers/projects_provider.dart';

/// Makes [plan] (a plain box from the wizard or the one-screen size form) the
/// active room: the plan and its mirrored legacy room, a fresh design
/// selection, and a Home placeholder until the save lands. The estimate (E1)
/// and the Studio both read from here.
void setUpRectRoom(WidgetRef ref, RoomPlan plan, {required String name}) {
  final roomId = DateTime.now().microsecondsSinceEpoch.toString();
  ref.read(activeRoomPlanProvider.notifier).setPlan(
        plan,
        legacyRoomId: roomId,
        legacyName: name,
      );
  ref.read(activeDesignProvider.notifier).setLocal(
        DesignSelection(
          id: '${roomId}_design',
          roomId: roomId,
          stage: DesignStage.floor,
          renovationStage: RenovationStage.suvoq,
        ),
      );
  ref.read(homeStateProvider.notifier).addProject(
        ProjectItem(
          id: roomId,
          name: name,
          location: '',
          roomCount: 1,
          createdAt: DateTime.now(),
        ),
      );
}

/// Saves the active room and returns its backend id, or null when the save
/// failed (the caller tells the user and offers a retry).
Future<String?> persistActiveRoom(WidgetRef ref) async {
  try {
    await ref.read(roomPersistenceProvider.notifier).ensurePersisted();
    return ref.read(roomPersistenceProvider).valueOrNull?.roomId;
  } catch (_) {
    return null;
  }
}
