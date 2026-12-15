import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../config/app_config.dart';
import 'sse_client.dart';

class ApiException implements Exception {
  ApiException({
    required this.message,
    this.statusCode,
    this.response,
    this.code,
    this.feature,
  });

  final String message;
  final int? statusCode;
  final dynamic response;

  /// Machine-readable `detail.code` when the server sent a structured error,
  /// e.g. `registration_required`.
  final String? code;

  /// `detail.feature` of a `registration_required` error (`render`, `contact`…).
  final String? feature;

  /// The guest-mode contract: HTTP 403 `{"detail": {"code":
  /// "registration_required", "feature": …, "message": …}}`.
  bool get isRegistrationRequired =>
      statusCode == 403 && code == 'registration_required';

  @override
  String toString() => message;
}

/// What [ApiClient.refreshNow] did.
enum RefreshOutcome {
  /// New tokens are in place.
  refreshed,

  /// The server refused the refresh token: the session is dead and cleared.
  refused,

  /// No refresh token, or the call failed (offline…): nothing changed.
  failed,
}

class ApiClient {
  ApiClient({
    required String baseUrl,
    this.onUnauthorized,
    this.onTokensRefreshed,
    this.onTokensCleared,
    this.language,
    this.connectTimeout = const Duration(seconds: 10),
    this.receiveTimeout = const Duration(seconds: 30),
    String? Function()? clientPlatform,
    Future<String?> Function()? appVersion,
  }) {
    final baseOptions = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        // Tells the API this is a native client, not a browser. Without it the
        // server treats us as web and returns `access_token`/`refresh_token`
        // as null in the body — tokens go to HttpOnly cookies only, which a
        // Dart HTTP client has no jar for — and login fails on the null cast
        // in AuthResponse.fromJson. See `_is_native_client()` in the backend's
        // app/routers/auth.py.
        'X-Client-Type': 'mobile',
      },
    );
    _dio = Dio(baseOptions);

    // Bare client used to refresh the access token and to replay the original
    // request after a refresh. It has no auth/refresh interceptors, so calling
    // it never re-enters the refresh flow (no 401 loop, no QueuedInterceptor
    // deadlock) — only an error logger that passes every error on unchanged.
    final clientInfo = _ClientInfoInterceptor(
      clientPlatform ?? defaultClientPlatform,
      appVersion ?? defaultAppVersion,
    );
    _refreshDio = Dio(baseOptions)
      ..interceptors.add(clientInfo)
      ..interceptors.add(_RefreshErrorLogInterceptor());

    // Order matters. The refresh interceptor goes first so that when it
    // successfully refreshes + replays a 401'd request it can `resolve` the
    // error before the auth interceptor's `onUnauthorized` would fire. Auth
    // second (attaches the bearer token before logging). Logging last. The
    // client-info headers go before all of them, so a replayed request keeps
    // them too.
    _dio.interceptors.add(clientInfo);
    _dio.interceptors.add(_buildRefreshInterceptor());
    _dio.interceptors.add(_AuthInterceptor(() => _authToken, onUnauthorized));
    if (language != null) _dio.interceptors.add(_LanguageInterceptor(language!));
    // Logging never runs in release, and only when explicitly enabled in debug —
    // it logs methods/paths/status only, never request/response bodies.
    if (kDebugMode && AppConfig.debugLogging) {
      _dio.interceptors.add(_LoggingInterceptor());
    }
  }

  late final Dio _dio;
  late final Dio _refreshDio;

  /// `X-Client-Platform`: `ios` or `android`; null elsewhere (tests, desktop),
  /// and then the header is left out. Lets the admin request log tell iOS from
  /// Android instead of showing the Dart user agent.
  static String? defaultClientPlatform() => switch (defaultTargetPlatform) {
        TargetPlatform.iOS => 'ios',
        TargetPlatform.android => 'android',
        _ => null,
      };

  static Future<String?>? _appVersion;

  /// `X-App-Version`: the installed `version+buildNumber`, e.g. `1.0.5+38`.
  /// Read once per process; null if the platform cannot say.
  static Future<String?> defaultAppVersion() => _appVersion ??= () async {
        try {
          final info = await PackageInfo.fromPlatform();
          return info.buildNumber.isEmpty
              ? info.version
              : '${info.version}+${info.buildNumber}';
        } catch (_) {
          return null;
        }
      }();

  /// Where a failed refresh (or replay) is logged. Swapped only by tests.
  @visibleForTesting
  static void Function(String message) refreshErrorLog = _debugLog;

  static void _debugLog(String message) {
    if (kDebugMode) debugPrint(message);
  }
  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// Invoked whenever the backend answers 401, so the app can drop to the
  /// login screen from a single place instead of every call site.
  final void Function()? onUnauthorized;

  /// Invoked after a successful silent token refresh so the app can persist the
  /// rotated tokens (the backend rotates the refresh token on every refresh).
  final Future<void> Function(String accessToken, String? refreshToken)?
      onTokensRefreshed;

  /// Invoked when a refresh attempt fails, so the app can drop the now-dead
  /// persisted tokens.
  final Future<void> Function()? onTokensCleared;

  /// The app's language code (uz/ru/en), sent as `Accept-Language` on every
  /// request so the server answers (e.g. its error messages) in it.
  final String Function()? language;

  String? _authToken;
  String? _refreshToken;

  void setAuthToken(String token) {
    _authToken = token;
  }

  void clearAuthToken() {
    _authToken = null;
    _refreshToken = null;
  }

  /// Seeds the refresh token (from login response or restored from storage) so
  /// the refresh interceptor can use it when the access token expires.
  void setRefreshToken(String token) {
    _refreshToken = token;
  }

  /// The current access token (null when signed out).
  String? get authToken => _authToken;

  /// Refreshes the session now, not on a 401 — a guest about to sign up or
  /// in needs a valid bearer, since the server recognises the guest (and
  /// keeps its rooms) only through one.
  Future<RefreshOutcome> refreshNow() async {
    final refreshToken = _refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      return RefreshOutcome.failed;
    }
    Response<dynamic> response;
    try {
      response = await _refreshDio.post<dynamic>(
        '/auth/refresh',
        options: Options(headers: {'Cookie': 'refresh_token=$refreshToken'}),
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if ((status == 401 || status == 403) && _refreshToken == refreshToken) {
        await _handleRefreshFailure(refreshToken);
        return RefreshOutcome.refused;
      }
      return RefreshOutcome.failed;
    }
    if (_refreshToken != refreshToken) return RefreshOutcome.failed;
    final data = response.data;
    final newAccess =
        data is Map<String, dynamic> ? data['access_token'] as String? : null;
    if (newAccess == null || newAccess.isEmpty) return RefreshOutcome.failed;
    final newRefresh = (data!['refresh_token'] as String?) ?? refreshToken;
    _authToken = newAccess;
    _refreshToken = newRefresh;
    await onTokensRefreshed?.call(newAccess, newRefresh);
    return RefreshOutcome.refreshed;
  }

  /// Forgets the refresh token, e.g. when a sign-in replaced a guest session
  /// but returned none: the guest's token is dead and must not be used.
  void clearRefreshToken() {
    _refreshToken = null;
  }

  /// Auth endpoints must never trigger a refresh-and-retry: a 401 from these is
  /// terminal (bad credentials / already-invalid refresh token), and retrying
  /// would loop.
  static const _authPaths = <String>{
    '/auth/login',
    '/auth/refresh',
    '/auth/logout',
    '/auth/otp/request',
    '/auth/otp/verify',
    '/auth/register',
    '/auth/google',
    '/auth/apple',
    '/auth/guest',
  };

  static bool _isAuthPath(String path) =>
      _authPaths.any((p) => path == p || path.endsWith(p));

  /// Serialized (QueuedInterceptorsWrapper) so that N concurrent 401s trigger a
  /// single refresh: the first error runs the refresh, the rest wait behind it
  /// in the queue and — because the tokens are already fresh by the time they
  /// run — succeed on their own retry.
  QueuedInterceptorsWrapper _buildRefreshInterceptor() {
    return QueuedInterceptorsWrapper(
      onError: (DioException err, ErrorInterceptorHandler handler) async {
        final requestOptions = err.requestOptions;
        final alreadyRetried = requestOptions.extra['__retried'] == true;

        if (err.response?.statusCode != 401 ||
            _isAuthPath(requestOptions.path) ||
            alreadyRetried) {
          handler.next(err);
          return;
        }

        final refreshToken = _refreshToken;
        if (refreshToken == null || refreshToken.isEmpty) {
          handler.next(err);
          return;
        }

        // Concurrency: because errors are queued, a sibling request may have
        // already refreshed the token by the time this one is processed. If the
        // bearer this request was sent with is no longer the current token, the
        // refresh already happened — just replay with the current token instead
        // of refreshing again (so N concurrent 401s => a single refresh).
        final currentBearer =
            _authToken != null ? 'Bearer $_authToken' : null;
        if (currentBearer != null &&
            requestOptions.headers['Authorization'] != currentBearer) {
          await _replayWithCurrentToken(requestOptions, err, handler);
          return;
        }

        Response<dynamic>? refreshResponse;
        DioException? refreshError;
        try {
          // The backend only accepts the refresh token via the `refresh_token`
          // cookie header — not as a body field or bearer token.
          refreshResponse = await _refreshDio.post<dynamic>(
            '/auth/refresh',
            options: Options(
              headers: {'Cookie': 'refresh_token=$refreshToken'},
            ),
          );
        } on DioException catch (e) {
          refreshError = e;
        } catch (e) {
          refreshError = DioException(requestOptions: requestOptions, error: e);
        }

        // A sign-in finished while this refresh was in flight (a guest signing
        // up or in): its tokens win, whatever the guest's refresh returned —
        // the server rejects the guest's tokens once upgraded or merged.
        // Replay with the new bearer instead of storing or clearing anything.
        if (_refreshToken != refreshToken) {
          await _replayWithCurrentToken(requestOptions, err, handler);
          return;
        }

        if (refreshError != null) {
          final status = refreshError.response?.statusCode;
          if (status == 401 || status == 403) {
            // The server refused the refresh token: the session is dead.
            await _handleRefreshFailure(refreshToken);
            handler.next(err);
            return;
          }
          // Offline, a timeout, a 5xx (a deploy, a proxy hiccup): the refresh
          // token may well be fine. Keep the session and report the transient
          // error — not the 401, which would sign the user out.
          handler.next(_transientRefreshError(requestOptions, refreshError));
          return;
        }

        final data = refreshResponse?.data;
        final newAccess = data is Map<String, dynamic>
            ? data['access_token'] as String?
            : null;
        if (newAccess == null || newAccess.isEmpty) {
          // A 2xx without tokens is not a refusal either; keep the session.
          handler.next(_transientRefreshError(
            requestOptions,
            DioException(
              requestOptions: requestOptions,
              type: DioExceptionType.badResponse,
              message: 'Refresh answered without tokens',
            ),
          ));
          return;
        }
        final newRefresh = (data['refresh_token'] as String?) ?? refreshToken;

        _authToken = newAccess;
        _refreshToken = newRefresh;
        await onTokensRefreshed?.call(newAccess, newRefresh);

        // Replay the original request through the bare client with the fresh
        // bearer. `__retried` guards against a second refresh if it 401s
        // again; using `_refreshDio` also keeps it out of this interceptor.
        try {
          requestOptions.extra['__retried'] = true;
          requestOptions.headers['Authorization'] = 'Bearer $newAccess';
          final retried =
              await _refreshDio.fetch<dynamic>(_replayable(requestOptions));
          handler.resolve(retried);
        } catch (e) {
          // The refresh worked, so the new tokens are good: report the
          // replay's own failure (a 500, offline) and keep them. A 401 here
          // still reaches onUnauthorized through _AuthInterceptor.
          handler.next(e is DioException ? e : err);
        }
      },
    );
  }

  /// [options] made safe to send again. A [FormData] body is streamed (and
  /// finalized) on the first send and throws if sent twice — which surfaced
  /// as «no internet» on the first multipart save after the access token
  /// expired — so a replay gets a fresh clone with the same boundary,
  /// fields and files. Other bodies (JSON maps, strings) are re-encoded on
  /// every send and are kept as they are.
  static RequestOptions _replayable(RequestOptions options) {
    final data = options.data;
    if (data is FormData) return options.copyWith(data: data.clone());
    return options;
  }

  /// The error to report for [original] when its refresh failed for a reason
  /// that is not a refusal. Never a 401, so [_AuthInterceptor] does not end
  /// the session; a 5xx keeps its status, anything else becomes a
  /// connection error.
  static DioException _transientRefreshError(
    RequestOptions original,
    DioException refreshError,
  ) {
    final response = refreshError.response;
    return DioException(
      requestOptions: original,
      response: response == null
          ? null
          : Response<dynamic>(
              requestOptions: original,
              statusCode: response.statusCode,
              statusMessage: response.statusMessage,
              data: response.data,
            ),
      type: response == null
          ? (refreshError.type == DioExceptionType.unknown
              ? DioExceptionType.connectionError
              : refreshError.type)
          : DioExceptionType.badResponse,
      error: refreshError.error,
      message: refreshError.message,
    );
  }

  Future<void> _replayWithCurrentToken(
    RequestOptions requestOptions,
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final current = _authToken;
    if (current == null || current.isEmpty) {
      handler.next(err);
      return;
    }
    try {
      requestOptions.extra['__retried'] = true;
      requestOptions.headers['Authorization'] = 'Bearer $current';
      handler.resolve(
          await _refreshDio.fetch<dynamic>(_replayable(requestOptions)));
    } catch (e) {
      // The replay's own failure (a 500, a refusal), not the first 401.
      handler.next(e is DioException ? e : err);
    }
  }

  /// Drops the session whose [usedRefreshToken] just failed — unless a
  /// sign-in replaced it while the call was in flight (a guest signing up:
  /// the server refuses the guest's tokens once it is upgraded or merged).
  Future<void> _handleRefreshFailure(String usedRefreshToken) async {
    if (_refreshToken != usedRefreshToken) return;
    _authToken = null;
    _refreshToken = null;
    await onTokensCleared?.call();
  }

  /// The main Dio (with interceptors). Exposed only so tests can swap in a fake
  /// [HttpClientAdapter].
  @visibleForTesting
  Dio get httpDioForTest => _dio;

  /// The bare Dio used for refresh + replay. Exposed only so tests can swap in a
  /// fake [HttpClientAdapter].
  @visibleForTesting
  Dio get refreshDioForTest => _refreshDio;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<T> post<T>(
    String path, {
    required dynamic data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<T> put<T>(
    String path, {
    required dynamic data,
    required T Function(dynamic) fromJson,
  }) async {
    try {
      final response = await _dio.put<dynamic>(path, data: data);
      return fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<T> patch<T>(
    String path, {
    required dynamic data,
    required T Function(dynamic) fromJson,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(path, data: data);
      return fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> delete(String path, {dynamic data}) async {
    try {
      await _dio.delete<dynamic>(path, data: data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Uploads a file as `multipart/form-data` under the field [fieldName].
  /// [bytes] + [filename] describe the file; dio sets the multipart content
  /// type (with boundary) automatically. Used for wallpaper image uploads.
  Future<T> uploadFile<T>(
    String path, {
    required List<int> bytes,
    required String filename,
    String fieldName = 'file',
    String? contentType,
    Map<String, String> fields = const {},
    required T Function(dynamic) fromJson,
  }) async {
    try {
      final formData = FormData.fromMap({
        ...fields,
        fieldName: MultipartFile.fromBytes(
          bytes,
          filename: filename,
          contentType: contentType == null
              ? null
              : DioMediaType.parse(contentType),
        ),
      });
      final response = await _dio.post<dynamic>(
        path,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Like [uploadFile] but for several files in one `multipart/form-data`
  /// request (POST unless [method] says otherwise, e.g. PATCH); each entry is `(fieldName, bytes, filename, contentType)`.
  /// A field name may repeat (`frames` × N): every file is sent.
  Future<T> uploadFiles<T>(
    String path, {
    required List<(String, List<int>, String, String)> files,
    Map<String, String> fields = const {},
    String method = 'POST',
    required T Function(dynamic) fromJson,
  }) async {
    try {
      final formData = FormData.fromMap(fields);
      for (final f in files) {
        formData.files.add(MapEntry(
          f.$1,
          MultipartFile.fromBytes(f.$2, filename: f.$3, contentType: DioMediaType.parse(f.$4)),
        ));
      }
      final response = await _dio.request<dynamic>(
        path,
        data: formData,
        options: Options(method: method, contentType: 'multipart/form-data'),
      );
      return fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Fetches a binary response (e.g. a generated PDF) as raw bytes. The auth
  /// token is attached via the interceptor like any other request.
  Future<List<int>> getBytes(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        queryParameters: queryParameters,
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data ?? const <int>[];
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Posts one file as multipart and returns the binary answer (e.g. a cleaned
  /// image). Auth is attached by the interceptor like any other request.
  Future<List<int>> postFileForBytes(
    String path, {
    required String field,
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    try {
      final formData = FormData.fromMap({
        field: MultipartFile.fromBytes(bytes, filename: filename, contentType: DioMediaType.parse(contentType)),
      });
      final response = await _dio.post<List<int>>(
        path,
        data: formData,
        options: Options(contentType: 'multipart/form-data', responseType: ResponseType.bytes),
      );
      return response.data ?? const <int>[];
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Opens a Server-Sent Events stream (used by the AI builder). Yields one
  /// [SseEvent] per server event until the response completes or the
  /// subscription is cancelled. The auth token is attached via the interceptor
  /// just like any other request.
  Stream<SseEvent> stream(
    String path, {
    String method = 'POST',
    dynamic data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async* {
    // Own a token when the caller didn't supply one, so we can abort the
    // underlying HTTP connection if the subscription is cancelled (otherwise dio
    // keeps the SSE socket open until the server finishes).
    final token = cancelToken ?? CancelToken();
    try {
      final response = await _dio.request<ResponseBody>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: token,
        options: Options(
          method: method,
          responseType: ResponseType.stream,
          headers: {'Accept': 'text/event-stream'},
          // SSE connections are long-lived; don't time out mid-stream.
          receiveTimeout: Duration.zero,
        ),
      );
      final body = response.data;
      if (body == null) return;
      yield* parseSseStream(body.stream.cast<List<int>>());
    } on DioException catch (e) {
      throw _handleDioError(await _withDecodedStreamBody(e));
    } finally {
      // Runs when the stream completes OR the subscription is cancelled — either
      // way, tear down the connection.
      if (!token.isCancelled) token.cancel();
    }
  }

  /// A `ResponseType.stream` request keeps an error body as a [ResponseBody];
  /// read and decode it so a 403's `detail.code` is not lost.
  Future<DioException> _withDecodedStreamBody(DioException e) async {
    final response = e.response;
    final data = response?.data;
    if (response == null || data is! ResponseBody) return e;
    dynamic decoded;
    try {
      final text = await utf8.decodeStream(data.stream);
      decoded = text.isEmpty ? null : jsonDecode(text);
    } catch (_) {
      decoded = null;
    }
    return e.copyWith(
      response: Response<dynamic>(
        requestOptions: response.requestOptions,
        data: decoded,
        statusCode: response.statusCode,
        statusMessage: response.statusMessage,
        headers: response.headers,
      ),
    );
  }

  ApiException _handleDioError(DioException error) {
    final data = error.response?.data;
    final detail = data is Map ? data['detail'] : null;
    if (detail is Map && detail['code'] is String) {
      final detailMessage = detail['message'];
      return ApiException(
        message: detailMessage is String && detailMessage.isNotEmpty
            ? detailMessage
            : _handleBadResponse(error),
        statusCode: error.response?.statusCode,
        response: data,
        code: detail['code'] as String,
        feature: detail['feature'] as String?,
      );
    }
    final message = switch (error.type) {
      DioExceptionType.connectionTimeout => 'Connection timeout',
      DioExceptionType.sendTimeout => 'Send timeout',
      DioExceptionType.receiveTimeout => 'Receive timeout',
      DioExceptionType.badResponse => _handleBadResponse(error),
      DioExceptionType.badCertificate => 'Bad SSL certificate',
      _ => 'Network error: ${error.message}',
    };

    return ApiException(
      message: message,
      statusCode: error.response?.statusCode,
      response: error.response?.data,
    );
  }

  String _handleBadResponse(DioException error) {
    final statusCode = error.response?.statusCode;
    final errorMessage = _extractErrorMessage(error.response?.data);

    return switch (statusCode) {
      400 => 'Bad request: $errorMessage',
      401 => 'Unauthorized',
      403 => 'Forbidden',
      404 => 'Not found',
      409 => 'Conflict: $errorMessage',
      422 => 'Validation error: $errorMessage',
      500 => 'Server error',
      _ => 'HTTP $statusCode: $errorMessage',
    };
  }

  /// FastAPI returns errors as `{"detail": "..."}` or, for validation
  /// failures, `{"detail": [{"msg": "...", "loc": [...]}, ...]}`. Fall back to
  /// the older `message`/`error` keys for anything non-FastAPI.
  String _extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final detail = data['detail'] ?? data['message'] ?? data['error'];
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] != null) {
          return first['msg'].toString();
        }
        return detail.join(', ');
      }
      if (detail != null) return detail.toString();
    }
    return 'Unknown error';
  }
}

/// Attaches the bearer token to every outgoing request and routes 401s to a
/// single [onUnauthorized] callback.
class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._tokenGetter, this._onUnauthorized);

  final String? Function() _tokenGetter;
  final void Function()? _onUnauthorized;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenGetter();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Only fire for a genuine authenticated-session 401. Auth-path 401s (a
    // failed login / dead refresh) are terminal and must not force-navigate.
    if (err.response?.statusCode == 401 &&
        !ApiClient._isAuthPath(err.requestOptions.path)) {
      _onUnauthorized?.call();
    }
    handler.next(err);
  }
}

/// Adds `X-Client-Platform` and `X-App-Version` to every request (the backend
/// treats both as optional, so older builds without them keep working).
class _ClientInfoInterceptor extends Interceptor {
  _ClientInfoInterceptor(this._platform, this._version);

  final String? Function() _platform;
  final Future<String?> Function() _version;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final platform = _platform();
    if (platform != null) options.headers['X-Client-Platform'] = platform;
    final version = await _version();
    if (version != null) options.headers['X-App-Version'] = version;
    handler.next(options);
  }
}

class _LanguageInterceptor extends Interceptor {
  _LanguageInterceptor(this._language);

  final String Function() _language;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = _language();
    handler.next(options);
  }
}

/// Logs a failed call of the bare refresh Dio — `/auth/refresh` or the replay
/// after it — by method, path and status (or error type) only: never a body, a
/// header or a token (room-types QA 2026-12-03, K14: refresh left no trace).
class _RefreshErrorLogInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final o = err.requestOptions;
    final status = err.response?.statusCode;
    ApiClient.refreshErrorLog(
      'refresh client: ${o.method} ${o.path} failed '
      '(${status != null ? 'HTTP $status' : err.type.name})',
    );
    handler.next(err);
  }
}

class _LoggingInterceptor extends Interceptor {
  static final _logger = Logger();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.i(
      'REQUEST: ${options.method} ${options.path}',
      error: options.queryParameters.isEmpty
          ? null
          : 'Query: ${options.queryParameters}',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.i(
      'RESPONSE: ${response.statusCode} ${response.requestOptions.path}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e(
      'ERROR: ${err.requestOptions.path}',
      error: err.message,
      stackTrace: err.stackTrace,
    );
    handler.next(err);
  }
}
