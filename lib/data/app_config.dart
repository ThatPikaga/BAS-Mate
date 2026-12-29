import 'dart:convert';

import 'app_paths.dart';
import 'platform/fs.dart';

/// Visual density/layout option chosen in settings.
enum AppLayout { classic, emerald, compact, ocean, sunset, violet, contrast }

extension AppLayoutInfo on AppLayout {
  String get key => switch (this) {
    AppLayout.classic => 'classic',
    AppLayout.emerald => 'emerald',
    AppLayout.compact => 'compact',
    AppLayout.ocean => 'ocean',
    AppLayout.sunset => 'sunset',
    AppLayout.violet => 'violet',
    AppLayout.contrast => 'contrast',
  };

  String get label => switch (this) {
    AppLayout.classic => 'Classic',
    AppLayout.emerald => 'Emerald',
    AppLayout.compact => 'Compact',
    AppLayout.ocean => 'Ocean',
    AppLayout.sunset => 'Sunset',
    AppLayout.violet => 'Violet',
    AppLayout.contrast => 'High Contrast',
  };

  String get description => switch (this) {
    AppLayout.classic => 'Familiar cards and comfortable spacing',
    AppLayout.emerald => 'Modern green & gold look with a floating nav bar',
    AppLayout.compact => 'Tighter spacing to fit more rows on screen',
    AppLayout.ocean => 'Cool blue and teal surfaces with calm cards',
    AppLayout.sunset =>
      'Warm amber and terracotta look with a floating nav bar',
    AppLayout.violet => 'Purple and slate palette with a gold accent',
    AppLayout.contrast =>
      'High-contrast black, white and yellow with strong borders',
  };
}

AppLayout appLayoutFromKey(String? key) {
  return switch (key) {
    'emerald' => AppLayout.emerald,
    'compact' => AppLayout.compact,
    'ocean' => AppLayout.ocean,
    'sunset' => AppLayout.sunset,
    'violet' => AppLayout.violet,
    'contrast' => AppLayout.contrast,
    _ => AppLayout.classic,
  };
}

/// Shape/surface style independent of the colour theme/layout.
enum UiStyle { rounded, flat, sharp, outlined }

extension UiStyleInfo on UiStyle {
  String get key => switch (this) {
    UiStyle.rounded => 'rounded',
    UiStyle.flat => 'flat',
    UiStyle.sharp => 'sharp',
    UiStyle.outlined => 'outlined',
  };

  String get label => switch (this) {
    UiStyle.rounded => 'Rounded',
    UiStyle.flat => 'Flat',
    UiStyle.sharp => 'Sharp',
    UiStyle.outlined => 'Outlined',
  };

  String get description => switch (this) {
    UiStyle.rounded => 'Soft rounded cards and buttons (default)',
    UiStyle.flat => 'Flat surfaces with minimal corners and elevation',
    UiStyle.sharp => 'Crisp square corners and tighter controls',
    UiStyle.outlined => 'Bold outlines and clear borders',
  };
}

UiStyle uiStyleFromKey(String? key) {
  return switch (key) {
    'flat' => UiStyle.flat,
    'sharp' => UiStyle.sharp,
    'outlined' => UiStyle.outlined,
    _ => UiStyle.rounded,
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
  bool tutorialSeen;
  bool soundEffects;
  String
  layout; // classic | emerald | compact | ocean | sunset | violet | contrast
  String uiStyle; // rounded | flat | sharp | outlined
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
    this.tutorialSeen = false,
    this.soundEffects = true,
    this.layout = 'classic',
    this.uiStyle = 'rounded',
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
        tutorialSeen: data['tutorialSeen'] as bool? ?? false,
        soundEffects: data['soundEffects'] as bool? ?? true,
        layout: appLayoutFromKey(data['layout'] as String?).key,
        uiStyle: uiStyleFromKey(data['uiStyle'] as String?).key,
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
          'tutorialSeen': tutorialSeen,
          'soundEffects': soundEffects,
          'layout': layout,
          'uiStyle': uiStyle,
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
