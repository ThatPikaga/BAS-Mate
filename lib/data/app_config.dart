import 'dart:convert';
import 'dart:io';

import 'app_paths.dart';

/// Small, human-readable preferences file kept in the app's support folder.
class AppConfig {
  String? activeFile;
  String themeMode; // system | light | dark
  String? worksheetBasName;
  int lastQuarter; // 0 = annual
  bool onboardingComplete;

  AppConfig({
    this.activeFile,
    this.themeMode = 'system',
    this.worksheetBasName,
    this.lastQuarter = 0,
    this.onboardingComplete = false,
  });

  static Future<AppConfig> load(AppPaths paths) async {
    try {
      final file = paths.configFile;
      if (!file.existsSync()) return AppConfig();
      final data = jsonDecode(await file.readAsString());
      if (data is! Map<String, dynamic>) return AppConfig();
      return AppConfig(
        activeFile: data['activeFile'] as String?,
        themeMode: (data['themeMode'] as String?) ?? 'system',
        worksheetBasName: data['worksheetBasName'] as String?,
        lastQuarter: (data['lastQuarter'] as num?)?.toInt() ?? 0,
        onboardingComplete: data['onboardingComplete'] as bool? ?? false,
      );
    } catch (_) {
      return AppConfig();
    }
  }

  Future<void> save(AppPaths paths) async {
    try {
      final file = paths.configFile;
      if (!file.parent.existsSync()) file.parent.createSync(recursive: true);
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert({
          'activeFile': activeFile,
          'themeMode': themeMode,
          'worksheetBasName': worksheetBasName,
          'lastQuarter': lastQuarter,
          'onboardingComplete': onboardingComplete,
        }),
      );
    } on FileSystemException {
      // Preferences are a convenience; never let a failed write break the app.
    }
  }
}
