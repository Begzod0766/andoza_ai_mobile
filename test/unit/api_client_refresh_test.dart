import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

/// A fake dio adapter that dispatches by request path so we can simulate an
/// expired-access-token flow without any real HTTP. It records how many times
/// the refresh endpoint was hit so tests can assert the loop/concurrency guards.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._handle);

  final ResponseBody Function(RequestOptions options) _handle;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return _handle(options);
  }

  @override
  void close({bool force = false}) {}
}

/// Like [_FakeAdapter] but drains the request body, as a real adapter does,
/// and hands it to the handler as text.
class _StreamingFakeAdapter implements HttpClientAdapter {
  _StreamingFakeAdapter(this._handle);

  final ResponseBody Function(RequestOptions options, String body) _handle;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    return _handle(options, latin1.decode(bytes));
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? body, int status) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  group('ApiClient auto-refresh on 401', () {
    test('401 on a normal call refreshes the token and retries once', () async {
      var refreshCalls = 0;
      String? refreshCookieSeen;
      final refreshedTokens = <List<String?>>[];

      final client = ApiClient(
        baseUrl: 'http://test.local/api/v1',
        onTokensRefreshed: (access, refresh) async {
          refreshedTokens.add([access, refresh]);
        },
      );
      client.setAuthToken('expired-access');
      client.setRefreshToken('refresh-abc');

      final adapter = _FakeAdapter((options) {
        final path = options.path;
        if (path.endsWith('/auth/refresh')) {
          refreshCalls++;
          refreshCookieSeen = options.headers['Cookie'] as String?;
          return _json({
            'access_token': 'fresh-access',
            'refresh_token': 'refresh-def',
            'token_type': 'bearer',
            'user': {'id': 'u1'},
          }, 200);
        }
        if (path.endsWith('/apartments')) {
          final auth = options.headers['Authorization'];
          if (auth == 'Bearer fresh-access') {
            return _json([
              {'id': 'a1'},
            ], 200);
          }
          return _json({'detail': 'Not authenticated'}, 401);
        }
        return _json({'detail': 'unexpected'}, 500);
      });
      client.httpDioForTest.httpClientAdapter = adapter;
      client.refreshDioForTest.httpClientAdapter = adapter;

      final result = await client.get<List<dynamic>>(
        '/apartments',
        fromJson: (json) => json as List<dynamic>,
      );

      expect(refreshCalls, 1);
      expect(refreshCookieSeen, 'refresh_token=refresh-abc');
      expect(result, isA<List<dynamic>>());
      expect(result.length, 1);
      // Rotated tokens were surfaced for persistence.
      expect(refreshedTokens, [
        ['fresh-access', 'refresh-def'],
      ]);
    });

    test('does NOT refresh when the 401 comes from an auth endpoint', () async {
      var refreshCalls = 0;

      final client = ApiClient(baseUrl: 'http://test.local/api/v1');
      client.setRefreshToken('refresh-abc');

      final adapter = _FakeAdapter((options) {
        if (options.path.endsWith('/auth/refresh')) {
          refreshCalls++;
          return _json({'access_token': 'x'}, 200);
        }
        // /auth/login etc. always 401 here.
        return _json({'detail': 'Invalid credentials'}, 401);
      });
      client.httpDioForTest.httpClientAdapter = adapter;
      client.refreshDioForTest.httpClientAdapter = adapter;

      await expectLater(
        client.post<Map<String, dynamic>>(
          '/auth/login',
          data: {'username': 'a', 'password': 'b'},
          fromJson: (json) => json as Map<String, dynamic>,
        ),
        throwsA(isA<ApiException>()),
      );

      expect(refreshCalls, 0, reason: 'auth endpoints must not loop');
    });

    test('concurrent 401s trigger only a single refresh', () async {
      var refreshCalls = 0;

      final client = ApiClient(baseUrl: 'http://test.local/api/v1');
      client.setAuthToken('expired-access');
      client.setRefreshToken('refresh-abc');

      final adapter = _FakeAdapter((options) {
        final path = options.path;
        if (path.endsWith('/auth/refresh')) {
          refreshCalls++;
          return _json({
            'access_token': 'fresh-access',
            'refresh_token': 'refresh-def',
          }, 200);
        }
        final auth = options.headers['Authorization'];
        if (auth == 'Bearer fresh-access') {
          return _json({'ok': true}, 200);
        }
        return _json({'detail': 'Not authenticated'}, 401);
      });
      client.httpDioForTest.httpClientAdapter = adapter;
      client.refreshDioForTest.httpClientAdapter = adapter;

      final results = await Future.wait([
        client.get<Map<String, dynamic>>('/apartments',
            fromJson: (j) => j as Map<String, dynamic>),
        client.get<Map<String, dynamic>>('/rooms',
            fromJson: (j) => j as Map<String, dynamic>),
        client.get<Map<String, dynamic>>('/orders',
            fromJson: (j) => j as Map<String, dynamic>),
      ]);

      expect(refreshCalls, 1);
      expect(results.every((r) => r['ok'] == true), isTrue);
    });

    test('refresh failure clears tokens and surfaces the original 401',
        () async {
      var cleared = false;

      final client = ApiClient(
        baseUrl: 'http://test.local/api/v1',
        onTokensCleared: () async {
          cleared = true;
        },
      );
      client.setAuthToken('expired-access');
      client.setRefreshToken('dead-refresh');

      final adapter = _FakeAdapter((options) {
        if (options.path.endsWith('/auth/refresh')) {
          return _json({'detail': 'Refresh token missing.'}, 401);
        }
        return _json({'detail': 'Not authenticated'}, 401);
      });
      client.httpDioForTest.httpClientAdapter = adapter;
      client.refreshDioForTest.httpClientAdapter = adapter;

      await expectLater(
        client.get<dynamic>('/apartments', fromJson: (j) => j),
        throwsA(isA<ApiException>()),
      );
      expect(cleared, isTrue);
    });

    for (final authPath in ['/auth/apple', '/auth/guest']) {
      final name = authPath == '/auth/apple'
          ? 'apple 401 does not refresh'
          : 'guest 401 does not refresh';
      test(name, () async {
        var refreshCalls = 0;
        var unauthorized = 0;
        final client = ApiClient(
          baseUrl: 'http://test.local/api/v1',
          onUnauthorized: () => unauthorized++,
        );
        client.setAuthToken('guest-access');
        client.setRefreshToken('guest-refresh');
        final adapter = _FakeAdapter((options) {
          if (options.path.endsWith('/auth/refresh')) {
            refreshCalls++;
            return _json({'access_token': 'x'}, 200);
          }
          return _json({'detail': 'Invalid token'}, 401);
        });
        client.httpDioForTest.httpClientAdapter = adapter;
        client.refreshDioForTest.httpClientAdapter = adapter;

        await expectLater(
          client.post<dynamic>(authPath, data: {}, fromJson: (j) => j),
          throwsA(isA<ApiException>()),
        );
        expect(refreshCalls, 0);
        expect(unauthorized, 0);
      });
    }
  
    test('a sign-in during the replay is not wiped by its failure', () async {
      var cleared = false;
      late ApiClient client;
      client = ApiClient(
        baseUrl: 'http://test.local/api/v1',
        onTokensCleared: () async => cleared = true,
      );
      client.setAuthToken('guest-expired');
      client.setRefreshToken('guest-refresh');
      final adapter = _FakeAdapter((options) {
        if (options.path.endsWith('/auth/refresh')) {
          return _json({'access_token': 'guest-new', 'refresh_token': 'gr2'}, 200);
        }
        if (options.headers['Authorization'] == 'Bearer guest-new') {
          // The guest's sign-in lands while the replay is on the wire; the
          // server has just merged the guest, so the replay is refused.
          client.setAuthToken('user-access');
          client.setRefreshToken('user-refresh');
          return _json({'detail': 'merged'}, 401);
        }
        return _json({'detail': 'expired'}, 401);
      });
      client.httpDioForTest.httpClientAdapter = adapter;
      client.refreshDioForTest.httpClientAdapter = adapter;

      await expectLater(
        client.get<dynamic>('/apartments', fromJson: (j) => j),
        throwsA(isA<ApiException>()),
      );
      expect(cleared, isFalse);
      expect(client.authToken, 'user-access');
    });

    test('a replay that fails reports its own error, not the first 401',
        () async {
      final client = ApiClient(baseUrl: 'http://test.local/api/v1');
      client.setAuthToken('guest-expired');
      client.setRefreshToken('guest-refresh');
      final adapter = _FakeAdapter((options) {
        if (options.path.endsWith('/auth/refresh')) {
          // A sign-in replaced the tokens while this refresh was in flight.
          client.setAuthToken('user-access');
          client.setRefreshToken('user-refresh');
          return _json({'detail': 'merged'}, 401);
        }
        if (options.headers['Authorization'] == 'Bearer user-access') {
          return _json({'detail': 'boom'}, 500);
        }
        return _json({'detail': 'expired'}, 401);
      });
      client.httpDioForTest.httpClientAdapter = adapter;
      client.refreshDioForTest.httpClientAdapter = adapter;

      await expectLater(
        client.get<dynamic>('/apartments', fromJson: (j) => j),
        throwsA(isA<ApiException>()
            .having((e) => e.statusCode, 'status', 500)),
      );
    });
  });

  group('a refresh that fails for a transient reason keeps the session', () {
    ApiClient makeClient(void Function() onCleared, void Function() onUnauth) {
      final client = ApiClient(
        baseUrl: 'http://test.local/api/v1',
        onTokensCleared: () async => onCleared(),
        onUnauthorized: onUnauth,
      );
      client.setAuthToken('expired-access');
      client.setRefreshToken('good-refresh');
      return client;
    }

    for (final status in [500, 502, 503, 504]) {
      test('refresh answering $status does not sign out', () async {
        var cleared = 0;
        var unauthorized = 0;
        final client = makeClient(() => cleared++, () => unauthorized++);
        final adapter = _FakeAdapter((options) {
          if (options.path.endsWith('/auth/refresh')) {
            return _json({'detail': 'upstream'}, status);
          }
          return _json({'detail': 'expired'}, 401);
        });
        client.httpDioForTest.httpClientAdapter = adapter;
        client.refreshDioForTest.httpClientAdapter = adapter;

        await expectLater(
          client.get<dynamic>('/apartments', fromJson: (j) => j),
          throwsA(isA<ApiException>()
              .having((e) => e.statusCode, 'status', isNot(401))),
        );
        expect(cleared, 0);
        expect(unauthorized, 0);
        expect(client.authToken, 'expired-access');

        // Once the server is back, the same refresh token still works.
        final ok = _FakeAdapter((options) {
          if (options.path.endsWith('/auth/refresh')) {
            return _json({'access_token': 'fresh', 'refresh_token': 'r2'}, 200);
          }
          return options.headers['Authorization'] == 'Bearer fresh'
              ? _json([], 200)
              : _json({'detail': 'expired'}, 401);
        });
        client.httpDioForTest.httpClientAdapter = ok;
        client.refreshDioForTest.httpClientAdapter = ok;
        await client.get<dynamic>('/apartments', fromJson: (j) => j);
        expect(client.authToken, 'fresh');
      });
    }

    test('refresh that times out / cannot connect does not sign out',
        () async {
      var cleared = 0;
      var unauthorized = 0;
      final client = makeClient(() => cleared++, () => unauthorized++);
      final adapter = _FakeAdapter((options) {
        if (options.path.endsWith('/auth/refresh')) {
          throw DioException.connectionTimeout(
            timeout: const Duration(seconds: 10),
            requestOptions: options,
          );
        }
        return _json({'detail': 'expired'}, 401);
      });
      client.httpDioForTest.httpClientAdapter = adapter;
      client.refreshDioForTest.httpClientAdapter = adapter;

      await expectLater(
        client.get<dynamic>('/apartments', fromJson: (j) => j),
        throwsA(isA<ApiException>()
            .having((e) => e.statusCode, 'status', isNot(401))),
      );
      expect(cleared, 0);
      expect(unauthorized, 0);
    });

    test('a replay failing with 5xx after a good refresh keeps the new tokens',
        () async {
      var cleared = 0;
      var unauthorized = 0;
      final refreshed = <String?>[];
      final client = ApiClient(
        baseUrl: 'http://test.local/api/v1',
        onTokensCleared: () async => cleared++,
        onUnauthorized: () => unauthorized++,
        onTokensRefreshed: (a, r) async => refreshed.add(r),
      );
      client.setAuthToken('expired-access');
      client.setRefreshToken('good-refresh');
      final adapter = _FakeAdapter((options) {
        if (options.path.endsWith('/auth/refresh')) {
          return _json({'access_token': 'fresh', 'refresh_token': 'r2'}, 200);
        }
        if (options.headers['Authorization'] == 'Bearer fresh') {
          return _json({'detail': 'boom'}, 500);
        }
        return _json({'detail': 'expired'}, 401);
      });
      client.httpDioForTest.httpClientAdapter = adapter;
      client.refreshDioForTest.httpClientAdapter = adapter;

      await expectLater(
        client.get<dynamic>('/apartments', fromJson: (j) => j),
        throwsA(isA<ApiException>()
            .having((e) => e.statusCode, 'status', 500)),
      );
      expect(cleared, 0);
      expect(unauthorized, 0);
      expect(client.authToken, 'fresh');
      expect(refreshed, ['r2']);
    });

    test('a refresh refused with 401 still signs out', () async {
      var cleared = 0;
      var unauthorized = 0;
      final client = makeClient(() => cleared++, () => unauthorized++);
      final adapter = _FakeAdapter((options) {
        if (options.path.endsWith('/auth/refresh')) {
          return _json({'detail': 'Invalid or expired refresh token.'}, 401);
        }
        return _json({'detail': 'expired'}, 401);
      });
      client.httpDioForTest.httpClientAdapter = adapter;
      client.refreshDioForTest.httpClientAdapter = adapter;

      await expectLater(
        client.get<dynamic>('/apartments', fromJson: (j) => j),
        throwsA(isA<ApiException>()
            .having((e) => e.statusCode, 'status', 401)),
      );
      expect(cleared, 1);
      expect(unauthorized, 1);
    });
  });

  group('ApiClient refresh-and-retry with multipart bodies', () {
    // A FormData can be finalized (streamed) only once; the replay after a
    // refresh must send a fresh copy, or dio throws and the UI reports
    // "no internet" on the first save after the access token expired.
    late List<String> bodiesSeen;
    late int refreshCalls;

    ApiClient buildClient() {
      bodiesSeen = [];
      refreshCalls = 0;
      final client = ApiClient(baseUrl: 'http://test.local/api/v1');
      client.setAuthToken('expired-access');
      client.setRefreshToken('refresh-abc');
      final adapter = _StreamingFakeAdapter((options, body) {
        if (options.path.endsWith('/auth/refresh')) {
          refreshCalls++;
          return _json({
            'access_token': 'fresh-access',
            'refresh_token': 'refresh-def',
          }, 200);
        }
        bodiesSeen.add(body);
        if (options.headers['Authorization'] == 'Bearer fresh-access') {
          return _json({'id': 'p1'}, 201);
        }
        return _json({'detail': 'Not authenticated'}, 401);
      });
      client.httpDioForTest.httpClientAdapter = adapter;
      client.refreshDioForTest.httpClientAdapter = adapter;
      return client;
    }

    test('uploadFile succeeds on the first call after a 401', () async {
      final client = buildClient();
      final result = await client.uploadFile<Map<String, dynamic>>(
        '/seller/products',
        bytes: utf8.encode('PHOTO-BYTES'),
        filename: 'p.jpg',
        contentType: 'image/jpeg',
        fields: {'name': 'Parket'},
        fromJson: (j) => j as Map<String, dynamic>,
      );
      expect(result['id'], 'p1');
      expect(refreshCalls, 1);
      expect(bodiesSeen, hasLength(2));
      // The replay carries the same fields and the whole file.
      expect(bodiesSeen.last, contains('PHOTO-BYTES'));
      expect(bodiesSeen.last, contains('Parket'));
    });

    test('uploadFiles (PATCH, several files) succeeds after a 401', () async {
      final client = buildClient();
      final result = await client.uploadFiles<Map<String, dynamic>>(
        '/seller/products/p1',
        method: 'PATCH',
        files: [
          ('images', utf8.encode('IMG-ONE'), 'a.jpg', 'image/jpeg'),
          ('images', utf8.encode('IMG-TWO'), 'b.jpg', 'image/jpeg'),
        ],
        fields: {'price': '1000'},
        fromJson: (j) => j as Map<String, dynamic>,
      );
      expect(result['id'], 'p1');
      expect(bodiesSeen.last, contains('IMG-ONE'));
      expect(bodiesSeen.last, contains('IMG-TWO'));
      expect(bodiesSeen.last, contains('1000'));
    });

    test(
      'a queued multipart 401 replays with the already-fresh token',
      () async {
        final client = buildClient();
        // Two uploads in flight: the second 401 finds the token already
        // refreshed and takes the replay-with-current-token path.
        final results = await Future.wait([
          client.uploadFile<Map<String, dynamic>>(
            '/seller/products',
            bytes: utf8.encode('FIRST'),
            filename: 'a.jpg',
            fromJson: (j) => j as Map<String, dynamic>,
          ),
          client.uploadFile<Map<String, dynamic>>(
            '/seller/products',
            bytes: utf8.encode('SECOND'),
            filename: 'b.jpg',
            fromJson: (j) => j as Map<String, dynamic>,
          ),
        ]);
        expect(results.every((r) => r['id'] == 'p1'), isTrue);
        expect(refreshCalls, 1);
      },
    );
  });
}
