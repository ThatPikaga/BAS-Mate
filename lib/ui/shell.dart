import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/app_controller.dart';
import '../services/sound_service.dart';
import 'calculator/calculator_screen.dart';
import 'records/transaction_editor.dart';
import 'home/bas_screen.dart';
import 'records/records_screen.dart';
import 'reports/reports_screen.dart';
import 'settings/settings_screen.dart';
import 'tutorial/tutorial_overlay.dart';

class AppShell extends StatefulWidget {
  final AppController controller;

  const AppShell({super.key, required this.controller});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  final List<GlobalKey> _tabKeys = List.generate(
    5,
    (i) => GlobalKey(debugLabel: 'nav-tab-$i'),
  );
  bool _tutorialVisible = false;
  bool _tutorialClosing = false;
  int _tutorialStep = 0;

  List<TutorialStep> get _tutorialSteps => [
    const TutorialStep(
      chapter: 'Getting started & worksheets',
      title: 'Welcome to OpenAusBAS',
      body:
          'This guided tour walks through every part of the app in twelve short '
          'chapters. Use Next and Back to move around, review the progress and '
          'chapter label at the top of each card, or tap Skip to close it. You '
          'can replay the whole tour whenever you like from Settings → '
          'Tutorial. Your books and receipts stay on this device unless you '
          'choose to connect cloud backup.',
    ),
    TutorialStep(
      chapter: 'Getting started & worksheets',
      title: 'Your BAS home',
      body:
          'The BAS tab opens on the current worksheet. The top bar shows the '
          'business name, financial year, selected period and row count; tap '
          'it to switch worksheets. Use the Q1–Q4 and Annual pills to change '
          'the period. The large card shows label 9 (payment or refund), the '
          '8A/8B split and a small chart of each quarter. Below it are the due '
          'date, the Income / Expense / Wage quick-add buttons, smart checks '
          'and the BAS label groups. The share icon exports or copies the '
          'current figures.',
      tabIndex: 0,
      targetKey: _tabKeys[0],
    ),
    TutorialStep(
      chapter: 'Getting started & worksheets',
      title: 'Worksheets and financial years',
      body:
          'A worksheet represents one business for one financial year ending '
          '30 June. Open the worksheet picker from the BAS title or Settings '
          'to switch, duplicate a worksheet into the next year, or delete one '
          '(a timestamped backup is made first). New worksheets ask for the '
          'business name, optional ABN (the ATO checksum is validated as you '
          'type), financial year, GST rate and whether to copy categories from '
          'the latest worksheet. A .qbs file can hold several worksheets and '
          'even several businesses.',
      tabIndex: 0,
      targetKey: _tabKeys[0],
    ),
    TutorialStep(
      chapter: 'Categories & employees',
      title: 'Categories, employees and the chart of accounts',
      body:
          'Open Categories from the Records toolbar or add the missing '
          'Australian chart of accounts from Settings. The Categories sheet '
          'has Income, Expenses and Staff tabs, a search box, and add, edit, '
          'delete and rename controls. Renaming a category also updates the '
          'rows already filed under it. Each category stores whether it '
          'includes GST and a default business-use percentage; each employee '
          'stores a superannuation rate. You can also type a new category or '
          'employee while adding a row, and duplicates prompt for '
          'confirmation first.',
      tabIndex: 4,
      targetKey: _tabKeys[4],
    ),
    TutorialStep(
      chapter: 'Income, expenses & receipts',
      title: 'Adding income',
      body:
          'Add income from the BAS quick action or the Records + button. The '
          'Amount is the GST-inclusive price charged. Pick an income category '
          'from the searchable list, then choose the GST treatment: Income '
          'with GST (GST is 1/11th of the amount and goes to 1A), GST-Free '
          'Income (no GST; included in G3) or Export Income (no GST; included '
          'in G2). The preview shows the GST and net amount. Choose the date '
          '(the form warns if it falls outside the financial year and shows '
          'which quarter it lands in), add optional notes such as an invoice '
          'number, then Add income or Save & add another. Matching rows '
          'trigger a possible-duplicate confirmation.',
      tabIndex: 1,
      targetKey: _tabKeys[1],
    ),
    TutorialStep(
      chapter: 'Income, expenses & receipts',
      title: 'Adding expenses and business use',
      body:
          'Expenses capture what you bought. Choose an expense type: '
          'Non-Capital Expense (everyday costs reported at G11), Capital '
          'Expense (assets reported at G10) or GST-Free Expense (no GST '
          'credit). Enter the GST-inclusive amount, choose a category, then '
          'set Business use with the slider or percentage field; only that '
          'share counts towards G10/G11 and the 1B GST credit. The preview '
          'shows the business cost and claimable GST. Pick the date, add '
          'notes, and save. Business-use defaults can be set on each category '
          'and are prefilled for receipts.',
      tabIndex: 1,
      targetKey: _tabKeys[1],
    ),
    TutorialStep(
      chapter: 'Income, expenses & receipts',
      title: 'Scanning receipts on the device',
      body:
          'Choose Expense, then Scan a receipt (from the BAS quick actions or the '
          'Records + button). Take a photo or pick one from your library. The photo is '
          'read on the device — ML Kit on Android, Tesseract in the browser — '
          'then checked line by line. The review screen lets you correct the '
          'merchant, date, total, category suggestion and alternatives, '
          'expense type, business-use percentage, notes and GST (including a '
          'warning when the printed GST does not match 1/11th). Toggle whether '
          'to keep the photo, resolve any duplicate warning, and nothing is '
          'saved until you tap Add expense. To view, replace or attach a photo '
          'to an existing expense later, long-press that row in Records.',
      tabIndex: 1,
      targetKey: _tabKeys[1],
    ),
    TutorialStep(
      chapter: 'Wages & super',
      title: 'Wages, PAYG withholding and super',
      body:
          'Add a wage from the BAS quick action or Records. Choose or create '
          'an employee, enter the gross Wage, the PAYG withheld amount and '
          'pick the withheld type: PAYG Tax Withheld, Other Amounts Withheld '
          'or No withholding. Superannuation is suggested automatically at '
          'the ATO rate for the financial year but you can overwrite it, and '
          'the total cost shows wage plus super. Add the date and notes. '
          'Wages feed W1 (total salary and wages), W2 (withheld from W1), W3 '
          '(other withholding) and W4 (withheld where no ABN was quoted); W5 '
          'is the total withheld. A super estimate card appears on the BAS '
          'home screen.',
      tabIndex: 1,
      targetKey: _tabKeys[1],
    ),
    TutorialStep(
      chapter: 'BAS labels & lodging',
      title: 'Sales, purchases and GST labels',
      body:
          'The Sales card shows G1 Total sales, G2 Export sales, G3 Other '
          'GST-free sales and 1A GST on sales. 1A is the GST inside G1 − G2 − '
          'G3, normally one eleventh when sales include GST. Under Purchases, '
          'G10 Capital purchases and G11 Non-capital purchases hold the '
          'business-use share of expenses, and 1B is the business share of '
          'GST paid on them. GST reporting option is chosen per quarter in '
          'Other ATO labels: option 1 calculates GST from sales, while option '
          '3 uses the PAYG instalment amount G21 (or varied amount G23) at 1A '
          'and leaves 1B blank.',
      tabIndex: 0,
      targetKey: _tabKeys[0],
    ),
    TutorialStep(
      chapter: 'BAS labels & lodging',
      title: 'PAYG, other labels and extras',
      body:
          'The PAYG withholding card shows W1 Total salary and wages, W2 '
          'Amounts withheld from W1, W3 Other amounts withheld, W4 Withheld '
          'with no ABN quoted and W5 Total withheld (W2 + W3 + W4). Tap 5A or '
          'Other ATO labels → Adjust to open the extras sheet for a quarter: '
          '5A PAYG instalment and 5B credit from a PAYG variation; 1C Wine '
          'equalisation tax and 1D WET refundable; 1E Luxury car tax and 1F '
          'LCT refundable; 6A FBT instalment and 6B FBT credit; 7 Deferred '
          'company instalment; 7C Fuel tax credit over-claim and 7D Fuel tax '
          'credit; W4; G21/G23 for GST option 3; and the PAYG instalment '
          'method fields T1, T2, T3, T7, T8, T9 and T11. Amounts you owe are '
          'summed into 8A, amounts the ATO owes you into 8B, and 9 is 8A minus '
          '8B (negative means a refund).',
      tabIndex: 0,
      targetKey: _tabKeys[0],
    ),
    TutorialStep(
      chapter: 'BAS labels & lodging',
      title: 'Checks, sharing and the lodging disclaimer',
      body:
          'The BAS screen highlights rows that need attention and shows smart '
          'checks for GST anomalies, repeating bills, missing categories and '
          'empty quarters. The share button offers Share as text, Export BAS '
          'CSV or TSV, Export BAS PDF, Copy summary and Share the .qbs file. The footer '
          'records which '
          'ATO rate table was used. OpenAusBAS only calculates from your .qbs '
          'data: it does not lodge a BAS, give tax advice or send anything to '
          'the ATO. Always check every figure against the ATO or your '
          'accountant before submitting.',
      tabIndex: 0,
      targetKey: _tabKeys[0],
    ),
    TutorialStep(
      chapter: 'Data health',
      title: 'Keeping the data healthy',
      body:
          'Open Data health from the warning banner, the quality card at '
          'the bottom of the BAS tab, or Settings → Data health. It confirms '
          'whether annual figures equal the four quarters, lists rows with '
          'missing dates, categories or employees, negative amounts, zero '
          'business use, out-of-year dates, invalid ABNs or GST that is not '
          'one eleventh, shows the superannuation estimate, and links straight '
          'to backups. Tap a GST check to jump to the expense that caused it. '
          'No problems found is a good moment to take a backup before lodging.',
      tabIndex: 0,
      targetKey: _tabKeys[0],
    ),
    TutorialStep(
      chapter: 'Reports & exports',
      title: 'Reports, PDF, CSV and TSV exports',
      body:
          'The Reports tab switches between Income, Expenses, Wages, Super '
          'and P&L, each with a summary card, a Month / Quarter / Year '
          'selector and a mode of Inc GST, Ex GST or GST only (With tax, '
          'Without tax or Tax only for wages). Profit & loss shows income '
          'minus expenses excluding GST; Super shows superannuation recorded '
          'on wages. Swipe the table sideways to see every period. The share '
          'icon exports the current report as a formatted PDF, CSV or TSV. '
          'Records also has Export this list as PDF, CSV or TSV in its menu, and '
          'BAS/backup screens can share their own files.',
      tabIndex: 2,
      targetKey: _tabKeys[2],
    ),
    TutorialStep(
      chapter: 'Reports & exports',
      title: 'Sharing, PDF/CSV/TSV exports and .qbs copies',
      body:
          'There are several ways to take your figures with you. On the BAS '
          'tab, the share icon offers a plain-text summary, a BAS PDF, CSV and TSV '
          'with every label code and amount, copying the summary, or sharing '
          'the whole .qbs file. Reports has a share button for the current '
          'table as PDF, CSV or TSV, Records has Export this list as PDF, CSV or TSV in '
          'its menu (PDF follows the selected kind, quarter and search), and '
          'Settings → Data can share a data file or a backup. On Android this '
          'opens the share sheet; in the browser it downloads the file. PDF is '
          'ready to print or send, CSV and TSV open in any spreadsheet, and a .qbs '
          'copy can be imported into OpenAusBAS here, on another device, or '
          'in the desktop companion.',
      tabIndex: 2,
      targetKey: _tabKeys[2],
    ),
    TutorialStep(
      chapter: 'Calculator',
      title: 'BAS, GST and PAYG scratchpad',
      body:
          'The Calc tab is a scratchpad for what-if numbers and never changes '
          'your .qbs file. Enter GST option 1 or 3, G1 Total sales, G2 Export '
          'sales, G3 Other GST-free, G10 Capital purchases and G11 Non-capital '
          'purchases, plus W1–W4 for withholding. Toggle whether G1 includes '
          'GST; option 3 exposes G21 and G23. Expand More ATO labels for 1C, '
          '1D, 1E, 1F, 5A, 5B, 6A, 6B, 7, 7C and 7D. The bottom bar shows 1A, '
          '1B, W5, 8A, 8B and 9; tap it for the workings, copy a summary or '
          'share it. Load from worksheet prefills the current period, and the '
          'menu can clear all fields. GST follows the rate table for the '
          'worksheet.',
      tabIndex: 3,
      targetKey: _tabKeys[3],
    ),
    TutorialStep(
      chapter: 'Records',
      title: 'Finding, editing and deleting rows',
      body:
          'The Records tab lists Income, Expenses and Wages with counts. '
          'Search by category, employee, note, date or amount and filter with '
          'the All year / Q1–Q4 chips; the summary shows the number of entries '
          'and their total. Rows are grouped by month. Tap a row to edit it, '
          'or swipe left to delete after confirmation — a timestamped backup '
          'is made before every change. Use the + button for the shared '
          'expense scan-or-type flow, the tag icon for Categories, and the '
          '⋮ menu to export the current list as PDF (following kind, quarter '
          'and search), CSV or TSV.',
      tabIndex: 1,
      targetKey: _tabKeys[1],
    ),
    TutorialStep(
      chapter: 'Cloud sync & backups',
      title: 'Data files, backups and imports',
      body:
          'Settings → Data is your safety net. Data files lists every .qbs '
          'in the app and lets you open, share, delete or import one. Backups '
          'holds automatic snapshots made before the first change and before '
          'restores, plus Back up now for a manual SQLite snapshot; restore a '
          'backup with one tap and the current file is copied aside first. '
          'Share a copy of this file sends the .qbs to your downloads, '
          'accountant or another device. Import a .qbs file validates it '
          'before making it active. Keep a copy somewhere real: clearing '
          'browser or app storage removes local files.',
      tabIndex: 4,
      targetKey: _tabKeys[4],
    ),
    TutorialStep(
      chapter: 'Cloud sync & backups',
      title: 'Optional Google Drive sync',
      body:
          'Settings → Cloud backup is off until you tap Sign in with Google '
          'and allow Drive app-data access. Connected devices using the same '
          'Google account and OAuth project as OpenAusBAS-Desktop share one '
          'hidden file, openausbas-sync.qbs, in your own Drive appDataFolder; '
          'there is no OpenAusBAS server or account. With Auto sync on, the '
          'app pulls when it opens and uploads shortly after edits. Sync now '
          'runs a full check, and Disconnect removes the token and stops sync '
          'without touching local books. If both sides changed, both are '
          'kept and the losing copy becomes a timestamped conflict backup in '
          'Backups. Tokens stay on this device.',
      tabIndex: 4,
      targetKey: _tabKeys[4],
    ),
    TutorialStep(
      chapter: 'Settings & updates',
      title: 'Appearance, rates, browser and about',
      body:
          'Settings starts with the current worksheet card and New / '
          'Worksheets buttons. Under Appearance choose System, Light or Dark '
          'and toggle Sound effects; the classic layout and rounded cards are '
          'used everywhere. ATO rates shows the GST and super rate table, '
          'when it was last checked and a Check for updates button that only '
          'downloads the rate table when you ask. On the web, This browser '
          'handles installing to the home screen and shows where storage '
          'lives. About has this Tutorial replay, the version, source code, '
          'legal disclaimer and ATO guidance link. Hosted web builds also '
          'check version.json and prompt New version available with Later or '
          'Update, which refreshes the service worker and caches.',
      tabIndex: 4,
      targetKey: _tabKeys[4],
    ),
    const TutorialStep(
      chapter: 'All set',
      title: 'All set',
      body:
          'That is the full tour. Remember: your data stays on this device '
          'unless you connect Google Drive backup, every edit makes a backup, '
          'and .qbs files can be exported or imported at any time. Replay this '
          'tour from Settings → Tutorial whenever you want a refresher. Tap '
          'Done to start bookkeeping.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    // The web manifest advertises shortcuts as `?screen=…`; honour them when
    // the app is launched from the home screen.
    final screen = Uri.base.queryParameters['screen'];
    var openEditor = false;
    switch (screen) {
      case 'bas':
        _index = 0;
      case 'records':
        _index = 1;
      case 'add-expense':
        _index = 1;
        openEditor = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (openEditor) {
        showTxnEditor(context, widget.controller, kind: 'expenses');
      }
      if (!widget.controller.tutorialSeen) {
        _startTutorial();
      }
    });
  }

  void _select(int value) {
    widget.controller.playSound(AppSound.tap);
    setState(() => _index = value);
  }

  void _startTutorial() {
    setState(() {
      _tutorialStep = 0;
      _tutorialClosing = false;
      _tutorialVisible = true;
    });
  }

  void _goToTutorialStep(int step) {
    final steps = _tutorialSteps;
    final next = step.clamp(0, steps.length - 1);
    final tab = steps[next].tabIndex;
    setState(() {
      _tutorialStep = next;
      if (tab != null) _index = tab;
    });
  }

  void _nextTutorial() {
    if (_tutorialClosing) return;
    final steps = _tutorialSteps;
    if (_tutorialStep >= steps.length - 1) {
      unawaited(_finishTutorial());
      return;
    }
    widget.controller.playSound(AppSound.tap);
    _goToTutorialStep(_tutorialStep + 1);
  }

  void _backTutorial() {
    if (_tutorialClosing || _tutorialStep <= 0) return;
    widget.controller.playSound(AppSound.tap);
    _goToTutorialStep(_tutorialStep - 1);
  }

  Future<void> _finishTutorial() async {
    if (_tutorialClosing) return;
    if (_tutorialVisible) setState(() => _tutorialClosing = true);
    // Wait until `tutorialSeen` has been written and flushed before closing, so
    // a reload or PWA restart never brings the tour back unexpectedly.
    await widget.controller.markTutorialSeen();
    if (!mounted) return;
    setState(() {
      _tutorialVisible = false;
      _tutorialClosing = false;
    });
    widget.controller.playSound(AppSound.success);
  }

  Rect? _rectFor(GlobalKey? key) {
    final context = key?.currentContext;
    if (context == null) return null;
    final box = context.findRenderObject();
    if (box is RenderBox && box.attached && box.hasSize) {
      return box.localToGlobal(Offset.zero) & box.size;
    }
    return null;
  }

  List<NavigationDestination> _destinations(
    BuildContext context,
    int warnCount,
  ) {
    return [
      NavigationDestination(
        key: _tabKeys[0],
        icon: const Icon(Icons.receipt_long_outlined),
        selectedIcon: const Icon(Icons.receipt_long),
        label: 'BAS',
      ),
      NavigationDestination(
        key: _tabKeys[1],
        icon: const Icon(Icons.list_alt_outlined),
        selectedIcon: const Icon(Icons.list_alt),
        label: 'Records',
      ),
      NavigationDestination(
        key: _tabKeys[2],
        icon: const Icon(Icons.insights_outlined),
        selectedIcon: const Icon(Icons.insights),
        label: 'Reports',
      ),
      NavigationDestination(
        key: _tabKeys[3],
        icon: const Icon(Icons.calculate_outlined),
        selectedIcon: const Icon(Icons.calculate),
        label: 'Calc',
      ),
      NavigationDestination(
        key: _tabKeys[4],
        icon: Badge(
          isLabelVisible: warnCount > 0,
          smallSize: 7,
          backgroundColor: Theme.of(context).colorScheme.error,
          child: const Icon(Icons.settings_outlined),
        ),
        selectedIcon: const Icon(Icons.settings),
        label: 'Settings',
      ),
    ];
  }

  Widget _classicNav(BuildContext context, int warnCount) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 1.0,
          ),
        ),
      ),
      child: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: _destinations(context, warnCount),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final warnCount = widget.controller.warnings.length;
    final steps = _tutorialSteps;
    final step = steps[_tutorialStep.clamp(0, steps.length - 1)];
    return Stack(
      children: [
        Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              BasScreen(
                controller: widget.controller,
                onOpenRecords: () => _select(1),
              ),
              RecordsScreen(controller: widget.controller),
              ReportsScreen(controller: widget.controller),
              CalculatorScreen(controller: widget.controller),
              SettingsScreen(
                controller: widget.controller,
                onReplayTutorial: _startTutorial,
              ),
            ],
          ),
          bottomNavigationBar: _classicNav(context, warnCount),
        ),
        if (_tutorialVisible)
          Positioned.fill(
            child: TutorialOverlay(
              key: const Key('tutorial-overlay'),
              step: step,
              stepNumber: _tutorialStep + 1,
              totalSteps: steps.length,
              targetRect: _rectFor(step.targetKey),
              onNext: _nextTutorial,
              onBack: _backTutorial,
              onSkip: () => unawaited(_finishTutorial()),
            ),
          ),
      ],
    );
  }
}
