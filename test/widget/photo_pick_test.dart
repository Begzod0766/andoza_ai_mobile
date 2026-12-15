import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/photo_pick.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the keyboard is closed before the picker opens', (t) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: TextField(focusNode: focus))));
    focus.requestFocus();
    await t.pump();
    expect(focus.hasFocus, isTrue);
    bool? focusedAtPick;
    await t.runAsync(() => pickPhotoSafely((_) async {
          focusedAtPick = focus.hasFocus;
          return XFile.fromData(Uint8List(1), name: 'a.jpg');
        }, ImageSource.gallery));
    expect(focusedAtPick, isFalse);
  });

  test('a second tap while the picker is open does not open another', () async {
    final open = Completer<XFile?>();
    var calls = 0;
    Future<XFile?> pick(ImageSource _) {
      calls++;
      return open.future;
    }

    final first = pickPhotoSafely(pick, ImageSource.gallery);
    while (calls == 0) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    expect(await pickPhotoSafely(pick, ImageSource.gallery), isNull);
    open.complete(null);
    await first;
    expect(calls, 1);
  });

  test('a picker failure is reported, not swallowed', () async {
    await expectLater(
      pickPhotoSafely((_) => throw PlatformException(code: 'already_active'), ImageSource.gallery),
      throwsA(isA<PhotoPickFailed>()),
    );
    // ...and the next tap opens the picker again.
    var opened = false;
    await pickPhotoSafely((_) async {
      opened = true;
      return null;
    }, ImageSource.gallery);
    expect(opened, isTrue);
  });

  testWidgets('while the picker is starting, a spinner shows and blocks taps', (t) async {
    await t.pumpWidget(MaterialApp(home: Builder(builder: (context) => const Scaffold(body: Text('form')))));
    final context = t.element(find.text('form'));
    final open = Completer<XFile?>();
    final result = pickPhotoSafely((_) => open.future, ImageSource.gallery, context: context);
    await t.pump();
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(ModalBarrier), findsWidgets);
    open.complete(null);
    await t.pumpAndSettle();
    await result;
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
