import 'dart:convert';

import 'app_paths.dart';
import 'platform/fs.dart';

/// Visual density/layout option chosen in settings.
enum AppLayout { classic, emerald, compact }

extension AppLayoutInfo on AppLayout {
  String get key => switch (this) {
        AppLayout.classic => 'classic',
        AppLayout.emerald => 'emerald',
        AppLayout.compact => 'compact',
      };

  String get label => switch (this) {
        AppLayout.classic => 'Classic',
        AppLayout.emerald => 'Emerald',
        AppLayout.compact => 'Compact',
      };

  String get description => switch (this) {
        AppLayout.classic => 'Familiar cards and comfortable spacing',
        AppLayout.emerald => 'Modern green & gold look with a floating nav bar',
        AppLayout.compact => 'Tighter spacing to fit more rows on screen',
      };
}

AppLayout appLayoutFromKey(String? key) {
  return switch (key) {
    'emerald' => AppLayout.emerald,
    'compact' => AppLayout.compact,
    _ => AppLayout.classic,
  };
}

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
  bool soundEffects;
  String layout; // classic | emerald | compact
  bool cloudAutoSync;
  String googleClientId;
  bool cloudConnected;
  String? cloudLastRemoteTime;
  String? cloudLastLocalHash;
  String? cloudLastSyncAt;

  AppConfig({
    this.activeFile,
    this.themeMode = 'system',
    this.worksheetBasName,
    this.lastQuarter = 0,
    this.onboardingComplete = false,
    this.soundEffects = true,
    this.layout = 'classic',
    this.cloudAutoSync = true,
    this.googleClientId = '',
    this.cloudConnected = false,
    this.cloudLastRemoteTime,
    this.cloudLastLocalHash,
    this.cloudLastSyncAt,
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
        soundEffects: data['soundEffects'] as bool? ?? true,
        layout: appLayoutFromKey(data['layout'] as String?).key,
        cloudAutoSync: data['cloudAutoSync'] as bool? ?? true,
        googleClientId: (data['googleClientId'] as String?) ?? '',
        cloudConnected: data['cloudConnected'] as bool? ?? false,
        cloudLastRemoteTime: data['cloudLastRemoteTime'] as String?,
        cloudLastLocalHash: data['cloudLastLocalHash'] as String?,
        cloudLastSyncAt: data['cloudLastSyncAt'] as String?,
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
          'soundEffects': soundEffects,
          'layout': layout,
          'cloudAutoSync': cloudAutoSync,
          'googleClientId': googleClientId,
          'cloudConnected': cloudConnected,
          'cloudLastRemoteTime': cloudLastRemoteTime,
          'cloudLastLocalHash': cloudLastLocalHash,
          'cloudLastSyncAt': cloudLastSyncAt,
        }),
      );
    } on FsException {
      // Preferences are a convenience; never let a failed write break the app.
    }
  }
}
