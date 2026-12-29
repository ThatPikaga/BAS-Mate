import 'dart:io';
import 'dart:typed_data';

import 'package:bas_mate/data/app_config.dart';
import 'package:bas_mate/data/app_paths.dart';
import 'package:bas_mate/data/platform/fs_memory.dart';
import 'package:bas_mate/data/platform/platform_io.dart';
import 'package:bas_mate/data/qbs_database.dart';
import 'package:bas_mate/services/cloud_sync.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeDrive implements CloudDrive {
  RemoteFile? file;
  Uint8List? bytes;
  int findCalls = 0;
  int downloadCalls = 0;
  int uploadCalls = 0;
  DateTime nextUploadTime = DateTime.utc(2025, 2, 1);

  @override
  Future<RemoteFile?> find() async {
    findCalls++;
    return file;
  }

  @override
  Future<Uint8List> download(String fileId) async {
    downloadCalls++;
    final data = bytes;
    if (data == null) throw StateError('no remote bytes');
    return Uint8List.fromList(data);
  }

  @override
  Future<RemoteFile> upload(Uint8List data, {RemoteFile? existing}) async {
    uploadCalls++;
    bytes = Uint8List.fromList(data);
    final uploaded = RemoteFile(
      id: existing?.id ?? 'remote-1',
      name: syncFileName,
      modifiedTime: nextUploadTime,
      size: data.length,
    );
    nextUploadTime = nextUploadTime.add(const Duration(minutes: 1));
    file = uploaded;
    return uploaded;
  }
}

String _hash(Uint8List bytes) => sha256.convert(bytes).toString();

Uint8List _createQbs(AppPaths paths, String path, String businessName) {
  final db = QbsDatabase.open(
    path,
    readOnly: false,
    backupsDir: paths.backupsDir,
    fs: paths.fs,
  );
  try {
    final ws = db.createWorksheet(
      businessName: businessName,
      abn: '51824753556',
      taxYear: 2025,
    );
    db.addTransaction(ws, 'income', {
      'entry_date': '2024-08-01',
      'income_category': 'Sales',
      'income_type': 'Income with GST',
      'amount': 110.0,
    });
  } finally {
    db.close();
  }
  return paths.fs.readBytes(path);
}

void main() {
  late Directory tmp;
  late AppPaths paths;
  late FakeDrive drive;
  late String localPath;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('openausbas_sync_test');
    paths = AppPaths(
      IoFs(root: tmp.path, scratchDir: '${tmp.path}/tmp'),
    )..ensureDirs();
    drive = FakeDrive();
    localPath = paths.defaultQbsPath;
  });

  tearDown(() {
    tmp.deleteSync(recursive: true);
  });

  CloudSyncEngine engine({
    Future<Uint8List> Function()? uploadSnapshot,
    Future<void> Function()? beforeReplace,
  }) {
    return CloudSyncEngine(
      fs: paths.fs,
      drive: drive,
      localPath: localPath,
      backupsDir: paths.backupsDir,
      tempDir: paths.tempDir,
      uploadSnapshot: uploadSnapshot,
      beforeReplace: beforeReplace,
    );
  }

  test('uploads a local-only ledger', () async {
    final localBytes = _createQbs(paths, localPath, 'Local Only');
    final result = await engine().sync();

    expect(result.action, SyncAction.upload);
    expect(result.pushed, isTrue);
    expect(result.pulled, isFalse);
    expect(drive.uploadCalls, 1);
    expect(drive.bytes, localBytes);
    expect(result.state.localHash, _hash(localBytes));
    expect(result.state.remoteTime, isNotNull);
  });

  test('downloads a remote-only ledger and validates it', () async {
    final seed = paths.tempFile('remote-seed.qbs');
    final remoteBytes = _createQbs(paths, seed, 'Remote Only');
    paths.fs.delete(seed);
    drive.file = RemoteFile(
      id: 'remote-1',
      modifiedTime: DateTime.utc(2025, 1, 2),
      size: remoteBytes.length,
    );
    drive.bytes = remoteBytes;
    var replaced = false;
    final result = await engine(beforeReplace: () async {
      replaced = true;
    }).sync();

    expect(result.action, SyncAction.download);
    expect(result.pulled, isTrue);
    expect(result.pushed, isFalse);
    expect(replaced, isTrue);
    expect(paths.fs.exists(localPath), isTrue);
    expect(paths.fs.readBytes(localPath), remoteBytes);
    expect(result.state.localHash, _hash(remoteBytes));
  });

  test('does nothing when both copies are unchanged', () async {
    final localBytes = _createQbs(paths, localPath, 'Same');
    final remoteTime = DateTime.utc(2025, 1, 2);
    drive.file = RemoteFile(
      id: 'remote-1',
      modifiedTime: remoteTime,
      size: localBytes.length,
    );
    drive.bytes = Uint8List.fromList(localBytes);

    final result = await engine().sync(
      remoteTime: remoteTime.toIso8601String(),
      localHash: _hash(localBytes),
    );

    expect(result.action, SyncAction.noop);
    expect(result.pulled, isFalse);
    expect(result.pushed, isFalse);
    expect(drive.downloadCalls, 0);
    expect(drive.uploadCalls, 0);
    expect(paths.fs.readBytes(localPath), localBytes);
  });

  test('pushes local changes when the remote copy is unchanged', () async {
    final localBytes = _createQbs(paths, localPath, 'Local Changed');
    final remoteTime = DateTime.utc(2025, 1, 2);
    drive.file = RemoteFile(
      id: 'remote-1',
      modifiedTime: remoteTime,
      size: 10,
    );
    drive.bytes = Uint8List.fromList([1, 2, 3]);

    final result = await engine().sync(
      remoteTime: remoteTime.toIso8601String(),
      localHash: 'old-local-hash',
    );

    expect(result.action, SyncAction.upload);
    expect(result.pushed, isTrue);
    expect(result.pulled, isFalse);
    expect(drive.uploadCalls, 1);
    expect(drive.bytes, localBytes);
    expect(result.state.localHash, _hash(localBytes));
  });

  test('downloads remote changes when the local copy is unchanged', () async {
    final localBytes = _createQbs(paths, localPath, 'Local Old');
    final seed = paths.tempFile('remote-new.qbs');
    final remoteBytes = _createQbs(paths, seed, 'Remote New');
    paths.fs.delete(seed);
    drive.file = RemoteFile(
      id: 'remote-1',
      modifiedTime: DateTime.utc(2025, 3, 1),
      size: remoteBytes.length,
    );
    drive.bytes = remoteBytes;

    final result = await engine().sync(
      remoteTime: DateTime.utc(2025, 1, 1).toIso8601String(),
      localHash: _hash(localBytes),
    );

    expect(result.action, SyncAction.download);
    expect(result.pulled, isTrue);
    expect(result.pushed, isFalse);
    expect(drive.downloadCalls, 1);
    expect(paths.fs.readBytes(localPath), remoteBytes);
    expect(result.state.localHash, _hash(remoteBytes));
  });

  test('conflict prefers the newer remote copy and backs up local', () async {
    final localBytes = _createQbs(paths, localPath, 'Local Conflict');
    final localModified = paths.fs.list(paths.dataDir)
        .firstWhere((f) => f.path == localPath)
        .modified;
    final seed = paths.tempFile('remote-newer.qbs');
    final remoteBytes = _createQbs(paths, seed, 'Remote Newer');
    paths.fs.delete(seed);
    drive.file = RemoteFile(
      id: 'remote-1',
      modifiedTime: localModified.add(const Duration(hours: 1)),
      size: remoteBytes.length,
    );
    drive.bytes = remoteBytes;

    final result = await engine().sync();

    expect(result.action, SyncAction.conflict);
    expect(result.pulled, isTrue);
    expect(result.pushed, isFalse);
    expect(result.conflictPath, isNotNull);
    expect(result.conflictPath, contains('openausbas-conflict-'));
    expect(paths.fs.exists(result.conflictPath!), isTrue);
    expect(paths.fs.readBytes(result.conflictPath!), localBytes);
    expect(paths.fs.readBytes(localPath), remoteBytes);
    expect(result.state.localHash, _hash(remoteBytes));
  });

  test('conflict keeps the newer local copy and backs up remote', () async {
    final localBytes = _createQbs(paths, localPath, 'Local Newer');
    final localModified = paths.fs.list(paths.dataDir)
        .firstWhere((f) => f.path == localPath)
        .modified;
    final seed = paths.tempFile('remote-older.qbs');
    final remoteBytes = _createQbs(paths, seed, 'Remote Older');
    paths.fs.delete(seed);
    drive.file = RemoteFile(
      id: 'remote-1',
      modifiedTime: localModified.subtract(const Duration(hours: 1)),
      size: remoteBytes.length,
    );
    drive.bytes = remoteBytes;

    final result = await engine().sync();

    expect(result.action, SyncAction.conflict);
    expect(result.pushed, isTrue);
    expect(result.pulled, isFalse);
    expect(result.conflictPath, isNotNull);
    expect(paths.fs.exists(result.conflictPath!), isTrue);
    expect(paths.fs.readBytes(result.conflictPath!), localBytes);
    expect(paths.fs.readBytes(localPath), localBytes);
    expect(drive.bytes, localBytes);
    expect(drive.uploadCalls, 1);
    final backups = paths.fs.list(paths.backupsDir, suffix: '.qbs');
    expect(
      backups.any((f) =>
          f.path.contains('openausbas-conflict-remote-') &&
          _sameBytes(paths.fs.readBytes(f.path), remoteBytes)),
      isTrue,
    );
    expect(result.state.localHash, _hash(localBytes));
  });

  test('invalid remote bytes never replace the local ledger', () async {
    final localBytes = _createQbs(paths, localPath, 'Keep Me');
    drive.file = RemoteFile(
      id: 'remote-1',
      modifiedTime: DateTime.utc(2025, 4, 1),
      size: 16,
    );
    drive.bytes = Uint8List.fromList('not a sqlite db'.codeUnits);
    var replaced = false;

    await expectLater(
      engine(beforeReplace: () async {
        replaced = true;
      }).sync(
        remoteTime: DateTime.utc(2025, 1, 1).toIso8601String(),
        localHash: _hash(localBytes),
      ),
      throwsA(isA<CloudSyncException>()),
    );

    expect(replaced, isFalse);
    expect(paths.fs.readBytes(localPath), localBytes);
    expect(paths.fs.list(paths.tempDir), isEmpty);
  });

  test('uploads through the snapshot callback when provided', () async {
    final localBytes = _createQbs(paths, localPath, 'Snapshot');
    final snapshotBytes = Uint8List.fromList(localBytes);
    var called = false;
    final result = await engine(uploadSnapshot: () async {
      called = true;
      return snapshotBytes;
    }).sync();

    expect(result.action, SyncAction.upload);
    expect(called, isTrue);
    expect(drive.bytes, snapshotBytes);
    expect(result.state.localHash, _hash(localBytes));
  });

  group('AppConfig', () {
    test('defaults and round-trips layout, sound and cloud fields', () async {
      final fs = MemoryFs();
      final configPaths = AppPaths(fs)..ensureDirs();
      final defaults = await AppConfig.load(configPaths);
      expect(defaults.soundEffects, isTrue);
      expect(defaults.layout, AppLayout.classic.key);
      expect(defaults.cloudAutoSync, isTrue);
      expect(defaults.googleClientId, '');
      expect(defaults.cloudConnected, isFalse);
      expect(defaults.cloudLastRemoteTime, isNull);
      expect(defaults.cloudLastLocalHash, isNull);
      expect(defaults.cloudLastSyncAt, isNull);

      defaults
        ..soundEffects = false
        ..layout = AppLayout.compact.key
        ..cloudAutoSync = false
        ..googleClientId = 'client-id'
        ..cloudConnected = true
        ..cloudLastRemoteTime = '2025-01-02T03:04:05.000Z'
        ..cloudLastLocalHash = 'abc123'
        ..cloudLastSyncAt = '2025-01-02T03:05:00.000Z';
      await defaults.save(configPaths);
      final loaded = await AppConfig.load(configPaths);
      expect(loaded.soundEffects, isFalse);
      expect(loaded.layout, 'compact');
      expect(loaded.cloudAutoSync, isFalse);
      expect(loaded.googleClientId, 'client-id');
      expect(loaded.cloudConnected, isTrue);
      expect(loaded.cloudLastRemoteTime, '2025-01-02T03:04:05.000Z');
      expect(loaded.cloudLastLocalHash, 'abc123');
      expect(loaded.cloudLastSyncAt, '2025-01-02T03:05:00.000Z');
    });

    test('old config files load with new defaults', () async {
      final fs = MemoryFs();
      final configPaths = AppPaths(fs)..ensureDirs();
      fs.writeString(
        configPaths.configFile,
        '{"themeMode":"dark","lastQuarter":2,"onboardingComplete":true}',
      );
      final loaded = await AppConfig.load(configPaths);
      expect(loaded.themeMode, 'dark');
      expect(loaded.lastQuarter, 2);
      expect(loaded.soundEffects, isTrue);
      expect(loaded.layout, 'classic');
      expect(loaded.cloudAutoSync, isTrue);
      expect(loaded.cloudConnected, isFalse);
    });

    test('layout keys and unknown fallback', () {
      expect(appLayoutFromKey('emerald'), AppLayout.emerald);
      expect(appLayoutFromKey('compact'), AppLayout.compact);
      expect(appLayoutFromKey(null), AppLayout.classic);
      expect(appLayoutFromKey('weird'), AppLayout.classic);
      for (final layout in AppLayout.values) {
        expect(layout.key, isNotEmpty);
        expect(layout.label, isNotEmpty);
        expect(layout.description, isNotEmpty);
      }
    });
  });
}

bool _sameBytes(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
