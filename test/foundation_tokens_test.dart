import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rakit_ui/rakit_ui.dart';

Widget host(Widget child, {ThemeData? theme, double textScale = 1}) =>
    MaterialApp(
      theme: theme,
      locale: const Locale('en'),
      localizationsDelegates: const [PaymentLocalizations.delegate],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

TextStyle labelStyle(WidgetTester tester, String label) => tester
    .widget<DefaultTextStyle>(
      find
          .ancestor(
            of: find.text(label),
            matching: find.byType(DefaultTextStyle),
          )
          .first,
    )
    .style;

void main() {
  testWidgets('each role has its size, leading, weight and tracking', (
    tester,
  ) async {
    late PaymentType type;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) {
            type = PaymentType.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    // size, line, weight, tracking
    final expected = <String, (TextStyle, double, double, FontWeight, double)>{
      'display': (type.display, 32, 36, FontWeight.w600, -0.32),
      'amountLarge': (type.amountLarge, 20, 28, FontWeight.w600, 0),
      'title': (type.title, 17, 24, FontWeight.w600, 0),
      'heading': (type.heading, 15, 20, FontWeight.w600, 0),
      'body': (type.body, 15, 22, FontWeight.w400, 0),
      'label': (type.label, 15, 20, FontWeight.w400, 0),
      'caption': (type.caption, 13, 18, FontWeight.w400, 0),
      'tag': (type.tag, 12, 16, FontWeight.w600, 0),
      'input': (type.input, 16, 24, FontWeight.w400, 0),
    };
    for (final MapEntry(key: name, value: (style, size, line, weight, track))
        in expected.entries) {
      expect(style.fontSize, size, reason: name);
      expect(
        style.fontSize! * style.height!,
        closeTo(line, 0.001),
        reason: name,
      );
      expect(style.fontWeight, weight, reason: name);
      expect(style.letterSpacing, track, reason: name);
      expect(
        style.leadingDistribution,
        TextLeadingDistribution.even,
        reason: name,
      );
    }
  });

  testWidgets('typeScale grows every role, not the large-text layouts', (
    tester,
  ) async {
    late PaymentType type;
    late bool large;
    late double firstLine;
    final theme = PaymentTheme.fromColorScheme(
      ColorScheme.fromSeed(seedColor: Colors.blue),
    ).copyWith(typeScale: 1.2);
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) {
            type = PaymentType.of(context);
            large = PaymentType.isLarge(context);
            firstLine = PaymentType.firstLineHeight(context);
            return const SizedBox();
          },
        ),
        theme: ThemeData(extensions: [theme]),
        textScale: 1.4,
      ),
    );
    // size, line: the phone sizes times 1.2, leading ratio unchanged.
    for (final (name, style, size, line) in [
      ('display', type.display, 38.4, 43.2),
      ('amountLarge', type.amountLarge, 24.0, 33.6),
      ('title', type.title, 20.4, 28.8),
      ('label', type.label, 18.0, 24.0),
      ('caption', type.caption, 15.6, 21.6),
    ]) {
      expect(style.fontSize, closeTo(size, 0.001), reason: name);
      expect(
        style.fontSize! * style.height!,
        closeTo(line, 0.001),
        reason: name,
      );
    }
    // 1.4 × 1.2 is past 1.5, but only the user's 1.4 decides the layout.
    expect(large, isFalse);
    expect(firstLine, closeTo(15 * 1.2 * 1.4 * 20 / 15, 0.001));
  });

  testWidgets('typeScaleByShortestSide steps by window, 1 at large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final theme = PaymentTheme.fromColorScheme(
      ColorScheme.fromSeed(seedColor: Colors.blue),
    ).copyWith(typeScaleByShortestSide: const {600: 1.15, 900: 1.3});
    late double label;
    late double scale;
    Future<void> at(Size size, {double textScale = 1}) async {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              label = PaymentType.of(context).label.fontSize!;
              scale = PaymentTheme.of(context).typeScaleOf(context);
              return const SizedBox();
            },
          ),
          theme: ThemeData(extensions: [theme]),
          textScale: textScale,
        ),
      );
    }

    await at(const Size(360, 640));
    expect(label, 15);
    // A phone on its side is wide but still a phone.
    await at(const Size(915, 412));
    expect(label, 15);
    await at(const Size(800, 1280));
    expect(label, closeTo(15 * 1.15, 0.001));
    await at(const Size(1366, 1024));
    expect(label, closeTo(15 * 1.3, 0.001));
    // 1.4× is below the large-text threshold, so the step still applies.
    await at(const Size(1280, 800), textScale: 1.4);
    expect(scale, 1.15);
    // At 200% the person's own scale enlarges text; the step is skipped.
    await at(const Size(1280, 800), textScale: 2);
    expect(scale, 1);
    expect(label, 15);
    // The fixed typeScale still works alone and is the base under steps.
    expect(theme.typeScale, 1);
  });

  testWidgets('typeScale does not move the 1.6× amount cap', (tester) async {
    Future<TextScaler?> scalerFor(
      double typeScale,
      AmountTextVariant variant,
    ) async {
      final theme = PaymentTheme.fromColorScheme(
        ColorScheme.fromSeed(seedColor: Colors.blue),
      ).copyWith(typeScale: typeScale);
      await tester.pumpWidget(
        host(
          AmountText(const Money.idr(102500), variant: variant),
          theme: ThemeData(extensions: [theme]),
          textScale: 2,
        ),
      );
      return tester.widget<Text>(find.byType(Text)).textScaler;
    }

    // An 18 sp large amount is still capped; a 21 sp row amount is not.
    expect((await scalerFor(0.9, AmountTextVariant.large))!.scale(10), 16);
    expect(await scalerFor(1.4, AmountTextVariant.row), isNull);
  });

  test('canvas follows surface until a host sets it', () {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF1A1F36));
    final theme = PaymentTheme.fromColorScheme(scheme);
    expect(theme.canvas, theme.surface);
    const paper = Color(0xFFF4F1EC);
    expect(theme.copyWith(surface: paper).canvas, paper);
    const desk = Color(0xFFE5DED4);
    final set = theme.copyWith(canvas: desk).copyWith(surface: paper);
    expect(set.canvas, desk);
    expect(set.surface, paper);
    // Lerp blends from the side that is unset, and stays derived when
    // neither is set.
    final mid = theme.lerp(theme.copyWith(canvas: desk, typeScale: 2), 0.5);
    expect(mid.canvas, Color.lerp(theme.surface, desk, 0.5));
    expect(mid.typeScale, 1.5);
    expect(theme.lerp(theme.copyWith(surface: paper), 1).canvas, paper);
  });

  test('card edge follows border until a host lightens it', () {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF1A1F36));
    final theme = PaymentTheme.fromColorScheme(scheme);
    expect(theme.cardBorder, theme.border);
    const ink = Color(0xFF908B87);
    expect(theme.copyWith(border: ink).cardBorder, ink);
    const hairline = Color(0xFFE1DEDB);
    final set = theme.copyWith(cardBorder: hairline).copyWith(border: ink);
    expect(set.cardBorder, hairline);
    expect(set.border, ink);
    expect(
      theme.lerp(theme.copyWith(cardBorder: hairline), 0.5).cardBorder,
      Color.lerp(theme.border, hairline, 0.5),
    );
  });

  test('derived border is a 3:1 control edge in light and dark', () {
    for (final brightness in Brightness.values) {
      final scheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFF1A1F36),
        brightness: brightness,
      );
      final theme = PaymentTheme.fromColorScheme(scheme);
      expect(
        contrast(theme.border, theme.surface),
        greaterThanOrEqualTo(3),
        reason: '$brightness on surface',
      );
      expect(
        contrast(theme.border, theme.surfaceMuted),
        greaterThanOrEqualTo(3),
        reason: '$brightness on surfaceMuted',
      );
    }
  });

  testWidgets('a disabled PaymentButton paints its label in disabled', (
    tester,
  ) async {
    for (final variant in PaymentButtonVariant.values) {
      await tester.pumpWidget(
        host(PaymentButton(label: 'Pay', onPressed: null, variant: variant)),
      );
      final theme = PaymentTheme.of(tester.element(find.text('Pay')));
      expect(
        labelStyle(tester, 'Pay').color,
        theme.disabled,
        reason: '$variant',
      );
    }
  });

  testWidgets('a 20 px AmountText stops growing at 1.6×', (tester) async {
    Future<double> height(double scale) async {
      await tester.pumpWidget(
        host(
          const Align(
            alignment: Alignment.topLeft,
            child: AmountText(
              Money.idr(102500),
              style: TextStyle(fontSize: 20),
            ),
          ),
          textScale: scale,
        ),
      );
      return tester.getSize(find.byType(Text)).height;
    }

    final normal = await height(1);
    final doubled = await height(2);
    expect(doubled, lessThanOrEqualTo(normal * 1.6 + 1));
  });

  testWidgets('AmountText takes a size between row and large', (tester) async {
    Future<TextStyle> pump(double scale) async {
      await tester.pumpWidget(
        host(
          const Align(
            alignment: Alignment.topLeft,
            child: AmountText(
              Money.idr(22000),
              style: TextStyle(fontSize: 17, height: 24 / 17),
            ),
          ),
          textScale: scale,
        ),
      );
      return tester.widget<Text>(find.byType(Text)).style!;
    }

    final style = await pump(1);
    expect(style.fontSize, 17);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
    expect(tester.getSize(find.byType(Text)).height, closeTo(24, 0.5));
    // Below 20 sp it keeps growing with the text, like the row it extends.
    await pump(2);
    expect(tester.getSize(find.byType(Text)).height, closeTo(48, 0.5));
  });

  test('copyWith re-derives border and disabled from textSecondary', () {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF1A1F36));
    const muted = Color(0xFF5E6678);
    final theme = PaymentTheme.fromColorScheme(
      scheme,
    ).copyWith(textSecondary: muted);
    expect(theme.border, Color.lerp(muted, scheme.surface, 0.25));
    expect(theme.disabled, Color.lerp(muted, scheme.surface, 0.45));

    // An explicit value survives a later override.
    const edge = Color(0xFF868C9A);
    final explicit = PaymentTheme.fromColorScheme(
      scheme,
    ).copyWith(border: edge).copyWith(textSecondary: muted);
    expect(explicit.border, edge);
  });

  testWidgets('the PaymentButton label uses the host font', (tester) async {
    await tester.pumpWidget(
      host(
        PaymentButton(label: 'Pay', onPressed: () {}),
        theme: ThemeData(fontFamily: 'X'),
      ),
    );
    expect(labelStyle(tester, 'Pay').fontFamily, 'X');
  });
}
