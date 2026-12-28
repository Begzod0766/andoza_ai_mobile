import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/seller_model.dart';

// Field order always follows room axes, even when the door form displays height second.
class ModelDimensions {
  ModelDimensions([double? width, double? depth, double? height])
    : _original = [
        for (final n in [width, depth, height]) n == null ? '' : formatModelCm(n),
      ] {
    reset();
  }
  List<String> _original;
  late List<String> values;
  bool locked = false;
  int yaw = 0;
  bool get hasValues => values.any((v) => v.isNotEmpty);
  bool get changed => values.indexed.any((e) => e.$2 != _original[e.$1]);
  ModelSize? get size => modelSize(values[0], values[1], values[2]);
  bool get hasBase => modelSize(_original[0], _original[1], _original[2]) != null;

  void reset() {
    locked = false;
    values = List.of(_original);
  }

  static void _swap(List<String> v) {
    final first = v[0];
    v[0] = v[1];
    v[1] = first;
  }

  void turn(int angle) {
    if (yaw % 180 != angle % 180) {
      _swap(values);
      _swap(_original);
    }
    yaw = angle;
  }

  void measured(ModelSize result) {
    if (hasBase) return;
    final manual = changed;
    _original = [result.width, result.depth, result.height].map(formatModelCm).toList();
    if (yaw % 180 != 0) _swap(_original);
    // A delayed WebView callback must not replace a seller's input.
    if (!manual) reset();
  }

  void change(int axis, String text) {
    values[axis] = text;
    final n = parseModelCm(text, height: axis == 2);
    if (!locked || !hasBase || n == null) return;
    for (var i = 0; i < 3; i++) {
      if (i == axis) continue;
      // Use integer hundredths, not the previously rounded field values.
      int units(String v) => (double.parse(v) * 100).round();
      final hundredths = (units(_original[i]) * (n * 100).round() / units(_original[axis])).round();
      values[i] = formatModelCm(hundredths / 100);
    }
  }
}

class ModelDimensionFields extends StatefulWidget {
  const ModelDimensionFields({super.key, required this.draft, required this.door, this.enabled = true, this.onChanged});
  final ModelDimensions draft;
  final bool door, enabled;
  final VoidCallback? onChanged;
  @override
  State<ModelDimensionFields> createState() => _ModelDimensionFieldsState();
}

class _ModelDimensionFieldsState extends State<ModelDimensionFields> {
  late final fields = [for (final s in widget.draft.values) TextEditingController(text: s)];

  void sync() {
    for (final (i, controller) in fields.indexed) {
      final text = widget.draft.values[i];
      if (controller.text != text) controller.text = text;
    }
  }

  @override
  void didUpdateWidget(ModelDimensionFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    sync();
  }

  @override
  void dispose() {
    for (final c in fields) {
      c.dispose();
    }
    super.dispose();
  }

  void update(VoidCallback change) {
    setState(() {
      change();
      sync();
    });
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final labels = [l.doorModelWidth, widget.door ? l.doorModelDepth : l.modelDepth, l.doorModelHeight];
    final draft = widget.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final i in widget.door ? [0, 2, 1] : [0, 1, 2])
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextFormField(
              key: ValueKey('modelAxis$i'),
              controller: fields[i],
              enabled: widget.enabled,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: labels[i], errorMaxLines: 5),
              onChanged: (v) => update(() => draft.change(i, v)),
              validator: (v) => !draft.changed || parseModelCm(v ?? '', height: i == 2) != null
                  ? null
                  : widget.door
                  ? l.doorModelSizeError
                  : l.modelSizeError,
            ),
          ),
        if (draft.hasBase) ...[
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l.modelKeepRatio),
            value: draft.locked,
            onChanged: widget.enabled ? (v) => update(() => draft.locked = v ?? false) : null,
          ),
          TextButton.icon(
            onPressed: widget.enabled && (draft.changed || draft.locked) ? () => update(draft.reset) : null,
            icon: const Icon(Icons.restore),
            label: Text(l.modelResetSize),
          ),
        ],
      ],
    );
  }
}
