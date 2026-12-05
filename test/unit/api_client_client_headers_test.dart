import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

/// Records every request; answers a token pair for `/auth/refresh`, else `{}`.
class _RecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body = options.path.endsWith('/auth/refresh')
        ? {'access_token': 'a2', 'refresh_token': 'r2'}
        : <String, Object>{};
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('client platform / app version headers', () {
    test('every request carries X-Client-Platform and X-App-Version', () async {
      final client = ApiClient(
        baseUrl: 'http://test.local/api/v1',
        clientPlatform: () => 'ios',
        appVersion: () async => '1.0.5+38',
      );
      final adapter = _RecordingAdapter();
      client.httpDioForTest.httpClientAdapter = adapter;

      await client.get<dynamic>('/projects', fromJson: (d) => d);

      final headers = adapter.requests.single.headers;
      expect(headers['X-Client-Platform'], 'ios');
      expect(headers['X-App-Version'], '1.0.5+38');
      // The native-client marker the auth flow depends on stays.
      expect(headers['X-Client-Type'], 'mobile');
    });

    test('the refresh client sends them too', () async {
      final client = ApiClient(
        baseUrl: 'http://test.local/api/v1',
        clientPlatform: () => 'android',
        appVersion: () async => '1.0.6+39',
      );
      final adapter = _RecordingAdapter();
      client.refreshDioForTest.httpClientAdapter = adapter;
      client.setRefreshToken('r1');

      await client.refreshNow();

      final headers = adapter.requests.single.headers;
      expect(headers['X-Client-Platform'], 'android');
      expect(headers['X-App-Version'], '1.0.6+39');
    });

    test('unknown platform or version leaves the header out', () async {
      final client = ApiClient(
        baseUrl: 'http://test.local/api/v1',
        clientPlatform: () => null,
        appVersion: () async => null,
      );
      final adapter = _RecordingAdapter();
      client.httpDioForTest.httpClientAdapter = adapter;

      await client.get<dynamic>('/projects', fromJson: (d) => d);

      final headers = adapter.requests.single.headers;
      expect(headers.containsKey('X-Client-Platform'), isFalse);
      expect(headers.containsKey('X-App-Version'), isFalse);
      expect(headers['X-Client-Type'], 'mobile');
    });

    test('default platform follows the target platform', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(ApiClient.defaultClientPlatform(), 'ios');
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(ApiClient.defaultClientPlatform(), 'android');
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(ApiClient.defaultClientPlatform(), isNull);
      debugDefaultTargetPlatformOverride = null;
    });
  });
}
