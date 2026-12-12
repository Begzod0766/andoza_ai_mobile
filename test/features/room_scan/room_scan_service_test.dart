import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/models/captured_room.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_service.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late RoomScanService service;

  void mock(Future<Object?>? Function(MethodCall) handler) {
    messenger.setMockMethodCallHandler(RoomScanService.channel, handler);
  }

  setUp(() => service = RoomScanService(apiClient: ApiClient(baseUrl: 'http://test')));
  tearDown(() => messenger.setMockMethodCallHandler(RoomScanService.channel, null));

  group('checkSupport', () {
    test('reports supported', () async {
      mock((call) async {
        expect(call.method, 'isSupported');
        return <String, dynamic>{'supported': true, 'reason': null};
      });
      final s = await service.checkSupport();
      expect(s.supported, isTrue);
      expect(s.reason, isNull);
    });

    test('reports unsupported with a reason', () async {
      mock((call) async => <String, dynamic>{'supported': false, 'reason': 'no_lidar'});
      final s = await service.checkSupport();
      expect(s.supported, isFalse);
      expect(s.reason, 'no_lidar');
    });

    test('checkSupport reads multiRoom', () async {
      mock((call) async =>
          <String, dynamic>{'supported': true, 'reason': null, 'multiRoom': true});
      final s = await service.checkSupport();
      expect(s.multiRoom, isTrue);
    });

    test('checkSupport defaults multiRoom to false', () async {
      mock((call) async => <String, dynamic>{'supported': true, 'reason': null});
      final s = await service.checkSupport();
      expect(s.multiRoom, isFalse);
    });

    test('no native handler (Android) → not_implemented, never throws', () async {
      // No mock handler installed → MissingPluginException path.
      final s = await service.checkSupport();
      expect(s.supported, isFalse);
      expect(s.reason, 'not_implemented');
    });
  });

  group('scan', () {
    final sampleJson = jsonEncode(<String, dynamic>{
      'walls': <dynamic>[],
      'doors': <dynamic>[],
      'windows': <dynamic>[],
      'openings': <dynamic>[],
      'objects': <dynamic>[],
    });

    test('returns a parsed ScanResult', () async {
      mock((call) async {
        expect(call.method, 'scanRoom');
        // The scanner's texts travel with the call, in the app's language.
        expect(call.arguments, {
          'labels': {'cancel': 'Отмена'},
          'captureFrames': true,
        });
        return <String, dynamic>{
          'json': sampleJson,
          'usdzPath': '/tmp/scan.usdz',
          'version': 'roomplan-1',
        };
      });
      final r = await service.scan(labels: const {'cancel': 'Отмена'});
      expect(r, isNotNull);
      expect(r!.usdzPath, '/tmp/scan.usdz');
      expect(r.version, 'roomplan-1');
      expect(r.room.walls, isEmpty);
    });

    test('cancel → null', () async {
      mock((call) async => null);
      expect(await service.scan(labels: const {}), isNull);
    });

    test('busy → RoomScanException(busy)', () async {
      mock((call) async =>
          throw PlatformException(code: 'busy', message: 'already scanning'));
      await expectLater(
        service.scan(labels: const {}),
        throwsA(isA<RoomScanException>().having((e) => e.code, 'code', 'busy')),
      );
    });

    test('scan_failed → RoomScanException(scan_failed)', () async {
      mock((call) async => throw PlatformException(code: 'scan_failed'));
      await expectLater(
        service.scan(labels: const {}),
        throwsA(isA<RoomScanException>()
            .having((e) => e.code, 'code', 'scan_failed')),
      );
    });
  });

  group('scanRooms', () {
    final roomJson = jsonEncode(<String, dynamic>{
      'walls': <dynamic>[],
      'doors': <dynamic>[],
      'windows': <dynamic>[],
      'openings': <dynamic>[],
      'objects': <dynamic>[],
    });
    const labels = {'nextRoom': 'Next', 'finish': 'Finish', 'cancel': 'Cancel', 'roomN': 'Room {n}'};

    test('scanRooms parses every room', () async {
      mock((call) async {
        expect(call.method, 'scanRooms');
        expect((call.arguments as Map)['labels'], labels);
        return <String, dynamic>{
          'rooms': [
            {'json': roomJson, 'usdzPath': '/tmp/a.usdz'},
            {'json': roomJson, 'usdzPath': '/tmp/b.usdz'},
          ],
          'version': 'roomplan-1',
          'partial': false,
        };
      });
      final r = await service.scanRooms(labels: labels);
      expect(r!.rooms.length, 2);
      expect(r.partial, isFalse);
      expect(r.rooms[0].version, 'roomplan-1');
      expect(r.rooms[1].usdzPath, '/tmp/b.usdz');
    });

    test('scanRooms returns null on cancel', () async {
      mock((call) async => null);
      expect(await service.scanRooms(labels: labels), isNull);
    });

    test('scanRooms keeps partial', () async {
      mock((call) async => <String, dynamic>{
            'rooms': [
              {'json': roomJson, 'usdzPath': '/tmp/a.usdz'},
            ],
            'version': 'roomplan-1',
            'partial': true,
          });
      final r = await service.scanRooms(labels: labels);
      expect(r!.partial, isTrue);
      expect(r.rooms.length, 1);
    });

    test('scanRooms maps busy', () async {
      mock((call) async => throw PlatformException(code: 'busy'));
      await expectLater(
        service.scanRooms(labels: labels),
        throwsA(isA<RoomScanException>().having((e) => e.code, 'code', 'busy')),
      );
    });
  });

  group('scan mode (Oddiy / Real)', () {
    final sampleJson = jsonEncode(<String, dynamic>{'walls': <dynamic>[]});

    test('a simple scan asks the scanner not to take photos and keeps its mode', () async {
      mock((call) async {
        expect((call.arguments as Map)['captureFrames'], isFalse);
        return <String, dynamic>{'json': sampleJson, 'usdzPath': '/tmp/s.usdz'};
      });
      final r = await service.scan(labels: const {}, mode: ScanMode.simple);
      expect(r!.mode, ScanMode.simple);
    });

    test('scanRooms passes the mode to the scanner and to every room', () async {
      mock((call) async {
        expect(call.method, 'scanRooms');
        expect((call.arguments as Map)['captureFrames'], isFalse);
        return <String, dynamic>{
          'rooms': [
            {'json': sampleJson, 'usdzPath': '/tmp/a.usdz'},
          ],
        };
      });
      final r = await service.scanRooms(labels: const {}, mode: ScanMode.simple);
      expect(r!.rooms.single.mode, ScanMode.simple);
    });

    test('real is the default', () async {
      mock((call) async {
        expect((call.arguments as Map)['captureFrames'], isTrue);
        return <String, dynamic>{'json': sampleJson, 'usdzPath': '/tmp/s.usdz'};
      });
      expect((await service.scan(labels: const {}))!.mode, ScanMode.real);
    });

    test('upload sends scan_mode', () async {
      final api = _RecordingApi();
      final dir = await Directory.systemTemp.createTemp('scan');
      final file = File('${dir.path}/a.usdz')..writeAsBytesSync([1]);
      ScanResult withMode(ScanMode m) => ScanResult(
          room: parseCapturedRoom(const {}), rawJson: '{}', usdzPath: file.path,
          version: 'roomplan-1', mode: m);
      await RoomScanService(apiClient: api).upload('r1', withMode(ScanMode.simple));
      expect(api.fields?['scan_mode'], 'simple');
      await RoomScanService(apiClient: api).upload('r1', withMode(ScanMode.real));
      expect(api.fields?['scan_mode'], 'real');
    });

    test('a simple scan never sends photos, and its files are deleted', () async {
      final api = _RecordingApi();
      final dir = await Directory.systemTemp.createTemp('frames');
      final file = File('${dir.path}/a.jpg')..writeAsBytesSync([1, 2]);
      final scan = ScanResult(
        room: parseCapturedRoom(const {}),
        rawJson: '{}',
        usdzPath: '/tmp/x.usdz',
        version: 'roomplan-1',
        mode: ScanMode.simple,
        frames: [ScanFrame(path: file.path, camera: List<double>.filled(16, 0))],
      );
      expect(await RoomScanService(apiClient: api).uploadWallFrames('r1', scan), isFalse);
      expect(api.filesPath, isNull);
      expect(file.existsSync(), isFalse);
    });
  });

  group('upload scan_group', () {
    late _RecordingApi api;
    late ScanResult scan;

    setUp(() async {
      api = _RecordingApi();
      final dir = await Directory.systemTemp.createTemp('scan');
      final file = File('${dir.path}/a.usdz')..writeAsBytesSync([1, 2, 3]);
      scan = ScanResult(
        room: parseCapturedRoom(const {}),
        rawJson: '{}',
        usdzPath: file.path,
        version: 'roomplan-1',
      );
    });

    test('upload sends scan_group', () async {
      await RoomScanService(apiClient: api).upload('r1', scan, scanGroup: 'g1');
      expect(api.fields?['scan_group'], 'g1');
      expect(api.fields?['room_json'], '{}');
    });

    test('upload omits scan_group when null', () async {
      await RoomScanService(apiClient: api).upload('r1', scan);
      expect(api.fields!.containsKey('scan_group'), isFalse);
    });
  });

  group('uploadWallFrames', () {
    late Directory dir;
    late _RecordingApi api;

    // One 4 m wall on z = 0 facing +z; a camera 2 m in front looking at it.
    final room = parseCapturedRoom({
      'walls': [
        {'transform': List<double>.filled(16, 0)}, // no dimensions: not counted
        {
          'dimensions': [4, 2.7, 0],
          'transform': [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 1.35, 0, 1],
        },
      ],
    });
    const facing = <double>[1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 1.4, 2, 1];
    const away = <double>[1, 0, 0, 0, 0, 1, 0, 0, 0, 0, -1, 0, 0, 1.4, 2, 1];

    ScanResult scanWith(List<ScanFrame> frames) => ScanResult(
          room: room,
          rawJson: '{}',
          usdzPath: '/tmp/x.usdz',
          version: 'roomplan-1',
          frames: frames,
        );

    ScanFrame frame(String name, List<double> cam, {int bytes = 10}) {
      final file = File('${dir.path}/$name.jpg')..writeAsBytesSync(List.filled(bytes, 1));
      return ScanFrame(path: file.path, camera: cam);
    }

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('frames');
      api = _RecordingApi();
    });
    tearDown(() => dir.delete(recursive: true));

    test('sends matched frames with their wall indexes, then deletes them', () async {
      final scan = scanWith([frame('a', facing), frame('b', away), frame('c', facing)]);
      final sent = await RoomScanService(apiClient: api).uploadWallFrames('r1', scan);
      expect(sent, isTrue);
      expect(api.filesPath, '/rooms/r1/room-scan/frames');
      expect(api.files!.map((f) => f.$1), ['frames', 'frames']);
      expect(api.files!.every((f) => f.$4 == 'image/jpeg'), isTrue);
      expect(api.fields?['wall_indexes'], '[0,0]');
      for (final f in scan.frames) {
        expect(File(f.path).existsSync(), isFalse);
      }
    });

    for (final status in [429, 502]) {
      test('$status is swallowed and the files still go', () async {
        api.failWith = ApiException(message: 'x', statusCode: status);
        final scan = scanWith([frame('a', facing)]);
        expect(await RoomScanService(apiClient: api).uploadWallFrames('r1', scan), isFalse);
        expect(File(scan.frames.single.path).existsSync(), isFalse);
      });
    }

    test('no matched or no small-enough frame → no request', () async {
      final scan = scanWith([
        frame('away', away),
        frame('big', facing, bytes: RoomScanService.maxFrameBytes + 1),
      ]);
      expect(await RoomScanService(apiClient: api).uploadWallFrames('r1', scan), isFalse);
      expect(api.files, isNull);
      expect(dir.listSync(), isEmpty);
    });

    test('each wall frame\'s window share goes as window_shares (server ignores it today)',
        () async {
      ScanFrame shared(String name, double? share) {
        final file = File('${dir.path}/$name.jpg')..writeAsBytesSync(List.filled(10, 1));
        return ScanFrame(path: file.path, camera: facing, windowShare: share);
      }

      final scan = scanWith([shared('a', 0.4567), shared('b', null)]);
      expect(await RoomScanService(apiClient: api).uploadWallFrames('r1', scan), isTrue);
      expect(api.fields?['wall_indexes'], '[0,0]');
      expect(api.fields?['window_shares'], '[0.46,null]');

      // A scan with no share at all (an older native side) sends no field.
      await RoomScanService(apiClient: api).uploadWallFrames('r1', scanWith([frame('c', facing)]));
      expect(api.fields?.containsKey('window_shares'), isFalse);
    });

    test('floor and ceiling frames go as surface_frames with their kinds', () async {
      ScanFrame surface(String name, ScanSurfaceKind kind) {
        final file = File('${dir.path}/$name.jpg')..writeAsBytesSync(List.filled(10, 2));
        return ScanFrame(path: file.path, camera: facing, surface: kind);
      }

      final scan = scanWith([
        frame('a', facing),
        surface('f', ScanSurfaceKind.floor),
        surface('c', ScanSurfaceKind.ceiling),
      ]);
      expect(await RoomScanService(apiClient: api).uploadWallFrames('r1', scan), isTrue);
      expect(api.files!.map((f) => f.$1), ['frames', 'surface_frames', 'surface_frames']);
      expect(api.fields?['wall_indexes'], '[0]');
      expect(api.fields?['surfaces'], '["floor","ceiling"]');
      expect(dir.listSync(), isEmpty);
    });

    test('only floor/ceiling frames are still sent; old-style scans send no surfaces field', () async {
      final file = File('${dir.path}/f.jpg')..writeAsBytesSync(List.filled(10, 2));
      final onlyFloor = scanWith([ScanFrame(path: file.path, camera: away, surface: ScanSurfaceKind.floor)]);
      expect(await RoomScanService(apiClient: api).uploadWallFrames('r1', onlyFloor), isTrue);
      expect(api.files!.map((f) => f.$1), ['surface_frames']);
      expect(api.fields?['wall_indexes'], '[]');

      final walls = scanWith([frame('a', facing)]);
      await RoomScanService(apiClient: api).uploadWallFrames('r1', walls);
      expect(api.fields!.containsKey('surfaces'), isFalse);
    });

    test('discardWallFrames deletes the files', () async {
      final scan = scanWith([frame('a', facing)]);
      await RoomScanService(apiClient: api).discardWallFrames(scan);
      expect(dir.listSync(), isEmpty);
    });
  });

  group('scanObject (Phase 6)', () {
    test('returns the usdz path', () async {
      mock((call) async {
        expect(call.method, 'scanObject');
        return <String, dynamic>{'usdzPath': '/tmp/object.usdz'};
      });
      expect(await service.scanObject(), '/tmp/object.usdz');
    });

    test('cancel → null', () async {
      mock((call) async => null);
      expect(await service.scanObject(), isNull);
    });

    test('not_implemented (no handler) → RoomScanException', () async {
      await expectLater(
        service.scanObject(),
        throwsA(isA<RoomScanException>()
            .having((e) => e.code, 'code', 'not_implemented')),
      );
    });
  });
}

class _RecordingApi extends ApiClient {
  _RecordingApi() : super(baseUrl: 'http://test');
  Map<String, String>? fields;

  @override
  Future<T> uploadFile<T>(
    String path, {
    required List<int> bytes,
    required String filename,
    String fieldName = 'file',
    String? contentType,
    Map<String, String> fields = const {},
    required T Function(dynamic) fromJson,
  }) async {
    this.fields = fields;
    return fromJson(<String, dynamic>{});
  }

  String? filesPath;
  List<(String, List<int>, String, String)>? files;
  Object? failWith;

  @override
  Future<T> uploadFiles<T>(
    String path, {
    required List<(String, List<int>, String, String)> files,
    Map<String, String> fields = const {},
    String method = 'POST',
    required T Function(dynamic) fromJson,
  }) async {
    filesPath = path;
    this.files = files;
    this.fields = fields;
    if (failWith != null) throw failWith!;
    return fromJson(<String, dynamic>{});
  }
}
