
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../config/app_config.dart';
import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../services/pdf_share_service.dart';
import '../../widgets/common/error_view.dart';
import 'eager_web_view.dart';
import 'external_link.dart';
import 'haptic_bridge.dart';
import 'projects_refresh_on_leave.dart';
import 'studio_overlay_back.dart';
import 'studio_auth_gate.dart';
import 'studio_back_button.dart';
import 'studio_direct_load.dart';
import 'studio_freshness.dart';
import 'studio_loading_overlay.dart';
import 'studio_session.dart';
import 'studio_tour_bridge.dart';
import 'webview_download.dart';
import 'webview_file_chooser.dart';

/// Embeds a web page from the React/Three.js frontend (the 3D Studio or the
/// room-capture wizard) in a WebView, authenticated as the current mobile user.
///
/// [path] is the frontend route to open once auth is bridged, e.g.
/// `/studio/{roomId}` or `/wizard`. [title] is the app-bar label.
///
/// Auth bridge: the web app authenticates via an HttpOnly `token` cookie
/// (sent to the API with `credentials: "include"`) and gates its routes on a
/// Zustand `uy-tamir-auth` localStorage flag. This screen reproduces both from
/// the mobile session — it sets the access-token cookie for the shared host
/// (cookies ignore port, so one cookie covers both the :5173 frontend and :8000
/// API), a matching `refresh_token` cookie so the studio's api.ts can silently
/// refresh past the access-token TTL, and seeds the localStorage flag before
/// navigating to [path].
class StudioWebViewScreen extends ConsumerStatefulWidget {
  const StudioWebViewScreen({
    required this.path,
    super.key,
  });

  /// Convenience constructor for a specific room's 3D Studio.
  // ignore: prefer_const_constructors_in_immutables
  ///
  /// [focus] opens the room on its own, without the flat's other rooms around
  /// it (the web studio's `?focus=1`).
  // ignore: prefer_const_constructors_in_immutables
  /// [aiPin] opens the studio's AI designer with that Pinterest pin already
  /// taken (the web studio's `?ai_pin=`), after "Share → Andoza AI".
  /// [place] is a shop's furniture id the studio puts into the room as it
  /// opens (the web studio's `?place=`), from "Xonamga qo'yish".
  StudioWebViewScreen.studio({
    required String roomId,
    bool focus = false,
    String? aiPin,
    String? place,
    String? phase,
    Key? key,
  }) : this(
         path: studioRoomPath(
           roomId,
           focus: focus,
           aiPin: aiPin,
           place: place,
           phase: phase,
         ),
         key: key,
       );

  /// The web room drawer (`/scan/draw`), «Xonani chizish». Once the room is
  /// closed the page goes on to the wizard (`/wizard?from=draw`, the ceiling
  /// height), which saves the room and opens its Studio — all in this one
  /// WebView, so the user ends up in the Studio as if opened from Home.
  const StudioWebViewScreen.draw({Key? key})
    : this(path: drawRoomPath, key: key);

  /// The frontend route to open (e.g. `/scan/draw`, `/studio/{roomId}`).
  final String path;

  @override
  ConsumerState<StudioWebViewScreen> createState() =>
      _StudioWebViewScreenState();
}

/// The web room drawer's route (andoza_ai#553).
const drawRoomPath = '/scan/draw';

/// Whether [url] is a page *outside* what this WebView hosts, i.e. the web
/// app has navigated away (back to `/projects`, `/login` on session end, the
/// `/apartments/...` menu entry, …), so the screen should return to the app.
///
/// Always hosted: the Studio itself and its tabs (`/studio`, `/studio/{id}`,
/// `/studio/{id}/{tab}`) and its smeta (`/smeta/{id}`, the 3D | Smeta
/// switch's other side, a top-level web route). With [drawFlow] (the screen
/// opened [drawRoomPath]) also the drawer and the wizard step it hands the
/// room to (`/wizard?from=draw`), which then opens the new room's Studio.
/// A null/empty URL returns false so a spurious url change never exits.
bool studioHasLeft(String? url, {bool drawFlow = false}) {
  if (url == null) return false;
  final uri = Uri.tryParse(url);
  final path = uri?.path ?? '';
  if (path.isEmpty) return false;
  if (path == '/studio' || path.startsWith('/studio/')) return false;
  if (path.startsWith('/smeta/')) return false;
  if (drawFlow) {
    if (path == drawRoomPath) return false;
    if (path == '/wizard' && uri!.queryParameters['from'] == 'draw') {
      return false;
    }
  }
  return true;
}

/// The studio path for a room: `?focus=1` opens it alone, `?ai_pin=` opens
/// the AI designer with a Pinterest pin, `?place=` puts a shop's furniture in,
/// `?phase=` opens it at that stage (a new room: [newRoomStudioPhase]).
String studioRoomPath(
  String roomId, {
  bool focus = false,
  String? aiPin,
  String? place,
  String? phase,
}) {
  final query = {
    if (focus) 'focus': '1',
    'ai_pin': ?aiPin,
    'place': ?place,
    'phase': ?phase,
  };
  return Uri(
    path: '/studio/$roomId',
    queryParameters: query.isEmpty ? null : query,
  ).toString();
}

/// The room a Studio [path] opens (`/studio/{roomId}…`), or null for any
/// other page (`/wizard`).
String? studioRoomIdOf(String path) {
  final segments = Uri.parse(path).pathSegments;
  return segments.length >= 2 && segments.first == 'studio' ? segments[1] : null;
}

/// Where the drawer's own ✕ lands inside the app: a page the WebView never
/// hosts, so reaching it closes the screen ([studioHasLeft]).
const drawExitPath = '/app-exit';

/// Puts a [drawExitPath] entry under the drawer in the WebView's history.
/// The drawer leaves with `navigate(-1)` (after its «leave?» question), and
/// as the WebView's first page there is nothing to go back to, so its ✕ did
/// nothing and iOS has no system back. Skipped when there is history already
/// (the bootstrap page, whose load also counts as leaving) or it is armed.
const drawExitArmJs = '''
(function () {
  if (window.__andozaDrawExit || history.length > 1) return;
  window.__andozaDrawExit = true;
  var here = location.pathname + location.search + location.hash;
  history.replaceState(history.state, '', '$drawExitPath');
  history.pushState(history.state, '', here);
})();
''';

/// Whether closing a screen that opened [path] and last showed [roomId]
/// should go Home: the draw flow once its room is saved.
bool leavesDrawFlowHome(String path, String? roomId) =>
    path == drawRoomPath && roomId != null;

/// The room a page path shows: `/studio/{id}…` or `/smeta/{id}`, else null.
String? roomIdOfPagePath(String path) {
  final segments = Uri.parse(path).pathSegments;
  if (segments.length < 2) return null;
  return segments.first == 'studio' || segments.first == 'smeta'
      ? segments[1]
      : null;
}

/// The stage the studio opens a brand-new room at, as the web wizard does
/// (andoza_ai `newRoomStudioPath`): a bathroom or a kitchen at Quvurlar, the
/// pipes laid before the plaster; every other room at Suvoq. Without it the
/// studio opens on the finished room (mobile QA 2026-11-18, andoza_ai#318).
String newRoomStudioPhase(String? roomType) =>
    roomType == 'hammom' || roomType == 'oshxona' ? 'quvurlar' : 'suvoq';

/// [url] as the debug log shows it: room ids become `:id`, and only the
/// stage and the app's own flags keep their values (`?phase=`, `?app=`,
/// `?lang=`, `?focus=`); a pin or furniture id shows as `…`. Used to see
/// where the Studio WebView went when a room opens at the wrong stage
/// (mobile QA 2026-11-18). Never logs bodies, tokens or cookies.
String studioLogUrl(String? url) {
  final uri = Uri.tryParse(url ?? '');
  if (uri == null || uri.path.isEmpty) return '?';
  final path = uri.pathSegments
      .map((s) => RegExp(r'^[0-9a-fA-F-]{8,}$').hasMatch(s) ? ':id' : s)
      .join('/');
  const shown = {'phase', 'app', 'lang', 'focus'};
  final query = uri.queryParameters.entries
      .map((e) => '${e.key}=${shown.contains(e.key) ? e.value : '…'}')
      .join('&');
  return '/$path${query.isEmpty ? '' : '?$query'}';
}

/// The web page to open for [path]. `app=1` tells the page it is inside the
/// app, so it hides its own back button — this screen draws one over the page.
/// `lang=` opens it in the app's language rather than the account's or the
/// phone's; the page then saves that language on the account.
String studioPageUrl(String base, String path, {String? language}) {
  final sep = path.contains('?') ? '&' : '?';
  final lang = language == null
      ? ''
      : '&lang=${Uri.encodeQueryComponent(language)}';
  return '$base$path${sep}app=1$lang';
}

/// The colour at the bottom of the web studio's 3D view.
const _studioFloorColor = Color(0xFF0F1B2A);

/// The room drawer's background at its bottom edge (a gradient, which the
/// page-colour probe cannot read).
const _drawerFloorColor = Color(0xFF1D1A2E);

/// The first opaque background colour from the element at the page's bottom
/// middle up to the root, as CSS gives it ("rgb(237, 227, 250)").
const _bottomColorJs = '''
(function () {
  var el = document.elementFromPoint(window.innerWidth / 2, window.innerHeight - 2);
  for (; el; el = el.parentElement) {
    var c = getComputedStyle(el).backgroundColor;
    if (c && c !== 'transparent' && !/rgba\\(.*,\\s*0\\)\$/.test(c)) return c;
  }
  return '';
})()
''';

/// The colour in a CSS `rgb(r, g, b)` / `rgba(r, g, b, a)` string (quotes
/// around it allowed, as a WebView may return them), or null.
Color? parseCssRgb(String css) {
  final m = RegExp(r'rgba?\((\d+),\s*(\d+),\s*(\d+)').firstMatch(css);
  if (m == null) return null;
  return Color.fromARGB(
    255,
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3)!),
  );
}

/// Fetches the studio's current `index.html` (public, no auth), or null on any
/// failure. A variable so tests can stand in for the network.
Future<String?> Function(String url) fetchStudioIndexHtml = (url) async {
  try {
    final res = await Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
      responseType: ResponseType.plain,
      headers: {'Cache-Control': 'no-cache'},
    )).get<String>(url);
    return res.data;
  } catch (_) {
    return null;
  }
};

class _StudioWebViewScreenState extends ConsumerState<StudioWebViewScreen>
    with WidgetsBindingObserver {
  // Nullable + built synchronously in _init before any await, so build() never
  // reads it uninitialised (a late field would throw LateInitializationError on
  // the first frame, before the async cookie/setup completes).
  WebViewController? _controller;
  bool _seeded = false;
  // True once the studio route itself has finished loading. Until then, any
  // bounce to /login is the expected pre-seed guard redirect and must be
  // ignored; only a /login navigation *after* this point means the web
  // session ended or the user exited, and should return us to the native app.
  bool _studioReady = false;
  // Guards against firing the return-to-app navigation more than once.
  bool _exiting = false;
  bool _loading = true;
  String? _error;
  // Whether the page shown is the 3D studio itself (`/studio/...`), not the
  // smeta (`/smeta/...`), whose title sits where the back button would.
  bool _onStudioPage = true;
  // The web tour is open: its blur covers the page, so our Back hides too.
  bool _tourOpen = false;

  /// A back press is asking the page whether an overlay is open.
  bool _backBusy = false;
  // The colour of the strip under the page, matched to the page's bottom.
  Color _bottomColor = _studioFloorColor;
  // The room the page shows (`/studio/{id}`, `/smeta/{id}`): from the path
  // the screen opened, then from where the page went (the draw flow opens a
  // room it has just saved).
  late String? _roomId = studioRoomIdOf(widget.path);
  // Counts [_pageChanged] calls, so a slow one (it waits for the page to draw)
  // cannot overwrite what a later one found.
  int _pageSeq = 0;

  String get _targetUrl => studioPageUrl(
    AppConfig.studioBaseUrl,
    widget.path,
    language: ref.read(localeProvider).languageCode,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The start mark for load timing (route push → this → `loaded`).
    if (kDebugMode) debugPrint('StudioWebView: route ${studioLogUrl(widget.path)}');
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _reloadIfStale();
  }

  // True while a freshness check runs, so quick resume/pause cycles do not
  // stack up requests.
  bool _checkingFresh = false;

  /// Back from the background: if a deploy happened while the Studio sat open,
  /// the page still runs the old build (see studio_freshness.dart). Compare it
  /// with the server's current entry script and reload the page when it is
  /// older. The Studio saves edits as they happen, so the reload keeps them.
  Future<void> _reloadIfStale() async {
    final controller = _controller;
    if (controller == null || !_studioReady || _checkingFresh) return;
    _checkingFresh = true;
    try {
      String? loaded;
      try {
        loaded = (await controller.runJavaScriptReturningResult(
          studioLoadedEntryJs,
        ))
            .toString();
      } catch (_) {
        return;
      }
      final html = await fetchStudioIndexHtml('${AppConfig.studioBaseUrl}/');
      if (!mounted || controller != _controller) return;
      if (studioIsStale(loaded: loaded, serverHtml: html)) {
        debugPrint('StudioWebView: new web build deployed, reloading the page');
        await controller.reload();
      }
    } finally {
      _checkingFresh = false;
    }
  }

  void _init() {
    final auth = ref.read(authStateProvider);
    if (auth is! AuthAuthenticated) {
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(context)!.studioLoginRequired;
      });
      return;
    }

    // Construct the controller synchronously so build() always has one; the
    // first load is kicked off from _bootstrap once the cookie is set.
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(DesignTokens.white)
      // "Download PDF" and other blob downloads: see webview_download.dart.
      ..addJavaScriptChannel(
        webDownloadChannel,
        onMessageReceived: (m) => _shareDownload(m.message),
      )
      // A guest tapped a paid/identity feature: see studio_auth_gate.dart.
      ..addJavaScriptChannel(
        studioAuthGateChannel,
        onMessageReceived: (m) => _onAuthGate(m.message),
      )
      // A buzz from the room drawer: see haptic_bridge.dart.
      ..addJavaScriptChannel(
        hapticChannel,
        onMessageReceived: (m) => playWebHaptic(m.message),
      )
      // A map, Telegram or product link from the smeta: see external_link.dart.
      ..addJavaScriptChannel(
        externalLinkChannel,
        onMessageReceived: (m) => openExternalLink(m.message),
      )
      // The Studio tour's open/closed state: see studio_tour_bridge.dart.
      ..addJavaScriptChannel(
        studioTourChannel,
        onMessageReceived: (m) {
          final open = studioTourOpenFromMessage(m.message);
          if (open != null && open != _tourOpen && mounted) {
            setState(() => _tourOpen = open);
          }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          // The WebView is meant to host ONLY the 3D Studio. Intercept a *hard*
          // navigation that leaves the studio (e.g. the web app's back button →
          // /projects, or `window.location = '/login'` on session end): cancel
          // it and pop back to the native app instead of stranding the user on
          // a web page inside the WebView. Studio sub-pages (the tabs, e.g.
          // /studio/{id}/mebelirovka) stay in the WebView.
          onNavigationRequest: (request) {
            // Origin containment: this WebView runs with JavaScript enabled and
            // is seeded with the user's auth cookies, so it must never follow a
            // main-frame navigation to a foreign host (e.g. an open-redirect to
            // https://evil.com/studio/x, which the old path-only check would
            // have happily kept in-WebView with the tokens attached). Anything
            // off the studio origin is blocked outright.
            if (request.isMainFrame && !isAllowedStudioUrl(request.url)) {
              debugPrint(
                'StudioWebView: blocked off-origin navigation to '
                '${request.url}',
              );
              return NavigationDecision.prevent;
            }
            if (_studioReady &&
                request.isMainFrame &&
                _hasLeftStudio(request.url)) {
              _returnToApp();
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          // Client-side (SPA / React Router) navigations — the studio back
          // button (→ /projects), an in-app logout (→ /login), etc. — don't
          // fire a navigation request, they only change the URL. Catch them
          // here so leaving the studio still returns the user to the native app.
          onUrlChange: (change) {
            if (kDebugMode) {
              debugPrint('StudioWebView: at ${studioLogUrl(change.url)}');
            }
            // The drawer's exit entry: arming it passes through it too (a
            // replaceState then a pushState back), so leave only if the page
            // is still there a moment later — its ✕ went back to it.
            if (_studioReady &&
                Uri.tryParse(change.url ?? '')?.path == drawExitPath) {
              _leaveIfStillAtDrawExit();
              return;
            }
            if (_studioReady && _hasLeftStudio(change.url)) {
              _returnToApp();
              return;
            }
            // Before the studio is up, the URL only bounces through the
            // bootstrap pages ('/', /login); the studio's own load reports it.
            if (_studioReady) _pageChanged(change.url);
          },
          onPageFinished: (url) async {
            if (kDebugMode) {
              debugPrint('StudioWebView: loaded ${studioLogUrl(url)}');
            }
            // Opened via the bootstrap page (no document-start script): on its
            // load, seed the auth flag then navigate to the studio route (now
            // past the RequireAuth guard).
            if (!_seeded) {
              _seeded = true;
              // The field is assigned before any page load fires this callback.
              await _controller!.runJavaScript(studioAuthSeedJs(auth.user));
              if (kDebugMode) {
                debugPrint('StudioWebView: open ${studioLogUrl(_targetUrl)}');
              }
              await _controller!.loadRequest(Uri.parse(_targetUrl));
              return;
            }
            // Arm the leave-studio exit ONLY once an actual studio page has
            // finished loading. During bootstrap the origin root bounces
            // through '/', /projects and /login (multiple pageFinished events);
            // those must not arm the exit, or the next bounce would pop us
            // straight back out before the studio ever renders.
            if (!_hasLeftStudio(url) && !_studioReady) {
              _studioReady = true;
            }
            if (mounted && _loading) setState(() => _loading = false);
            if (_studioReady) {
              _controller?.runJavaScript(webDownloadHookJs).catchError((_) {});
              if (Uri.tryParse(url)?.path == drawRoomPath) {
                _controller?.runJavaScript(drawExitArmJs).catchError((_) {});
              }
              _pageChanged(url);
            }
          },
          onWebResourceError: (err) {
            // Ignore sub-resource errors and cancelled navigations; only
            // surface a hard main-frame fail.
            if (isStudioLoadFailure(err)) {
              if (mounted) {
                setState(() {
                  _loading = false;
                  _error = AppLocalizations.of(context)!
                      .studioLoadFailed(err.description);
                });
              }
            }
          },
        ),
      );
    // Android's WebView ignores <input type="file"> unless the app answers it,
    // so every Studio image upload did nothing there. iOS has its own picker.
    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setOnShowFileSelector(
        (params) => answerFileSelector(
          acceptTypes: params.acceptTypes,
          multiple: params.mode == FileSelectorMode.openMultiple,
          capture: params.isCaptureEnabled,
          chooseSource: _chooseImageSource,
          pick: pickWithImagePicker,
        ),
      );
    }
    setState(() => _controller = controller);
    _bootstrap(auth, controller);
  }

  Future<void> _onAuthGate(String message) async {
    final controller = _controller;
    if (controller == null || !mounted) return;
    await onStudioAuthGate(
      context,
      message,
      readAuth: () => ref.read(authStateProvider),
      storage: ref.read(secureStorageProvider),
      runJavaScript: controller.runJavaScript,
      reopen: () => controller.loadRequest(Uri.parse(_targetUrl)),
    );
  }

  /// Follows the page shown: the back button only over the 3D studio, and
  /// the strip under the page in that page's bottom colour.
  Future<void> _pageChanged(String? url) async {
    final path = Uri.tryParse(url ?? '')?.path;
    if (path == null || path.isEmpty) return;
    final seq = ++_pageSeq;
    final onStudio = path.startsWith('/studio');
    final roomId = roomIdOfPagePath(path);
    var color = _studioFloorColor;
    if (path == drawRoomPath) {
      color = _drawerFloorColor;
    } else if (!onStudio) {
      // A client-side route change lands before the new page has drawn.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      color = await _pageBottomColor() ?? DesignTokens.white;
    }
    if (!mounted || seq != _pageSeq) return;
    setState(() {
      _onStudioPage = onStudio;
      _bottomColor = color;
      if (roomId != null) _roomId = roomId;
      // The tour lives on the 3D page only; elsewhere it cannot be open.
      // (Not reset on the 3D page: its `open` can arrive before pageFinished.)
      if (!onStudio) _tourOpen = false;
    });
  }

  /// The background colour at the bottom middle of the page, or null.
  Future<Color?> _pageBottomColor() async {
    final controller = _controller;
    if (controller == null) return null;
    try {
      final result = await controller.runJavaScriptReturningResult(
        _bottomColorJs,
      );
      return parseCssRgb(result.toString());
    } catch (_) {
      return null;
    }
  }

  /// Opens the share sheet for a file the page downloaded.
  Future<void> _shareDownload(String message) async {
    final download = parseWebDownload(message);
    if (download == null || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : const Rect.fromLTWH(0, 0, 1, 1);
    try {
      await shareFileBytes(
        download.bytes,
        fileName: download.fileName,
        mimeType: download.mimeType,
        origin: origin,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.estimatePdfFailed('$e')),
        ),
      );
    }
  }

  /// Camera or gallery, for an image upload in the Studio (Android).
  Future<ImageSource?> _chooseImageSource() {
    if (!mounted) return Future.value();
    final l10n = AppLocalizations.of(context)!;
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.addProductCamera),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.addProductGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _bootstrap(
    AuthAuthenticated auth,
    WebViewController controller,
  ) async {
    // The studio URL straight away when the auth flag can go in as a
    // document-start script; else a static page on the origin first, so the
    // flag is written on its pageFinished (see studio_direct_load.dart).
    final first = await prepareStudioFirstLoad(
      webViewId: studioWebViewId(controller),
      user: auth.user,
      seedCookies: () => seedStudioCookies(auth, ref.read(secureStorageProvider)),
      targetUrl: _targetUrl,
      baseUrl: AppConfig.studioBaseUrl,
    );
    if (!mounted || controller != _controller) return;
    if (first != studioBootstrapUri(AppConfig.studioBaseUrl)) _seeded = true;
    await controller.loadRequest(first);
  }

  Future<void> _leaveIfStillAtDrawExit() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final url = await _controller?.currentUrl();
    if (!mounted) return;
    if (Uri.tryParse(url ?? '')?.path == drawExitPath) _returnToApp();
  }

  /// See [studioHasLeft]; the draw flow when this screen opened the drawer.
  bool _hasLeftStudio(String? url) =>
      studioHasLeft(url, drawFlow: widget.path == drawRoomPath);

  /// Leave the WebView and return to the native app. Pops the studio route
  /// when it was pushed (e.g. from E1); otherwise (entered via `context.go`
  /// from the wizard) falls back to the native home. Runs at most once, and is
  /// deferred so it never mutates navigation from inside a WebView callback.
  ///
  /// Also fires the Studio's client-side room-thumbnail capture first: when
  /// the exit is a client-side SPA navigation (`onUrlChange`), the studio's
  /// own React unmount effect already captures the thumbnail on its own, so
  /// this is a harmless no-op duplicate. But when the exit instead comes from
  /// this WebView being torn down natively (app-bar back, system back
  /// gesture — see [_onWillPop]), that unmount effect never runs, so this is
  /// the only chance to grab the canvas before it's gone.
  void _returnToApp() {
    if (_exiting || !mounted) return;
    _exiting = true;
    _captureThumbnail();
    Future.microtask(_leave);
  }

  /// Closes the screen: back to whoever pushed it, or Home. A drawn room
  /// that has been saved (the flow reached its Studio) goes Home instead:
  /// the form or scanner that opened the drawer is done with, and Home
  /// lists the new room.
  void _leave() {
    if (!mounted) return;
    if (leavesDrawFlowHome(widget.path, _roomId) || !context.canPop()) {
      context.go('/');
    } else {
      context.pop();
    }
  }

  /// Fire-and-forget: asks the Studio page to capture+upload the current
  /// room's thumbnail, if it's exposed `window.__captureRoomThumbnail` (see
  /// frontend/src/pages/studio/three-d/useCanvasCapture.ts). No-op on pages
  /// that never define it (e.g. not a 3D-view route, or JS not yet loaded).
  void _captureThumbnail() {
    _controller
        ?.runJavaScript('window.__captureRoomThumbnail?.();')
        .catchError((_) {});
  }

  /// Intercepts the back button over the page and the system back gesture — both go
  /// through the Navigator's pop, which this blocks (`canPop: false`) so the
  /// thumbnail capture can fire before the WebView is torn down. Without
  /// this, only an in-studio (web) navigation away triggers a capture (via
  /// the web app's own unmount effect); a native back exit would otherwise
  /// skip it entirely.
  ///
  /// Back with the estimate overlay open (`?smeta=1`) closes the overlay, both
  /// for system back and for the ← over the page ([closeStudioOverlayOnBack]).
  Future<void> _onBackPressed() async {
    if (_exiting || _backBusy) return;
    // System Back while the tour is open ends the tour, like its Skip.
    if (_tourOpen) {
      _controller?.runJavaScript(studioTourSkipJs).catchError((_) {});
      setState(() => _tourOpen = false);
      return;
    }
    final controller = _controller;
    if (controller != null) {
      _backBusy = true;
      try {
        if (await closeStudioOverlayOnBack(WebViewStudioHistory(controller))) return;
      } catch (_) {
        // A WebView that cannot answer: leave as before.
      } finally {
        _backBusy = false;
      }
      if (!mounted || _exiting) return;
    }
    _exiting = true;
    _captureThumbnail();
    // Fire-and-forget capture needs a brief head start before the WebView
    // (and its canvas) is destroyed; the delay is imperceptible to the user.
    Future.delayed(const Duration(milliseconds: 150), _leave);
  }

  @override
  Widget build(BuildContext context) {
    // Rooms added here must show on the project cards once the user is back.
    return ProjectsRefreshOnLeave(roomId: _roomId, child: PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _onBackPressed();
      },
      // No app bar: the page gets the whole screen under the status bar
      // (the web studio has its own toolbar). Its left end is free, so the way
      // out sits there.
      child: Scaffold(
        backgroundColor: DesignTokens.white,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    if (_error == null && _controller != null)
                      EagerWebView(controller: _controller!),
                    // Opaque until the studio page paints: nothing the WebView
                    // draws before it (a blank or bootstrap page) shows.
                    if (_loading && _error == null)
                      const Positioned.fill(child: StudioLoadingOverlay()),
                    if (_error != null)
                      ErrorView(
                        message: _error!,
                        onRetry: _retry,
                        icon: Icons.view_in_ar_outlined,
                      ),
                    // Always offer a way out: the web page hides its own
                    // back button inside the app, and a Studio opened with
                    // `go` (e.g. from the room wizard) has nothing to pop.
                    // Not over the smeta page, whose title is there; its
                    // 3D/Smeta switch leads back, and system back works.
                    // Hidden while the web tour is open (it blurs the page).
                    if ((_onStudioPage && !_tourOpen) || _error != null)
                      Positioned(
                        top: DesignTokens.spacingSm,
                        left: DesignTokens.spacingXs,
                        child: StudioBackButton(onPressed: _onBackPressed),
                      ),
                  ],
                ),
              ),
            ),
            // The page stops above the home indicator (iOS) and the system
            // navigation bar (Android, drawn over the app edge to edge): the
            // studio's buttons sit at its bottom edge, and there a swipe went
            // home or the 3-button bar covered them. The strip is the 3D
            // view's floor colour (or the other page's bottom colour), so it
            // reads as part of the page.
            Container(
              height: MediaQuery.paddingOf(context).bottom,
              // White under the loading cover, not a dark strip below it.
              color: _loading && _error == null ? DesignTokens.white : _bottomColor,
            ),
          ],
        ),
      ),
    ));
  }

  void _retry() {
    setState(() {
      _error = null;
      _loading = true;
      _seeded = false;
      _studioReady = false;
      _exiting = false;
      _tourOpen = false;
      _controller = null;
    });
    _init();
  }
}
