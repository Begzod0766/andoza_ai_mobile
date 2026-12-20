import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/providers/estimate_provider.dart';

/// Review #05 (2026-12-20): a real server savings of 0 was replaced by the
/// local figure, so the banner promised savings the server said were none.
void main() {
  test('server says 0: show 0, not the local figure', () {
    final s = pickSavings(localSavings: 500000, backendSavingsUzs: 0);
    expect(s.amount, 0);
    expect(s.fromBackend, isTrue);
  });

  test('no server value (not saved, loading or failed): local figure', () {
    final s = pickSavings(localSavings: 500000, backendSavingsUzs: null);
    expect(s.amount, 500000);
    expect(s.fromBackend, isFalse);
  });

  test('server value present: it wins', () {
    final s = pickSavings(localSavings: 500000, backendSavingsUzs: 300000);
    expect(s.amount, 300000);
    expect(s.fromBackend, isTrue);
  });
}
