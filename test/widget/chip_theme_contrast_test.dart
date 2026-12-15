import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/config/design_tokens.dart';

/// WCAG relative luminance and contrast ratio.
double _lum(Color c) {
  double ch(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _contrast(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// The colour a chip's plain `Text` label is painted in (its DefaultTextStyle).
Color _labelColor(WidgetTester t, String text) =>
    DefaultTextStyle.of(t.element(find.text(text))).style.color!;

void main() {
  testWidgets('chip labels read at 4.5:1 or better, selected and not', (t) async {
    final theme = AndozaTheme.lightTheme();
    await t.pumpWidget(MaterialApp(
      theme: theme,
      home: Scaffold(
        body: Wrap(children: [
          ChoiceChip(label: const Text('Oq'), selected: true, onSelected: (_) {}),
          ChoiceChip(label: const Text('Qora'), selected: false, onSelected: (_) {}),
        ]),
      ),
    ));
    final chips = theme.chipTheme;
    final selected = _labelColor(t, 'Oq');
    final idle = _labelColor(t, 'Qora');
    expect(_contrast(selected, chips.selectedColor!), greaterThanOrEqualTo(4.5),
        reason: 'selected label $selected on ${chips.selectedColor}');
    expect(_contrast(idle, chips.backgroundColor!), greaterThanOrEqualTo(4.5),
        reason: 'label $idle on ${chips.backgroundColor}');
    expect(chips.checkmarkColor, isNotNull);
    expect(_contrast(chips.checkmarkColor!, chips.selectedColor!), greaterThanOrEqualTo(4.5));
  });

  testWidgets('a selected chip stays readable while the form is busy (disabled)', (t) async {
    final theme = AndozaTheme.lightTheme();
    await t.pumpWidget(MaterialApp(
      theme: theme,
      home: const Scaffold(body: ChoiceChip(label: Text('Parket'), selected: true, onSelected: null)),
    ));
    final c = _labelColor(t, 'Parket');
    expect(_contrast(c, theme.chipTheme.selectedColor!), greaterThanOrEqualTo(4.5), reason: '$c');
  });

  test('field errors and helpers may take two lines, not cut with «…»', () {
    final d = AndozaTheme.lightTheme().inputDecorationTheme;
    expect(d.errorMaxLines, 2);
    expect(d.helperMaxLines, 2);
  });
}
