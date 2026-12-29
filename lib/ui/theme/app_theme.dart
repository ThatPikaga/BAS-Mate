import 'package:material_ui/material_ui.dart';

import '../../data/app_config.dart';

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

  static const emeraldLight = BasTint(
    income: Color(0xFFE4F3EC),
    incomeHead: Color(0xFFBEDFCE),
    expense: Color(0xFFFBF1E2),
    expenseHead: Color(0xFFF0DDB8),
    wages: Color(0xFFFBF5DC),
    wagesHead: Color(0xFFF3E2A6),
    bas: Color(0xFFE8EEF3),
    basHead: Color(0xFFC1D2E2),
    reports: Color(0xFFEAF2EC),
    reportsHead: Color(0xFFC4DBCC),
    warningBg: Color(0xFFF6E2A8),
    warningFg: Color(0xFF5E4200),
    ok: Color(0xFF0A6B4F),
    bad: Color(0xFFB3261E),
    sunken: Color(0xFFEFF3EE),
    heroStart: Color(0xFF0F8A66),
    heroEnd: Color(0xFF0A5A46),
    heroInk: Color(0xFFFFFDF8),
  );

  static const emeraldDark = BasTint(
    income: Color(0xFF102A22),
    incomeHead: Color(0xFF174234),
    expense: Color(0xFF2C2418),
    expenseHead: Color(0xFF3E321E),
    wages: Color(0xFF2B2818),
    wagesHead: Color(0xFF3A3520),
    bas: Color(0xFF1A2530),
    basHead: Color(0xFF283B50),
    reports: Color(0xFF152822),
    reportsHead: Color(0xFF214136),
    warningBg: Color(0xFF4B3A16),
    warningFg: Color(0xFFFFE2A0),
    ok: Color(0xFF5FD39A),
    bad: Color(0xFFFF8A80),
    sunken: Color(0xFF0F1814),
    heroStart: Color(0xFF168B68),
    heroEnd: Color(0xFF0A3A2C),
    heroInk: Color(0xFFECF7F1),
  );

  static const oceanLight = BasTint(
    income: Color(0xFFDFF3EE),
    incomeHead: Color(0xFFB8E3D8),
    expense: Color(0xFFFBEADE),
    expenseHead: Color(0xFFF1CDAF),
    wages: Color(0xFFFAF2DC),
    wagesHead: Color(0xFFF0DFAE),
    bas: Color(0xFFE2EEF8),
    basHead: Color(0xFFB9D4EA),
    reports: Color(0xFFE7F1F5),
    reportsHead: Color(0xFFC0D6E3),
    warningBg: Color(0xFFF6E2A8),
    warningFg: Color(0xFF5E4200),
    ok: Color(0xFF0F7B6C),
    bad: Color(0xFFB3261E),
    sunken: Color(0xFFE0ECF3),
    heroStart: Color(0xFF1E8AB8),
    heroEnd: Color(0xFF0E4E75),
    heroInk: Color(0xFFF7FCFF),
  );

  static const oceanDark = BasTint(
    income: Color(0xFF0F2A2A),
    incomeHead: Color(0xFF174542),
    expense: Color(0xFF2D211B),
    expenseHead: Color(0xFF402E23),
    wages: Color(0xFF2C2819),
    wagesHead: Color(0xFF3B3520),
    bas: Color(0xFF132638),
    basHead: Color(0xFF1C3A54),
    reports: Color(0xFF12262F),
    reportsHead: Color(0xFF1B3B48),
    warningBg: Color(0xFF4B3A16),
    warningFg: Color(0xFFFFE2A0),
    ok: Color(0xFF52D1C0),
    bad: Color(0xFFFF8A80),
    sunken: Color(0xFF0B1A24),
    heroStart: Color(0xFF1B7FA8),
    heroEnd: Color(0xFF0A3550),
    heroInk: Color(0xFFECF7FB),
  );

  static const sunsetLight = BasTint(
    income: Color(0xFFE8F2E4),
    incomeHead: Color(0xFFC9E0BF),
    expense: Color(0xFFF9E6DC),
    expenseHead: Color(0xFFEFC7B3),
    wages: Color(0xFFFBF1D4),
    wagesHead: Color(0xFFF3DDA2),
    bas: Color(0xFFF2E8DF),
    basHead: Color(0xFFDFC9B8),
    reports: Color(0xFFF5EDE4),
    reportsHead: Color(0xFFE5D2C0),
    warningBg: Color(0xFFF6E2A8),
    warningFg: Color(0xFF5E4200),
    ok: Color(0xFF2E7D4F),
    bad: Color(0xFFB3261E),
    sunken: Color(0xFFF5E9DD),
    heroStart: Color(0xFFD06A35),
    heroEnd: Color(0xFF8E3A18),
    heroInk: Color(0xFFFFF9F3),
  );

  static const sunsetDark = BasTint(
    income: Color(0xFF1B2E1D),
    incomeHead: Color(0xFF29462C),
    expense: Color(0xFF33201A),
    expenseHead: Color(0xFF482C22),
    wages: Color(0xFF322817),
    wagesHead: Color(0xFF44361E),
    bas: Color(0xFF2A211C),
    basHead: Color(0xFF403029),
    reports: Color(0xFF28201B),
    reportsHead: Color(0xFF3D2E26),
    warningBg: Color(0xFF4B3A16),
    warningFg: Color(0xFFFFE2A0),
    ok: Color(0xFF6FD39A),
    bad: Color(0xFFFF8A80),
    sunken: Color(0xFF150E0C),
    heroStart: Color(0xFFC46A3F),
    heroEnd: Color(0xFF6E2A10),
    heroInk: Color(0xFFFFF1E6),
  );

  static const violetLight = BasTint(
    income: Color(0xFFE9F2EA),
    incomeHead: Color(0xFFC9DFCC),
    expense: Color(0xFFF7E7E4),
    expenseHead: Color(0xFFEBC8C3),
    wages: Color(0xFFF8F0D8),
    wagesHead: Color(0xFFEEDDA8),
    bas: Color(0xFFEAE7F7),
    basHead: Color(0xFFCCC5E8),
    reports: Color(0xFFEEEAF7),
    reportsHead: Color(0xFFD6CEEA),
    warningBg: Color(0xFFF6E2A8),
    warningFg: Color(0xFF5E4200),
    ok: Color(0xFF2E7D5B),
    bad: Color(0xFFB3261E),
    sunken: Color(0xFFECE7F5),
    heroStart: Color(0xFF7C5CC7),
    heroEnd: Color(0xFF4A3184),
    heroInk: Color(0xFFFBF9FF),
  );

  static const violetDark = BasTint(
    income: Color(0xFF16281F),
    incomeHead: Color(0xFF223D2F),
    expense: Color(0xFF2E2028),
    expenseHead: Color(0xFF422C38),
    wages: Color(0xFF2C2819),
    wagesHead: Color(0xFF3B3520),
    bas: Color(0xFF1D1A3F),
    basHead: Color(0xFF2B2757),
    reports: Color(0xFF1B1935),
    reportsHead: Color(0xFF29254A),
    warningBg: Color(0xFF4B3A16),
    warningFg: Color(0xFFFFE2A0),
    ok: Color(0xFF63D3A0),
    bad: Color(0xFFFF8A80),
    sunken: Color(0xFF100E1E),
    heroStart: Color(0xFF7E5FC4),
    heroEnd: Color(0xFF3B2669),
    heroInk: Color(0xFFF2EEFF),
  );

  static const contrastLight = BasTint(
    income: Color(0xFFE6F7EA),
    incomeHead: Color(0xFF006B2E),
    expense: Color(0xFFFFF0E6),
    expenseHead: Color(0xFF9A3B00),
    wages: Color(0xFFFFF8CC),
    wagesHead: Color(0xFF7A5C00),
    bas: Color(0xFFE6F0FF),
    basHead: Color(0xFF004A99),
    reports: Color(0xFFF0ECFF),
    reportsHead: Color(0xFF4B2C99),
    warningBg: Color(0xFFFFE44D),
    warningFg: Color(0xFF000000),
    ok: Color(0xFF006B2E),
    bad: Color(0xFFB00020),
    sunken: Color(0xFFF2F2F2),
    heroStart: Color(0xFF000000),
    heroEnd: Color(0xFF000000),
    heroInk: Color(0xFFFFFFFF),
  );

  static const contrastDark = BasTint(
    income: Color(0xFF0A1A0A),
    incomeHead: Color(0xFF4CFF88),
    expense: Color(0xFF1F1000),
    expenseHead: Color(0xFFFF9A4C),
    wages: Color(0xFF1A1800),
    wagesHead: Color(0xFFFFD400),
    bas: Color(0xFF001020),
    basHead: Color(0xFF66B3FF),
    reports: Color(0xFF100820),
    reportsHead: Color(0xFFB699FF),
    warningBg: Color(0xFFFFD400),
    warningFg: Color(0xFF000000),
    ok: Color(0xFF66E08A),
    bad: Color(0xFFFF6B6B),
    sunken: Color(0xFF111111),
    heroStart: Color(0xFFFFD400),
    heroEnd: Color(0xFFFFD400),
    heroInk: Color(0xFF000000),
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

const _emeraldLight = _Palette(
  bg: Color(0xFFF4F6F2),
  surface: Color(0xFFFFFFFF),
  surfaceAlt: Color(0xFFEEF3ED),
  text: Color(0xFF15251F),
  muted: Color(0xFF5C6E65),
  border: Color(0xFFD2DDD4),
  borderSoft: Color(0xFFE0E8E1),
  accent: Color(0xFF0A6B4F),
  accentDark: Color(0xFF084F3B),
  inputBg: Color(0xFFFFFFFF),
);

const _emeraldDark = _Palette(
  bg: Color(0xFF0F1714),
  surface: Color(0xFF16221D),
  surfaceAlt: Color(0xFF1B2A24),
  text: Color(0xFFE8F0EB),
  muted: Color(0xFF9FB3A8),
  border: Color(0xFF31453B),
  borderSoft: Color(0xFF25352D),
  accent: Color(0xFF35B98B),
  accentDark: Color(0xFF1F8A66),
  inputBg: Color(0xFF111C17),
);

const _oceanLight = _Palette(
  bg: Color(0xFFEAF2F7),
  surface: Color(0xFFFFFFFF),
  surfaceAlt: Color(0xFFF2F7FB),
  text: Color(0xFF0E2233),
  muted: Color(0xFF4E6477),
  border: Color(0xFFBED1DF),
  borderSoft: Color(0xFFD4E2EC),
  accent: Color(0xFF1673A8),
  accentDark: Color(0xFF0E4E75),
  inputBg: Color(0xFFFFFFFF),
);

const _oceanDark = _Palette(
  bg: Color(0xFF0A1620),
  surface: Color(0xFF102230),
  surfaceAlt: Color(0xFF162C3D),
  text: Color(0xFFE7F1F8),
  muted: Color(0xFF9AB4C7),
  border: Color(0xFF2C4A60),
  borderSoft: Color(0xFF223C4F),
  accent: Color(0xFF4CA9DE),
  accentDark: Color(0xFF2B86BC),
  inputBg: Color(0xFF0C1A26),
);

const _sunsetLight = _Palette(
  bg: Color(0xFFFBF1E6),
  surface: Color(0xFFFFFFFF),
  surfaceAlt: Color(0xFFFFF7EF),
  text: Color(0xFF3B2418),
  muted: Color(0xFF7A5B49),
  border: Color(0xFFE5CDB9),
  borderSoft: Color(0xFFEFDDCE),
  accent: Color(0xFFC45A2C),
  accentDark: Color(0xFF8E3A18),
  inputBg: Color(0xFFFFFFFF),
);

const _sunsetDark = _Palette(
  bg: Color(0xFF1A1210),
  surface: Color(0xFF241916),
  surfaceAlt: Color(0xFF2C201C),
  text: Color(0xFFF6E9E0),
  muted: Color(0xFFC2A392),
  border: Color(0xFF4A342B),
  borderSoft: Color(0xFF3A2922),
  accent: Color(0xFFEA8A57),
  accentDark: Color(0xFFC46A3F),
  inputBg: Color(0xFF1E1512),
);

const _violetLight = _Palette(
  bg: Color(0xFFF3F0FA),
  surface: Color(0xFFFFFFFF),
  surfaceAlt: Color(0xFFF8F5FD),
  text: Color(0xFF231C3A),
  muted: Color(0xFF6A5F85),
  border: Color(0xFFD7CCEB),
  borderSoft: Color(0xFFE5DDF3),
  accent: Color(0xFF6B4BB5),
  accentDark: Color(0xFF4A3184),
  inputBg: Color(0xFFFFFFFF),
);

const _violetDark = _Palette(
  bg: Color(0xFF141225),
  surface: Color(0xFF1D1A33),
  surfaceAlt: Color(0xFF25213F),
  text: Color(0xFFECE9F8),
  muted: Color(0xFFACA3C8),
  border: Color(0xFF3D3660),
  borderSoft: Color(0xFF302A4D),
  accent: Color(0xFF9B7AE0),
  accentDark: Color(0xFF7E5FC4),
  inputBg: Color(0xFF171429),
);

const _contrastLight = _Palette(
  bg: Color(0xFFFFFFFF),
  surface: Color(0xFFFFFFFF),
  surfaceAlt: Color(0xFFFFF6CC),
  text: Color(0xFF000000),
  muted: Color(0xFF1A1A1A),
  border: Color(0xFF000000),
  borderSoft: Color(0xFF000000),
  accent: Color(0xFF000000),
  accentDark: Color(0xFF000000),
  inputBg: Color(0xFFFFFFFF),
);

const _contrastDark = _Palette(
  bg: Color(0xFF000000),
  surface: Color(0xFF000000),
  surfaceAlt: Color(0xFF1A1A1A),
  text: Color(0xFFFFFFFF),
  muted: Color(0xFFF0F0F0),
  border: Color(0xFFFFFFFF),
  borderSoft: Color(0xFFFFFFFF),
  accent: Color(0xFFFFD400),
  accentDark: Color(0xFFFFD400),
  inputBg: Color(0xFF000000),
);

TextTheme _scaledTextTheme(TextTheme t, double factor) {
  TextStyle? scale(TextStyle? style) => style?.copyWith(
    fontSize: style.fontSize == null ? null : style.fontSize! * factor,
  );
  return t.copyWith(
    displayLarge: scale(t.displayLarge),
    displayMedium: scale(t.displayMedium),
    displaySmall: scale(t.displaySmall),
    headlineLarge: scale(t.headlineLarge),
    headlineMedium: scale(t.headlineMedium),
    headlineSmall: scale(t.headlineSmall),
    titleLarge: scale(t.titleLarge),
    titleMedium: scale(t.titleMedium),
    titleSmall: scale(t.titleSmall),
    bodyLarge: scale(t.bodyLarge),
    bodyMedium: scale(t.bodyMedium),
    bodySmall: scale(t.bodySmall),
    labelLarge: scale(t.labelLarge),
    labelMedium: scale(t.labelMedium),
    labelSmall: scale(t.labelSmall),
  );
}

ThemeData basTheme(
  Brightness brightness, {
  AppLayout layout = AppLayout.classic,
  UiStyle style = UiStyle.rounded,
}) {
  final dark = brightness == Brightness.dark;
  final compact = layout == AppLayout.compact;
  final contrast = layout == AppLayout.contrast;

  final _Palette p = switch (layout) {
    AppLayout.classic => dark ? _dark : _light,
    AppLayout.emerald ||
    AppLayout.compact => dark ? _emeraldDark : _emeraldLight,
    AppLayout.ocean => dark ? _oceanDark : _oceanLight,
    AppLayout.sunset => dark ? _sunsetDark : _sunsetLight,
    AppLayout.violet => dark ? _violetDark : _violetLight,
    AppLayout.contrast => dark ? _contrastDark : _contrastLight,
  };
  final BasTint tint = switch (layout) {
    AppLayout.classic => dark ? BasTint.dark : BasTint.light,
    AppLayout.emerald ||
    AppLayout.compact => dark ? BasTint.emeraldDark : BasTint.emeraldLight,
    AppLayout.ocean => dark ? BasTint.oceanDark : BasTint.oceanLight,
    AppLayout.sunset => dark ? BasTint.sunsetDark : BasTint.sunsetLight,
    AppLayout.violet => dark ? BasTint.violetDark : BasTint.violetLight,
    AppLayout.contrast => dark ? BasTint.contrastDark : BasTint.contrastLight,
  };

  // Layout defaults: classic/emerald/compact keep their original values.
  var cardRadius = switch (layout) {
    AppLayout.classic => 20.0,
    AppLayout.emerald => 26.0,
    AppLayout.compact => 14.0,
    AppLayout.ocean => 20.0,
    AppLayout.sunset => 24.0,
    AppLayout.violet => 22.0,
    AppLayout.contrast => 3.0,
  };
  var fieldRadius = switch (layout) {
    AppLayout.classic => 14.0,
    AppLayout.emerald => 16.0,
    AppLayout.compact => 10.0,
    AppLayout.ocean => 14.0,
    AppLayout.sunset => 16.0,
    AppLayout.violet => 16.0,
    AppLayout.contrast => 3.0,
  };
  var buttonRadius = switch (layout) {
    AppLayout.classic => 14.0,
    AppLayout.emerald => 16.0,
    AppLayout.compact => 10.0,
    AppLayout.ocean => 14.0,
    AppLayout.sunset => 16.0,
    AppLayout.violet => 16.0,
    AppLayout.contrast => 3.0,
  };
  var chipRadius = switch (layout) {
    AppLayout.classic => 12.0,
    AppLayout.emerald => 14.0,
    AppLayout.compact => 8.0,
    AppLayout.ocean => 12.0,
    AppLayout.sunset => 14.0,
    AppLayout.violet => 14.0,
    AppLayout.contrast => 3.0,
  };
  var smallRadius = switch (layout) {
    AppLayout.classic => 12.0,
    AppLayout.emerald => 14.0,
    AppLayout.compact => 8.0,
    AppLayout.ocean => 12.0,
    AppLayout.sunset => 14.0,
    AppLayout.violet => 14.0,
    AppLayout.contrast => 3.0,
  };
  var dialogRadius = switch (layout) {
    AppLayout.classic => 24.0,
    AppLayout.emerald => 28.0,
    AppLayout.compact => 18.0,
    AppLayout.ocean => 24.0,
    AppLayout.sunset => 26.0,
    AppLayout.violet => 26.0,
    AppLayout.contrast => 4.0,
  };
  var sheetRadius = switch (layout) {
    AppLayout.classic => 26.0,
    AppLayout.emerald => 32.0,
    AppLayout.compact => 18.0,
    AppLayout.ocean => 26.0,
    AppLayout.sunset => 30.0,
    AppLayout.violet => 30.0,
    AppLayout.contrast => 4.0,
  };
  var listTileRadius = switch (layout) {
    AppLayout.classic => 14.0,
    AppLayout.emerald => 18.0,
    AppLayout.compact => 10.0,
    AppLayout.ocean => 14.0,
    AppLayout.sunset => 16.0,
    AppLayout.violet => 16.0,
    AppLayout.contrast => 3.0,
  };
  var snackRadius = switch (layout) {
    AppLayout.classic => 14.0,
    AppLayout.emerald => 16.0,
    AppLayout.compact => 10.0,
    AppLayout.ocean => 14.0,
    AppLayout.sunset => 16.0,
    AppLayout.violet => 16.0,
    AppLayout.contrast => 3.0,
  };
  var fabRadius = switch (layout) {
    AppLayout.classic => 18.0,
    AppLayout.emerald => 22.0,
    AppLayout.compact => 12.0,
    AppLayout.ocean => 18.0,
    AppLayout.sunset => 22.0,
    AppLayout.violet => 20.0,
    AppLayout.contrast => 3.0,
  };
  var popupRadius = switch (layout) {
    AppLayout.classic => 16.0,
    AppLayout.emerald => 20.0,
    AppLayout.compact => 12.0,
    AppLayout.ocean => 16.0,
    AppLayout.sunset => 20.0,
    AppLayout.violet => 20.0,
    AppLayout.contrast => 3.0,
  };

  var cardElevation = switch (layout) {
    AppLayout.emerald => 1.5,
    AppLayout.sunset => 1.0,
    AppLayout.violet => 1.5,
    _ => 0.0,
  };
  var fabElevation = contrast ? 0.0 : 3.0;
  var snackElevation = contrast ? 0.0 : 4.0;
  var borderWidth = contrast ? 2.0 : 1.0;
  var focusBorderWidth = contrast ? 2.4 : 1.6;

  // Independent UI shape/style overrides layout radii/borders/elevation while
  // leaving the layout's palette and navigation untouched.
  switch (style) {
    case UiStyle.rounded:
      break;
    case UiStyle.flat:
      cardRadius = 10.0;
      fieldRadius = 8.0;
      buttonRadius = 8.0;
      chipRadius = 6.0;
      smallRadius = 6.0;
      dialogRadius = 12.0;
      sheetRadius = 16.0;
      listTileRadius = 8.0;
      snackRadius = 8.0;
      fabRadius = 10.0;
      popupRadius = 8.0;
      cardElevation = 0.0;
      fabElevation = 0.0;
      snackElevation = 0.0;
      borderWidth = 1.0;
      focusBorderWidth = 1.6;
    case UiStyle.sharp:
      cardRadius = 3.0;
      fieldRadius = 3.0;
      buttonRadius = 3.0;
      chipRadius = 2.0;
      smallRadius = 2.0;
      dialogRadius = 4.0;
      sheetRadius = 4.0;
      listTileRadius = 3.0;
      snackRadius = 3.0;
      fabRadius = 3.0;
      popupRadius = 3.0;
      cardElevation = 0.0;
      fabElevation = 1.0;
      snackElevation = 2.0;
      borderWidth = 1.3;
      focusBorderWidth = 1.8;
    case UiStyle.outlined:
      cardRadius = 16.0;
      fieldRadius = 14.0;
      buttonRadius = 14.0;
      chipRadius = 12.0;
      smallRadius = 12.0;
      dialogRadius = 16.0;
      sheetRadius = 20.0;
      listTileRadius = 14.0;
      snackRadius = 14.0;
      fabRadius = 14.0;
      popupRadius = 14.0;
      cardElevation = 0.0;
      fabElevation = 0.0;
      snackElevation = 0.0;
      borderWidth = 1.8;
      focusBorderWidth = 2.0;
  }

  final gold = dark ? const Color(0xFFD4A64A) : const Color(0xFFC8962E);
  final onPrimary = switch (layout) {
    AppLayout.classic =>
      dark ? const Color(0xFF04241B) : const Color(0xFFFFFFFF),
    AppLayout.emerald || AppLayout.compact => const Color(0xFFFFFFFF),
    AppLayout.ocean => dark ? const Color(0xFF04202F) : const Color(0xFFFFFFFF),
    AppLayout.sunset =>
      dark ? const Color(0xFF2A1208) : const Color(0xFFFFFFFF),
    AppLayout.violet =>
      dark ? const Color(0xFF150F2E) : const Color(0xFFFFFFFF),
    AppLayout.contrast =>
      dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
  };
  final primaryContainer = switch (layout) {
    AppLayout.classic =>
      dark ? const Color(0xFF1B4A3C) : const Color(0xFFD5EDE3),
    AppLayout.emerald || AppLayout.compact =>
      dark ? const Color(0xFF113A2C) : const Color(0xFFD7EEE1),
    AppLayout.ocean => dark ? const Color(0xFF123A52) : const Color(0xFFCDE6F5),
    AppLayout.sunset =>
      dark ? const Color(0xFF4A2818) : const Color(0xFFF7DCCB),
    AppLayout.violet =>
      dark ? const Color(0xFF30275A) : const Color(0xFFE2D9F5),
    AppLayout.contrast =>
      dark ? const Color(0xFF4D3F00) : const Color(0xFFFFE97F),
  };
  final onPrimaryContainer = switch (layout) {
    AppLayout.classic =>
      dark ? const Color(0xFFB8F0D9) : const Color(0xFF0A5A46),
    AppLayout.emerald || AppLayout.compact =>
      dark ? const Color(0xFFB9F0D8) : const Color(0xFF0A4D3A),
    AppLayout.ocean => dark ? const Color(0xFFBFE3F8) : const Color(0xFF0E4E75),
    AppLayout.sunset =>
      dark ? const Color(0xFFFFD8C2) : const Color(0xFF7A2E10),
    AppLayout.violet =>
      dark ? const Color(0xFFE4D9FF) : const Color(0xFF4A3184),
    AppLayout.contrast =>
      dark ? const Color(0xFFFFF3B8) : const Color(0xFF000000),
  };
  final secondary = switch (layout) {
    AppLayout.classic => p.accentDark,
    AppLayout.emerald || AppLayout.compact => gold,
    AppLayout.ocean => p.accentDark,
    AppLayout.sunset =>
      dark ? const Color(0xFFE8B35A) : const Color(0xFFD08A2E),
    AppLayout.violet =>
      dark ? const Color(0xFFD9B25A) : const Color(0xFFB98A24),
    AppLayout.contrast => const Color(0xFFFFD400),
  };
  final onSecondary = contrast
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
  final secondaryContainer = switch (layout) {
    AppLayout.classic =>
      dark ? const Color(0xFF24343D) : const Color(0xFFEFE6D5),
    AppLayout.emerald || AppLayout.compact =>
      dark ? const Color(0xFF3B3220) : const Color(0xFFF4E8CE),
    AppLayout.ocean => dark ? const Color(0xFF1A3445) : const Color(0xFFE1EEF5),
    AppLayout.sunset =>
      dark ? const Color(0xFF45331C) : const Color(0xFFF6E4C5),
    AppLayout.violet =>
      dark ? const Color(0xFF2F284E) : const Color(0xFFEFE9F8),
    AppLayout.contrast =>
      dark ? const Color(0xFF3D3200) : const Color(0xFFFFF3B8),
  };
  final tertiary = switch (layout) {
    AppLayout.classic => const Color(0xFFD99A3E),
    AppLayout.emerald || AppLayout.compact => p.accentDark,
    AppLayout.ocean => p.accentDark,
    AppLayout.sunset => p.accentDark,
    AppLayout.violet => p.accentDark,
    AppLayout.contrast => const Color(0xFFFFD400),
  };
  final onTertiary = switch (layout) {
    AppLayout.classic => const Color(0xFF241703),
    AppLayout.contrast => const Color(0xFF000000),
    _ => const Color(0xFFFFFFFF),
  };
  final errorColor = contrast
      ? (dark ? const Color(0xFFFF6B6B) : const Color(0xFFB00020))
      : tint.bad;
  final onError = contrast
      ? (dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF))
      : const Color(0xFFFFFFFF);
  final errorContainer = contrast
      ? (dark ? const Color(0xFF4A0E0E) : const Color(0xFFFFDAD7))
      : (dark ? const Color(0xFF4A201C) : const Color(0xFFFBDAD7));
  final onErrorContainer = contrast
      ? (dark ? const Color(0xFFFFDAD6) : const Color(0xFF5A0008))
      : (dark ? const Color(0xFFFFDAD6) : const Color(0xFF7A1710));

  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.accent,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    secondary: secondary,
    onSecondary: onSecondary,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: p.text,
    tertiary: tertiary,
    onTertiary: onTertiary,
    error: errorColor,
    onError: onError,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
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

  var text = base.textTheme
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
  if (compact) text = _scaledTextTheme(text, 0.9);
  if (contrast) {
    TextStyle? heavy(TextStyle? s, [FontWeight w = FontWeight.w900]) =>
        s?.copyWith(fontWeight: w);
    text = text.copyWith(
      displayLarge: heavy(text.displayLarge),
      displayMedium: heavy(text.displayMedium),
      displaySmall: heavy(text.displaySmall),
      headlineLarge: heavy(text.headlineLarge),
      headlineMedium: heavy(text.headlineMedium),
      headlineSmall: heavy(text.headlineSmall),
      titleLarge: heavy(text.titleLarge),
      titleMedium: heavy(text.titleMedium, FontWeight.w800),
      titleSmall: heavy(text.titleSmall, FontWeight.w800),
      bodyLarge: heavy(text.bodyLarge, FontWeight.w600),
      bodyMedium: heavy(text.bodyMedium, FontWeight.w600),
      bodySmall: heavy(text.bodySmall, FontWeight.w600),
      labelLarge: heavy(text.labelLarge),
      labelMedium: heavy(text.labelMedium, FontWeight.w800),
      labelSmall: heavy(text.labelSmall),
    );
  }

  final crispBorder =
      contrast || style == UiStyle.outlined || style == UiStyle.sharp;
  final borderColor = crispBorder ? p.border : p.borderSoft;
  final strongShapeBorder = borderWidth > 1.0
      ? BorderSide(color: p.border, width: borderWidth)
      : BorderSide.none;

  Color? cardShadow;
  if (cardElevation > 0) {
    cardShadow = switch (layout) {
      AppLayout.emerald =>
        dark ? Colors.black.withValues(alpha: 0.45) : const Color(0x160A6B4F),
      AppLayout.sunset =>
        dark ? Colors.black.withValues(alpha: 0.4) : const Color(0x1FC45A2C),
      AppLayout.violet =>
        dark ? Colors.black.withValues(alpha: 0.45) : const Color(0x1F6B4BB5),
      _ => null,
    };
  }

  return base.copyWith(
    textTheme: text,
    extensions: [tint],
    splashFactory: InkSparkle.splashFactory,
    visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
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
      shadowColor: cardShadow,
      elevation: cardElevation,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
        side: BorderSide(color: borderColor, width: borderWidth),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: p.borderSoft,
      thickness: compact ? 0.6 : 1,
      space: 1,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: p.accent.withValues(alpha: dark ? 0.26 : 0.16),
      height: compact ? 56 : 70,
      elevation: 0,
      labelBehavior: compact
          ? NavigationDestinationLabelBehavior.onlyShowSelected
          : NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return text.labelMedium!.copyWith(
          color: selected ? p.accent : p.muted,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          fontSize: compact ? 10.3 : 11.5,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: compact ? 21 : 23,
          color: selected ? p.accent : p.muted,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.inputBg,
      contentPadding: compact
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 11)
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: text.bodyMedium!.copyWith(color: p.muted),
      labelStyle: text.bodyMedium!.copyWith(color: p.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        borderSide: BorderSide(color: p.border, width: borderWidth),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        borderSide: BorderSide(color: p.border, width: borderWidth),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        borderSide: BorderSide(color: p.accent, width: focusBorderWidth),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        borderSide: BorderSide(color: tint.bad, width: borderWidth),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        borderSide: BorderSide(color: tint.bad, width: focusBorderWidth),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: scheme.onPrimary,
        minimumSize: Size(0, compact ? 44 : 50),
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        textStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.text,
        minimumSize: Size(0, compact ? 42 : 48),
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        side: BorderSide(color: p.border, width: borderWidth),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.accentDark,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 8 : 10,
        ),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(smallRadius),
        ),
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
      elevation: fabElevation,
      focusElevation: fabElevation,
      hoverElevation: fabElevation,
      highlightElevation: fabElevation > 0 ? fabElevation + 1 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(fabRadius),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.surface,
      selectedColor: p.accent.withValues(alpha: dark ? 0.28 : 0.16),
      disabledColor: p.surfaceAlt,
      side: BorderSide(color: borderColor, width: borderWidth),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(chipRadius),
      ),
      labelStyle: text.labelMedium!.copyWith(color: p.text),
      secondaryLabelStyle: text.labelMedium!.copyWith(
        color: p.accentDark,
        fontWeight: FontWeight.w700,
      ),
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
        side: WidgetStatePropertyAll(
          BorderSide(color: borderColor, width: borderWidth),
        ),
        textStyle: WidgetStatePropertyAll(
          text.labelMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
        padding: WidgetStatePropertyAll(
          compact
              ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
              : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(smallRadius),
          ),
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sheetRadius)),
        side: strongShapeBorder,
      ),
      showDragHandle: true,
      dragHandleColor: p.border,
      constraints: const BoxConstraints(maxWidth: 640),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(dialogRadius),
        side: strongShapeBorder,
      ),
      titleTextStyle: text.headlineSmall,
      contentTextStyle: text.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: contrast
          ? (dark ? const Color(0xFF1A1A1A) : const Color(0xFF000000))
          : (dark ? const Color(0xFF2B3744) : const Color(0xFF24324A)),
      contentTextStyle: text.bodyMedium!.copyWith(
        color: const Color(0xFFF5F7FA),
      ),
      actionTextColor: contrast
          ? const Color(0xFFFFD400)
          : const Color(0xFF7FE0BC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(snackRadius),
        side: contrast
            ? const BorderSide(color: Colors.white, width: 2)
            : (style == UiStyle.outlined ? strongShapeBorder : BorderSide.none),
      ),
      insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      elevation: snackElevation,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: p.muted,
      textColor: p.text,
      contentPadding: compact
          ? const EdgeInsets.symmetric(horizontal: 14, vertical: 2)
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(listTileRadius),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(popupRadius),
        side: BorderSide(color: borderColor, width: borderWidth),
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
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? Colors.white : p.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? p.accent : p.borderSoft,
      ),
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
