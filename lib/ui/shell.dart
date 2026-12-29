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

class AppShell extends StatefulWidget {
  final AppController controller;

  const AppShell({super.key, required this.controller});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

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
    if (openEditor) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showTxnEditor(context, widget.controller, kind: 'expenses');
      });
    }
  }

  void _select(int value) {
    widget.controller.playSound(AppSound.tap);
    setState(() => _index = value);
  }

  List<NavigationDestination> _destinations(
    BuildContext context,
    int warnCount,
  ) {
    return [
      NavigationDestination(
        icon: const Icon(Icons.receipt_long_outlined),
        selectedIcon: const Icon(Icons.receipt_long),
        label: 'BAS',
      ),
      NavigationDestination(
        icon: const Icon(Icons.list_alt_outlined),
        selectedIcon: const Icon(Icons.list_alt),
        label: 'Records',
      ),
      NavigationDestination(
        icon: const Icon(Icons.insights_outlined),
        selectedIcon: const Icon(Icons.insights),
        label: 'Reports',
      ),
      NavigationDestination(
        icon: const Icon(Icons.calculate_outlined),
        selectedIcon: const Icon(Icons.calculate),
        label: 'Calc',
      ),
      NavigationDestination(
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
    return Scaffold(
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
          SettingsScreen(controller: widget.controller),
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
    );
  }
}
