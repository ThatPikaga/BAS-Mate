import 'package:material_ui/material_ui.dart';

import '../../core/bas.dart' as bas;
import '../../core/money.dart';
import '../../data/app_controller.dart';
import '../categories/categories_sheet.dart';
import '../exporters.dart';
import '../receipts/scan_receipt.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'transaction_editor.dart';

class RecordsScreen extends StatefulWidget {
  final AppController controller;

  const RecordsScreen({super.key, required this.controller});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  String _kind = 'income';
  int _quarter = 0;
  String _search = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, Object?>> get _rows => switch (_kind) {
        'income' => widget.controller.income,
        'expenses' => widget.controller.expenses,
        _ => widget.controller.wages,
      };

  List<Map<String, Object?>> get _filtered {
    final ws = widget.controller.worksheet;
    if (ws == null) return const [];
    final needle = _search.trim().toLowerCase();
    final rows = _rows.where((row) {
      final q = bas.quarterOf(row['entry_date'], ws.taxYear);
      if (q == null) return false;
      if (_quarter != 0 && q != _quarter) return false;
      if (needle.isEmpty) return true;
      final haystack = [
        _titleFor(row),
        row['notes'] ?? '',
        row['entry_date'] ?? '',
        money(asDouble(row[_amountKey])),
      ].join(' ').toLowerCase();
      return haystack.contains(needle);
    }).toList();
    rows.sort((a, b) {
      final dateCompare = (b['entry_date'] ?? '')
          .toString()
          .compareTo((a['entry_date'] ?? '').toString());
      if (dateCompare != 0) return dateCompare;
      return asInt(b['id']).compareTo(asInt(a['id']));
    });
    return rows;
  }

  String get _amountKey => _kind == 'wages' ? 'wage' : 'amount';

  String _titleFor(Map<String, Object?> row) => switch (_kind) {
        'income' => (row['income_category'] ?? '').toString(),
        'expenses' => (row['expense_category'] ?? '').toString(),
        _ => (row['employee'] ?? '').toString(),
      };

  String get _kindLabel => switch (_kind) {
        'income' => 'Income',
        'expenses' => 'Expenses',
        _ => 'Wages',
      };

  int _count(String kind) {
    final ws = widget.controller.worksheet;
    if (ws == null) return 0;
    final rows = switch (kind) {
      'income' => widget.controller.income,
      'expenses' => widget.controller.expenses,
      _ => widget.controller.wages,
    };
    return rows.where((row) {
      final q = bas.quarterOf(row['entry_date'], ws.taxYear);
      return q != null && (_quarter == 0 || q == _quarter);
    }).length;
  }

  double get _total => _filtered.fold(
      0.0, (sum, row) => sum + asDouble(row[_amountKey]));

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ws = widget.controller.worksheet;
        if (ws == null) {
          return const Scaffold(
            body: EmptyState(
              icon: Icons.folder_off_outlined,
              title: 'No worksheet',
              message: 'Open or create a worksheet first.',
            ),
          );
        }
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Records'),
                Text(
                  '$_kindLabel · FY ${ws.fy}',
                  style: context.text.bodySmall!.copyWith(fontSize: 11.5),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Scan a receipt',
                icon: const Icon(Icons.document_scanner_outlined),
                onPressed: () => startReceiptScan(context, widget.controller),
              ),
              IconButton(
                tooltip: 'Categories',
                icon: const Icon(Icons.sell_outlined),
                onPressed: () =>
                    showCategoriesSheet(context, widget.controller),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz),
                onSelected: (value) async {
                  if (value == 'csv') {
                    try {
                      await shareRecordsCsv(widget.controller, _kind);
                    } catch (error) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error.toString())),
                        );
                      }
                    }
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'csv',
                    child: Text('Export this list as CSV'),
                  ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: 'Add $_kindLabel',
            onPressed: () => _openAddMenu(context),
            child: const Icon(Icons.add, size: 26),
          ),
          body: Column(
            children: [
              _kindSelector(context),
              _filterBar(context, ws),
              _summaryBar(context, ws),
              Expanded(
                child: _filtered.isEmpty
                    ? EmptyState(
                        icon: _search.isNotEmpty
                            ? Icons.search_off
                            : Icons.list_alt_outlined,
                        title: _search.isNotEmpty
                            ? 'Nothing matches'
                            : 'No $_kindLabel yet',
                        message: _search.isNotEmpty
                            ? 'Try another category, note or amount.'
                            : 'Add your first row and the BAS works itself out.',
                        action: FilledButton.icon(
                          onPressed: () => showTxnEditor(
                            context,
                            widget.controller,
                            kind: _kind,
                          ),
                          icon: const Icon(Icons.add, size: 19),
                          label: Text('Add $_kindLabel'),
                        ),
                      )
                    : _groupedList(context, ws),
              ),
              const SizedBox(height: 76),
            ],
          ),
        );
      },
    );
  }

  /// One "add" button with the quickest route first: scan a receipt, or type
  /// it in. Income and wage tabs go straight to the editor.
  Future<void> _openAddMenu(BuildContext context) async {
    if (_kind != 'expenses') {
      await showTxnEditor(context, widget.controller, kind: _kind);
      return;
    }
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Row(
                children: [
                  Text(
                    'Add an expense',
                    style: Theme.of(ctx).textTheme.titleMedium!.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.document_scanner_outlined),
              title: const Text('Scan a receipt'),
              subtitle: const Text(
                  'Reads the photo, fills in the total, GST and category'),
              onTap: () => Navigator.of(ctx).pop('scan'),
            ),
            ListTile(
              leading: const Icon(Icons.keyboard_outlined),
              title: const Text('Type it in'),
              subtitle: const Text('The usual form, with every field'),
              onTap: () => Navigator.of(ctx).pop('manual'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'scan') {
      await startReceiptScan(context, widget.controller);
    } else if (action == 'manual') {
      await showTxnEditor(context, widget.controller, kind: 'expenses');
    }
  }

  /// Long-press menu for a row: look at the receipt or attach one.
  Future<void> _openRowMenu(
    BuildContext context,
    Map<String, Object?> row,
  ) async {
    final id = asInt(row['id']);
    final has = widget.controller.hasAttachment(id);
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (has)
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('View the receipt photo'),
                onTap: () => Navigator.of(ctx).pop('view'),
              ),
            ListTile(
              leading: const Icon(Icons.add_a_photo_outlined),
              title: Text(has ? 'Replace the receipt photo' : 'Attach a receipt photo'),
              onTap: () => Navigator.of(ctx).pop('attach'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit this row'),
              onTap: () => Navigator.of(ctx).pop('edit'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case 'view':
        await showReceiptPhoto(context, widget.controller, id, row);
      case 'attach':
        await attachReceiptToExpense(context, widget.controller, row);
      case 'edit':
        await showTxnEditor(context, widget.controller, kind: _kind, row: row);
    }
  }

  Widget _kindSelector(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          for (final kind in ['income', 'expenses', 'wages'])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 7),
                child: Material(
                  color: kind == _kind
                      ? context.scheme.primary
                      : context.scheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() {
                      _kind = kind;
                      _searchController.clear();
                      _search = '';
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: kind == _kind
                              ? Colors.transparent
                              : context.scheme.outlineVariant,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            switch (kind) {
                              'income' => 'Income',
                              'expenses' => 'Expenses',
                              _ => 'Wages',
                            },
                            style: context.text.labelMedium!.copyWith(
                              fontWeight: FontWeight.w800,
                              color: kind == _kind
                                  ? context.scheme.onPrimary
                                  : context.scheme.onSurface,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: kind == _kind
                                  ? context.scheme.onPrimary
                                      .withValues(alpha: 0.18)
                                  : context.tint.sunken,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${_count(kind)}',
                              style: context.text.labelSmall!.copyWith(
                                fontSize: 9.5,
                                letterSpacing: 0,
                                color: kind == _kind
                                    ? context.scheme.onPrimary
                                    : context.scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _filterBar(BuildContext context, dynamic ws) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _search = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search ${_kindLabel.toLowerCase()}',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _search.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _search = '');
                      },
                    ),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            children: [
              _filterChip(context, 0, 'All year'),
              for (final q in [1, 2, 3, 4])
                _filterChip(
                  context,
                  q,
                  '${bas.quarterShort[q]} ${bas.quarterMonths[q]}',
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filterChip(BuildContext context, int value, String label) {
    final selected = _quarter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: Material(
        color: selected
            ? context.scheme.primary.withValues(alpha: context.isDark ? 0.3 : 0.14)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => setState(() => _quarter = value),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? context.scheme.primary
                    : context.scheme.outlineVariant,
              ),
            ),
            child: Text(
              label,
              style: context.text.labelSmall!.copyWith(
                fontSize: 10.5,
                letterSpacing: 0.2,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected
                    ? context.scheme.primary
                    : context.scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _summaryBar(BuildContext context, dynamic ws) {
    final rows = _filtered;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
      child: Row(
        children: [
          Text(
            '${rows.length} ${rows.length == 1 ? 'entry' : 'entries'}',
            style: context.text.bodySmall!.copyWith(fontSize: 11.5),
          ),
          const Spacer(),
          Text(
            money(_total),
            style: moneyStyle(context, size: 13, weight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _groupedList(BuildContext context, dynamic ws) {
    final groups = <String, List<Map<String, Object?>>>{};
    for (final row in _filtered) {
      final date = bas.parseLooseDate(row['entry_date']);
      final key = date == null
          ? 'unknown'
          : '${date.year}-${date.month.toString().padLeft(2, '0')}';
      groups.putIfAbsent(key, () => []).add(row);
    }
    final keys = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index];
        final rows = groups[key]!;
        final total = rows.fold(
            0.0, (sum, row) => sum + asDouble(row[_amountKey]));
        final date = key == 'unknown'
            ? null
            : DateTime.parse('$key-01');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(4, index == 0 ? 6 : 16, 4, 8),
              child: Row(
                children: [
                  Text(
                    date == null
                        ? 'No date'
                        : monthYear(bas.isoDate(date)),
                    style: context.text.titleMedium!.copyWith(fontSize: 13.5),
                  ),
                  const Spacer(),
                  Text(
                    '${rows.length} · ${money(total)}',
                    style: context.text.bodySmall!.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SectionCard(
                padding: EdgeInsets.zero,
                radius: 18,
                child: Column(
                  children: [
                    for (var i = 0; i < rows.length; i++) ...[
                      _rowTile(context, rows[i]),
                      if (i < rows.length - 1) const DividerLine(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _rowTile(BuildContext context, Map<String, Object?> row) {
    final id = asInt(row['id']);
    final title = _titleFor(row).isEmpty
        ? (_kind == 'wages' ? '[no employee]' : '[no category]')
        : _titleFor(row);
    final amount = asDouble(row[_amountKey]);
    final date = shortDate(row['entry_date'].toString());
    final notes = (row['notes'] ?? '').toString().trim();
    final gst = asDouble(row['gst']);
    final withheld = asDouble(row['withheld']);
    final superAmount = asDouble(row['superannuation']);
    final use = asDouble(row['business_use'], 100);
    final tint = switch (_kind) {
      'income' => (context.tint.income, context.scheme.primary),
      'expenses' => (context.tint.expense, const Color(0xFFB26A2E)),
      _ => (context.tint.wages, const Color(0xFF9A7A16)),
    };
    final detail = switch (_kind) {
      'income' => [
          date,
          (row['income_type'] ?? '').toString(),
          if (notes.isNotEmpty) notes,
        ].join('  ·  '),
      'expenses' => [
          date,
          '${use.toStringAsFixed(0)}% business',
          if (widget.controller.hasAttachment(id)) 'receipt attached',
          if (notes.isNotEmpty) notes,
        ].join('  ·  '),
      _ => [
          date,
          if (withheld > 0) 'PAYG ${money(withheld)}',
          if (superAmount > 0) 'Super ${money(superAmount)}',
        ].join('  ·  '),
    };
    final subAmount = switch (_kind) {
      'income' => gst > 0 ? 'GST ${money(gst)}' : 'No GST',
      'expenses' =>
        'GST credit ${money(gst * use / 100)}',
      _ => withheld > 0 ? 'Withheld ${money(withheld)}' : 'No withholding',
    };
    return Dismissible(
      key: ValueKey('$id-$_kind'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        final ok = await showConfirmDialog(
          context,
          title: 'Delete this row?',
          message:
              '$title · ${money(amount)}. A timestamped backup is made first.',
        );
        if (ok) {
          widget.controller.deleteTransaction(_kind, id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Row deleted · backup kept')),
            );
          }
        }
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        color: context.scheme.error,
        child: Icon(Icons.delete_outline, color: context.scheme.onError),
      ),
      child: Material(
        color: context.scheme.surface,
        child: InkWell(
          onTap: () => showTxnEditor(
            context,
            widget.controller,
            kind: _kind,
            row: row,
          ),
          onLongPress: _kind == 'expenses'
              ? () => _openRowMenu(context, row)
              : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 11, 14, 11),
            child: Row(
              children: [
                IconBadge(
                  icon: switch (_kind) {
                    'income' => Icons.arrow_downward,
                    'expenses' => Icons.arrow_upward,
                    _ => Icons.person_outline,
                  },
                  background: tint.$1,
                  foreground: tint.$2,
                  size: 36,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            context.text.bodySmall!.copyWith(fontSize: 11.2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      money(amount),
                      style: moneyStyle(context,
                          size: 14,
                          weight: FontWeight.w800,
                          color: _kind == 'income'
                              ? context.tint.ok
                              : context.scheme.onSurface),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subAmount,
                      style: context.text.bodySmall!.copyWith(fontSize: 10.3),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
