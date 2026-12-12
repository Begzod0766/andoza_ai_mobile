import 'package:flutter/services.dart';

/// The JavaScript channel the web room drawer (`/scan/draw`) asks for a buzz
/// on: andoza_ai `frontend/src/features/roomDraw/haptics.ts`. iOS WebViews
/// have no `navigator.vibrate`, so the page posts the kind here instead.
const hapticChannel = 'AndozaHaptic';

/// Plays the buzz for a [message] from [hapticChannel]:
/// `snap` (a wall locks straight), `wall` (a wall is laid), `close` (the room
/// closes), `reject` (a move the drawer refused). Anything else is ignored,
/// and so is a failure: haptics never break drawing.
Future<void> playWebHaptic(String message) async {
  final play = switch (message.trim()) {
    'snap' => HapticFeedback.selectionClick,
    'wall' => HapticFeedback.lightImpact,
    'close' => HapticFeedback.mediumImpact,
    'reject' => HapticFeedback.heavyImpact,
    _ => null,
  };
  if (play == null) return;
  try {
    await play();
  } catch (_) {}
}
