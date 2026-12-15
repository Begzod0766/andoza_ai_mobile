import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/config/design_tokens.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/seller_material.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_building_material_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_ceiling_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_electrical_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_plumbing_screen.dart';
import 'package:tamir_uy_mobile_flutter/widgets/common/form_title.dart';

/// Every seller form's kind name, in one language.
List<String> _kindNames(AppLocalizations l) => [
      for (final c in SellerMaterialCategory.values) ...{
        ceilingKindTitle(l, c),
        electricalKindTitle(l, c),
        buildingKindTitle(l, c),
        plumbingKindTitle(l, c),
      },
    ];

void main() {
  // Real Inter glyphs, not the test font's full-width squares, so the widths
  // are what a phone measures.
  setUpAll(() async {
    final loader = FontLoader(DesignTokens.fontFamily);
    for (final w in [400, 600, 700]) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter-$w.ttf').readAsBytesSync())));
    }
    await loader.load();
  });

  for (final lang in ['uz', 'ru', 'en']) {
    testWidgets('every seller form title fits a 375 pt app bar ($lang)', (t) async {
      await t.binding.setSurfaceSize(const Size(375, 812));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final l = lookupAppLocalizations(Locale(lang));
      final titles = {
        for (final k in _kindNames(l)) ...[l.ceilingAddTitle(k), l.ceilingEditTitle(k)],
      };
      for (final title in titles) {
        await t.pumpWidget(MaterialApp(
          theme: AndozaTheme.lightTheme(),
          home: Scaffold(appBar: AppBar(leading: const BackButton(), title: FormTitle(title))),
        ));
        final paragraph = t.renderObject<RenderParagraph>(
            find.descendant(of: find.byType(FormTitle), matching: find.byType(RichText)));
        expect(paragraph.didExceedMaxLines, isFalse, reason: title);
        expect(t.takeException(), isNull, reason: title);
      }
    });
  }

  testWidgets('a short title keeps the big heading on one line', (t) async {
    await t.pumpWidget(MaterialApp(
      home: Scaffold(appBar: AppBar(title: const FormTitle("Kafel qo'shish"))),
    ));
    final text = t.widget<Text>(find.descendant(of: find.byType(FormTitle), matching: find.byType(Text)));
    expect(text.style!.fontSize, DesignTokens.heading3.fontSize);
  });
}
