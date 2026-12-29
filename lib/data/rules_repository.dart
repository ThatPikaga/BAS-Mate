import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../core/rules.dart';
import 'app_paths.dart';

const String rulesUrl =
    'https://raw.githubusercontent.com/ThatPikaga/OpenAusBAS/master/rules.json';

/// Loads the ATO rate table: a user-updated copy on disk wins, otherwise the
/// table bundled with the app. Works identically on the phone and in a
/// browser.
class RulesRepository {
  final AppPaths paths;

  RulesRepository(this.paths);

  Future<AtoRules> load() async {
    AtoRules? best;
    try {
      final override = paths.rulesOverrideFile;
      if (paths.fs.exists(override)) {
        final data = jsonDecode(paths.fs.readString(override));
        if (data is Map<String, dynamic> && AtoRules.isValid(data)) {
          best = AtoRules(data);
        }
      }
    } catch (_) {
      // Ignore a corrupt override and fall back to the bundled table.
    }

    try {
      final bundled = jsonDecode(await rootBundle.loadString('assets/rules.json'));
      if (bundled is Map<String, dynamic> && AtoRules.isValid(bundled)) {
        final candidate = AtoRules(bundled);
        if (best == null || candidate.checkedOn.compareTo(best.checkedOn) > 0) {
          best = candidate;
        }
      }
    } catch (_) {
      // The bundled file should always exist; keep going if it cannot load.
    }

    return best ?? const AtoRules({});
  }

  /// Fetches the project's rate table. Returns true when a newer table was saved.
  Future<bool> checkForUpdate({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final response = await http
        .get(
          Uri.parse(rulesUrl),
          headers: const {'User-Agent': 'OpenAusBAS'},
        )
        .timeout(timeout);
    if (response.statusCode != 200) {
      throw Exception('Rates server returned ${response.statusCode}');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic> || !AtoRules.isValid(data)) {
      throw const FormatException('The downloaded rate table is malformed');
    }
    final current = await load();
    if ((data['checked_on']?.toString() ?? '').compareTo(current.checkedOn) <=
        0) {
      return false;
    }
    paths.fs.writeString(
      paths.rulesOverrideFile,
      const JsonEncoder.withIndent('  ').convert(data),
    );
    return true;
  }
}
