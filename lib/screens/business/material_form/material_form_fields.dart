import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../config/design_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/common/app_image.dart';
import '../business_labels.dart';
import 'material_form_state.dart';

/// «#RRGGBB» as a colour.
Color hexToColor(String hex) => Color(int.parse('FF${hex.substring(1)}', radix: 16));

/// The wrapper's own key, from its text field's: a field keeps its focus and cursor when another one
/// appears above it in the list.
Key _fieldSlot(Key fieldKey) => ValueKey(fieldKey);

/// The heading over a group of chips or fields.
class FormLabel extends StatelessWidget {
  const FormLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: DesignTokens.spacingMd, bottom: DesignTokens.spacingXs),
        child: Text(text, style: DesignTokens.body1.copyWith(fontWeight: FontWeight.w600)),
      );
}

/// A grey line under a field; [style] replaces the small caption.
class FormHint extends StatelessWidget {
  const FormHint(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: DesignTokens.spacingXs),
        child: Text(text, style: (style ?? DesignTokens.caption).copyWith(color: DesignTokens.textGray)),
      );
}

/// What is wrong with a group of chips; nothing for null.
class FormErrorLine extends StatelessWidget {
  const FormErrorLine(this.text, {super.key});

  final String? text;

  @override
  Widget build(BuildContext context) => text == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: DesignTokens.spacingXs),
          child: Text(text!, style: DesignTokens.body2.copyWith(color: DesignTokens.errorText)),
        );
}

/// An info box.
class FormNote extends StatelessWidget {
  const FormNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DesignTokens.spacingSm),
      decoration: BoxDecoration(
        color: DesignTokens.primaryTint,
        borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: DesignTokens.primaryBlue),
          const SizedBox(width: DesignTokens.spacingSm),
          Expanded(child: Text(text, style: DesignTokens.body2)),
        ],
      ),
    );
  }
}

/// The product's name, required.
class FormNameField extends StatelessWidget {
  FormNameField({required this.form, required this.fieldKey}) : super(key: _fieldSlot(fieldKey));

  final MaterialFormState form;
  final Key fieldKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TextField(
      key: fieldKey,
      controller: form.nameField,
      enabled: !form.busy,
      maxLength: 120,
      decoration: InputDecoration(labelText: l10n.shopProductName, errorText: form.nameError(l10n)),
    );
  }
}

/// The product's brand, optional.
class FormBrandField extends StatelessWidget {
  FormBrandField({required this.form, required this.fieldKey}) : super(key: _fieldSlot(fieldKey));

  final MaterialFormState form;
  final Key fieldKey;

  @override
  Widget build(BuildContext context) => TextField(
        key: fieldKey,
        controller: form.brandField,
        enabled: !form.busy,
        maxLength: 80,
        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.paintBrand),
      );
}

/// The price; [label] says what it buys (a piece, a metre, a can).
class FormPriceField extends StatelessWidget {
  FormPriceField({required this.form, required this.fieldKey, required this.label})
      : super(key: _fieldSlot(fieldKey));

  final MaterialFormState form;
  final Key fieldKey;
  final String label;

  @override
  Widget build(BuildContext context) => TextField(
        key: fieldKey,
        controller: form.priceField,
        enabled: !form.busy,
        keyboardType: TextInputType.number,
        inputFormatters: priceInputFormatters,
        decoration: InputDecoration(labelText: label, errorText: form.priceError(AppLocalizations.of(context)!)),
      );
}

/// One choice out of [options]; a null [onPick] turns the chips off.
class FormChips<T> extends StatelessWidget {
  const FormChips({
    super.key,
    required this.options,
    required this.value,
    required this.onPick,
    this.keyOf,
    this.runSpacing = DesignTokens.spacingSm,
  });

  final List<(T, String)> options;
  final T? value;
  final ValueChanged<T>? onPick;

  /// Each chip's key, or null for none.
  final String Function(T)? keyOf;
  final double runSpacing;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: DesignTokens.spacingSm,
        runSpacing: runSpacing,
        children: [
          for (final (v, text) in options)
            ChoiceChip(
              key: keyOf == null ? null : ValueKey(keyOf!(v)),
              label: Text(text),
              selected: value == v,
              onSelected: onPick == null ? null : (_) => onPick!(v),
            ),
        ],
      );
}

/// Preset colours as chips: a dot and the colour's name.
class ColorNameChips extends StatelessWidget {
  const ColorNameChips({
    super.key,
    required this.presets,
    required this.keyPrefix,
    required this.value,
    required this.onPick,
  });

  /// (#RRGGBB, name).
  final List<(String, String)> presets;
  final String keyPrefix;
  final String? value;
  final ValueChanged<String>? onPick;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: DesignTokens.spacingSm,
        runSpacing: DesignTokens.spacingXs,
        children: [
          for (final (hex, name) in presets)
            ChoiceChip(
              key: ValueKey('$keyPrefix$hex'),
              avatar: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: hexToColor(hex),
                  shape: BoxShape.circle,
                  border: Border.all(color: DesignTokens.borderGray),
                ),
              ),
              label: Text(name),
              selected: value == hex,
              onSelected: onPick == null ? null : (_) => onPick!(hex),
            ),
        ],
      );
}

/// Preset colours as squares.
class ColorSwatches extends StatelessWidget {
  const ColorSwatches({
    super.key,
    required this.presets,
    required this.keyPrefix,
    required this.value,
    required this.onPick,
    this.size = 36,
  });

  final List<String> presets;
  final String keyPrefix;
  final String? value;
  final ValueChanged<String>? onPick;
  final double size;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: DesignTokens.spacingSm,
        runSpacing: DesignTokens.spacingSm,
        children: [
          for (final hex in presets)
            Semantics(
              button: true,
              selected: value == hex,
              label: hex,
              child: GestureDetector(
                key: ValueKey('$keyPrefix$hex'),
                onTap: onPick == null ? null : () => onPick!(hex),
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: hexToColor(hex),
                    borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                    border: Border.all(
                      color: value == hex ? DesignTokens.primaryBlue : DesignTokens.borderGray,
                      width: value == hex ? 3 : 1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
}

/// Any other colour, typed as #RRGGBB.
class HexField extends StatelessWidget {
  HexField({
    required this.fieldKey,
    required this.controller,
    required this.enabled,
    required this.errorText,
    this.prefixIcon,
  }) : super(key: _fieldSlot(fieldKey));

  final Key fieldKey;
  final TextEditingController controller;
  final bool enabled;
  final String? errorText;
  final Widget? prefixIcon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TextField(
      key: fieldKey,
      controller: controller,
      enabled: enabled,
      inputFormatters: [LengthLimitingTextInputFormatter(7)],
      decoration: InputDecoration(
        labelText: l10n.paintColorHex,
        helperText: l10n.paintHexHint,
        errorText: errorText,
        prefixIcon: prefixIcon,
      ),
    );
  }
}

/// The product's photo: the one just picked, else the saved one, else [placeholder].
class MaterialPreview extends StatelessWidget {
  const MaterialPreview({
    super.key,
    required this.bytes,
    required this.url,
    required this.placeholder,
    Widget? broken,
    this.fit = BoxFit.contain,
  }) : broken = broken ?? placeholder;

  /// With no photo: [icon] on the product's colour, or on white.
  MaterialPreview.icon({
    super.key,
    required this.bytes,
    required this.url,
    required IconData icon,
    String? colorHex,
  })  : fit = BoxFit.contain,
        broken = Center(child: Icon(icon, size: 56, color: DesignTokens.textMuted)),
        placeholder = ColoredBox(
          color: colorHex == null ? DesignTokens.white : hexToColor(colorHex),
          child: Center(child: Icon(icon, size: 56, color: DesignTokens.textMuted)),
        );

  final List<int>? bytes;
  final String? url;
  final Widget placeholder;

  /// Shown when the saved photo does not load.
  final Widget broken;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (bytes != null) return Image.memory(Uint8List.fromList(bytes!), fit: fit);
    if (url == null) return placeholder;
    return AppImage(
      url: url!,
      width: double.infinity,
      height: double.infinity,
      fit: fit,
      placeholder: const ColoredBox(color: DesignTokens.backgroundLight),
      errorWidget: broken,
    );
  }
}
