import 'dart:typed_data';
import 'dart:io';

import 'package:tamir_uy_mobile_flutter/screens/business/seller_preview.dart';

import '../support/sample_model.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_product_screen.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

class _OversizedFile extends XFile {
  _OversizedFile() : super('large.glb');
  @override
  Future<int> length() async => 52428801;
  @override
  Future<Uint8List> readAsBytes() => throw StateError('Must reject before reading');
}

class _Upload implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (options.path.endsWith('/models/from-photo/glb')) {
      return ResponseBody.fromBytes(sampleModel(), 200);
    }
    if (options.path.endsWith('/models/from-photo') || options.path.endsWith('/jobs/test')) {
      return ResponseBody.fromString(
        '{"job_id":"test","status":"SUCCESS","result":{"status":"ok","key":"mock"}}',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      '{"id":"door","name_uz":"Classic","category":"eshik","status":"pending"}',
      201,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  for (final mode in ['door', 'file', 'photo']) {
    final door = mode == 'door';
    final photo = mode == 'photo';
    testWidgets('seller 3D model flow: $mode', (t) async {
      await t.binding.setSurfaceSize(const Size(520, 3200));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final upload = _Upload();
      final client = ApiClient(baseUrl: 'http://test.local/api/v1', appVersion: () async => '1.0.0');
      client.httpDioForTest.httpClientAdapter = upload;
      final glb = sampleModel();
      var valid = false;
      var oversized = true;
      final router = GoRouter(
        initialLocation: '/new',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (_, _) => AddProductScreen(
                  pickPhoto: (_) async =>
                      XFile.fromData(File('assets/images/2.0x/google_g.png').readAsBytesSync(), path: 'misleading.jpg'),
                  pickModel: () async => oversized
                      ? _OversizedFile()
                      : XFile.fromData(valid ? Uint8List.fromList(glb) : Uint8List(48), path: 'leaf.glb'),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await t.pumpWidget(
        ProviderScope(
          overrides: [businessRepositoryProvider.overrideWithValue(BusinessRepository(client))],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('uz'),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text(door ? '3D eshiklar' : 'Stol'));
      await t.pumpAndSettle();
      Future<void> pickPhoto() async {
        await t.tap(find.byIcon(Icons.photo_library_outlined));
        await t.pump();
        await t.pump(const Duration(milliseconds: 350));
        for (var i = 0; i < 80 && find.byType(LinearProgressIndicator).evaluate().isNotEmpty; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
          await t.pump();
        }
        await t.pumpAndSettle();
        expect(find.byType(Image), findsOneWidget);
      }

      if (photo) {
        await pickPhoto();
      } else {
        if (!door) await t.tap(find.text('Tayyor GLB'));
        await t.pumpAndSettle();
        if (door) expect(find.text('Polda'), findsNothing);
        await t.tap(find.text('.glb fayl tanlash'));
        await t.pumpAndSettle();
        expect(find.textContaining('GLB fayli 50 MB'), findsOneWidget);
        expect(upload.requests, isEmpty);
        oversized = false;
        await t.tap(find.text('.glb fayl tanlash'));
        await t.pumpAndSettle();
        expect(find.textContaining(door ? 'GLB 2.0 formatidagi' : 'Geometriyasi'), findsOneWidget);
        valid = true;
        await t.tap(find.text('.glb fayl tanlash'));
        await t.pumpAndSettle();
        expect(find.text('leaf.glb'), findsOneWidget);
        final preview = t.widget<SellerPreview>(find.byType(SellerPreview));
        preview.onMeasured((width: 184.12, depth: 182.7, height: 81.82));
        await t.pumpAndSettle();
        expect(find.text('184.12'), findsOneWidget);
        await t.tap(find.text('Nisbatlarni saqlash'));
        await t.enterText(find.byType(TextField).first, '92,06');
        await t.pumpAndSettle();
        expect(find.text('91.35'), findsOneWidget);
        expect(find.text('40.91'), findsOneWidget);
        await t.tap(find.text('Dastlabki o‘lchamlar'));
        await t.pumpAndSettle();
        expect(find.text('184.12'), findsOneWidget);
        await t.tap(find.text('0°'));
        await t.pumpAndSettle();
        await t.tap(find.text('270°').last);
        await t.pumpAndSettle();
        expect(t.widget<TextField>(find.byType(TextField).first).controller!.text, '182.7');
        await pickPhoto();
        await t.tap(find.text('leaf.glb'));
        await t.pumpAndSettle();
        preview.onMeasured((width: 1, depth: 1, height: 1));
        await t.pumpAndSettle();
        expect(find.byType(Image), findsNothing);
        expect(find.text('0°'), findsOneWidget);
        expect(t.widget<TextField>(find.byType(TextField).first).controller!.text, isEmpty);
        expect(t.widget<SellerPreview>(find.byType(SellerPreview)).key, isNot(preview.key));
      }
      final submit = find.text(
        photo
            ? "3D model yaratish va qo'shish"
            : door
            ? 'Eshikni tekshiruvga yuborish'
            : 'Modelni tekshiruvga yuborish',
      );
      await t.tap(submit);
      await t.pumpAndSettle();
      expect(upload.requests, isEmpty);
      final sizeError = find.textContaining('santimetrda kiriting');
      expect(sizeError, findsOneWidget);
      final inputs = find.byType(TextField);
      for (final (i, s) in (door ? ['90', '210', '4,5', 'Classic'] : ['149,75', '80', '75', 'Classic']).indexed) {
        await t.enterText(inputs.at(i), s);
      }
      await t.pump();
      expect(sizeError, findsNothing);
      if (!photo) {
        await t.tap(find.text('0°'));
        await t.pumpAndSettle();
        await t.tap(find.text('90°').last);
        await t.pumpAndSettle();
      }
      await t.tap(submit);
      await t.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 10),
      );
      if (photo) {
        expect(upload.requests.map((e) => e.path.split('/').last), ['from-photo', 'test', 'glb', 'furniture']);
      }
      final request = photo ? upload.requests.last : upload.requests.single;
      expect(request.method, 'POST');
      expect(request.path, endsWith('/seller/furniture'));
      final data = request.data as FormData;
      expect(data.files.first.value.filename, 'model.glb');
      if (photo) {
        expect(data.files.last.value.filename, 'photo.png');
        expect(data.files.last.value.contentType.toString(), 'image/png');
      } else {
        expect(data.files, hasLength(1));
      }
      expect(Map.fromEntries(data.fields), {
        'name_uz': 'Classic',
        'category': door ? 'eshik' : 'stol',
        'placement': door ? 'devor' : 'pol',
        'footprint_w': door
            ? '4.5'
            : photo
            ? '149.75'
            : '80.0',
        'footprint_d': door
            ? '90.0'
            : photo
            ? '80.0'
            : '149.75',
        'height_cm': door ? '210.0' : '75.0',
        if (!photo) 'model_yaw': '90',
      });
      expect(find.byType(AddProductScreen), findsNothing);
    });
  }
}
