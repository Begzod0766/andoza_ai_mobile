import 'dart:io';

import 'package:dio/dio.dart';

import '../../l10n/app_localizations.dart';
import '../../services/api_client.dart';

/// The snackbar text when a scanned room could not be saved.
///
/// 2026-12-10 the server refused a real scan (422) and the review screen said
/// «Xonani saqlab bo'lmadi. Internetni tekshiring.» — the internet was fine.
/// So the text now follows the cause, and the two new ones say the scan is
/// kept: `PendingScanStore` is cleared only after a successful save, and the
/// screen stays open, so «Davom etish» can simply be tapped again.
///
/// * no connection / timeout, or no error known → [scanReviewSaveFailed]
///   («check your internet»);
/// * 400 / 422 — the server refused the room → [scanReviewSaveRejected];
/// * anything else (5xx, an unexpected failure) → [scanReviewSaveServerError].
///
/// Never shows the server's own text or the error object (bodies are not
/// logged or shown).
String scanSaveFailedMessage(AppLocalizations l10n, Object? error) {
  if (error == null || _isOffline(error)) return l10n.scanReviewSaveFailed;
  final status = switch (error) {
    ApiException e => e.statusCode,
    DioException e => e.response?.statusCode,
    _ => null,
  };
  if (status == 400 || status == 422) return l10n.scanReviewSaveRejected;
  return l10n.scanReviewSaveServerError;
}

bool _isOffline(Object error) {
  if (error is SocketException) return true;
  if (error is DioException) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError =>
        true,
      DioExceptionType.unknown => error.error is SocketException,
      _ => false,
    };
  }
  if (error is ApiException && error.statusCode == null) {
    final m = error.message.toLowerCase();
    return m.contains('timeout') ||
        m.contains('network') ||
        m.contains('connection');
  }
  return false;
}
