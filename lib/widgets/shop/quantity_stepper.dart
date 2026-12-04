import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/currency.dart';

/// `[−]  12 rulon  [+]` for the shop: buttons big enough for a thumb (48 pt on
/// the product page, 44 pt in the cart — the platform minimum), and a number
/// you can tap to type, so 120 m² is not 119 taps on "+". The value stays in
/// [min]…[max]; typing with a comma ("24,5") works too.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.value,
    required this.unitLabel,
    required this.onChanged,
    this.min = 1,
    this.max = 9999,
    this.buttonSize = 48,
    this.textStyle,
    super.key,
  });

  final double value;
  final String unitLabel;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final double buttonSize;
  final TextStyle? textStyle;

  double _clamp(double v) => v.clamp(min, max).toDouble();

  void _set(double v) {
    final next = _clamp(v);
    if (next != value) onChanged(next);
  }

  Future<void> _type(BuildContext context) async {
    final typed = await showDialog<double>(
      context: context,
      builder: (_) => _QuantityDialog(initial: value),
    );
    if (typed != null) _set(typed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = textStyle ?? DesignTokens.subtitle1.copyWith(fontSize: 20);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          key: const ValueKey('qty-minus'),
          icon: Icons.remove,
          label: l10n.a11yQuantityDecrease,
          size: buttonSize,
          onTap: value > min ? () => _set(value - 1) : null,
        ),
        Semantics(
          button: true,
          hint: l10n.shopQuantityEditHint,
          child: InkWell(
            onTap: () => _type(context),
            borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
            child: Container(
              constraints: BoxConstraints(minWidth: buttonSize * 1.8, minHeight: buttonSize),
              margin: const EdgeInsets.symmetric(horizontal: DesignTokens.spacingXs),
              padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacingSm),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: DesignTokens.white,
                borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                border: Border.all(color: DesignTokens.borderGray),
              ),
              child: Text('${formatQuantity(value)} $unitLabel', style: style),
            ),
          ),
        ),
        _StepButton(
          key: const ValueKey('qty-plus'),
          icon: Icons.add,
          label: l10n.a11yQuantityIncrease,
          size: buttonSize,
          onTap: value < max ? () => _set(value + 1) : null,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.size,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Material(
          color: DesignTokens.borderGrayAlt,
          borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
            child: Icon(
              icon,
              size: 24,
              color: enabled ? DesignTokens.textDark : DesignTokens.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuantityDialog extends StatefulWidget {
  const _QuantityDialog({required this.initial});

  final double initial;

  @override
  State<_QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<_QuantityDialog> {
  late final _controller = TextEditingController(text: formatQuantity(widget.initial))
    ..selection = TextSelection(baseOffset: 0, extentOffset: formatQuantity(widget.initial).length);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() {
    final parsed = double.tryParse(_controller.text.trim().replaceAll(',', '.'));
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.shopQuantityEnterTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _done(),
        style: DesignTokens.heading3,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _done, child: Text(l10n.actionDone)),
      ],
    );
  }
}
