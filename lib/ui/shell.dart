import 'package:material_ui/material_ui.dart';

import '../data/app_config.dart';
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
  int _tutorialStep = 0;

  List<TutorialStep> get _tutorialSteps => [
    const TutorialStep(
      title: 'Welcome to OpenAusBAS',
      body:
          'This quick tour shows where everything lives. You can skip it at '
          'any time and replay it later from Settings → Tutorial.',
    ),
    TutorialStep(
      title: 'BAS',
      body:
          'Your BAS home shows GST, PAYG and the amount payable or '
          'refundable. Tap Income, Expense or Wage to add a row.',
      tabIndex: 0,
      targetKey: _tabKeys[0],
    ),
    TutorialStep(
      title: 'Records',
      body:
          'Every income, expense and wage row lives here. Search or edit '
          'them, or use the + button to scan a receipt or add a row.',
      tabIndex: 1,
      targetKey: _tabKeys[1],
    ),
    TutorialStep(
      title: 'Reports',
      body:
          'Profit & loss, GST summaries and yearly figures are worked out '
          'from your records.',
      tabIndex: 2,
      targetKey: _tabKeys[2],
    ),
    TutorialStep(
      title: 'Calculator',
      body:
          'Check GST or BAS figures without changing your books — handy '
          'for a quick what-if.',
      tabIndex: 3,
      targetKey: _tabKeys[3],
    ),
    TutorialStep(
      title: 'Settings',
      body:
          'Choose a theme, back up or sync, check ATO rates, and replay '
          'this tour whenever you like.',
      tabIndex: 4,
      targetKey: _tabKeys[4],
    ),
    const TutorialStep(
      title: 'All set',
      body:
          'Your books stay on this device unless you connect optional '
          'cloud backup. Tap Done to get started.',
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
    final steps = _tutorialSteps;
    if (_tutorialStep >= steps.length - 1) {
      _finishTutorial();
      return;
    }
    widget.controller.playSound(AppSound.tap);
    _goToTutorialStep(_tutorialStep + 1);
  }

  void _backTutorial() {
    if (_tutorialStep <= 0) return;
    widget.controller.playSound(AppSound.tap);
    _goToTutorialStep(_tutorialStep - 1);
  }

  void _finishTutorial() {
    setState(() => _tutorialVisible = false);
    widget.controller.playSound(AppSound.success);
    widget.controller.markTutorialSeen();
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
    final layout = widget.controller.layout;
    final style = widget.controller.uiStyle;
    var borderWidth = layout == AppLayout.contrast ? 2.0 : 1.0;
    if (style == UiStyle.sharp) borderWidth = 1.3;
    if (style == UiStyle.outlined) borderWidth = 1.8;
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: borderWidth,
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

  Widget _compactNav(BuildContext context, int warnCount) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 0.6,
          ),
        ),
      ),
      child: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        height: 56,
        destinations: _destinations(context, warnCount),
      ),
    );
  }

  Widget _emeraldNav(BuildContext context, int warnCount) {
    final scheme = Theme.of(context).colorScheme;
    final style = widget.controller.uiStyle;
    final radius = switch (style) {
      UiStyle.rounded => 26.0,
      UiStyle.flat => 10.0,
      UiStyle.sharp => 3.0,
      UiStyle.outlined => 18.0,
    };
    final borderWidth = switch (style) {
      UiStyle.rounded => 1.0,
      UiStyle.flat => 1.0,
      UiStyle.sharp => 1.3,
      UiStyle.outlined => 1.8,
    };
    final shadowAlpha = switch (style) {
      UiStyle.rounded => 0.12,
      UiStyle.flat => 0.0,
      UiStyle.sharp => 0.08,
      UiStyle.outlined => 0.0,
    };
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: scheme.outlineVariant, width: borderWidth),
          boxShadow: shadowAlpha == 0
              ? null
              : [
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: shadowAlpha),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        clipBehavior: Clip.antiAlias,
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          backgroundColor: scheme.surface,
          elevation: 0,
          destinations: _destinations(context, warnCount),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final warnCount = widget.controller.warnings.length;
    final layout = widget.controller.layout;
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
          bottomNavigationBar: switch (layout) {
            AppLayout.classic => _classicNav(context, warnCount),
            AppLayout.emerald => _emeraldNav(context, warnCount),
            AppLayout.compact => _compactNav(context, warnCount),
            AppLayout.ocean => _classicNav(context, warnCount),
            AppLayout.sunset => _emeraldNav(context, warnCount),
            AppLayout.violet => _classicNav(context, warnCount),
            AppLayout.contrast => _classicNav(context, warnCount),
          },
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
              onSkip: _finishTutorial,
            ),
          ),
      ],
    );
  }
}
