import 'package:flutter/material.dart';

import '../../config/design_tokens.dart';

/// The round ← over the Studio's top-left corner: the way back to the app.
/// The web page hides its own back button inside the app, so this is it.
class StudioBackButton extends StatelessWidget {
  const StudioBackButton({super.key, required this.onPressed});

  /// 44 pt, like the Studio's own buttons and the iOS minimum touch target.
  static const double size = 44;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DesignTokens.white,
      shape: const CircleBorder(),
      elevation: 2,
      child: SizedBox.square(
        dimension: size,
        child: BackButton(
          onPressed: onPressed,
          style: IconButton.styleFrom(padding: EdgeInsets.zero, iconSize: 20),
        ),
      ),
    );
  }
}
