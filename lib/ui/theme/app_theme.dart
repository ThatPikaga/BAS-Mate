import 'package:material_ui/material_ui.dart';

/// Colours carried over from the desktop OpenAusBAS palette: warm paper,
/// deep ink and a eucalyptus green. Dark mode keeps the same accents on navy.
class BasTint extends ThemeExtension<BasTint> {
  final Color income;
  final Color incomeHead;
  final Color expense;
  final Color expenseHead;
  final Color wages;
  final Color wagesHead;
  final Color bas;
  final Color basHead;
  final Color reports;
  final Color reportsHead;
  final Color warningBg;
  final Color warningFg;
  final Color ok;
  final Color bad;
  final Color sunken;
  final Color heroStart;
  final Color heroEnd;
  final Color heroInk;

  const BasTint({
    required this.income,
    required this.incomeHead,
    required this.expense,
    required this.expenseHead,
    required this.wages,
    required this.wagesHead,
    required this.bas,
    required this.basHead,
    required this.reports,
    required this.reportsHead,
    required this.warningBg,
    required this.warningFg,
    required this.ok,
    required this.bad,
    required this.sunken,
    required this.heroStart,
    required this.heroEnd,
    required this.heroInk,
  });

  static const light = BasTint(
    income: Color(0xFFE8F4EE),
    incomeHead: Color(0xFFC3E2D3),
    expense: Color(0xFFF9ECE0),
    expenseHead: Color(0xFFEFD0B0),
    wages: Color(0xFFFBF4DD),
    wagesHead: Color(0xFFF5E1A8),
    bas: Color(0xFFE9EEF5),
    basHead: Color(0xFFC5D4E6),
    reports: Color(0xFFEDF2EF),
    reportsHead: Color(0xFFCDDCD5),
    warningBg: Color(0xFFF6E2A8),
    warningFg: Color(0xFF5E4200),
    ok: Color(0xFF1F7D4D),
    bad: Color(0xFFB3261E),
    sunken: Color(0xFFF3EDE2),
    heroStart: Color(0xFF1F9D78),
    heroEnd: Color(0xFF0A5A46),
    heroInk: Color(0xFFFFFDF8),
  );

  static const dark = BasTint(
    income: Color(0xFF132C24),
    incomeHead: Color(0xFF1D4336),
    expense: Color(0xFF2D211B),
    expenseHead: Color(0xFF402E23),
    wages: Color(0xFF2C2819),
    wagesHead: Color(0xFF3B3520),
    bas: Color(0xFF1B2430),
    basHead: Color(0xFF293A50),
    reports: Color(0xFF172822),
    reportsHead: Color(0xFF234136),
    warningBg: Color(0xFF4B3A16),
    warningFg: Color(0xFFFFE2A0),
    ok: Color(0xFF5FD39A),
    bad: Color(0xFFFF8A80),
    sunken: Color(0xFF10161C),
    heroStart: Color(0xFF1B7A5D),
    heroEnd: Color(0xFF0A3A2C),
    heroInk: Color(0xFFECF7F1),
  );

  @override
  BasTint copyWith({
    Color? income,
    Color? incomeHead,
    Color? expense,
    Color? expenseHead,
    Color? wages,
    Color? wagesHead,
    Color? bas,
    Color? basHead,
    Color? reports,
    Color? reportsHead,
    Color? warningBg,
    Color? warningFg,
    Color? ok,
    Color? bad,
    Color? sunken,
    Color? heroStart,
    Color? heroEnd,
    Color? heroInk,
  }) {
    return BasTint(
      income: income ?? this.income,
      incomeHead: incomeHead ?? this.incomeHead,
      expense: expense ?? this.expense,
      expenseHead: expenseHead ?? this.expenseHead,
      wages: wages ?? this.wages,
      wagesHead: wagesHead ?? this.wagesHead,
      bas: bas ?? this.bas,
      basHead: basHead ?? this.basHead,
      reports: reports ?? this.reports,
      reportsHead: reportsHead ?? this.reportsHead,
      warningBg: warningBg ?? this.warningBg,
      warningFg: warningFg ?? this.warningFg,
      ok: ok ?? this.ok,
      bad: bad ?? this.bad,
      sunken: sunken ?? this.sunken,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      heroInk: heroInk ?? this.heroInk,
    );
  }

  @override
  BasTint lerp(BasTint? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return BasTint(
      income: mix(income, other.income),
      incomeHead: mix(incomeHead, other.incomeHead),
      expense: mix(expense, other.expense),
      expenseHead: mix(expenseHead, other.expenseHead),
      wages: mix(wages, other.wages),
      wagesHead: mix(wagesHead, other.wagesHead),
      bas: mix(bas, other.bas),
      basHead: mix(basHead, other.basHead),
      reports: mix(reports, other.reports),
      reportsHead: mix(reportsHead, other.reportsHead),
      warningBg: mix(warningBg, other.warningBg),
      warningFg: mix(warningFg, other.warningFg),
      ok: mix(ok, other.ok),
      bad: mix(bad, other.bad),
      sunken: mix(sunken, other.sunken),
      heroStart: mix(heroStart, other.heroStart),
      heroEnd: mix(heroEnd, other.heroEnd),
      heroInk: mix(heroInk, other.heroInk),
    );
  }
}

class _Palette {
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color text;
  final Color muted;
  final Color border;
  final Color borderSoft;
  final Color accent;
  final Color accentDark;
  final Color inputBg;

  const _Palette({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.text,
    required this.muted,
    required this.border,
    required this.borderSoft,
    required this.accent,
    required this.accentDark,
    required this.inputBg,
  });
}

const _light = _Palette(
  bg: Color(0xFFEFEAE0),
  surface: Color(0xFFFFFFFF),
  surfaceAlt: Color(0xFFF7F2E8),
  text: Color(0xFF24324A),
  muted: Color(0xFF6B6254),
  border: Color(0xFFD9CFBD),
  borderSoft: Color(0xFFE7DFD1),
  accent: Color(0xFF1F9D78),
  accentDark: Color(0xFF0A5A46),
  inputBg: Color(0xFFFFFDF8),
);

const _dark = _Palette(
  bg: Color(0xFF141B22),
  surface: Color(0xFF1E2731),
  surfaceAlt: Color(0xFF232D38),
  text: Color(0xFFE8EDF3),
  muted: Color(0xFF9AA8B7),
  border: Color(0xFF344252),
  borderSoft: Color(0xFF2A3644),
  accent: Color(0xFF3FBF92),
  accentDark: Color(0xFF1F7D63),
  inputBg: Color(0xFF121920),
);

ThemeData basTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final p = dark ? _dark : _light;
  final tint = dark ? BasTint.dark : BasTint.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.accent,
    onPrimary: dark ? const Color(0xFF04241B) : const Color(0xFFFFFFFF),
    primaryContainer:
        dark ? const Color(0xFF1B4A3C) : const Color(0xFFD5EDE3),
    onPrimaryContainer:
        dark ? const Color(0xFFB8F0D9) : const Color(0xFF0A5A46),
    secondary: p.accentDark,
    onSecondary: const Color(0xFFFFFFFF),
    secondaryContainer:
        dark ? const Color(0xFF24343D) : const Color(0xFFEFE6D5),
    onSecondaryContainer: p.text,
    tertiary: const Color(0xFFD99A3E),
    onTertiary: const Color(0xFF241703),
    error: tint.bad,
    onError: const Color(0xFFFFFFFF),
    errorContainer:
        dark ? const Color(0xFF4A201C) : const Color(0xFFFBDAD7),
    onErrorContainer: dark ? const Color(0xFFFFDAD6) : const Color(0xFF7A1710),
    surface: p.surface,
    onSurface: p.text,
    surfaceDim: p.bg,
    surfaceBright: p.surface,
    surfaceContainerLowest: p.surface,
    surfaceContainerLow: p.surfaceAlt,
    surfaceContainer: p.surfaceAlt,
    surfaceContainerHigh: p.surfaceAlt,
    surfaceContainerHighest: p.surfaceAlt,
    onSurfaceVariant: p.muted,
    outline: p.border,
    outlineVariant: p.borderSoft,
    shadow: const Color(0x33000000),
    scrim: const Color(0x66000000),
    inverseSurface: p.text,
    onInverseSurface: p.surface,
    inversePrimary: p.accent,
    surfaceTint: Colors.transparent,
  );

  final base = ThemeData(
    brightness: brightness,
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.bg,
    fontFamily: 'Manrope',
  );

  final text = base.textTheme
      .apply(fontFamily: 'Manrope', bodyColor: p.text, displayColor: p.text)
      .copyWith(
        displayLarge: base.textTheme.displayLarge?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 48,
          height: 1.02,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.5,
          color: p.text,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        displayMedium: base.textTheme.displayMedium?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 36,
          height: 1.05,
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
          color: p.text,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        headlineLarge: base.textTheme.headlineLarge?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
          color: p.text,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: p.text,
        ),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: p.text,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: p.text,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: p.text,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 15.5,
          height: 1.45,
          color: p.text,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 14,
          height: 1.4,
          color: p.text,
        ),
        bodySmall: base.textTheme.bodySmall?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 12.5,
          height: 1.35,
          color: p.muted,
        ),
        labelLarge: base.textTheme.labelLarge?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
        labelMedium: base.textTheme.labelMedium?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: p.muted,
        ),
        labelSmall: base.textTheme.labelSmall?.copyWith(
          fontFamily: 'Manrope',
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: p.muted,
        ),
      );

  return base.copyWith(
    textTheme: text,
    extensions: [tint],
    splashFactory: InkSparkle.splashFactory,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
      iconTheme: IconThemeData(color: p.text, size: 22),
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.borderSoft),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: p.borderSoft,
      thickness: 1,
      space: 1,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: p.accent.withValues(alpha: dark ? 0.26 : 0.16),
      height: 70,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return text.labelMedium!.copyWith(
          color: selected ? p.accent : p.muted,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          fontSize: 11.5,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 23,
          color: selected ? p.accent : p.muted,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: text.bodyMedium!.copyWith(color: p.muted),
      labelStyle: text.bodyMedium!.copyWith(color: p.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.accent, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: tint.bad),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: tint.bad, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: scheme.onPrimary,
        minimumSize: const Size(0, 50),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        textStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.text,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        side: BorderSide(color: p.border),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.accentDark,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: p.text,
        highlightColor: p.accent.withValues(alpha: 0.12),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: p.accent,
      foregroundColor: scheme.onPrimary,
      elevation: 3,
      focusElevation: 3,
      hoverElevation: 3,
      highlightElevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.surface,
      selectedColor: p.accent.withValues(alpha: dark ? 0.28 : 0.16),
      disabledColor: p.surfaceAlt,
      side: BorderSide(color: p.borderSoft),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: text.labelMedium!.copyWith(color: p.text),
      secondaryLabelStyle:
          text.labelMedium!.copyWith(color: p.accentDark, fontWeight: FontWeight.w700),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      showCheckmark: false,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.accent;
          return p.surface;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.onPrimary;
          return p.text;
        }),
        side: WidgetStatePropertyAll(BorderSide(color: p.borderSoft)),
        textStyle: WidgetStatePropertyAll(
          text.labelMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      showDragHandle: true,
      dragHandleColor: p.border,
      constraints: const BoxConstraints(maxWidth: 640),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: text.headlineSmall,
      contentTextStyle: text.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? const Color(0xFF2B3744) : const Color(0xFF24324A),
      contentTextStyle: text.bodyMedium!.copyWith(color: const Color(0xFFF5F7FA)),
      actionTextColor: const Color(0xFF7FE0BC),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      elevation: 4,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: p.muted,
      textColor: p.text,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.borderSoft),
      ),
      textStyle: text.bodyMedium,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
    sliderTheme: SliderThemeData(
      activeTrackColor: p.accent,
      inactiveTrackColor: p.borderSoft,
      thumbColor: p.accent,
      overlayColor: p.accent.withValues(alpha: 0.14),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected) ? Colors.white : p.muted),
      trackColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? p.accent
              : p.borderSoft),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
  );
}

extension BasTintContext on BuildContext {
  BasTint get tint => Theme.of(this).extension<BasTint>() ?? BasTint.light;
  ColorScheme get scheme => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
