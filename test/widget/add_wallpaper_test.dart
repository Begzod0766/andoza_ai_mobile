import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tamir_uy_mobile_flutter/config/design_tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_product_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_wallpaper_screen.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';
import 'package:tamir_uy_mobile_flutter/utils/wallpaper_brightness.dart';

class _FakeRepo implements BusinessRepository {
  final calls = <String>[];
  Object? failWith;

  /// What the cleanup answers; null means the fake has no cleanup (it throws).
  List<int>? cleaned;
  Completer<List<int>>? cleanGate;
  List<int>? sentBytes;
  List<int>? sentOriginal;
  double? sentBrightness;
  WallpaperBrightnessMode? sentMode;
  final autoIds = <String?>[];
  final updates = <Map<String, Object?>>[];
  final cleanCalls = <List<int>>[];

  /// The server's suggestion per picture; null means the fake has none (throws).
  double? Function(List<int> bytes)? auto;
  final autoCalls = <List<int>>[];

  @override
  Future<double> autoWallpaperBrightness(List<int> bytes,
      {String contentType = 'image/jpeg', String? wallpaperId}) async {
    autoCalls.add(bytes);
    autoIds.add(wallpaperId);
    final v = auto?.call(bytes);
    if (v == null) throw Exception('no auto');
    return v;
  }

  @override
  Future<List<int>> cleanWallpaperPhoto(List<int> bytes) async {
    cleanCalls.add(bytes);
    if (cleanGate != null) return cleanGate!.future;
    if (cleaned == null) throw Exception('no cleanup');
    return cleaned!;
  }

  @override
  Future<ShopWallpaper> addWallpaper({
    required List<int> bytes,
    required String filename,
    required String contentType,
    required String name,
    required int priceUzs,
    required double widthCm,
    required double totalLengthM,
    double? rapportCm,
    List<int>? originalBytes,
    String originalContentType = 'image/jpeg',
    double? brightness,
    WallpaperBrightnessMode? brightnessMode,
  }) async {
    if (failWith != null) throw failWith!;
    sentBytes = bytes;
    sentOriginal = originalBytes;
    sentBrightness = brightness;
    sentMode = brightnessMode;
    calls.add('add $name $priceUzs $widthCm $totalLengthM $filename');
    return ShopWallpaper(
        id: 'n', name: name, url: 'u', status: 'pending', createdAt: DateTime(2026));
  }

  @override
  Future<ShopWallpaper> updateWallpaper(
    String id, {
    List<int>? bytes,
    String? filename,
    String? contentType,
    String? name,
    int? priceUzs,
    double? widthCm,
    double? totalLengthM,
    double? rapportCm,
    List<int>? originalBytes,
    String originalContentType = 'image/jpeg',
    double? brightness,
    WallpaperBrightnessMode? brightnessMode,
  }) async {
    updates.add({
      'mode': ?brightnessMode,
      'rapport': ?rapportCm,
      'bytes': bytes,
      'name': name,
      'price': priceUzs,
      'width': widthCm,
      'length': totalLengthM,
      'brightness': brightness,
    });
    return ShopWallpaper(id: id, name: 'x', url: 'u', status: 'approved', createdAt: DateTime(2026));
  }

  @override
  Future<List<ShopWallpaper>> fetchWallpapers() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==');

Future<XFile?> _pick(ImageSource _) async => XFile.fromData(
      _png,
      name: 'a.jpg',
    );

Widget _app(_FakeRepo repo, Widget home, {Locale locale = const Locale('uz')}) => ProviderScope(
      overrides: [businessRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        theme: AndozaTheme.lightTheme(),
        routerConfig: GoRouter(
          initialLocation: '/editor',
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(),
              routes: [GoRoute(path: 'editor', builder: (_, _) => home)],
            ),
          ],
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
      ),
    );

Finder get _save => find.widgetWithText(FilledButton, 'Saqlash');
bool _saveEnabled(WidgetTester t) => t.widget<FilledButton>(_save).onPressed != null;

Future<void> _fill(WidgetTester t, {String name = 'Gul', String price = '85000', String w = '106', String l = '10'}) async {
  final f = find.byType(TextField);
  await t.enterText(f.at(0), name);
  await t.enterText(f.at(1), price);
  await t.enterText(f.at(2), w);
  await t.enterText(f.at(3), l);
  await t.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final inter = FontLoader('Inter');
    for (final weight in [400, 500, 600, 700, 800]) {
      inter.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
    }
    await inter.load();
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('approved wallpaper controls fit a narrow phone in $locale', (t) async {
      await t.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final w = ShopWallpaper(id: 'silver', name: 'Silver', url: '', status: 'approved', priceUzs: 1000,
          widthCm: 30, totalLengthM: 10, brightnessIsAuto: true, brightness: 1.5, brightnessAuto: 1.5,
          createdAt: DateTime(2026));
      await t.pumpWidget(_app(_FakeRepo(), AddWallpaperScreen(wallpaper: w), locale: locale));
      await t.pump();
      final reset = find.byKey(const ValueKey('wallpaperBrightnessReset'));
      await Scrollable.ensureVisible(t.element(reset), alignment: 0.5);
      await t.tap(reset);
      await t.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
      await t.scrollUntilVisible(find.byKey(const ValueKey('wallpaperRapport')), 180,
          scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
    });
  }


  testWidgets('save stays disabled until a photo is chosen and the numbers are in range', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final repo = _FakeRepo();
    await t.pumpWidget(_app(repo, const AddWallpaperScreen(pickImage: _pick)));

    expect(_saveEnabled(t), isFalse);
    await _fill(t); // valid values, still no photo
    expect(_saveEnabled(t), isFalse);

    await t.tap(find.text('Galereyadan'));
    await t.pumpAndSettle();
    expect(_saveEnabled(t), isTrue);

    for (final bad in [
      (price: '0', w: '106', l: '10'),
      (price: '85000', w: '29', l: '10'),
      (price: '85000', w: '151', l: '10'),
      (price: '85000', w: '106', l: '0.5'),
      (price: '85000', w: '106', l: '51'),
    ]) {
      await _fill(t, price: bad.price, w: bad.w, l: bad.l);
      expect(_saveEnabled(t), isFalse, reason: '$bad');
    }
    await _fill(t, w: '106.5', l: '10,5');
    expect(_saveEnabled(t), isTrue);
    await _fill(t, name: '  ');
    expect(_saveEnabled(t), isFalse);
  });

  testWidgets('valid form calls addWallpaper and shows the pending snackbar', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final repo = _FakeRepo();
    await t.pumpWidget(_app(
      repo,
      Builder(
        builder: (ctx) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(ctx).push(MaterialPageRoute<void>(
                builder: (_) => const AddWallpaperScreen(pickImage: _pick))),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await _fill(t, w: '106.5');
    await t.tap(find.text('Galereyadan'));
    await t.pumpAndSettle();
    await t.tap(_save);
    await t.pumpAndSettle();

    expect(repo.calls, ['add Gul 85000 106.5 10.0 wallpaper.jpg']);
    expect(find.text("Admin tasdiqlagach Studio'da ko'rinadi."), findsOneWidget);
  });

  testWidgets('the server detail of a 409 is shown', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final repo = _FakeRepo()
      ..failWith = ApiException(
        message: 'Conflict',
        statusCode: 409,
        response: {'detail': "Bu oboy ro'yxatingizda bor, uni tahrirlang"},
      );
    await t.pumpWidget(_app(repo, const AddWallpaperScreen(pickImage: _pick)));
    await _fill(t);
    await t.tap(find.text('Galereyadan'));
    await t.pumpAndSettle();
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(find.text("Bu oboy ro'yxatingizda bor, uni tahrirlang"), findsOneWidget);
  });

  testWidgets('editing an approved wallpaper hides the photo picker', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final w = ShopWallpaper(
        id: 'a', name: 'Gul', url: '', status: 'approved', priceUzs: 1000, widthCm: 106, totalLengthM: 10,
        createdAt: DateTime(2026));
    await t.pumpWidget(_app(_FakeRepo(), AddWallpaperScreen(wallpaper: w, pickImage: _pick)));
    expect(find.text('Galereyadan'), findsNothing);
    expect(find.text('Oboyni tahrirlash'), findsOneWidget);
    expect(_saveEnabled(t), isTrue);
    // Says why the photo cannot change, and what to do instead.
    expect(find.text("Tasdiqlangan oboy rasmini almashtirib bo'lmaydi — yangi oboy qo'shing."),
        findsOneWidget);
    expect(find.text('Saqlangach qayta tekshiruvga yuboriladi.'), findsNothing);
  });

  testWidgets('editing a rejected wallpaper warns it goes back to review', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final w = ShopWallpaper(
        id: 'a', name: 'Gul', url: '', status: 'rejected', priceUzs: 1000, widthCm: 106, totalLengthM: 10,
        moderationNote: 'Xira', createdAt: DateTime(2026));
    await t.pumpWidget(_app(_FakeRepo(), AddWallpaperScreen(wallpaper: w, pickImage: _pick)));
    expect(find.text('Saqlangach qayta tekshiruvga yuboriladi.'), findsOneWidget);
    expect(find.textContaining('Tasdiqlangan oboy rasmini'), findsNothing);
  });

  testWidgets('a pending wallpaper keeps the photo picker', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final w = ShopWallpaper(
        id: 'a', name: 'Gul', url: '', status: 'pending', priceUzs: 1000, widthCm: 106, totalLengthM: 10,
        createdAt: DateTime(2026));
    await t.pumpWidget(_app(_FakeRepo(), AddWallpaperScreen(wallpaper: w, pickImage: _pick)));
    expect(find.text('Galereyadan'), findsOneWidget);
  });

  group('brightness slider', () {
    Finder slider() => find.byKey(const ValueKey('wallpaperBrightnessSlider'));
    Future<void> slide(WidgetTester t, double v) async {
      await t.ensureVisible(slider());
      t.widget<Slider>(slider()).onChanged!(v);
      await t.pump();
    }

    testWidgets('a new wallpaper sends the chosen brightness', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo();
      await t.pumpWidget(_app(repo, const AddWallpaperScreen(pickImage: _pick)));
      await t.tap(find.text('Galereyadan'));
      await t.pumpAndSettle();
      await _fill(t);
      expect(find.text('100%'), findsOneWidget);
      await slide(t, 1.62);
      expect(find.text('160%'), findsOneWidget);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.sentBrightness, 1.6);
      expect(repo.sentMode, WallpaperBrightnessMode.manual);
    });

    testWidgets('a new wallpaper with a moderate suggestion uses auto', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo()..auto = (_) => 1.3;
      await t.pumpWidget(_app(repo, const AddWallpaperScreen(pickImage: _pick)));
      await t.tap(find.text('Galereyadan'));
      await t.pumpAndSettle();
      await _fill(t);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.sentBrightness, isNull);
      expect(repo.sentMode, WallpaperBrightnessMode.auto);
    });

    testWidgets('an approved wallpaper can change only its brightness', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo();
      final w = ShopWallpaper(
          id: 'a', name: 'Gul', url: '', status: 'approved', priceUzs: 1000, widthCm: 106, totalLengthM: 10,
          createdAt: DateTime(2026));
      await t.pumpWidget(_app(repo, AddWallpaperScreen(wallpaper: w, pickImage: _pick)));
      expect(find.text('Galereyadan'), findsNothing);
      expect(slider(), findsOneWidget);
      await slide(t, 1.3);
      await t.ensureVisible(_save);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.updates.single, {
        'mode': WallpaperBrightnessMode.manual,
        'bytes': null,
        'name': null,
        'price': null,
        'width': null,
        'length': null,
        'brightness': 1.3,
      });
    });

    testWidgets('editing without moving the slider sends no brightness', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo();
      final w = ShopWallpaper(
          id: 'a', name: 'Gul', url: '', status: 'approved', priceUzs: 1000, widthCm: 106, totalLengthM: 10,
          brightness: 1.4, createdAt: DateTime(2026));
      await t.pumpWidget(_app(repo, AddWallpaperScreen(wallpaper: w, pickImage: _pick)));
      expect(find.text('140%'), findsOneWidget);
      await t.enterText(find.byType(TextField).at(1), '2000');
      await t.ensureVisible(_save);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.updates.single['brightness'], isNull);
      expect(repo.updates.single.containsKey('mode'), isFalse);
      expect(repo.updates.single['price'], 2000);
    });

    testWidgets('«Asl» puts the slider back to 100%', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo();
      await t.pumpWidget(_app(repo, const AddWallpaperScreen(pickImage: _pick)));
      await t.tap(find.text('Galereyadan'));
      await t.pumpAndSettle();
      await slide(t, 1.5);
      expect(find.text('150%'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('wallpaperBrightnessReset')));
      await t.pump();
      expect(find.text('100%'), findsOneWidget);
    });
  });

  testWidgets('the title is translated in Russian', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(_app(_FakeRepo(), const AddWallpaperScreen(pickImage: _pick),
        locale: const Locale('ru')));
    expect(find.text('Добавить обои'), findsOneWidget);
  });

  testWidgets('the furniture form no longer carries a wallpaper link', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(_app(_FakeRepo(), const AddProductScreen()));
    await t.pumpAndSettle();
    expect(find.text("Oboy qo'shmoqchimisiz?"), findsNothing);
    expect(find.text("Oboy qo'shish"), findsNothing);
  });

  group('photo cleanup', () {
    // Another valid 1x1 image, so the preview can decode it.
    final cleanedBytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFBQIAX8jx0gAAAABJRU5ErkJggg==');

    Future<void> pickAndFill(WidgetTester t, _FakeRepo repo) async {
      await t.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(_app(repo, const AddWallpaperScreen(pickImage: _pick)));
      await _fill(t);
      await t.tap(find.text('Galereyadan'));
      await t.pumpAndSettle();
    }

    testWidgets('the picked photo is sent for cleanup and the cleaned one is the default', (t) async {
      final repo = _FakeRepo()..cleaned = cleanedBytes;
      await pickAndFill(t, repo);
      expect(repo.cleanCalls.single, _png);
      expect(find.text('Tozalangan'), findsOneWidget);
      expect(find.text('Asl'), findsOneWidget);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.sentBytes, cleanedBytes);
      expect(repo.sentOriginal, _png); // the photo it was made from is kept
      expect(repo.calls.single, endsWith('wallpaper.jpg'));
    });

    testWidgets('choosing Asl saves the photo as it was, with no original', (t) async {
      final repo = _FakeRepo()..cleaned = cleanedBytes;
      await pickAndFill(t, repo);
      await t.tap(find.text('Asl'));
      await t.pump();
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.sentBytes, _png);
      expect(repo.sentOriginal, isNull);
    });

    testWidgets('a failed cleanup says so and never blocks saving', (t) async {
      final repo = _FakeRepo(); // cleanup throws
      await pickAndFill(t, repo);
      expect(find.text("Tozalab bo'lmadi — asl rasm ishlatiladi"), findsOneWidget);
      expect(find.text('Tozalangan'), findsNothing);
      expect(_saveEnabled(t), isTrue);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.sentBytes, _png);
      expect(repo.sentOriginal, isNull);
    });

    testWidgets('while cleaning, a progress line shows and saving waits', (t) async {
      final repo = _FakeRepo()..cleanGate = Completer<List<int>>();
      await t.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(_app(repo, const AddWallpaperScreen(pickImage: _pick)));
      await _fill(t);
      await t.tap(find.text('Galereyadan'));
      // The keyboard from _fill is closed first; the picker opens 300 ms later.
      await t.pump(const Duration(milliseconds: 300));
      await t.pump();
      await t.pump();
      expect(find.text('Rasm tozalanmoqda…'), findsOneWidget);
      expect(_saveEnabled(t), isFalse);
      repo.cleanGate!.complete(cleanedBytes);
      await t.pumpAndSettle();
      expect(find.text('Rasm tozalanmoqda…'), findsNothing);
      expect(_saveEnabled(t), isTrue);
    });
  });

  group('auto brightness', () {
    Finder slider() => find.byKey(const ValueKey('wallpaperBrightnessSlider'));
    Finder toAuto() => find.byKey(const ValueKey('wallpaperBrightnessToAuto'));
    Future<void> slide(WidgetTester t, double v) async {
      await t.ensureVisible(slider());
      t.widget<Slider>(slider()).onChanged!(v);
      await t.pump();
    }

    Future<_FakeRepo> newPhoto(WidgetTester t, {double? Function(List<int>)? auto, List<int>? cleaned}) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo()
        ..auto = auto
        ..cleaned = cleaned;
      await t.pumpWidget(_app(repo, const AddWallpaperScreen(pickImage: _pick)));
      await t.tap(find.text('Galereyadan'));
      await t.pumpAndSettle();
      return repo;
    }

    testWidgets('150% cannot wash out a new neutral wallpaper without opt-in', (t) async {
      final repo = await newPhoto(t, auto: (_) => 1.5);
      expect(find.text('100%'), findsOneWidget);
      expect(find.byKey(const ValueKey('wallpaperBrightnessAutoBadge')), findsNothing);
      await _fill(t);
      await t.ensureVisible(_save);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.sentBrightness, 1.0);
      expect(repo.sentMode, WallpaperBrightnessMode.manual);
    });

    testWidgets('strong brightness is available by explicit choice', (t) async {
      final repo = await newPhoto(t, auto: (_) => 1.55);
      await t.tap(toAuto());
      await t.pump();
      expect(find.text('155%'), findsOneWidget);
      await _fill(t);
      await t.ensureVisible(_save);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.sentBrightness, isNull);
      expect(repo.sentMode, WallpaperBrightnessMode.auto);
    });

    testWidgets('approved silver wallpaper can return to 100% and set the repeat without replacing the file', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo();
      final w = ShopWallpaper(id: 'silver', name: 'Silver', url: '', status: 'approved', priceUzs: 1000,
          widthCm: 30, totalLengthM: 10, brightnessIsAuto: true, brightness: 1.5, brightnessAuto: 1.5,
          createdAt: DateTime(2026));
      await t.pumpWidget(_app(repo, AddWallpaperScreen(wallpaper: w)));
      expect(find.text('150%'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('wallpaperBrightnessReset')));
      await t.pump();
      expect(find.text('100%'), findsOneWidget);
      final repeat = find.byKey(const ValueKey('wallpaperRapport'));
      for (final value in ['0', '0.5', '201', '1..2']) {
        await t.enterText(repeat, value);
        await t.pump();
        expect(_saveEnabled(t), isFalse);
      }
      await t.enterText(repeat, '64,5');
      await t.pump();
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(find.byType(AddWallpaperScreen), findsNothing);
      final change = repo.updates.single;
      expect(change['mode'], WallpaperBrightnessMode.manual);
      expect(change['brightness'], 1.0);
      expect(change['rapport'], 64.5);
      expect(change['width'], isNull);
      expect(change['bytes'], isNull);
    });

    testWidgets('clearing an existing repeat sends zero', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo();
      final w = ShopWallpaper(id: 'a', name: 'Gul', url: '', status: 'approved', priceUzs: 1000,
          widthCm: 106, totalLengthM: 10, rapportCm: 64, createdAt: DateTime(2026));
      await t.pumpWidget(_app(repo, AddWallpaperScreen(wallpaper: w)));
      expect(find.text('64'), findsOneWidget);
      await t.enterText(find.byKey(const ValueKey('wallpaperRapport')), '');
      await t.pump();
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.updates.single['rapport'], 0.0);
      expect(repo.updates.single['brightness'], isNull);
    });

    testWidgets('moving the slider leaves «Avto»; the button goes back', (t) async {
      final repo = await newPhoto(t, auto: (_) => 1.45);
      await slide(t, 1.0);
      expect(find.text('100%'), findsOneWidget);
      expect(find.byKey(const ValueKey('wallpaperBrightnessAutoBadge')), findsNothing);
      await _fill(t);
      await t.ensureVisible(_save);
      await t.tap(_save);
      await t.pumpAndSettle();
      // The seller's own 100% is sent as manual, or the server would brighten it.
      expect(repo.sentBrightness, 1.0);
      expect(repo.sentMode, WallpaperBrightnessMode.manual);
    });

    testWidgets('«Avto» button puts the suggestion back', (t) async {
      final repo = await newPhoto(t, auto: (_) => 1.4);
      await slide(t, 0.8);
      await t.ensureVisible(toAuto());
      await t.tap(toAuto());
      await t.pump();
      expect(find.text('140%'), findsOneWidget);
      await _fill(t);
      await t.ensureVisible(_save);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.sentBrightness, isNull);
    });

    testWidgets('the suggestion follows the picture that will be sent', (t) async {
      final cleaned = List<int>.of(_png);
      final repo = await newPhoto(t, cleaned: cleaned, auto: (b) => identical(b, cleaned) ? 1.55 : 1.3);
      expect(find.text('100%'), findsOneWidget); // cleaned is the default
      await t.tap(find.text('Asl'));
      await t.pumpAndSettle();
      expect(find.text('130%'), findsOneWidget);
      await t.tap(find.text('Tozalangan'));
      await t.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
      expect(repo.autoCalls, hasLength(2)); // each picture asked once
    });

    testWidgets('no suggestion keeps the unadjusted preview on save', (t) async {
      final repo = await newPhoto(t);
      expect(find.text('100%'), findsOneWidget);
      expect(find.byKey(const ValueKey('wallpaperBrightnessAutoBadge')), findsNothing);
      await _fill(t);
      await t.ensureVisible(_save);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.sentBrightness, 1.0);
      expect(repo.sentMode, WallpaperBrightnessMode.manual);
    });

    testWidgets('a saved wallpaper goes back to the suggestion with auto_brightness', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo();
      final w = ShopWallpaper(
          id: 'a', name: 'Gul', url: '', status: 'approved', priceUzs: 1000, widthCm: 106, totalLengthM: 10,
          brightness: 0.85, brightnessAuto: 1.0, createdAt: DateTime(2026));
      await t.pumpWidget(_app(repo, AddWallpaperScreen(wallpaper: w, pickImage: _pick)));
      expect(find.text('85%'), findsOneWidget);
      await t.ensureVisible(toAuto());
      await t.tap(toAuto());
      await t.pump();
      expect(find.text('100%'), findsOneWidget);
      await t.ensureVisible(_save);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.updates.single['mode'], WallpaperBrightnessMode.auto);
      expect(repo.updates.single['brightness'], isNull);
    });

    testWidgets('a saved wallpaper already on «Avto» sends nothing for brightness', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo();
      final w = ShopWallpaper(
          id: 'a', name: 'Gul', url: '', status: 'approved', priceUzs: 1000, widthCm: 106, totalLengthM: 10,
          brightness: 1.55, brightnessAuto: 1.55, brightnessIsAuto: true, createdAt: DateTime(2026));
      await t.pumpWidget(_app(repo, AddWallpaperScreen(wallpaper: w, pickImage: _pick)));
      expect(find.byKey(const ValueKey('wallpaperBrightnessAutoBadge')), findsOneWidget);
      await t.enterText(find.byType(TextField).at(1), '2000');
      await t.ensureVisible(_save);
      await t.tap(_save);
      await t.pumpAndSettle();
      expect(repo.updates.single.containsKey('mode'), isFalse);
      expect(repo.updates.single['brightness'], isNull);
    });

    testWidgets('picking the suggested value by hand on a saved «Avto» wallpaper marks it manual', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo();
      final w = ShopWallpaper(
          id: 'a', name: 'Gul', url: '', status: 'approved', priceUzs: 1000, widthCm: 106, totalLengthM: 10,
          brightness: 1.55, brightnessAuto: 1.55, brightnessIsAuto: true, createdAt: DateTime(2026));
      await t.pumpWidget(_app(repo, AddWallpaperScreen(wallpaper: w, pickImage: _pick)));
      await slide(t, 1.2);
      await slide(t, 1.55);
      expect(find.byKey(const ValueKey('wallpaperBrightnessAutoBadge')), findsNothing);
      await t.ensureVisible(_save);
      await t.tap(_save);
      await t.pumpAndSettle();
      // Same picture: only the mode changes, nothing is rewritten.
      expect(repo.updates.single['mode'], WallpaperBrightnessMode.manual);
      expect(repo.updates.single['brightness'], isNull);
    });

    testWidgets('a new photo on a saved wallpaper asks the suggestion with its id', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = _FakeRepo()..auto = (_) => 1.3;
      final w = ShopWallpaper(
          id: 'a', name: 'Gul', url: '', status: 'pending', priceUzs: 1000, widthCm: 106, totalLengthM: 10,
          createdAt: DateTime(2026));
      await t.pumpWidget(_app(repo, AddWallpaperScreen(wallpaper: w, pickImage: _pick)));
      await t.ensureVisible(find.text('Galereyadan'));
      await t.tap(find.text('Galereyadan'));
      await t.pumpAndSettle();
      expect(repo.autoIds, ['a']);
      expect(find.text('130%'), findsOneWidget);
    });
  });
}
