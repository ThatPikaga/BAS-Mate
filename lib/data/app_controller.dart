import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../core/bas.dart' as bas;
import '../core/reports.dart' as reports;
import '../core/rules.dart';
import 'app_config.dart';
import 'app_paths.dart';
import 'platform/fs.dart';
import 'qbs_database.dart';
import 'rules_repository.dart';

/// Owns the open `.qbs` file, the selected worksheet and every derived figure
/// the screens show. Widgets listen to this instead of talking to SQLite.
class AppController extends ChangeNotifier {
  final AppPaths paths;
  final RulesRepository _rulesRepository;

  AppConfig config = AppConfig();
  AtoRules rules = const AtoRules({});

  QbsDatabase? _db;
  String? _activePath;
  List<Worksheet> _worksheets = [];
  Worksheet? _worksheet;
  int _selectedQuarter = 0;
  bool _busy = false;
  bool _initialised = false;
  String? _lastError;

  List<Map<String, Object?>> _income = [];
  List<Map<String, Object?>> _expenses = [];
  List<Map<String, Object?>> _wages = [];
  List<Map<String, Object?>> _extras = [];
  List<Map<String, Object?>> _categories = [];
  Map<String, double> _basValues = {};
  Map<int, double> _quarterNet = {1: 0, 2: 0, 3: 0, 4: 0};
  List<String> _warnings = [];
  bas.AnnualCheck? _annualCheck;

  AppController(this.paths) : _rulesRepository = RulesRepository(paths);

  // ---- read-only state -------------------------------------------------
  QbsDatabase? get database => _db;
  String? get activePath => _activePath;
  List<Worksheet> get worksheets => _worksheets;
  Worksheet? get worksheet => _worksheet;
  int get selectedQuarter => _selectedQuarter;
  bool get isAnnual => _selectedQuarter == 0;
  bool get busy => _busy;
  bool get initialised => _initialised;
  String? get lastError => _lastError;
  AtoRules get atoRules => rules;
  ThemeMode get themeMode => switch (config.themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  List<Map<String, Object?>> get income => List.unmodifiable(_income);
  List<Map<String, Object?>> get expenses => List.unmodifiable(_expenses);
  List<Map<String, Object?>> get wages => List.unmodifiable(_wages);
  List<Map<String, Object?>> get extras => List.unmodifiable(_extras);
  List<Map<String, Object?>> get categories =>
      List.unmodifiable(_categories);
  Map<String, double> get basValues => _basValues;
  List<String> get warnings => _warnings;
  bas.AnnualCheck? get annualCheck => _annualCheck;
  Map<int, double> get quarterNet => _quarterNet;

  bool get hasWorksheet => _worksheet != null && _db != null;
  bool get needsSetup => _worksheets.isEmpty;
  String? get lastBackupPath => _db?.lastBackupPath;

  int get currentTaxYear =>
      DateTime.now().month >= 7 ? DateTime.now().year + 1 : DateTime.now().year;

  int? get currentQuarter {
    if (_worksheet == null) return null;
    return bas.quarterOf(DateTime.now(), _worksheet!.taxYear);
  }

  List<Map<String, Object?>> categoriesOf(String type) => [
        for (final category in _categories)
          if ((category['category_type'] ?? '').toString().toUpperCase() ==
              type)
            category,
      ];

  List<String> categoryNames(String type) {
    final names = <String>[];
    for (final c in categoriesOf(type)) {
      final name = (c['category'] ?? '').toString();
      if (name.isNotEmpty && !names.contains(name)) names.add(name);
    }
    return names;
  }

  List<String> get employeeNames {
    final names = categoryNames('EMPLOYEE');
    for (final row in _wages) {
      final name = (row['employee'] ?? '').toString();
      if (name.isNotEmpty && !names.contains(name)) names.add(name);
    }
    return names;
  }

  // ---- startup ---------------------------------------------------------
  Future<void> init() async {
    config = await AppConfig.load(paths);
    rules = await _rulesRepository.load();

    final files = paths.dataFiles();
    var target = config.activeFile;
    if (target == null || !paths.fs.exists(target)) {
      target = files.isEmpty ? null : files.first.path;
    }
    if (target != null) {
      try {
        _open(target);
      } catch (error) {
        _lastError = _friendlyError(error);
      }
    }
    _initialised = true;
    notifyListeners();
  }

  String _friendlyError(Object error) {
    if (error is InvalidQbsException) return error.message;
    return error.toString();
  }

  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  // ---- opening files ---------------------------------------------------
  void _open(String path) {
    final opened = QbsDatabase.open(
      path,
      readOnly: false,
      backupsDir: paths.backupsDir,
      fs: paths.fs,
    );
    _db?.close();
    _db = opened;
    _activePath = path;
    _worksheets = opened.worksheets();

    Worksheet? chosen;
    if (_worksheets.isNotEmpty) {
      final remembered = config.worksheetBasName;
      for (final candidate in _worksheets) {
        if (candidate.basName == remembered) chosen = candidate;
      }
      chosen ??= _worksheets.reduce(
          (a, b) => a.taxYear >= b.taxYear ? a : b);
    }
    _worksheet = chosen;
    _selectedQuarter = _defaultQuarter(chosen);
    _reloadData(notify: false);

    config
      ..activeFile = path
      ..worksheetBasName = chosen?.basName
      ..lastQuarter = _selectedQuarter;
    config.save(paths);
  }

  int _defaultQuarter(Worksheet? ws) {
    if (ws == null) return 0;
    final nowQuarter = bas.quarterOf(DateTime.now(), ws.taxYear);
    if (nowQuarter != null) return nowQuarter;
    if (config.lastQuarter >= 1 &&
        config.lastQuarter <= 4 &&
        config.activeFile == _activePath) {
      return config.lastQuarter;
    }
    return 0;
  }

  void openFile(String path) {
    _guard(() {
      _open(path);
      _lastError = null;
      notifyListeners();
    });
  }

  void openWorksheet(Worksheet ws) {
    _worksheet = ws;
    _selectedQuarter = _defaultQuarter(ws);
    config
      ..worksheetBasName = ws.basName
      ..lastQuarter = _selectedQuarter;
    config.save(paths);
    _reloadData();
  }

  void setQuarter(int quarter) {
    if (quarter < 0 || quarter > 4) return;
    _selectedQuarter = quarter;
    config.lastQuarter = quarter;
    config.save(paths);
    _reloadData();
  }

  // ---- first run / worksheets ------------------------------------------
  Future<void> createFirstWorksheet({
    required String businessName,
    required String abn,
    required int taxYear,
    required double gst,
    bool copyCategories = true,
  }) async {
    var target = paths.defaultQbsPath;
    if (paths.fs.exists(target)) target = paths.uniqueDataPath('BAS Mate.qbs');
    final db = QbsDatabase.open(
      target,
      readOnly: false,
      backupsDir: paths.backupsDir,
      fs: paths.fs,
    );
    try {
      db.createWorksheet(
        businessName: businessName,
        abn: abn,
        taxYear: taxYear,
        gst: gst,
        copyCategories: copyCategories,
      );
    } finally {
      db.close();
    }
    config.onboardingComplete = true;
    _open(target);
    _lastError = null;
    notifyListeners();
  }

  Worksheet createWorksheet({
    required String businessName,
    required String abn,
    required int taxYear,
    required double gst,
    bool copyCategories = true,
  }) {
    final db = _requireDb();
    final created = db.createWorksheet(
      businessName: businessName,
      abn: abn,
      taxYear: taxYear,
      gst: gst,
      copyCategories: copyCategories,
    );
    _worksheets = db.worksheets();
    openWorksheet(created);
    return created;
  }

  Worksheet duplicateWorksheet(Worksheet ws) {
    final db = _requireDb();
    final created = db.duplicateWorksheet(ws);
    _worksheets = db.worksheets();
    openWorksheet(created);
    return created;
  }

  void deleteWorksheet(Worksheet ws) {
    final db = _requireDb();
    db.deleteWorksheet(ws);
    _worksheets = db.worksheets();
    if (_worksheets.isEmpty) {
      _worksheet = null;
      _income = [];
      _expenses = [];
      _wages = [];
      _extras = [];
      _categories = [];
      _basValues = {};
      _warnings = [];
      _annualCheck = null;
      notifyListeners();
      return;
    }
    final next = _worksheets.reduce((a, b) => a.taxYear >= b.taxYear ? a : b);
    openWorksheet(next);
  }

  // ---- importing / switching / deleting files --------------------------
  /// Returns the number of worksheets found in the imported file.
  int importQbs(Uint8List bytes, String fileName) {
    final fs = paths.fs;
    final temp = paths.tempFile(
        'import-${DateTime.now().microsecondsSinceEpoch}.qbs');
    try {
      fs.writeBytes(temp, bytes);
      final found = QbsDatabase.inspect(fs, temp);
      final destination = paths.uniqueDataPath(
          fileName.isEmpty ? 'Imported.qbs' : fileName);
      fs.writeBytes(destination, bytes);
      openFile(destination);
      return found.length;
    } finally {
      fs.delete(temp);
    }
  }

  String createBackupNow() {
    final db = _requireDb();
    return db.backup();
  }

  List<AppFile> backups() => paths.backupFiles();
  List<AppFile> dataFiles() => paths.dataFiles();

  void restoreBackup(AppFile backup) {
    final db = _requireDb();
    final active = _activePath;
    if (active == null) throw StateError('No data file is open');
    final fs = paths.fs;
    // Keep a safety copy of what is being replaced.
    final safety = joinPath(
      paths.backupsDir,
      '${_stem(active)}-before-restore-'
          '${DateTime.now().millisecondsSinceEpoch}.qbs',
    );
    db.backup();
    db.close();
    _db = null;
    fs.copy(active, safety);
    fs.externalWrite(safety);
    fs.copy(backup.path, active);
    _open(active);
    _lastError = null;
    notifyListeners();
  }

  void deleteDataFile(AppFile file) {
    final isActive = file.path == _activePath;
    if (isActive) {
      _db?.close();
      _db = null;
      _activePath = null;
      _worksheet = null;
      _worksheets = [];
    }
    paths.fs.delete(file.path);
    if (isActive) {
      final remaining = paths.dataFiles();
      if (remaining.isNotEmpty) {
        _open(remaining.first.path);
      } else {
        _income = [];
        _expenses = [];
        _wages = [];
        _extras = [];
        _categories = [];
        _basValues = {};
      }
      config.activeFile = _activePath;
      config.save(paths);
    }
    notifyListeners();
  }

  String _stem(String path) {
    final name = path.split('/').last;
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  // ---- transactions ----------------------------------------------------
  String? addTransaction(String kind, Map<String, Object?> data) {
    _guard(() {
      _requireDb().addTransaction(_requireWorksheet(), kind, data);
      _reloadData();
    });
    return _db?.lastBackupPath;
  }

  void updateTransaction(
      String kind, int rowId, Map<String, Object?> data) {
    _guard(() {
      _requireDb()
          .updateTransaction(_requireWorksheet(), kind, rowId, data);
      _reloadData();
    });
  }

  void deleteTransaction(String kind, int rowId) {
    _guard(() {
      _requireDb().deleteTransaction(_requireWorksheet(), kind, rowId);
      _reloadData();
    });
  }

  void addCategory(Map<String, Object?> data) {
    _guard(() {
      _requireDb().addCategory(_requireWorksheet(), data);
      _reloadData();
    });
  }

  int updateCategory(int rowId, Map<String, Object?> data) {
    var updated = 0;
    _guard(() {
      updated = _requireDb()
          .updateCategory(_requireWorksheet(), rowId, data);
      _reloadData();
    });
    return updated;
  }

  void deleteCategory(int rowId) {
    _guard(() {
      _requireDb().deleteCategory(_requireWorksheet(), rowId);
      _reloadData();
    });
  }

  double extraValue(String label, int quarter) {
    if (_db == null || _worksheet == null) return 0;
    return _db!.extraAmount(_worksheet!, label, quarter);
  }

  void saveExtras(int quarter, Map<String, double> values) {
    _guard(() {
      final db = _requireDb();
      final ws = _requireWorksheet();
      values.forEach((label, amount) {
        db.setExtra(ws, label, quarter, amount);
      });
      _reloadData();
    });
  }

  // ---- derived data ----------------------------------------------------
  void _reloadData({bool notify = true}) {
    final ws = _worksheet;
    final db = _db;
    if (ws == null || db == null) {
      _income = [];
      _expenses = [];
      _wages = [];
      _extras = [];
      _categories = [];
      _basValues = {};
      _warnings = [];
      _annualCheck = null;
      _quarterNet = {1: 0, 2: 0, 3: 0, 4: 0};
      if (notify) notifyListeners();
      return;
    }

    _income = db.transactions(ws, 'income');
    _expenses = db.transactions(ws, 'expenses');
    _wages = db.transactions(ws, 'wages');
    _extras = db.transactions(ws, 'extras');
    _categories = db.transactions(ws, 'categories');

    _basValues = bas.computeBas(
      income: _income,
      expenses: _expenses,
      wages: _wages,
      extras: _extras,
      fyEnd: ws.taxYear,
      quarter: _selectedQuarter == 0 ? null : _selectedQuarter,
    );
    _quarterNet = {
      for (final q in [1, 2, 3, 4])
        q: bas
            .computeBas(
              income: _income,
              expenses: _expenses,
              wages: _wages,
              extras: _extras,
              fyEnd: ws.taxYear,
              quarter: q,
            )['9']!,
    };
    _annualCheck = bas.annualCheck(
      income: _income,
      expenses: _expenses,
      wages: _wages,
      extras: _extras,
      fyEnd: ws.taxYear,
    );

    final warnings = bas.dataWarnings(
      income: _income,
      expenses: _expenses,
      wages: _wages,
      fyEnd: ws.taxYear,
    );
    _annualCheck!.differences.forEach((key, difference) {
      warnings.add(
          'annual vs quarters: $key differs by ${difference.toStringAsFixed(2)}');
    });
    _warnings = warnings;

    if (notify) notifyListeners();
  }

  ({double amount, double rate})? get superEstimate {
    if (_worksheet == null) return null;
    return bas.superEstimate(
      wages: _wages,
      fyEnd: _worksheet!.taxYear,
      rules: rules,
    );
  }

  String basSummary() {
    final ws = _requireWorksheet();
    return reports.basSummaryText(
      businessName: ws.businessName,
      abn: ws.abn,
      fyEnd: ws.taxYear,
      quarter: _selectedQuarter == 0 ? null : _selectedQuarter,
      values: _basValues,
    );
  }

  String csvFor(String kind) {
    final ws = _requireWorksheet();
    final quarter = _selectedQuarter == 0 ? null : _selectedQuarter;
    return switch (kind) {
      'income' => reports.incomeCsv(_income, ws.taxYear, quarter),
      'expenses' => reports.expenseCsv(_expenses, ws.taxYear, quarter),
      'wages' => reports.wagesCsv(_wages, ws.taxYear, quarter),
      _ => throw ArgumentError('unknown CSV kind $kind'),
    };
  }

  String reportCsv(reports.ReportResult report) => reports.reportCsv(report);

  /// Writes a text export into the app's exports folder and returns the file.
  AppFile writeExport(String fileName, String contents) {
    final safe = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-');
    final path = joinPath(paths.exportsDir, safe);
    paths.fs.writeString(path, contents);
    return AppFile(
      path: path,
      size: contents.length,
      modified: DateTime.now(),
    );
  }

  // ---- rates / theme ---------------------------------------------------
  Future<bool> checkRulesForUpdates() async {
    _busy = true;
    notifyListeners();
    try {
      final updated = await _rulesRepository.checkForUpdate();
      rules = await _rulesRepository.load();
      return updated;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void setThemeMode(ThemeMode mode) {
    config.themeMode = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    config.save(paths);
    notifyListeners();
  }

  // ---- helpers ---------------------------------------------------------
  QbsDatabase _requireDb() {
    final db = _db;
    if (db == null) throw StateError('No .qbs file is open');
    return db;
  }

  Worksheet _requireWorksheet() {
    final ws = _worksheet;
    if (ws == null) throw StateError('No worksheet is open');
    return ws;
  }

  void _guard(void Function() action) {
    try {
      action();
      _lastError = null;
    } catch (error) {
      _lastError = _friendlyError(error);
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _db?.close();
    super.dispose();
  }
}
