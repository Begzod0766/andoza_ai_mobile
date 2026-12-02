import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/studio_back_button.dart';

/// QA K4: the Studio's way out was 40 pt while the Studio's own buttons are
/// 44 pt — the minimum touch target on iOS.
void main() {
  Future<void> pump(WidgetTester tester, VoidCallback onPressed) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                Positioned(
                  top: 8,
                  left: 4,
                  child: StudioBackButton(onPressed: onPressed),
                ),
              ],
            ),
          ),
        ),
      );

  testWidgets('is at least 44 x 44 pt', (tester) async {
    await pump(tester, () {});
    final size = tester.getSize(find.byType(StudioBackButton));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
  });

  testWidgets('a tap near its edge still counts', (tester) async {
    var taps = 0;
    await pump(tester, () => taps++);
    final rect = tester.getRect(find.byType(StudioBackButton));
    await tester.tapAt(rect.topLeft + const Offset(6, 22));
    expect(taps, 1);
  });

  testWidgets('says what it does to screen readers', (tester) async {
    await pump(tester, () {});
    expect(find.byTooltip('Back'), findsOneWidget);
  });
}
