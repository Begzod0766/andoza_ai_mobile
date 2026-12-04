import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../features/new_project/rect_room_flow.dart';
import '../../l10n/app_localizations.dart';
import '../../models/room_plan.dart';
import '../../providers/room_persistence_provider.dart';
import '../../utils/room_type_size.dart';
import '../../widgets/room/isometric_room_view.dart';
import '../../widgets/room/room_type_picker.dart';
import '../studio/studio_webview_screen.dart';
import 'room_wizard_screen.dart';

/// «Xonamni o'zim chizaman»: the room's type, width, length and ceiling height
/// on one screen (testers, 2026-12-04: the wizard spread them over five
/// steps), a live box with its floor area, and the estimate one tap away.
/// Doors and windows are optional and open the wizard's wall steps with these
/// sizes; a room that is not a rectangle goes to the drawing.
class QuickRoomScreen extends ConsumerStatefulWidget {
  const QuickRoomScreen({this.initialType, this.initialHeight, super.key});

  /// A template's room type: the form opens at its usual size.
  final String? initialType;
  final double? initialHeight;

  static const widthKey = Key('quickRoomWidth');
  static const lengthKey = Key('quickRoomLength');
  static const heightKey = Key('quickRoomHeight');
  static const widthPlusKey = Key('quickRoomWidthPlus');
  static const projectNameKey = Key('quickRoomProjectName');

  @override
  ConsumerState<QuickRoomScreen> createState() => _QuickRoomScreenState();
}

class _QuickRoomScreenState extends ConsumerState<QuickRoomScreen> {
  // The wizard's limits: its wall slider runs 1–10 m, its ceiling 2–5 m.
  static const _sideMin = 1.0;
  static const _sideMax = 10.0;
  static const _heightMin = 2.0;
  static const _heightMax = 5.0;
  static const _heightPresets = [2.5, 2.7, 2.8, 3.0];
  static const _step = 0.1;

  String? _roomType;
  late double _width; // walls B/D
  late double _length; // walls A/C
  late double _height;
  bool _widthOk = true;
  bool _lengthOk = true;
  bool _heightOk = true;
  bool _saving = false;

  final _widthCtrl = TextEditingController();
  final _lengthCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _projectNameCtrl = TextEditingController();

  /// This room starts a project of its own, so its name is asked here
  /// (room-types QA 2026-12-03, K10: it was always «Mening uyim N»).
  late final bool _asksProjectName =
      ref.read(roomPersistenceProvider.notifier).newProjectPending;

  @override
  void initState() {
    super.initState();
    _roomType = widget.initialType;
    final size = kRoomTypeSizeM[_roomType] ?? kNoTypeSizeM;
    _width = size.width;
    _length = size.length;
    _height = widget.initialHeight ?? 2.7;
    _widthCtrl.text = _fmt(_width);
    _lengthCtrl.text = _fmt(_length);
    _heightCtrl.text = _fmt(_height);
  }

  @override
  void dispose() {
    _widthCtrl.dispose();
    _lengthCtrl.dispose();
    _heightCtrl.dispose();
    _projectNameCtrl.dispose();
    super.dispose();
  }

  static String _fmt(double v) => v.toStringAsFixed(1);

  static double? _parse(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));

  bool get _valid => _widthOk && _lengthOk && _heightOk;

  String get _roomName =>
      wizardRoomName(AppLocalizations.of(context)!, _roomType);

  RoomPlan get _plan => RoomPlan.rectangle(
        width: _width,
        length: _length,
        ceilingHeightM: _height,
        source: RoomSource.wizard,
        name: _roomName,
        roomType: _roomType,
      );

  void _typedSide(String raw, {required bool width}) {
    final v = _parse(raw);
    final ok = v != null && v >= _sideMin && v <= _sideMax;
    setState(() {
      if (width) {
        _widthOk = ok;
        if (ok) _width = v;
      } else {
        _lengthOk = ok;
        if (ok) _length = v;
      }
    });
  }

  void _typedHeight(String raw) {
    final v = _parse(raw);
    final ok = v != null && v >= _heightMin && v <= _heightMax;
    setState(() {
      _heightOk = ok;
      if (ok) _height = v;
    });
  }

  void _nudge({required bool width, required double by}) {
    final current = width ? _width : _length;
    final next = ((current + by) * 10).round() / 10;
    final v = next.clamp(_sideMin, _sideMax).toDouble();
    setState(() {
      if (width) {
        _width = v;
        _widthOk = true;
        _widthCtrl.text = _fmt(v);
      } else {
        _length = v;
        _lengthOk = true;
        _lengthCtrl.text = _fmt(v);
      }
    });
  }

  void _pickHeight(double h) {
    setState(() {
      _height = h;
      _heightOk = true;
      _heightCtrl.text = _fmt(h);
    });
  }

  /// Like the wizard: an untouched room takes the new type's usual size;
  /// sizes the user has set stay.
  void _setRoomType(String? type) {
    final size = sizeForRoomType(
      length: _length,
      width: _width,
      hasOpenings: false,
      prev: _roomType,
      next: type,
    );
    setState(() {
      _roomType = type;
      if (size != null) {
        _length = size.length;
        _width = size.width;
        _widthOk = _lengthOk = true;
        _widthCtrl.text = _fmt(_width);
        _lengthCtrl.text = _fmt(_length);
      }
    });
  }

  void _viewSmeta() {
    setUpRectRoom(ref, _plan, name: _roomName);
    context.go('/estimation/e1');
  }

  Future<void> _startDesign() async {
    setUpRectRoom(ref, _plan, name: _roomName);
    setState(() => _saving = true);
    final roomId = await persistActiveRoom(ref);
    if (!mounted) return;
    setState(() => _saving = false);
    if (roomId != null) {
      context.go(
        studioRoomPath(roomId, phase: newRoomStudioPhase(_roomType)),
      );
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(l10n.roomSaveFailed),
      duration: const Duration(seconds: 8),
      action: SnackBarAction(label: l10n.actionRetry, onPressed: _startDesign),
    ));
  }

  void _openWalls() => context.push(
        '/wizard',
        extra: WizardSeed(
          width: _width,
          length: _length,
          height: _height,
          roomType: _roomType,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plan = _plan;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final sideError = l10n.quickRoomOutOfRange(
      _sideMin.toStringAsFixed(0),
      _sideMax.toStringAsFixed(0),
    );
    final heightError = l10n.quickRoomOutOfRange(
      _heightMin.toStringAsFixed(0),
      _heightMax.toStringAsFixed(0),
    );

    return Scaffold(
      backgroundColor: DesignTokens.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: DesignTokens.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: DesignTokens.textDark),
          tooltip: l10n.actionBack,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(l10n.quickRoomTitle, style: DesignTokens.heading3),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(
                DesignTokens.screenPaddingHorizontal,
              ),
              children: [
                if (_asksProjectName) ...[
                  TextField(
                    key: QuickRoomScreen.projectNameKey,
                    controller: _projectNameCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.quickRoomProjectName,
                      hintText: l10n.projectDefaultName,
                      isDense: true,
                    ),
                    onChanged: (v) => ref
                        .read(roomPersistenceProvider.notifier)
                        .setNewProjectName(v),
                  ),
                  const SizedBox(height: DesignTokens.spacingLg),
                ],
                Text(l10n.quickRoomType, style: DesignTokens.subtitle2),
                const SizedBox(height: DesignTokens.spacingSm),
                RoomTypePicker(value: _roomType, onChanged: _setRoomType),
                const SizedBox(height: DesignTokens.spacingLg),
                _SideField(
                  label: l10n.quickRoomWidth,
                  fieldKey: QuickRoomScreen.widthKey,
                  plusKey: QuickRoomScreen.widthPlusKey,
                  controller: _widthCtrl,
                  error: _widthOk ? null : sideError,
                  onChanged: (v) => _typedSide(v, width: true),
                  onMinus: () => _nudge(width: true, by: -_step),
                  onPlus: () => _nudge(width: true, by: _step),
                ),
                const SizedBox(height: DesignTokens.spacingMd),
                _SideField(
                  label: l10n.quickRoomLength,
                  fieldKey: QuickRoomScreen.lengthKey,
                  controller: _lengthCtrl,
                  error: _lengthOk ? null : sideError,
                  onChanged: (v) => _typedSide(v, width: false),
                  onMinus: () => _nudge(width: false, by: -_step),
                  onPlus: () => _nudge(width: false, by: _step),
                ),
                const SizedBox(height: DesignTokens.spacingMd),
                Text(l10n.quickRoomHeight, style: DesignTokens.subtitle2),
                const SizedBox(height: DesignTokens.spacingSm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: DesignTokens.spacingXs,
                        runSpacing: DesignTokens.spacingXs,
                        children: [
                          for (final h in _heightPresets)
                            ChoiceChip(
                              label: Text(_fmt(h)),
                              selected: _heightOk && (_height - h).abs() < 1e-3,
                              onSelected: (_) => _pickHeight(h),
                              selectedColor: DesignTokens.primaryBlue,
                              labelStyle: TextStyle(
                                color: _heightOk && (_height - h).abs() < 1e-3
                                    ? DesignTokens.white
                                    : DesignTokens.textDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spacingSm),
                    SizedBox(
                      width: 84,
                      child: _NumberField(
                        fieldKey: QuickRoomScreen.heightKey,
                        controller: _heightCtrl,
                        onChanged: _typedHeight,
                      ),
                    ),
                  ],
                ),
                if (!_heightOk)
                  Padding(
                    padding: const EdgeInsets.only(top: DesignTokens.spacingXs),
                    child: Text(
                      heightError,
                      style: DesignTokens.caption.copyWith(
                        color: DesignTokens.errorText,
                      ),
                    ),
                  ),
                if (!keyboardOpen) ...[
                  const SizedBox(height: DesignTokens.spacingMd),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 150,
                          child: ExcludeSemantics(
                            child: IsometricRoomView.polygon(
                              floorCornersM: [
                                for (final c in plan.corners) Offset(c.x, c.y),
                              ],
                              heightM: _height,
                              showEdgeLengths: true,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: DesignTokens.spacingMd),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${plan.areaM2.toStringAsFixed(1)} m²',
                            style: DesignTokens.heading2.copyWith(
                              color: DesignTokens.primaryBlue,
                            ),
                          ),
                          Text(
                            l10n.quickRoomFloorArea,
                            style: DesignTokens.caption.copyWith(
                              color: DesignTokens.textGray,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: DesignTokens.spacingSm),
                _LinkTile(
                  icon: Icons.add,
                  title: l10n.quickRoomOpenings,
                  subtitle: l10n.quickRoomOpeningsHint,
                  onTap: _valid ? _openWalls : null,
                ),
                _LinkTile(
                  icon: Icons.gesture,
                  title: l10n.quickRoomDrawShape,
                  onTap: () => context.push('/setup/draw'),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                DesignTokens.screenPaddingHorizontal,
                DesignTokens.spacingSm,
                DesignTokens.screenPaddingHorizontal,
                DesignTokens.spacingMd,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: DesignTokens.buttonHeightLarge,
                    child: ElevatedButton(
                      onPressed: _valid && !_saving ? _viewSmeta : null,
                      child: Text(l10n.quickRoomViewSmeta),
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spacingSm),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _valid && !_saving ? _startDesign : null,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.view_in_ar_outlined),
                      label: Text(l10n.quickRoomStartDesign),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.fieldKey,
    required this.controller,
    required this.onChanged,
    this.error = false,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool error;

  @override
  Widget build(BuildContext context) => TextField(
        key: fieldKey,
        controller: controller,
        textAlign: TextAlign.center,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: DesignTokens.subtitle1,
        decoration: InputDecoration(
          isDense: true,
          border: const OutlineInputBorder(),
          enabledBorder: error
              ? const OutlineInputBorder(
                  borderSide: BorderSide(color: DesignTokens.errorRed),
                )
              : null,
        ),
        onChanged: onChanged,
      );
}

/// «Eni (m) [3.5] − +»: a typed value plus 10 cm steps.
class _SideField extends StatelessWidget {
  const _SideField({
    required this.label,
    required this.fieldKey,
    required this.controller,
    required this.onChanged,
    required this.onMinus,
    required this.onPlus,
    this.plusKey,
    this.error,
  });

  final String label;
  final Key fieldKey;
  final Key? plusKey;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: DesignTokens.subtitle2)),
            SizedBox(
              width: 84,
              child: _NumberField(
                fieldKey: fieldKey,
                controller: controller,
                onChanged: onChanged,
                error: error != null,
              ),
            ),
            IconButton(
              tooltip: '− 0.1',
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: onMinus,
            ),
            IconButton(
              key: plusKey,
              tooltip: '+ 0.1',
              icon: const Icon(Icons.add_circle_outline),
              onPressed: onPlus,
            ),
          ],
        ),
        if (error != null)
          Text(
            error!,
            style: DesignTokens.caption.copyWith(color: DesignTokens.errorText),
          ),
      ],
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: DesignTokens.primaryBlue),
        title: Text(
          title,
          style: DesignTokens.body2.copyWith(
            color: DesignTokens.primaryBlue,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                style: DesignTokens.caption.copyWith(
                  color: DesignTokens.textGray,
                ),
              ),
        trailing: const Icon(Icons.chevron_right, color: DesignTokens.textMuted),
        onTap: onTap,
      );
}
