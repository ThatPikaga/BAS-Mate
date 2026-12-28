import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;

import '../core/rules.dart';
import 'app_paths.dart';

const String rulesUrl =
    'https://raw.githubusercontent.com/ThatPikaga/OpenAusBAS/master/rules.json';

class RulesRepository {
  final AppPaths paths;

  RulesRepository(this.paths);

  Future<AtoRules> load() async {
    AtoRules? best;
    try {
      final override = paths.rulesOverrideFile;
      if (override.existsSync()) {
        final data = jsonDecode(await override.readAsString());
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
  Future<bool> checkForUpdate({Duration timeout = const Duration(seconds: 10)}) async {
    final client = HttpClient();
    try {
      client.connectionTimeout = timeout;
      final request = await client.getUrl(Uri.parse(rulesUrl));
      request.headers.set(HttpHeaders.userAgentHeader, 'BAS Mate');
      final response = await request.close().timeout(timeout);
      if (response.statusCode != 200) {
        throw HttpException('ATO rates server returned ${response.statusCode}');
      }
      final text = await response.transform(utf8.decoder).join().timeout(timeout);
      final data = jsonDecode(text);
      if (data is! Map<String, dynamic> || !AtoRules.isValid(data)) {
        throw const FormatException('The downloaded rate table is malformed');
      }
      final current = await load();
      if ((data['checked_on']?.toString() ?? '')
              .compareTo(current.checkedOn) <=
          0) {
        return false;
      }
      final file = paths.rulesOverrideFile;
      if (!file.parent.existsSync()) file.parent.createSync(recursive: true);
      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
      return true;
    } finally {
      client.close(force: true);
    }
  }
}
