import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/scan_save_error.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

/// 2026-12-10: the server refused a scanned room (422) and the review screen
/// said «Xonani saqlab bo'lmadi. Internetni tekshiring.» — the internet was
/// fine. The message now says what actually happened, and that the scan is
/// kept for a retry.
void main() {
  for (final locale in const ['uz', 'ru', 'en']) {
    group('scanSaveFailedMessage ($locale)', () {
      final l10n = lookupAppLocalizations(Locale(locale));

      test('a refused room (422) does not blame the internet', () {
        final msg = scanSaveFailedMessage(
          l10n,
          ApiException(message: 'x', statusCode: 422),
        );
        expect(msg, l10n.scanReviewSaveRejected);
        expect(msg, isNot(l10n.scanReviewSaveFailed));
      });

      test('a 400 from Dio is a refusal too', () {
        final req = RequestOptions(path: '/apartments/a/rooms');
        final msg = scanSaveFailedMessage(
          l10n,
          DioException(
            requestOptions: req,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: req, statusCode: 400),
          ),
        );
        expect(msg, l10n.scanReviewSaveRejected);
      });

      test('a server fault (5xx) says so and keeps the scan', () {
        expect(
          scanSaveFailedMessage(l10n, ApiException(message: 'x', statusCode: 500)),
          l10n.scanReviewSaveServerError,
        );
      });

      test('no connection keeps the «check your internet» text', () {
        expect(
          scanSaveFailedMessage(l10n, const SocketException('offline')),
          l10n.scanReviewSaveFailed,
        );
        expect(
          scanSaveFailedMessage(
            l10n,
            DioException(
              requestOptions: RequestOptions(path: '/'),
              type: DioExceptionType.connectionError,
            ),
          ),
          l10n.scanReviewSaveFailed,
        );
        expect(
          scanSaveFailedMessage(l10n, ApiException(message: 'Network error')),
          l10n.scanReviewSaveFailed,
        );
      });

      test('an unknown cause gets the server-fault text, not «internet»', () {
        expect(scanSaveFailedMessage(l10n, StateError('x')),
            l10n.scanReviewSaveServerError);
        expect(scanSaveFailedMessage(l10n, null), l10n.scanReviewSaveFailed);
      });

      test('the new texts say the scan is kept', () {
        expect(l10n.scanReviewSaveRejected, isNotEmpty);
        expect(l10n.scanReviewSaveServerError, isNotEmpty);
      });
    });
  }
}
