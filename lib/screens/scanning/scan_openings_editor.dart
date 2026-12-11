import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../config/design_tokens.dart';
import '../../features/room_scan/screen_window.dart';
import '../../geometry/room_geometry.dart';
import '../../l10n/app_localizations.dart';
import '../../models/room_model.dart' show OpeningType;
import '../../models/room_plan.dart';
import '../../utils/opening_position.dart';
import '../room_setup/door_window_modal.dart';

/// Where a scanned room's plan sits in a box of [size]: fitted with [pad],
/// centred, +y (the room's length) up. The review plan draws with it and a
/// tap on the plan is read back through it, so the two always agree.
class ScanPlanFrame {
  factory ScanPlanFrame(List<Vec2> corners, Size size, {double pad = 16}) {
    if (corners.isEmpty) return ScanPlanFrame._(corners, size, 0, 0, 1, 0, 0);
    var minX = corners.first.x, maxX = corners.first.x;
    var minY = corners.first.y, maxY = corners.first.y;
    for (final c in corners) {
      minX = math.min(minX, c.x);
      maxX = math.max(maxX, c.x);
      minY = math.min(minY, c.y);
      maxY = math.max(maxY, c.y);
    }
    final spanX = math.max(maxX - minX, 0.01);
    final spanY = math.max(maxY - minY, 0.01);
    final scale = math.min((size.width - 2 * pad) / spanX, (size.height - 2 * pad) / spanY);
    return ScanPlanFrame._(
      corners,
      size,
      minX,
      minY,
      scale,
      (size.width - spanX * scale) / 2,
      (size.height - spanY * scale) / 2,
    );
  }

  ScanPlanFrame._(this.corners, this.size, this._minX, this._minY, this.scale, this._offX, this._offY);

  final List<Vec2> corners;
  final Size size;
  final double _minX, _minY, _offX, _offY;

  /// Pixels per metre.
  final double scale;

  Offset toScreen(Vec2 v) => Offset(
        _offX + (v.x - _minX) * scale,
        size.height - (_offY + (v.y - _minY) * scale),
      );

  /// The wall (edge `corners[i] → corners[i+1]`) a tap at [tap] is on, and
  /// how far along it (0..1); null when no wall is within [maxPx].
  ({int wall, double t})? wallAt(Offset tap, {double maxPx = 24}) {
    final n = corners.length;
    if (n < 3) return null;
    ({int wall, double t})? best;
    var bestDist = maxPx;
    for (var i = 0; i < n; i++) {
      final a = toScreen(corners[i]);
      final b = toScreen(corners[(i + 1) % n]);
      final ab = b - a;
      final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
      if (len2 == 0) continue;
      final ap = tap - a;
      final t = ((ap.dx * ab.dx + ap.dy * ab.dy) / len2).clamp(0.0, 1.0);
      final d = (tap - (a + ab * t)).distance;
      if (d <= bestDist) {
        bestDist = d;
        best = (wall: i, t: t);
      }
    }
    return best;
  }
}

/// Opens the door/window sheet for a new opening on wall [wall] of [plan];
/// [atM] (metres from the wall's start, the opening's centre) presets the
/// position, e.g. where the user tapped the plan. The new plan goes to
/// [onChanged].
Future<void> addScanOpening(
  BuildContext context,
  RoomPlan plan,
  int wall,
  ValueChanged<RoomPlan> onChanged, {
  double? atM,
}) {
  final w = plan.walls[wall];
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => DoorWindowModal(
      showSill: true,
      maxOffset: w.lengthM,
      // The sheet starts on a 90 cm door: centre it under the finger.
      initialOffset: atM == null ? null : (atM - 0.45).clamp(0.0, math.max(0.0, w.lengthM - 0.9)),
      onAdd: (type, width, height, offset, sill) {
        final opening = _openingFromSheet(w.lengthM, type, width, height, offset, sill);
        onChanged(withWallOpenings(plan, wall, [...w.openings, opening]));
        Navigator.of(sheet).pop();
      },
    ),
  );
}

/// The opening the door/window sheet describes, on a wall [wallLengthM] long.
RoomOpening _openingFromSheet(
    double wallLengthM, OpeningType type, double width, double height, double offset, double sill) {
  final window = type == OpeningType.dual;
  return RoomOpening(
    type: window ? 'window' : 'door',
    width: width,
    height: height,
    position: leftEdgeToCentreFraction(offsetM: offset, wallLengthM: wallLengthM, widthM: width),
    sillHeight: window ? sill : 0,
  );
}

/// [plan] with wall [wall]'s openings replaced by [openings]; everything else as is.
RoomPlan withWallOpenings(RoomPlan plan, int wall, List<RoomOpening> openings) => RoomPlan(
      corners: plan.corners,
      walls: List.unmodifiable([
        for (var i = 0; i < plan.walls.length; i++)
          i == wall
              ? RoomWall(plan.walls[i].a, plan.walls[i].b, plan.walls[i].lengthM,
                  openings: List.unmodifiable(openings))
              : plan.walls[i],
      ]),
      ceilingHeightM: plan.ceilingHeightM,
      source: plan.source,
      name: plan.name,
      roomType: plan.roomType,
      floorPolygon: plan.floorPolygon,
    );

/// [edited] from the door/window sheet, keeping [was]'s door kind, hinge and
/// swing (from the Android scanner) while it stays a door: the sheet edits
/// sizes and position only.
RoomOpening keepDoorDetails(RoomOpening was, RoomOpening edited) =>
    edited.type == 'window' || was.type == 'window'
        ? edited
        : RoomOpening(
            type: edited.type,
            width: edited.width,
            height: edited.height,
            position: edited.position,
            sillHeight: edited.sillHeight,
            doorKind: was.doorKind,
            hinge: was.hinge,
            swing: was.swing,
          );

/// Scan review: the plan's doors and windows, each editable or removable in
/// the door/window sheet, plus "+ Qo'shish" for ones the scan missed. Changes
/// come back through [onChanged] as a new plan; nothing is saved here.
///
/// [screens] are the TV-shaped windows the page took out of the plan
/// ([setAsideScreens]): shown greyed and struck through, each with «Bu deraza»
/// ([onKeepScreen]) to put a real window back.
class ScanOpeningsEditor extends StatelessWidget {
  const ScanOpeningsEditor({
    required this.plan,
    required this.onChanged,
    this.screens = const [],
    this.onKeepScreen,
    super.key,
  });

  final RoomPlan plan;
  final ValueChanged<RoomPlan> onChanged;
  final List<SetAsideScreen> screens;
  final ValueChanged<SetAsideScreen>? onKeepScreen;

  static bool _isWindow(RoomOpening o) => o.type == 'window';

  Future<void> _edit(BuildContext context, int wall, int index) {
    final w = plan.walls[wall];
    final o = w.openings[index];
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => DoorWindowModal(
        initial: DoorWindowInitial(
          type: _isWindow(o) ? OpeningType.dual : OpeningType.single,
          width: o.width,
          height: o.height,
          offset: centreFractionToLeftEdgeM(position: o.position, wallLengthM: w.lengthM, widthM: o.width),
          sill: o.sillHeight,
        ),
        showSill: true,
        maxOffset: w.lengthM,
        onAdd: (type, width, height, offset, sill) {
          final list = List.of(w.openings)..[index] = keepDoorDetails(o, _openingFromSheet(w.lengthM, type, width, height, offset, sill));
          onChanged(withWallOpenings(plan, wall, list));
          Navigator.of(sheet).pop();
        },
        onDelete: () {
          onChanged(withWallOpenings(plan, wall, List.of(w.openings)..removeAt(index)));
          Navigator.of(sheet).pop();
        },
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final wall = await showModalBottomSheet<int>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(DesignTokens.spacingMd),
              child: Text(l10n.scanReviewPickWall, style: DesignTokens.subtitle2),
            ),
            for (var i = 0; i < plan.walls.length; i++)
              ListTile(
                title: Text(l10n.scanReviewWall(i + 1)),
                trailing: Text('${plan.walls[i].lengthM.toStringAsFixed(2)} m'),
                onTap: () => Navigator.of(sheet).pop(i),
              ),
          ],
        ),
      ),
    );
    if (wall == null || !context.mounted) return;
    await addScanOpening(context, plan, wall, onChanged);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = <Widget>[
      for (var i = 0; i < plan.walls.length; i++)
        for (var k = 0; k < plan.walls[i].openings.length; k++)
          _row(context, l10n, i, k, plan.walls[i].openings[k]),
      for (var k = 0; k < screens.length; k++) _screenRow(l10n, k, screens[k]),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.scanReviewOpeningsTitle, style: DesignTokens.subtitle2)),
            TextButton(onPressed: () => _add(context), child: Text(l10n.scanReviewOpeningAdd)),
          ],
        ),
        if (screens.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: DesignTokens.spacingXs),
            child: Text(l10n.scanReviewScreensNote(screens.length),
                style: DesignTokens.caption.copyWith(color: DesignTokens.textGray)),
          ),
        if (rows.isEmpty)
          Text(l10n.scanReviewOpeningsEmpty, style: DesignTokens.body2.copyWith(color: DesignTokens.textGray))
        else
          ...rows,
      ],
    );
  }

  Widget _row(BuildContext context, AppLocalizations l10n, int wall, int index, RoomOpening o) {
    final window = _isWindow(o);
    final type = window ? l10n.openingTypeWindow : l10n.openingTypeDoor;
    return ListTile(
      key: Key('scan-opening-$wall-$index'),
      dense: true,
      visualDensity: VisualDensity.compact,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        window ? Icons.window_outlined : Icons.door_front_door_outlined,
        // Same colours as the plan preview: door green, window blue.
        color: window ? DesignTokens.primaryBlue : DesignTokens.success,
      ),
      title: Text(l10n.scanReviewWall(wall + 1), style: DesignTokens.body2),
      subtitle: Text('$type · ${o.width.toStringAsFixed(2)} × ${o.height.toStringAsFixed(2)} m',
          style: DesignTokens.caption.copyWith(color: DesignTokens.textGray)),
      trailing: const Icon(Icons.edit_outlined, size: 18, color: DesignTokens.textGray),
      onTap: () => _edit(context, wall, index),
    );
  }

  /// A window left out as a TV: greyed, struck through, «Bu deraza» keeps it.
  Widget _screenRow(AppLocalizations l10n, int k, SetAsideScreen s) {
    final o = s.opening;
    const muted = DesignTokens.disabledGray;
    return ListTile(
      key: Key('scan-screen-$k'),
      dense: true,
      visualDensity: VisualDensity.compact,
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.tv_outlined, color: muted),
      title: Text(l10n.scanReviewWall(s.wall + 1), style: DesignTokens.body2.copyWith(color: muted)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.openingTypeWindow} · ${o.width.toStringAsFixed(2)} × ${o.height.toStringAsFixed(2)} m',
            style: DesignTokens.caption.copyWith(color: muted, decoration: TextDecoration.lineThrough),
          ),
          Text(l10n.scanReviewScreenSetAside, style: DesignTokens.caption.copyWith(color: DesignTokens.textGray)),
        ],
      ),
      trailing: onKeepScreen == null
          ? null
          : TextButton(
              onPressed: () => onKeepScreen!(s),
              child: Text(l10n.scanReviewKeepWindow),
            ),
    );
  }
}
