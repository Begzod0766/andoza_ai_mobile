import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/studio_overlay_back.dart';

/// A WebView history: [url] is what the page shows, [back] how many entries
/// lie behind it.
class _History implements StudioHistory {
  _History(this.url, {this.back = 1});

  String? url;
  int back;
  int goBacks = 0;

  @override
  Future<String?> currentUrl() async => url;

  @override
  Future<bool> canGoBack() async => back > 0;

  @override
  Future<void> goBack() async {
    goBacks++;
    back--;
  }
}

const _room = 'https://andozaai.uz/studio/r-1';

void main() {
  // andoza_ai#579: «Рассчитать» opens the estimate over the Studio as
  // `?smeta=1` on the same URL, and web history back closes it. Android
  // system back used to leave the whole Studio instead.
  test('back with the estimate open closes it and stays in the Studio', () async {
    final h = _History('$_room?smeta=1');
    expect(await closeStudioOverlayOnBack(h), isTrue);
    expect(h.goBacks, 1);
  });

  test('back with no overlay leaves the Studio as before', () async {
    final h = _History(_room, back: 3);
    expect(await closeStudioOverlayOnBack(h), isFalse);
    expect(h.goBacks, 0, reason: 'history back could step into the bootstrap page');
  });

  test('an estimate opened as the first page has nothing to go back to: leave', () async {
    final h = _History('$_room?smeta=1', back: 0);
    expect(await closeStudioOverlayOnBack(h), isFalse);
    expect(h.goBacks, 0);
  });

  test('only the Studio page counts, and only smeta=1', () async {
    expect(studioOverlayOpen('$_room?smeta=1'), isTrue);
    expect(studioOverlayOpen('$_room/plan?tab=x&smeta=1'), isTrue);
    expect(studioOverlayOpen('$_room?smeta=0'), isFalse);
    expect(studioOverlayOpen('https://andozaai.uz/smeta/r-1?smeta=1'), isFalse);
    expect(studioOverlayOpen(null), isFalse);
    expect(studioOverlayOpen('not a url'), isFalse);
  });
}
