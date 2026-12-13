import 'payment_tokens.dart';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Semantic tone of a status. Widgets always pair a tone with an icon and a
/// text label, so color is never the only signal.
enum StatusTone { neutral, info, success, warning, danger }

/// Foreground/container pair for one [StatusTone].
@immutable
class ToneColors {
  const ToneColors({required this.foreground, required this.container});

  final Color foreground;
  final Color container;

  static ToneColors lerp(ToneColors a, ToneColors b, double t) => ToneColors(
    foreground: Color.lerp(a.foreground, b.foreground, t)!,
    container: Color.lerp(a.container, b.container, t)!,
  );
}

/// Brand tokens for every rakit_ui widget.
///
/// Register it on `ThemeData.extensions`. Widgets fall back to
/// [PaymentTheme.fromColorScheme] when no extension is installed, so the kit
/// follows the host [ColorScheme] by default and a full brand is opt-in.
@immutable
class PaymentTheme extends ThemeExtension<PaymentTheme> {
  const PaymentTheme({
    required this.accent,
    required this.onAccent,
    required this.surface,
    required this.surfaceMuted,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.neutral,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    this.radius = 8,
    this.tagRadius,
    this.controlRadius,
    this.sheetRadius,
    this.spacing = 8,
    this.typeScale = 1,
    this.typeScaleByShortestSide,
    this.amountWeight = FontWeight.w600,
    this.amountFontFamily,
    this._border,
    this._disabled,
    this._referenceFontFamily,
    this._canvas,
    this._cardBorder,
  }) : assert(
         typeScale > 0 && typeScale < double.infinity,
         'typeScale must be finite and positive',
       ),
       assert(
         tagRadius == null || (tagRadius >= 0 && tagRadius < double.infinity),
         'tagRadius must be finite and non-negative',
       ),
       assert(
         controlRadius == null ||
             (controlRadius >= 0 && controlRadius < double.infinity),
         'controlRadius must be finite and non-negative',
       ),
       assert(
         sheetRadius == null ||
             (sheetRadius >= 0 && sheetRadius < double.infinity),
         'sheetRadius must be finite and non-negative',
       );

  /// Derives tokens from a Material [ColorScheme].
  factory PaymentTheme.fromColorScheme(ColorScheme scheme) {
    final dark = scheme.brightness == Brightness.dark;
    // Tone foregrounds are fixed, contrast-checked values (each at least
    // 5.8:1 on white in light mode and 7.6:1 on #131417 in dark mode), so
    // status text stays readable whatever the host's seed color is.
    ToneColors tone(Color light, Color darkForeground) {
      final foreground = dark ? darkForeground : light;
      return ToneColors(
        foreground: foreground,
        container: Color.lerp(foreground, scheme.surface, dark ? 0.84 : 0.9)!,
      );
    }

    return PaymentTheme(
      accent: scheme.primary,
      onAccent: scheme.onPrimary,
      surface: scheme.surface,
      surfaceMuted: scheme.surfaceContainerHighest,
      outline: scheme.outlineVariant,
      textPrimary: scheme.onSurface,
      textSecondary: scheme.onSurfaceVariant,
      neutral: ToneColors(
        foreground: scheme.onSurfaceVariant,
        container: scheme.surfaceContainerHigh,
      ),
      info: tone(const Color(0xFF2A55A8), const Color(0xFF93B2F0)),
      success: tone(const Color(0xFF1D6B45), const Color(0xFF6FC79B)),
      warning: tone(const Color(0xFF8A5300), const Color(0xFFE3A64C)),
      danger: tone(const Color(0xFFA8231C), const Color(0xFFF2897F)),
    );
  }

  final Color accent;
  final Color onAccent;
  final Color surface;
  final Color surfaceMuted;

  /// Hairline rule, decorative: dividers, the method-group edge and the
  /// action-bar top. It may sit below 3:1; control edges use [border].
  final Color outline;
  final Color textPrimary;
  final Color textSecondary;
  final ToneColors neutral;
  final ToneColors info;
  final ToneColors success;
  final ToneColors warning;
  final ToneColors danger;

  /// Corner radius of selectable boxes such as the method list (the box
  /// role). It is also the base of the other corner roles: tags use half of
  /// it, controls three quarters and sheets one and a half, unless
  /// [tagRadius], [controlRadius] or [sheetRadius] sets that role (D101).
  final double radius;

  /// Corner radius of badges and tags. Null derives `radius * 0.5`.
  /// Zero gives square corners; a large value such as 999 gives pills.
  final double? tagRadius;

  /// Corner radius of buttons, inputs, notices and menus. Null derives
  /// `radius * 0.75`.
  final double? controlRadius;

  /// Corner radius of sheet tops and dialogs. Null derives `radius * 1.5`.
  final double? sheetRadius;

  double get _tag => tagRadius ?? radius * 0.5;
  double get _control => controlRadius ?? radius * 0.75;
  double get _sheet => sheetRadius ?? radius * 1.5;

  /// Base spacing unit. Kit widgets never multiply it by hand; they resolve
  /// a named role with [space] (D46), one value per role:
  ///
  /// * inline (4): label → caption, title → message, title → meta.
  /// * related (8): between actions and chips, text → trailing control.
  /// * block (12): icon → text, list row and header padding, notice padding.
  /// * group (16): screen, sheet and field gutters, label → value.
  /// * section (24): content → primary action, between field groups.
  /// * major (32): the largest gap; no kit widget uses it today.
  final double spacing;

  /// Resolves a semantic spacing role using this theme's base unit.
  double space(PaymentSpace role) => switch (role) {
    PaymentSpace.none => 0,
    PaymentSpace.inline => spacing * 0.5,
    PaymentSpace.related => spacing,
    PaymentSpace.block => spacing * 1.5,
    PaymentSpace.group => spacing * 2,
    PaymentSpace.section => spacing * 3,
    PaymentSpace.major => spacing * 4,
  };

  /// Multiplies every [PaymentType] role's size and line height, for layouts
  /// read from further away such as a counter tablet: 1.2 turns 15 sp rows
  /// into 18 sp. Default 1, the phone sizes.
  ///
  /// It is a design size, not an accessibility one: it stacks with the
  /// user's text scale, while the 1.5× large-text layouts
  /// ([PaymentType.isLarge]) and the 1.6× amount cap still follow only the
  /// user's setting. Tap targets and spacing do not change. Set it only for
  /// wide layouts; phones keep 1 so 200% text still fits 320 dp (B4).
  ///
  /// With [typeScaleByShortestSide] set, this is the phone scale below the
  /// smallest step. Read the scale in use with [typeScaleOf].
  final double typeScale;

  /// Type scales by window size, so one theme serves phones and tablets:
  /// `{600: 1.15}` uses 1.15 once the window's shortest side reaches 600 dp
  /// and [typeScale] below that. The largest key that fits wins.
  ///
  /// The shortest side, not the width, so a phone turned on its side keeps
  /// its phone scale. While the user's large-text setting applies
  /// ([PaymentType.isLarge]) the steps are skipped and [typeScale] is used:
  /// the person's own scale already enlarges the text, and stacking a tablet
  /// step on 200% would break words. Default null: [typeScale] everywhere.
  final Map<int, double>? typeScaleByShortestSide;

  /// The type scale for this window: [typeScale], or the matching
  /// [typeScaleByShortestSide] step at normal text sizes. [PaymentType] and
  /// [amountStyle] use it.
  double typeScaleOf(BuildContext context) {
    final steps = typeScaleByShortestSide;
    if (steps == null || steps.isEmpty) return typeScale;
    assert(
      steps.values.every((v) => v > 0 && v < double.infinity),
      'typeScaleByShortestSide values must be finite and positive',
    );
    // Same threshold as PaymentType.isLarge, read here without the import.
    if (MediaQuery.textScalerOf(context).scale(10) > 15) return typeScale;
    final side = MediaQuery.sizeOf(context).shortestSide;
    int? from;
    var scale = typeScale;
    for (final MapEntry(key: min, value: value) in steps.entries) {
      if (side >= min && (from == null || min > from)) {
        from = min;
        scale = value;
      }
    }
    return scale;
  }

  final FontWeight amountWeight;
  final String? amountFontFamily;

  final Color? _border;
  final Color? _disabled;
  final String? _referenceFontFamily;
  final Color? _canvas;
  final Color? _cardBorder;

  /// The page behind kit panels, sheets and cards. Defaults to [surface], the
  /// color a Material 3 scaffold already paints. The kit does not paint it;
  /// set it as `ThemeData.scaffoldBackgroundColor` (or a page's color) so a
  /// darker canvas lets [surface] panels stand out.
  Color get canvas => _canvas ?? surface;

  /// Edge of a control: inputs, secondary buttons, unselected checkboxes.
  /// Unlike [outline] it must reach 3:1 against [surface]. Defaults to
  /// [textSecondary] a quarter of the way to [surface].
  Color get border => _border ?? Color.lerp(textSecondary, surface, 0.25)!;

  /// Resting edge of a card a person taps, such as [PaymentProductTile] and
  /// the unselected category chip. Defaults to [border], so cards and input
  /// edges match until a host sets it. Set it toward [outline] for subtle
  /// cards without weakening input edges; below 3:1 the card then needs
  /// another cue that it is a control, such as its add button.
  Color get cardBorder => _cardBorder ?? border;

  /// Label and icon color of a disabled control, drawn on [surfaceMuted].
  /// Defaults to [textSecondary] 45% of the way to [surface].
  Color get disabled => _disabled ?? Color.lerp(textSecondary, surface, 0.45)!;

  /// Font for references people copy or compare: virtual account numbers,
  /// transaction IDs, promo codes. Defaults to the platform monospace.
  String get referenceFontFamily => _referenceFontFamily ?? 'Menlo';

  List<String> get referenceFontFamilyFallback => const [
    'monospace',
    'Courier',
  ];

  static PaymentTheme of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<PaymentTheme>() ??
        PaymentTheme.fromColorScheme(theme.colorScheme);
  }

  ToneColors tone(StatusTone tone) => switch (tone) {
    StatusTone.neutral => neutral,
    StatusTone.info => info,
    StatusTone.success => success,
    StatusTone.warning => warning,
    StatusTone.danger => danger,
  };

  /// Selectable boxes such as the method list: [radius].
  BorderRadius get borderRadius => BorderRadius.circular(radius);

  /// Badges and tags: [tagRadius], else half of [radius].
  BorderRadius get tagBorderRadius => BorderRadius.circular(_tag);

  /// Buttons, inputs, notices and menus: [controlRadius], else three
  /// quarters of [radius].
  BorderRadius get controlBorderRadius => BorderRadius.circular(_control);

  /// The top of a sheet and dialogs: [sheetRadius], else one and a half
  /// times [radius].
  BorderRadius get sheetBorderRadius => BorderRadius.circular(_sheet);

  /// Text style for amounts: the 32/36 display total when [large], otherwise
  /// a 15/20 row amount, both times [typeScaleOf]. Both use [amountWeight] and
  /// tabular figures, and the host's font unless [amountFontFamily] is set.
  /// Same as `PaymentType.of(context).display`.
  TextStyle amountStyle(
    BuildContext context, {
    @Deprecated(
      'Row amounts use PaymentType.of(context).label with tabular figures (AmountText does this).',
    )
    bool large = true,
  }) {
    final host = Theme.of(context).textTheme.bodyMedium;
    final typeScale = typeScaleOf(context);
    return TextStyle(
      color: textPrimary,
      fontWeight: amountWeight,
      fontSize: (large ? 32 : 15) * typeScale,
      height: large ? 36 / 32 : 20 / 15,
      letterSpacing: large ? -0.32 * typeScale : 0,
      leadingDistribution: TextLeadingDistribution.even,
      fontFamily: amountFontFamily ?? host?.fontFamily,
      fontFamilyFallback: host?.fontFamilyFallback,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// A null argument keeps the current value. For [tagRadius],
  /// [controlRadius] and [sheetRadius] that keeps an override that is set:
  /// copyWith cannot clear one back to its derived value, so build a new
  /// [PaymentTheme] for that. A role that is unset keeps following a later
  /// [radius] change.
  @override
  PaymentTheme copyWith({
    Color? accent,
    Color? onAccent,
    Color? surface,
    Color? surfaceMuted,
    Color? outline,
    Color? textPrimary,
    Color? textSecondary,
    ToneColors? neutral,
    ToneColors? info,
    ToneColors? success,
    ToneColors? warning,
    ToneColors? danger,
    double? radius,
    double? tagRadius,
    double? controlRadius,
    double? sheetRadius,
    double? spacing,
    double? typeScale,
    Map<int, double>? typeScaleByShortestSide,
    FontWeight? amountWeight,
    String? amountFontFamily,
    Color? border,
    Color? disabled,
    String? referenceFontFamily,
    Color? canvas,
    Color? cardBorder,
  }) {
    return PaymentTheme(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      outline: outline ?? this.outline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      neutral: neutral ?? this.neutral,
      info: info ?? this.info,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      radius: radius ?? this.radius,
      tagRadius: tagRadius ?? this.tagRadius,
      controlRadius: controlRadius ?? this.controlRadius,
      sheetRadius: sheetRadius ?? this.sheetRadius,
      spacing: spacing ?? this.spacing,
      typeScale: typeScale ?? this.typeScale,
      typeScaleByShortestSide:
          typeScaleByShortestSide ?? this.typeScaleByShortestSide,
      amountWeight: amountWeight ?? this.amountWeight,
      amountFontFamily: amountFontFamily ?? this.amountFontFamily,
      // The raw fields, so a later textSecondary or surface override still
      // re-derives an unset border, disabled color, canvas and card edge.
      border: border ?? _border,
      disabled: disabled ?? _disabled,
      referenceFontFamily: referenceFontFamily ?? _referenceFontFamily,
      canvas: canvas ?? _canvas,
      cardBorder: cardBorder ?? _cardBorder,
    );
  }

  @override
  PaymentTheme lerp(covariant PaymentTheme? other, double t) {
    if (other == null) return this;
    return PaymentTheme(
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      neutral: ToneColors.lerp(neutral, other.neutral, t),
      info: ToneColors.lerp(info, other.info, t),
      success: ToneColors.lerp(success, other.success, t),
      warning: ToneColors.lerp(warning, other.warning, t),
      danger: ToneColors.lerp(danger, other.danger, t),
      radius: lerpDouble(radius, other.radius, t)!,
      // A role set on either side interpolates the radii each side actually
      // draws, so an unset side animates from its derived value, never from
      // zero. Unset on both sides stays null and keeps following radius.
      tagRadius: _lerpRole(tagRadius, other.tagRadius, _tag, other._tag, t),
      controlRadius: _lerpRole(
        controlRadius,
        other.controlRadius,
        _control,
        other._control,
        t,
      ),
      sheetRadius: _lerpRole(
        sheetRadius,
        other.sheetRadius,
        _sheet,
        other._sheet,
        t,
      ),
      spacing: lerpDouble(spacing, other.spacing, t)!,
      typeScale: lerpDouble(typeScale, other.typeScale, t)!,
      typeScaleByShortestSide: t < 0.5
          ? typeScaleByShortestSide
          : other.typeScaleByShortestSide,
      amountWeight: t < 0.5 ? amountWeight : other.amountWeight,
      amountFontFamily: t < 0.5 ? amountFontFamily : other.amountFontFamily,
      border: Color.lerp(border, other.border, t),
      disabled: Color.lerp(disabled, other.disabled, t),
      referenceFontFamily: t < 0.5
          ? _referenceFontFamily
          : other._referenceFontFamily,
      // Unset on both sides stays null and keeps following surface.
      canvas: _canvas == null && other._canvas == null
          ? null
          : Color.lerp(canvas, other.canvas, t),
      // Unset on both sides stays null and keeps following border.
      cardBorder: _cardBorder == null && other._cardBorder == null
          ? null
          : Color.lerp(cardBorder, other.cardBorder, t),
    );
  }

  static double? _lerpRole(
    double? a,
    double? b,
    double resolvedA,
    double resolvedB,
    double t,
  ) {
    if (a == null && b == null) return null;
    return lerpDouble(resolvedA, resolvedB, t);
  }
}
