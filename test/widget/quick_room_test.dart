import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_uz.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_persistence_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/room_setup/quick_room_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/room_setup/room_wizard_screen.dart';

final l10n = AppLocalizationsUz();

/// Saves instantly and records that it was asked to.
class _FakePersistence extends RoomPersistenceNotifier {
  _FakePersistence(super.ref);
  int saves = 0;
  String? name;
  @override
  void setNewProjectName(String? name) {
    this.name = name;
    super.setNewProjectName(name);
  }

  @override
  Future<void> ensurePersisted({RoomCreate? override}) async {
    saves++;
    state = AsyncValue.data(PersistedRoom(
      clientRoomId: 'c',
      room: RoomOut(
        id: 'r42',
        apartmentId: 'a',
        name: 'x',
        updatedAt: DateTime(2026),
      ),
    ));
  }
}

Object? _wizardExtra;

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  String? type = 'yotoqxona',
  double? height = 2.7,
  bool newProject = false,
}) async {
  await tester.binding.setSurfaceSize(const Size(500, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  _wizardExtra = null;
  final container = ProviderContainer(overrides: [
    roomPersistenceProvider.overrideWith(_FakePersistence.new),
  ]);
  addTearDown(container.dispose);
  if (newProject) container.read(roomPersistenceProvider.notifier).startNewProject();
  final router = GoRouter(routes: [
    GoRoute(
      path: '/',
      builder: (_, _) =>
          QuickRoomScreen(initialType: type, initialHeight: height),
    ),
    GoRoute(
      path: '/estimation/e1',
      builder: (_, _) => const Scaffold(body: Text('E1')),
    ),
    GoRoute(
      path: '/setup/draw',
      builder: (_, _) => const Scaffold(body: Text('DRAW')),
    ),
    GoRoute(
      path: '/wizard',
      builder: (_, state) {
        _wizardExtra = state.extra;
        return const Scaffold(body: Text('WIZARD'));
      },
    ),
    GoRoute(
      path: '/studio/:id',
      builder: (_, state) =>
          Scaffold(body: Text('STUDIO ${state.pathParameters['id']}')),
    ),
  ]);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
    ),
  ));
  await tester.pumpAndSettle();
  return container;
}

String _field(WidgetTester tester, Key key) =>
    tester.widget<TextField>(find.byKey(key)).controller!.text;

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('width, length and height are asked on one screen', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text(l10n.quickRoomWidth), findsOneWidget);
    expect(find.text(l10n.quickRoomLength), findsOneWidget);
    expect(find.text(l10n.quickRoomHeight), findsOneWidget);
    // A bedroom starts at the web wizard's usual size, 3.5 × 4.0, at 2.7 m.
    expect(_field(tester, QuickRoomScreen.widthKey), '3.5');
    expect(_field(tester, QuickRoomScreen.lengthKey), '4.0');
    expect(_field(tester, QuickRoomScreen.heightKey), '2.7');
    expect(find.text('14.0 m²'), findsOneWidget);
  });

  testWidgets('+ grows the width by 10 cm and the area follows', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byKey(QuickRoomScreen.widthPlusKey));
    await tester.pumpAndSettle();
    expect(_field(tester, QuickRoomScreen.widthKey), '3.6');
    expect(find.text('14.4 m²'), findsOneWidget);
  });

  testWidgets('a size out of range says why and the Studio waits', (
    tester,
  ) async {
    await _pump(tester);
    await tester.enterText(find.byKey(QuickRoomScreen.widthKey), '25');
    await tester.pumpAndSettle();
    expect(find.text(l10n.quickRoomOutOfRange('1', '10')), findsOneWidget);
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text(l10n.quickRoomStartDesign),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a typed comma decimal is read as metres', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byKey(QuickRoomScreen.lengthKey), '5,5');
    await tester.pumpAndSettle();
    expect(find.text('19.3 m²'), findsOneWidget); // 3.5 × 5.5 = 19.25
  });

  testWidgets('picking a type on an untouched room takes its usual size', (
    tester,
  ) async {
    await _pump(tester, type: null, height: null);
    await tester.tap(find.byKey(const ValueKey('roomType_hammom')));
    await tester.pumpAndSettle();
    expect(_field(tester, QuickRoomScreen.widthKey), '2.0');
    expect(_field(tester, QuickRoomScreen.lengthKey), '2.5');
  });

  testWidgets('a height chip sets the height', (tester) async {
    await _pump(tester);
    await _tapText(tester, '3.0');
    expect(_field(tester, QuickRoomScreen.heightKey), '3.0');
  });

  testWidgets('the form has no «Smetani ko\'rish» button, only the Studio', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text("Smetani ko'rish"), findsNothing);
    expect(find.text(l10n.quickRoomStartDesign), findsOneWidget);
  });

  testWidgets('"Bezashni boshlash" saves the room and opens the Studio', (
    tester,
  ) async {
    final container = await _pump(tester);
    await tester.enterText(find.byKey(QuickRoomScreen.widthKey), '3.2');
    await tester.pumpAndSettle();
    await _tapText(tester, l10n.quickRoomStartDesign);
    expect(find.textContaining('STUDIO r42'), findsOneWidget);
    final plan = container.read(activeRoomPlanProvider)!;
    expect(plan.isAxisAlignedRect, isTrue);
    expect(plan.boundingSize.width, closeTo(3.2, 1e-9));
    expect(plan.boundingSize.length, closeTo(4.0, 1e-9));
    expect(plan.ceilingHeightM, closeTo(2.7, 1e-9));
    expect(plan.roomType, 'yotoqxona');
    final fake =
        container.read(roomPersistenceProvider.notifier) as _FakePersistence;
    expect(fake.saves, 1);
  });

  testWidgets('a room that is not a rectangle goes to the drawing', (
    tester,
  ) async {
    await _pump(tester);
    await _tapText(tester, l10n.quickRoomDrawShape);
    expect(find.text('DRAW'), findsOneWidget);
  });

  testWidgets('doors and windows open the wall steps with these sizes', (
    tester,
  ) async {
    await _pump(tester);
    await _tapText(tester, l10n.quickRoomOpenings);
    expect(find.text('WIZARD'), findsOneWidget);
    final seed = _wizardExtra! as WizardSeed;
    expect(seed.width, 3.5);
    expect(seed.length, 4.0);
    expect(seed.height, 2.7);
    expect(seed.roomType, 'yotoqxona');
  });

  // Room-types QA 2026-12-03 (K10): the project's name was never asked.
  testWidgets('a new project asks for its name', (tester) async {
    final c = await _pump(tester, newProject: true);
    expect(find.byKey(QuickRoomScreen.projectNameKey), findsOneWidget);
    await tester.enterText(find.byKey(QuickRoomScreen.projectNameKey), 'Dacha');
    await tester.pumpAndSettle();
    final p = c.read(roomPersistenceProvider.notifier) as _FakePersistence;
    expect(p.name, 'Dacha');
  });

  testWidgets('a room added to a project asks no project name', (tester) async {
    await _pump(tester);
    expect(find.byKey(QuickRoomScreen.projectNameKey), findsNothing);
  });
}
