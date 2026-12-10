import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/projects_refresh_on_leave.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/studio_webview_screen.dart';

/// QA andoza_ai#430 «C»: rooms added in the web Studio did not show on the
/// project card (1 room instead of 5) until the app was restarted — leaving
/// the Studio never fetched the project list again.
void main() {
  testWidgets('leaving the Studio fetches the project list again', (
    tester,
  ) async {
    var fetches = 0;
    final showStudio = ValueNotifier(true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apartmentsProvider.overrideWith((ref) async {
            fetches++;
            return const <Apartment>[];
          }),
        ],
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) {
              ref.watch(
                apartmentsProvider,
              ); // Home stays mounted under the Studio
              return ValueListenableBuilder<bool>(
                valueListenable: showStudio,
                builder: (_, show, _) => show
                    ? const ProjectsRefreshOnLeave(child: Text('studio'))
                    : const Text('home'),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(fetches, 1);

    showStudio.value = false;
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(fetches, 2);
  });

  test('the Studio path names the room whose smeta to refresh', () {
    expect(studioRoomIdOf('/studio/r1?phase=suvoq'), 'r1');
    expect(studioRoomIdOf(studioRoomPath('r2', focus: true)), 'r2');
    expect(studioRoomIdOf('/wizard'), isNull);
  });
}
