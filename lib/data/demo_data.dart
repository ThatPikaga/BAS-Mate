import 'dart:math';

import '../data/app_paths.dart';
import '../data/qbs_database.dart';

/// Builds a realistic demonstration file, used by the "See it with demo data"
/// button on first run and for screenshots. It never touches existing files.
class DemoData {
  static String build(AppPaths paths, {required int taxYear}) {
    final path = paths.uniqueDataPath('Kangaroo Coast Coffee Roasters.qbs');
    final db = QbsDatabase.open(
      path,
      readOnly: false,
      backupsDir: paths.backupsDir,
      fs: paths.fs,
    );
    try {
      final ws = db.createWorksheet(
        businessName: 'Kangaroo Coast Coffee Roasters',
        abn: '51824753556',
        taxYear: taxYear,
      );

      const incomeTypes = {
        'Cafe Bar Sales': 'Income with GST',
        'Wholesale Beans': 'Income with GST',
        'Online Orders': 'Income with GST',
        'GST-Free Catering': 'GST-Free Income',
        'Export Beans': 'Export Income',
      };
      for (final entry in incomeTypes.entries) {
        db.addCategory(ws, {
          'category': entry.key,
          'category_type': 'INCOME',
          'includes_gst': entry.value == 'Income with GST' ? 'TRUE' : 'FALSE',
          'business_use': 100,
        });
      }

      const expenseTypes = {
        'Coffee Beans': 'Non-Capital Expense',
        'Packaging': 'Non-Capital Expense',
        'Rent': 'Non-Capital Expense',
        'Utilities': 'Non-Capital Expense',
        'Marketing': 'Non-Capital Expense',
        'Professional Fees': 'Non-Capital Expense',
        'Espresso Machine': 'Capital Expense',
        'Business Insurance': 'GST-Free Expense',
      };
      for (final entry in expenseTypes.entries) {
        db.addCategory(ws, {
          'category': entry.key,
          'category_type': 'EXPENSE',
          'includes_gst':
              entry.value == 'GST-Free Expense' ? 'FALSE' : 'TRUE',
          'business_use': 100,
        });
      }

      for (final employee in ['Mia Chen', 'Jack Wilson']) {
        db.addCategory(ws, {
          'category': employee,
          'category_type': 'EMPLOYEE',
          'super_percent': 12,
          'business_use': 100,
        });
      }
      db.addCategory(ws, {
        'category': 'Store Room',
        'category_type': 'EXPENSE',
        'includes_gst': 'TRUE',
        'business_use': 80,
      });

      final random = Random(7);
      final startYear = taxYear - 1;
      const months = [
        [7, 8, 9, 10, 11, 12],
        [1, 2, 3, 4, 5, 6],
      ];
      String date(int year, int month, int day) =>
          '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

      for (final half in months) {
        for (final month in half) {
          final year = half == months[0] ? startYear : taxYear;
          for (final entry in incomeTypes.entries) {
            if (entry.key == 'GST-Free Catering' && month % 2 != 0) continue;
            if (entry.key == 'Export Beans' && month % 3 != 0) continue;
            final base = switch (entry.key) {
              'Cafe Bar Sales' => 5400,
              'Wholesale Beans' => 2600,
              'Online Orders' => 1700,
              'GST-Free Catering' => 900,
              _ => 2200,
            };
            final amount = base + random.nextInt(900) + random.nextDouble();
            db.addTransaction(ws, 'income', {
              'entry_date': date(
                  year, month, 4 + random.nextInt(20)),
              'income_category': entry.key,
              'income_type': entry.value,
              'amount': amount,
              'notes': entry.key == 'Online Orders' ? 'Web store payout' : '',
            });
          }

          for (final entry in expenseTypes.entries) {
            if (entry.key == 'Espresso Machine' && month != 8) continue;
            if (entry.key == 'Marketing' && month % 2 == 0) continue;
            final amount = switch (entry.key) {
              'Coffee Beans' => 1650,
              'Packaging' => 420,
              'Rent' => 2400,
              'Utilities' => 310,
              'Marketing' => 380,
              'Professional Fees' => 260,
              'Espresso Machine' => 2850,
              _ => 340,
            };
            db.addTransaction(ws, 'expenses', {
              'entry_date': date(year, month, 2 + random.nextInt(24)),
              'expense_category': entry.key,
              'expense_type': entry.value,
              'amount': amount + random.nextInt(120),
              'business_use':
                  entry.key == 'Utilities' ? 80 : 100,
              'notes': '',
            });
          }

          for (final employee in ['Mia Chen', 'Jack Wilson']) {
            final wage = employee == 'Mia Chen' ? 3100.0 : 2400.0;
            final withheld = employee == 'Mia Chen' ? 620.0 : 390.0;
            db.addTransaction(ws, 'wages', {
              'entry_date': date(year, month, 25),
              'employee': employee,
              'wage': wage,
              'withheld_type': 'PAYG Tax Withheld',
              'withheld': withheld,
              'superannuation': (wage * 0.12).roundToDouble(),
              'notes': '',
            });
          }
        }
      }

      // A couple of ATO labels so the "other labels" section has something real.
      db.setExtra(ws, '5A', 2, 1240);
      db.setExtra(ws, '7D', 2, 96.5);
      db.setExtra(ws, '1C', 4, 210);
    } finally {
      db.close();
    }
    return path;
  }
}
