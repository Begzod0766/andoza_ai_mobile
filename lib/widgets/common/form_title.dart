import 'package:flutter/material.dart';

import '../../config/design_tokens.dart';

/// An app bar title for a form whose name can be long («Skinali (shisha
/// fartuk) qo'shish», «Добавить: Гидроизоляционная мастика»): the big
/// heading when it fits on one line, else a smaller heading on up to two
/// lines, so the whole name is read instead of being cut with «…».
class FormTitle extends StatelessWidget {
  const FormTitle(this.text, {super.key});

  final String text;

  static const _compactSize = 17.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final big = DesignTokens.heading3;
      final painter = TextPainter(
        text: TextSpan(text: text, style: big),
        maxLines: 1,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: constraints.maxWidth);
      final fits = !painter.didExceedMaxLines;
      painter.dispose();
      return Text(
        text,
        maxLines: fits ? 1 : 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: fits ? big : big.copyWith(fontSize: _compactSize, height: 1.2),
      );
    });
  }
}
