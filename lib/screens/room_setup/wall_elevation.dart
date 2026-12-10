import 'package:flutter/material.dart';
import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/room_model.dart';

// The wall-by-wall elevation the room wizard draws (its wall step). Moved out
// of the deleted legacy wall-measurements screen (UX audit 2026-12-10, F1).

/// A single opening (door/window) placed on a wall, positioned by offset
/// from the wall's start.
class WallOpening {
  final String id;
  final OpeningType type;
  final double width;
  final double height;
  final double offset;

  const WallOpening({
    required this.id,
    required this.type,
    required this.width,
    required this.height,
    required this.offset,
  });
}

/// One measured wall — uses the canonical [WallType] enum (A-D) rather
/// than a free-text name, per plans/screen-mapping.md's reconciliation note.
class WallMeasurement {
  final WallType type;
  final double length;
  final double height;
  final List<WallOpening> openings;

  const WallMeasurement({
    required this.type,
    required this.length,
    required this.height,
    this.openings = const [],
  });

  WallMeasurement copyWith({
    double? length,
    double? height,
    List<WallOpening>? openings,
  }) {
    return WallMeasurement(
      type: type,
      length: length ?? this.length,
      height: height ?? this.height,
      openings: openings ?? this.openings,
    );
  }

  String label(AppLocalizations l10n) => switch (type) {
    WallType.wallA => l10n.roomSetupWallLabelA,
    WallType.wallB => l10n.roomSetupWallLabelB,
    WallType.wallC => l10n.roomSetupWallLabelC,
    WallType.wallD => l10n.roomSetupWallLabelD,
    WallType.unknown => l10n.roomSetupWallLabelFallback,
  };
}

/// Where a window's sill sits when none is given — the Studio's 0.9 m.
const kDefaultWindowSillM = 0.9;

/// [opening] on [wall] drawn in [wallRect]: at its own width and height, a
/// door on the floor and a window on a [kDefaultWindowSillM] sill, never above
/// the ceiling (room-types QA 2026-12-03, K10: every opening was drawn from
/// floor to ceiling).
Rect openingElevationRect(Rect wallRect, WallMeasurement wall, WallOpening opening) {
  final pxPerM = wallRect.width / wall.length;
  final pxPerMUp = wallRect.height / wall.height;
  final sill = opening.type == OpeningType.dual ? kDefaultWindowSillM : 0.0;
  final bottom = wallRect.bottom - sill * pxPerMUp;
  final top = (bottom - opening.height * pxPerMUp).clamp(wallRect.top, bottom);
  return Rect.fromLTRB(
    wallRect.left + opening.offset * pxPerM,
    top,
    wallRect.left + (opening.offset + opening.width) * pxPerM,
    bottom,
  );
}

class WallElevationPainter extends CustomPainter {
  final WallMeasurement wall;

  WallElevationPainter({required this.wall});

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 40.0;
    final width = size.width - (2 * padding);
    final height = size.height - (2 * padding);
    final wallRect = Rect.fromLTWH(padding, padding, width, height);

    canvas.drawRect(
      wallRect,
      Paint()..color = DesignTokens.primaryBlue.withValues(alpha: 0.05),
    );
    canvas.drawRect(
      wallRect,
      Paint()
        ..color = const Color(0xFFEF4444)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );

    for (final opening in wall.openings) {
      canvas.drawRect(
        openingElevationRect(wallRect, wall, opening),
        Paint()..color = DesignTokens.accentOrange.withValues(alpha: 0.3),
      );
    }

    // Human silhouette for scale (~1.7m relative to wall height).
    final silhouetteHeight = (1.7 / wall.height) * height;
    final silhouetteX = padding + width - 30;
    final silhouetteTop = padding + height - silhouetteHeight;
    canvas.drawOval(
      Rect.fromLTWH(silhouetteX, silhouetteTop, 14, 14),
      Paint()..color = DesignTokens.textMuted,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          silhouetteX - 3,
          silhouetteTop + 14,
          20,
          silhouetteHeight - 14,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = DesignTokens.textMuted,
    );

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    textPainter.text = TextSpan(
      text: '${wall.length.toStringAsFixed(1)} m',
      style: const TextStyle(
        color: DesignTokens.accentOrangeStrong,
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        padding + (width / 2) - (textPainter.width / 2),
        padding + height + 12,
      ),
    );
  }

  @override
  bool shouldRepaint(WallElevationPainter oldDelegate) {
    return oldDelegate.wall.length != wall.length ||
        oldDelegate.wall.height != wall.height ||
        oldDelegate.wall.openings.length != wall.openings.length;
  }
}
