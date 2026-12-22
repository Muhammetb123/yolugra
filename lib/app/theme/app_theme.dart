import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Ýolugra palette: a confident road blue with an amber accent, on cool light neutrals.
/// Colors are defined once here and reached through the theme. #081C4A is deliberately not used.
abstract final class AppColors {
  /// Buttons, the selected state, headers and the road in the logo.
  static const brand = Color(0xFF0E5AE0);

  /// Pressed state of [brand].
  static const brandDark = Color(0xFF0A47B3);

  /// Soft blue: free seats, avatars, the primary color of the dark theme.
  static const sky = Color(0xFFB5D2F8);

  /// Tint for selected chips and secondary buttons.
  static const skyTint = Color(0xFFEAF2FE);

  /// The accent; always carries dark text ([ink]), never white.
  static const amber = Color(0xFFFFA500);

  /// Amber dark enough for text on a light background.
  static const amberDeep = Color(0xFF9A5B00);

  /// Warm background for banners and empty states.
  static const peach = Color(0xFFFCE1C4);

  static const ink = Color(0xFF15171C);
  static const inkMuted = Color(0xFF5F6673);
  static const mist = Color(0xFFF5F7FB);
  static const line = Color(0xFFE4E8EF);
  static const danger = Color(0xFFC2413A);
  static const success = Color(0xFF0F7A42);
  static const night = Color(0xFF0E1118);
  static const nightCard = Color(0xFF181C25);
}

/// Status colors that both themes share.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({required this.pending, required this.positive, required this.negative, required this.neutral});

  final Color pending;
  final Color positive;
  final Color negative;
  final Color neutral;

  @override
  StatusColors copyWith({Color? pending, Color? positive, Color? negative, Color? neutral}) => StatusColors(
    pending: pending ?? this.pending,
    positive: positive ?? this.positive,
    negative: negative ?? this.negative,
    neutral: neutral ?? this.neutral,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) => other == null
      ? this
      : StatusColors(
          pending: Color.lerp(pending, other.pending, t)!,
          positive: Color.lerp(positive, other.positive, t)!,
          negative: Color.lerp(negative, other.negative, t)!,
          neutral: Color.lerp(neutral, other.neutral, t)!,
        );
}

abstract final class AppTheme {
  static const radius = 18.0;

  /// The bottom corners of the blue header and of the app bar.
  static const headerRadius = 32.0;
  static const gap = 16.0;

  /// Corner radius of cards and sheets' content blocks.
  static const cardRadius = 22.0;

  /// Height of the full-width filled and outlined buttons.
  static const buttonHeight = 56.0;

  static ThemeData light() => _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      primary: AppColors.brand,
      onPrimary: Colors.white,
      primaryContainer: AppColors.skyTint,
      onPrimaryContainer: AppColors.brandDark,
      secondary: AppColors.amber,
      onSecondary: AppColors.ink,
      // Tonal buttons (swap, plus) take this: the soft blue tint, not the warm banner color.
      secondaryContainer: AppColors.skyTint,
      onSecondaryContainer: AppColors.brand,
      surface: Colors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkMuted,
      outlineVariant: AppColors.line,
      error: AppColors.danger,
    ),
    scaffold: AppColors.mist,
  );

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: Brightness.dark,
      primary: AppColors.sky,
      onPrimary: AppColors.ink,
      secondary: AppColors.amber,
      onSecondary: AppColors.ink,
      surface: AppColors.nightCard,
    ),
    scaffold: AppColors.night,
  );

  /// How much of the content scrolling behind the system navigation bar is covered.
  static const _systemBarAlpha = 0.85;

  /// The system bars in the colors of the app's theme, which may differ from the phone's: without it the
  /// navigation bar stays white on a dark screen. A blue header sets its own status bar icons.
  static SystemUiOverlayStyle systemBars(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    return (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
      systemNavigationBarColor: scheme.surface.withValues(alpha: _systemBarAlpha),
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData _build(ColorScheme scheme, {required Color scaffold}) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, scaffoldBackgroundColor: scaffold);
    final text = _text(base.textTheme.apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface));
    return base.copyWith(
      textTheme: text,
      appBarTheme: _appBar(text),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
      ),
      filledButtonTheme: _filledButton(shape, text),
      outlinedButtonTheme: _outlinedButton(scheme, shape, text),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(textStyle: text.labelLarge)),
      inputDecorationTheme: _inputs(scheme),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      navigationBarTheme: _navigationBar(scheme, text),
      bottomSheetTheme: const BottomSheetThemeData(
        showDragHandle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: shape),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      extensions: [_statusColors(scheme)],
    );
  }

  static FilledButtonThemeData _filledButton(OutlinedBorder shape, TextTheme text) => FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(buttonHeight),
      shape: shape,
      textStyle: text.titleMedium,
    ),
  );

  static OutlinedButtonThemeData _outlinedButton(ColorScheme scheme, OutlinedBorder shape, TextTheme text) =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(buttonHeight),
          shape: shape,
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: text.titleMedium,
        ),
      );

  /// Inner screens wear the brand blue like the main screens' header: white title and icons, rounded at the
  /// bottom, light status bar icons.
  static AppBarTheme _appBar(TextTheme text) => AppBarTheme(
    backgroundColor: AppColors.brand,
    foregroundColor: Colors.white,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(headerRadius))),
    titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
  );

  static NavigationBarThemeData _navigationBar(ColorScheme scheme, TextTheme text) => NavigationBarThemeData(
    backgroundColor: scheme.surface,
    indicatorColor: scheme.primaryContainer,
    labelTextStyle: WidgetStatePropertyAll(text.labelSmall?.copyWith(fontWeight: FontWeight.w600)),
  );

  static TextTheme _text(TextTheme t) => t.copyWith(
    headlineMedium: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
    headlineSmall: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3),
    titleLarge: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w700),
  );

  static InputDecorationTheme _inputs(ColorScheme scheme) {
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color, width: width),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(scheme.outlineVariant),
      enabledBorder: border(scheme.outlineVariant),
      focusedBorder: border(scheme.primary, 2),
    );
  }

  static StatusColors _statusColors(ColorScheme scheme) => StatusColors(
    pending: scheme.brightness == Brightness.dark ? AppColors.amber : AppColors.amberDeep,
    positive: AppColors.success,
    negative: AppColors.danger,
    neutral: scheme.onSurfaceVariant,
  );
}
