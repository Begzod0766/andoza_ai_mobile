import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/models/seller_material.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/seller_material_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_opening_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_paint_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/material_form/material_form_fields.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/material_form/material_form_scaffold.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/material_form/material_form_state.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

/// What the seller product forms share (2026-12-27), tested once through a tiny form: the name,
/// price, brand and colour fields, the photo, the recheck dialog, the save flow and the page.

final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');

late AppLocalizations l10n;

class _Repo implements SellerMaterialRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Form extends ConsumerStatefulWidget {
  const _Form({
    required this.saves,
    this.material,
    this.pickImage = _pickJpg,
    this.needsPhoto = false,
    this.fail,
  });

  /// The photo of every save, in order (null: saved without one).
  final List<MaterialPhoto?> saves;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;
  final bool needsPhoto;

  /// What the server answers instead of saving, or null.
  final Object? Function()? fail;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> with MaterialFormState<_Form> {
  String? _chip;

  @override
  SellerMaterial? get editing => widget.material;
  @override
  FinishImagePicker get imagePicker => widget.pickImage;
  @override
  String get photoStem => 'stem';
  @override
  List<TextEditingController> get extraFields => const [];
  @override
  bool get formValid => hexError(l10n) == null;
  @override
  bool get reviewedChanged => _chip != editing?.finish;
  @override
  bool get hasExtraInput => _chip != null;
  @override
  bool get photoRequired => widget.needsPhoto;

  @override
  void initState() {
    super.initState();
    _chip = editing?.finish;
  }

  @override
  Future<void> save(SellerMaterialRepository repo, MaterialPhoto? photo) async {
    widget.saves.add(photo);
    final error = widget.fail?.call();
    if (error != null) throw error;
  }

  @override
  Widget build(BuildContext context) => MaterialFormScaffold(
        form: this,
        title: 'Forma',
        photoHint: const FormHint('rasm'),
        preview: (_) => MaterialPreview(bytes: photoBytes, url: editing?.imageUrl, placeholder: const SizedBox()),
        fields: () => [
          FormNameField(form: this, fieldKey: const ValueKey('name')),
          if (_chip == 'glossy') const FormHint('yaltiroq'),
          FormPriceField(form: this, fieldKey: const ValueKey('price'), label: 'narx'),
          FormChips<String>(
            options: const [('matte', 'Mat'), ('glossy', 'Glyanets')],
            value: _chip,
            onPick: busy ? null : (v) => setState(() => _chip = v),
          ),
          HexField(
            fieldKey: const ValueKey('hex'),
            controller: hexField,
            enabled: !busy,
            errorText: hexError(l10n),
          ),
          Text('rang: $colorValue'),
        ],
      );
}

Future<XFile?> _pickJpg(ImageSource _) async => XFile.fromData(_png, name: 'a.jpg', path: 'a.jpg');

SellerMaterial _saved({ModerationStatus status = ModerationStatus.approved, String finish = 'matte'}) => SellerMaterial(
      id: 'm1',
      category: SellerMaterialCategory.plitka,
      name: 'Kafel',
      priceUzs: 150000,
      status: status,
      finish: finish,
      createdAt: DateTime(2026, 12, 27),
    );

Future<void> _pump(WidgetTester t, Widget form, {double height = 1400}) async {
  await t.binding.setSurfaceSize(Size(400, height));
  addTearDown(() => t.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('home'))),
    GoRoute(path: '/form', builder: (_, _) => form),
  ]);
  await t.pumpWidget(ProviderScope(
    overrides: [sellerMaterialRepositoryProvider.overrideWithValue(_Repo())],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
    ),
  ));
  await t.pumpAndSettle();
  router.push('/form');
  await t.pumpAndSettle();
}

Finder _field(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> _save(WidgetTester t) => _tap(t, find.widgetWithText(FilledButton, l10n.shopProductSave));

Future<void> _fill(WidgetTester t, {String price = '150000'}) async {
  await t.enterText(_field('name'), 'Kafel');
  await t.enterText(_field('price'), price);
  await t.pumpAndSettle();
}

String _text(WidgetTester t, String key) => t.widget<TextField>(_field(key)).controller!.text;

void main() {
  setUpAll(() async => l10n = await AppLocalizations.delegate.load(const Locale('uz')));

  for (final (price, ok) in [('1 000', true), ('20 000 000', true), ('999', false), ('20 000 001', false)]) {
    testWidgets('price bounds, typed with spaces: $price', (t) async {
      final saves = <MaterialPhoto?>[];
      await _pump(t, _Form(saves: saves));
      await _fill(t, price: price);
      expect(_text(t, 'price'), price);
      await _save(t);
      expect(saves, hasLength(ok ? 1 : 0));
      expect(find.text(l10n.finishPriceInvalid), ok ? findsNothing : findsOneWidget);
    });
  }

  testWidgets('an empty submit asks for the name and the price, and sends nothing', (t) async {
    final saves = <MaterialPhoto?>[];
    await _pump(t, _Form(saves: saves));
    expect(find.text(l10n.addProductNeedName), findsNothing);
    await _save(t);
    expect(find.text(l10n.addProductNeedName), findsOneWidget);
    expect(find.text(l10n.finishNeedPrice), findsOneWidget);
    expect(saves, isEmpty);
  });

  testWidgets('colour code is normalised or refused', (t) async {
    final saves = <MaterialPhoto?>[];
    await _pump(t, _Form(saves: saves));
    await _fill(t);
    await t.enterText(_field('hex'), 'c9cdd2');
    await t.pumpAndSettle();
    expect(find.text('rang: #C9CDD2'), findsOneWidget);
    await t.enterText(_field('hex'), '12345G');
    await t.pumpAndSettle();
    expect(find.text('rang: null'), findsOneWidget);
    expect(find.text(l10n.paintHexInvalid), findsOneWidget);
    await _save(t);
    expect(saves, isEmpty);
  });

  testWidgets('a refused save keeps the form and can be sent again', (t) async {
    final saves = <MaterialPhoto?>[];
    const detail = "Tekshiruvda juda ko'p mahsulot";
    await _pump(
      t,
      _Form(
        saves: saves,
        fail: () => saves.length > 1
            ? null
            : ApiException(message: 'conflict', statusCode: 409, response: const {'detail': detail}),
      ),
    );
    await _fill(t);
    final price = _text(t, 'price');
    await _tap(t, find.text(l10n.addProductGallery));
    await _save(t);
    expect(find.text(detail), findsOneWidget);
    expect(_text(t, 'name'), 'Kafel');
    expect(_text(t, 'price'), price);
    await _save(t);
    expect(saves, hasLength(2));
    expect(saves.last?.bytes, _png);
    expect(find.text('home'), findsOneWidget);
    expect(find.text(l10n.finishSentForReview), findsOneWidget);
  });

  testWidgets('an unexplained failure says so in the app language', (t) async {
    await _pump(t, _Form(saves: [], fail: () => Exception('boom')));
    await _fill(t);
    await _save(t);
    expect(find.text(l10n.finishFailed), findsOneWidget);
  });

  testWidgets('cancelling the recheck sends nothing', (t) async {
    final saves = <MaterialPhoto?>[];
    await _pump(t, _Form(saves: saves, material: _saved()));
    await _tap(t, find.text('Glyanets'));
    await _save(t);
    await _tap(t, find.widgetWithText(TextButton, l10n.actionCancel));
    expect(saves, isEmpty);
    expect(find.text('Forma'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await _save(t);
    await _tap(t, find.widgetWithText(FilledButton, l10n.finishRecheckConfirm));
    expect(saves, hasLength(1));
    expect(find.text(l10n.finishSentForReview), findsOneWidget);
  });

  testWidgets('a changed price alone is rechecked too', (t) async {
    final saves = <MaterialPhoto?>[];
    await _pump(t, _Form(saves: saves, material: _saved()));
    await t.enterText(_field('price'), '160000');
    await _save(t);
    expect(find.text(l10n.finishRecheckTitle), findsOneWidget);
    expect(saves, isEmpty);
  });

  testWidgets('a new name on an approved row needs no recheck', (t) async {
    final saves = <MaterialPhoto?>[];
    await _pump(t, _Form(saves: saves, material: _saved()));
    await t.enterText(_field('name'), 'Kafel 2');
    await _save(t);
    expect(saves, hasLength(1));
    expect(find.text(l10n.finishUpdated), findsOneWidget);
  });

  testWidgets('a removed photo is not sent', (t) async {
    final saves = <MaterialPhoto?>[];
    await _pump(t, _Form(saves: saves));
    await _fill(t);
    await _tap(t, find.text(l10n.addProductGallery));
    await _tap(t, find.byIcon(Icons.delete_outline));
    await _save(t);
    expect(saves, [null]);
  });

  for (final (name, file, type) in [('a.PNG', 'stem.png', 'image/png'), ('a.heic', 'stem.jpg', 'image/jpeg')]) {
    testWidgets('$name is sent as $file', (t) async {
      final saves = <MaterialPhoto?>[];
      await _pump(t, _Form(saves: saves, pickImage: (_) async => XFile.fromData(_png, name: name, path: name)));
      await _fill(t);
      await _tap(t, find.text(l10n.addProductGallery));
      await _save(t);
      expect(saves.single!.filename, file);
      expect(saves.single!.contentType, type);
      expect(saves.single!.bytes, _png);
    });
  }

  testWidgets('only a chip picked still guards leaving', (t) async {
    await _pump(t, _Form(saves: []));
    await _tap(t, find.text('Mat'));
    await _tap(t, find.byType(BackButton));
    expect(find.text(l10n.unsavedChangesTitle), findsOneWidget);
    await _tap(t, find.text(l10n.unsavedChangesStay));
    await _fill(t);
    await _save(t);
    expect(find.text(l10n.unsavedChangesTitle), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a field keeps its focus when something appears above it', (t) async {
    await _pump(t, _Form(saves: []));
    await t.showKeyboard(_field('price'));
    await _tap(t, find.text('Glyanets'));
    expect(find.text('yaltiroq'), findsOneWidget);
    final price = find.descendant(of: _field('price'), matching: find.byType(EditableText));
    expect(t.widget<EditableText>(price).focusNode.hasFocus, isTrue);
  });

  testWidgets('an untouched form is left without a question', (t) async {
    await _pump(t, _Form(saves: []));
    await _tap(t, find.byType(BackButton));
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a failing picker says so', (t) async {
    await _pump(t, _Form(saves: [], pickImage: (_) async => throw Exception('already_active')));
    await _tap(t, find.text(l10n.addProductGallery));
    expect(find.text(l10n.photoPickFailed), findsOneWidget);
  });

  testWidgets('a required photo is asked for on a new product only', (t) async {
    final saves = <MaterialPhoto?>[];
    await _pump(t, _Form(saves: saves, needsPhoto: true));
    await _fill(t);
    await _save(t);
    expect(find.text(l10n.finishNeedPhoto), findsOneWidget);
    expect(saves, isEmpty);
    await _tap(t, find.text(l10n.addProductGallery));
    expect(find.text(l10n.finishNeedPhoto), findsNothing);
    await _save(t);
    expect(saves, hasLength(1));
  });

  testWidgets('a saved row is not asked for its photo again', (t) async {
    final saves = <MaterialPhoto?>[];
    await _pump(t, _Form(saves: saves, needsPhoto: true, material: _saved(status: ModerationStatus.pending)));
    await _save(t);
    expect(saves, [null]);
  });

  testWidgets('an approved row keeps its photo; a rejected one says to fix and resend', (t) async {
    await _pump(t, _Form(saves: [], material: _saved()));
    expect(find.text(l10n.finishPhotoLocked), findsOneWidget);
    expect(find.text(l10n.addProductGallery), findsNothing);
    await _pump(t, _Form(saves: [], material: _saved(status: ModerationStatus.rejected)));
    expect(find.text(l10n.finishRejectedResubmit), findsOneWidget);
    expect(find.text(l10n.addProductGallery), findsOneWidget);
  });

  // Where two forms differ from the shared behaviour on purpose.
  testWidgets('a saved door without a photo is asked for one', (t) async {
    final door = SellerMaterial(
      id: 'd1',
      category: SellerMaterialCategory.eshik,
      name: 'Eshik',
      priceUzs: 1450000,
      status: ModerationStatus.pending,
      createdAt: DateTime(2026, 12, 27),
    );
    await _pump(t, AddOpeningScreen(kind: SellerMaterialCategory.eshik, material: door, pickImage: _pickJpg), height: 2600);
    expect(find.text(l10n.finishNeedPhoto), findsNothing);
    await _save(t);
    expect(find.text(l10n.finishNeedPhoto), findsOneWidget);
  });

  testWidgets('a second tap on a paint colour keeps it', (t) async {
    await _pump(t, const AddPaintScreen());
    final swatch = _field('paintSwatch${paintPresets.first}');
    await _tap(t, swatch);
    final picked = _text(t, 'paintHex');
    expect(picked, isNotEmpty);
    await _tap(t, swatch);
    expect(_text(t, 'paintHex'), picked);
  });
}
