import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// A trash badge for the top-right corner of a photo the seller has just picked (2026-12-17: a photo
/// picked by mistake could only be replaced, not taken away). The badge is 32 px, its hit area 48 px
/// (Material minimum tap target). Removing only drops the new pick: a saved product's photo stays.
class PhotoRemoveButton extends StatelessWidget {
  const PhotoRemoveButton({super.key, required this.onRemove});

  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: AppLocalizations.of(context)!.addProductAngleRemove,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onRemove,
          child: const SizedBox(
            width: 48,
            height: 48,
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(6),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.delete_outline, size: 18, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// [child] with a [PhotoRemoveButton] over its top-right corner when [onRemove] is set.
class PhotoWithRemove extends StatelessWidget {
  const PhotoWithRemove({super.key, required this.child, this.onRemove});

  final Widget child;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    if (onRemove == null) return child;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(top: 0, right: 0, child: PhotoRemoveButton(onRemove: onRemove!)),
      ],
    );
  }
}
