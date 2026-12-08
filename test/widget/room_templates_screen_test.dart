import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/features/new_project/room_templates.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_uz.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/estimate_api_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_persistence_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/apartment_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/room_setup/room_templates_screen.dart';
import 'package:tamir_uy_mobile_flutter/utils/currency.dart';

final l10n = AppLocalizationsUz();

class _FakeRepo implements ApartmentRepository {
  _FakeRepo({this.fail = false});
  final bool fail;
  final rooms = <RoomCreate>[];

  @override
  Future<List<Apartment>> listApartments() async => const [];

  @override
  Future<Apartment> createApartment({
    required String name,
    String? address,
    String? developer,
  }) async {
    if (fail) throw Exception('offline');
    return Apartment(id: 'a1', userId: 'u', name: name, createdAt: DateTime(2026));
  }

  @override
  Future<RoomOut> createRoom(String apartmentId, RoomCreate body) async {
    rooms.add(body);
    return RoomOut(
      id: 'r${rooms.length}',
      apartmentId: apartmentId,
      name: body.name,
      updatedAt: DateTime(2026),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordingPersistence extends RoomPersistenceNotifier {
  _RecordingPersistence(super.ref, this.calls);
  final List<String> calls;
  @override
  void startNewProject() => calls.add('start');
  @override
  void continueCurrentProject() => calls.add('continue');
}

Estimate _estimate(String roomId, int total) => Estimate(
      id: 'e-$roomId',
      roomId: roomId,
      totalUzs: total,
      totalMin: total,
      totalMax: total,
      createdAt: DateTime(2026),
    );

String? _quickUri;

Future<(_FakeRepo, List<String>)> _pump(
  WidgetTester tester, {
  bool fail = false,
}) async {
  await tester.binding.setSurfaceSize(const Size(500, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  _quickUri = null;
  final repo = _FakeRepo(fail: fail);
  final calls = <String>[];
  final container = ProviderContainer(overrides: [
    apartmentRepositoryProvider.overrideWithValue(repo),
    roomPersistenceProvider.overrideWith(
      (ref) => _RecordingPersistence(ref, calls),
    ),
    estimatePreviewProvider.overrideWith(
      (ref, id) async => _estimate(id, 1000000 * int.parse(id.substring(1))),
    ),
  ]);
  addTearDown(container.dispose);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const RoomTemplatesScreen()),
    GoRoute(
      path: '/setup/quick',
      builder: (_, state) {
        _quickUri = state.uri.toString();
        return const Scaffold(body: Text('QUICK'));
      },
    ),
    GoRoute(
      path: '/setup/template-estimate',
      builder: (_, state) =>
          TemplateEstimateScreen(args: state.extra! as TemplateEstimateArgs),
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
  return (repo, calls);
}

void main() {
  testWidgets('shows the three flats and a room of every type', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text(l10n.templatesFlatHeader), findsOneWidget);
    for (final n in [1, 2, 3]) {
      expect(find.text(l10n.templatesFlatName(n)), findsOneWidget);
    }
    expect(find.text(l10n.templatesRoomHeader), findsOneWidget);
    expect(find.text(l10n.roomYotoqxona), findsOneWidget);
    expect(find.text(l10n.templatesApproxNote), findsOneWidget);
  });

  testWidgets('a single room opens the size form at its type and 2.7 m', (
    tester,
  ) async {
    await _pump(tester);
    await tester.ensureVisible(find.text(l10n.roomOshxona));
    await tester.tap(find.text(l10n.roomOshxona));
    await tester.pumpAndSettle();
    expect(find.text('QUICK'), findsOneWidget);
    expect(_quickUri, '/setup/quick?type=oshxona&h=2.7');
  });

  testWidgets('a flat creates its rooms and shows their estimate', (
    tester,
  ) async {
    final (repo, calls) = await _pump(tester);
    await tester.tap(find.text(l10n.templatesFlatName(2)));
    await tester.pumpAndSettle();
    expect(repo.rooms.length, kApartmentTemplates[1].rooms.length);
    // The flat is its own project; nothing is left pending for the next room.
    expect(calls, ['continue']);
    expect(find.text(l10n.templateEstimateTitle), findsOneWidget);
    // r1..r4 priced 1..4 mln: the total is their sum.
    expect(find.text(formatSom(10000000, l10n)), findsOneWidget);
    expect(find.text(formatSom(4000000, l10n)), findsOneWidget);
    expect(find.text(l10n.roomMehmonxona), findsOneWidget);
  });

  testWidgets('a failed flat says so and stays', (tester) async {
    await _pump(tester, fail: true);
    await tester.tap(find.text(l10n.templatesFlatName(1)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.templatesCreateFailed), findsOneWidget);
    expect(find.text(l10n.templatesFlatHeader), findsOneWidget);
  });
}
