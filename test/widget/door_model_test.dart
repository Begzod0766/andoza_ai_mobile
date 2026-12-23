import 'dart:typed_data';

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

class _Upload implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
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
  testWidgets(
    'door upload checks the GLB and posts a wall leaf directly for review',
    (t) async {
      await t.binding.setSurfaceSize(const Size(520, 3200));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final upload = _Upload();
      final client = ApiClient(
        baseUrl: 'http://test.local/api/v1',
        appVersion: () async => '1.0.0',
      );
      client.httpDioForTest.httpClientAdapter = upload;
      final glb = Uint8List.fromList([
        ...'glTF'.codeUnits,
        2,
        0,
        0,
        0,
        48,
        0,
        0,
        0,
        28,
        0,
        0,
        0,
        ...'JSON'.codeUnits,
        ...'{"asset":{"version":"2.0"}} '.codeUnits,
      ]);
      var valid = false;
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
                  pickDoor: () async => XFile.fromData(
                    valid ? glb : Uint8List(48),
                    path: 'leaf.glb',
                  ),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            businessRepositoryProvider.overrideWithValue(
              BusinessRepository(client),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('uz'),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('3D eshiklar'));
      await t.pumpAndSettle();
      expect(find.text('Polda'), findsNothing);
      await t.tap(find.text('.glb fayl tanlash'));
      await t.pumpAndSettle();
      expect(find.textContaining('GLB 2.0'), findsOneWidget);
      valid = true;
      await t.tap(find.text('.glb fayl tanlash'));
      await t.pumpAndSettle();
      expect(find.text('leaf.glb'), findsOneWidget);
      final submit = find.text('Eshikni tekshiruvga yuborish');
      await t.tap(submit);
      await t.pumpAndSettle();
      expect(upload.requests, isEmpty);
      final sizeError = find.textContaining('santimetrda kiriting');
      expect(sizeError, findsOneWidget);
      final inputs = find.byType(TextField);
      for (final (i, s) in ['90', '210', '4,5', 'Classic'].indexed) {
        await t.enterText(inputs.at(i), s);
      }
      await t.pump();
      expect(sizeError, findsNothing);
      await t.tap(find.text('0°'));
      await t.pumpAndSettle();
      await t.tap(find.text('90°').last);
      await t.pumpAndSettle();
      await t.tap(submit);
      await t.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 10),
      );
      final request = upload.requests.single;
      expect(request.method, 'POST');
      expect(request.path, endsWith('/seller/furniture'));
      final data = request.data as FormData;
      expect(data.files.single.value.filename, 'model.glb');
      expect(Map.fromEntries(data.fields), {
        'name_uz': 'Classic',
        'category': 'eshik',
        'placement': 'devor',
        'footprint_w': '90.0',
        'footprint_d': '4.5',
        'height_cm': '210.0',
        'model_yaw': '90',
      });
      expect(find.byType(AddProductScreen), findsNothing);
    },
  );
}
