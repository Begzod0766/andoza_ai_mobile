import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

// Room-types QA 2026-12-03 (K14): the refresh call went through a bare Dio
// with no logging, so a failed refresh left no trace in the app's log. Only
// the failure is logged — the path and status, never a body or a token.
class _Adapter implements HttpClientAdapter {
  _Adapter(this._handle);
  final ResponseBody Function(RequestOptions) _handle;
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async => _handle(o);
  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? body, int status) => ResponseBody.fromString(jsonEncode(body), status,
    headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});

void main() {
  late List<String> logs;
  late void Function(String) saved;

  setUp(() {
    logs = [];
    saved = ApiClient.refreshErrorLog;
    ApiClient.refreshErrorLog = logs.add;
  });
  tearDown(() => ApiClient.refreshErrorLog = saved);

  ApiClient client(ResponseBody Function(RequestOptions) handle) {
    final c = ApiClient(baseUrl: 'http://test.local/api/v1')
      ..setAuthToken('expired-access')
      ..setRefreshToken('refresh-secret');
    final a = _Adapter(handle);
    c.httpDioForTest.httpClientAdapter = a;
    c.refreshDioForTest.httpClientAdapter = a;
    return c;
  }

  test('a failed refresh logs its path and status, not the body or token', () async {
    final c = client((o) => o.path.endsWith('/auth/refresh')
        ? _json({'detail': 'server-detail-text'}, 503)
        : _json({'detail': 'Not authenticated'}, 401));
    await expectLater(c.get<dynamic>('/apartments', fromJson: (j) => j), throwsA(anything));

    expect(logs, hasLength(1));
    expect(logs.single, contains('/auth/refresh'));
    expect(logs.single, contains('503'));
    expect(logs.single, isNot(contains('refresh-secret')));
    expect(logs.single, isNot(contains('server-detail-text')));
  });

  test('a successful refresh logs nothing', () async {
    final c = client((o) {
      if (o.path.endsWith('/auth/refresh')) {
        return _json({'access_token': 'fresh', 'refresh_token': 'r2'}, 200);
      }
      return o.headers['Authorization'] == 'Bearer fresh' ? _json([], 200) : _json({}, 401);
    });
    await c.get<dynamic>('/apartments', fromJson: (j) => j);
    expect(logs, isEmpty);
  });
}
