import 'dart:convert';

import 'app_paths.dart';
import 'platform/fs.dart';

/// Small, human-readable preferences file next to the ledger.
///
/// It lives in the virtual file system on both platforms, so the web build
/// behaves exactly like the phone build.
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
      final path = paths.configFile;
      if (!paths.fs.exists(path)) return AppConfig();
      final data = jsonDecode(paths.fs.readString(path));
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
      paths.fs.writeString(
        paths.configFile,
        const JsonEncoder.withIndent('  ').convert({
          'activeFile': activeFile,
          'themeMode': themeMode,
          'worksheetBasName': worksheetBasName,
          'lastQuarter': lastQuarter,
          'onboardingComplete': onboardingComplete,
        }),
      );
    } on FsException {
      // Preferences are a convenience; never let a failed write break the app.
    }
  }
}
