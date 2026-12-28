import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The app's private folders. Nothing here needs storage permission: Android
/// gives the app its own sandbox, and files leave it only when the person
/// chooses Share or picks a `.qbs` to import.
class AppPaths {
  final Directory root;
  final Directory dataDir;
  final Directory backupsDir;
  final Directory exportsDir;
  final Directory supportDir;
  final Directory tempDir;

  AppPaths({
    required this.root,
    required this.dataDir,
    required this.backupsDir,
    required this.exportsDir,
    required this.supportDir,
    required this.tempDir,
  });

  static Future<AppPaths> resolve() async {
    final documents = await getApplicationDocumentsDirectory();
    final support = await getApplicationSupportDirectory();
    final temp = await getTemporaryDirectory();

    final root = Directory(p.join(documents.path, 'BAS Mate'));
    final data = Directory(p.join(root.path, 'data'));
    final backups = Directory(p.join(root.path, 'backups'));
    final exports = Directory(p.join(root.path, 'exports'));
    for (final dir in [root, data, backups, exports]) {
      if (!dir.existsSync()) dir.createSync(recursive: true);
    }
    return AppPaths(
      root: root,
      dataDir: data,
      backupsDir: backups,
      exportsDir: exports,
      supportDir: support,
      tempDir: temp,
    );
  }

  File get configFile => File(p.join(supportDir.path, 'bas_mate_config.json'));

  File get rulesOverrideFile => File(p.join(supportDir.path, 'rules.json'));

  String get defaultQbsPath => p.join(dataDir.path, 'BAS Mate.qbs');

  List<File> dataFiles() {
    if (!dataDir.existsSync()) return [];
    final files = dataDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.toLowerCase().endsWith('.qbs'))
        .toList();
    files.sort(
        (a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    return files;
  }

  String uniqueDataPath(String fileName) {
    final safeName = fileName
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '-')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final base = safeName.toLowerCase().endsWith('.qbs')
        ? safeName
        : '$safeName.qbs';
    var candidate = p.join(dataDir.path, base);
    var n = 1;
    final stem = base.substring(0, base.length - 4);
    while (File(candidate).existsSync()) {
      candidate = p.join(dataDir.path, '$stem ($n).qbs');
      n++;
    }
    return candidate;
  }

  List<File> backupFiles() {
    if (!backupsDir.existsSync()) return [];
    final files = backupsDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.toLowerCase().endsWith('.qbs'))
        .toList();
    files.sort(
        (a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    return files;
  }

  File tempFile(String name) => File(p.join(tempDir.path, name));
}
