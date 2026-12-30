import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rakit_ui/rakit_ui.dart';
import 'first_line_test.dart' show host;
import 'helpers/reduced_motion.dart';

Widget app(Widget home, {bool reduceMotion = false}) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: const [Locale('en'), Locale('id')],
  localizationsDelegates: const [
    PaymentLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: child!,
  ),
  home: home,
);

/// Body for the shell state test: owns a counter and a scrolling list with
/// no external controller, like a host menu page.
class _NavBodyProbe extends StatefulWidget {
  const _NavBodyProbe();

  @override
  State<_NavBodyProbe> createState() => _NavBodyProbeState();
}

class _NavBodyProbeState extends State<_NavBodyProbe> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextButton(
        onPressed: () => setState(() => _taps++),
        child: Text('taps $_taps'),
      ),
      Expanded(
        child: ListView.builder(
          itemExtent: 56,
          itemCount: 120,
          itemBuilder: (context, index) =>
              SizedBox(height: 56, child: Text('Row $index')),
        ),
      ),
    ],
  );
}

/// Records the commands the player widget sends to the host's engine.
class FakeVideo extends PaymentVideoController {
  final calls = <String>[];

  @override
  Future<void> initialize() async {
    calls.add('initialize');
    value = value.copyWith(
      phase: VideoPhase.ready,
      duration: const Duration(seconds: 8),
    );
  }

  @override
  Future<void> play() async {
    calls.add('play');
    value = value.copyWith(phase: VideoPhase.playing);
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    value = value.copyWith(phase: VideoPhase.paused);
  }

  @override
  Future<void> seekTo(Duration position) async => calls.add('seek');

  @override
  Future<void> setMuted(bool muted) async {
    calls.add('mute:$muted');
    value = value.copyWith(muted: muted);
  }

  @override
  Future<void> retry() async {
    calls.add('retry');
    await initialize();
  }

  @override
  Widget buildSurface(BuildContext context) => const SizedBox.expand();
}

void main() {
  testWidgets('action bar at 2x keeps one height while updating toggles', (
    tester,
  ) async {
    Widget bar(bool updating) => host(
      Align(
        alignment: Alignment.bottomCenter,
        child: PaymentActionBar(
          total: const Money.idr(102500),
          updating: updating,
          action: PaymentButton(
            label: 'Pay',
            width: PaymentWidth.hug,
            onPressed: updating ? null : () {},
          ),
        ),
      ),
      2,
    );
    await tester.pumpWidget(bar(false));
    await tester.pumpAndSettle();
    final settled = tester.getSize(find.byType(PaymentActionBar)).height;
    await tester.pumpWidget(bar(true));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(PaymentActionBar)).height, settled);
    expect(find.text('Updating total…'), findsOneWidget);
  });
  testWidgets('a re-quoted total reaches screen readers as soon as it lands '
      '(#299)', (tester) async {
    final semantics = tester.ensureSemantics();
    Widget bar(int amount, bool updating, {bool reduce = false}) => app(
      Scaffold(
        bottomNavigationBar: PaymentActionBar(
          total: Money.idr(amount),
          updating: updating,
          action: PaymentButton(
            label: 'Pay',
            width: PaymentWidth.hug,
            onPressed: updating ? null : () {},
          ),
        ),
      ),
      reduceMotion: reduce,
    );
    // What a screen reader can reach inside the bar's live region.
    String spoken() {
      final labels = <String>[];
      void visit(SemanticsNode node) {
        labels.add(node.getSemanticsData().label);
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      visit(tester.getSemantics(find.byType(PaymentActionBar)));
      return labels.join(' | ');
    }

    // Opacity the text is painted at, through every fade above it.
    double painted(Finder text) {
      var opacity = 1.0;
      RenderObject? node = tester.renderObject(text);
      while (node != null && node is! RenderView) {
        if (node is RenderOpacity) opacity *= node.opacity;
        if (node is RenderAnimatedOpacity) opacity *= node.opacity.value;
        node = node.parent;
      }
      return opacity;
    }

    final old = find.textContaining('102');
    final fresh = find.textContaining('98');
    await tester.pumpWidget(bar(102500, false));
    await tester.pumpWidget(bar(102500, true));
    await tester.pumpAndSettle();
    // The host replaces the total as the update clears.
    await tester.pumpWidget(bar(98000, false));
    expect(spoken(), contains('98000 IDR'));
    expect(spoken(), isNot(contains('102500')));
    expect(spoken(), isNot(contains('Updating')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(spoken(), contains('98000 IDR'));
    expect(spoken(), isNot(contains('102500')));
    // The old amount still fades out under standard motion.
    expect(painted(old), greaterThan(0));
    expect(painted(old), lessThan(1));
    // Reduced motion turns on mid-fade: the current state shows at once.
    await tester.pumpWidget(bar(98000, false, reduce: true));
    expect(old, findsNothing);
    expect(painted(fresh), 1);
    expect(painted(find.text('Updating total…')), 0);
    expect(spoken(), contains('98000 IDR'));
    expect(spoken(), isNot(contains('Updating')));
    // With reduced motion on, a whole re-quote changes without a fade.
    await tester.pumpWidget(bar(98000, true, reduce: true));
    expect(painted(fresh), 0);
    expect(painted(find.text('Updating total…')), 1);
    expect(spoken(), contains('Updating'));
    expect(spoken(), isNot(contains('98000')));
    await tester.pumpWidget(bar(102500, false, reduce: true));
    expect(fresh, findsNothing);
    expect(painted(old), 1);
    expect(spoken(), contains('102500 IDR'));
    expect(spoken(), isNot(contains('Updating')));
    semantics.dispose();
  });
  testWidgets('iOS Reduce Motion ends a re-quote fade that is already '
      'running (#318)', (tester) async {
    Widget bar(int amount) => app(
      Scaffold(
        bottomNavigationBar: PaymentActionBar(
          total: Money.idr(amount),
          action: PaymentButton(
            label: 'Pay',
            width: PaymentWidth.hug,
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.pumpWidget(bar(102500));
    await tester.pumpWidget(bar(98000));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('102'), findsOneWidget);
    // iOS delivers the flag outside MediaQueryData, and the host does not
    // rebuild the bar, so only the bar itself can notice it.
    ReducedMotion.iosReduceMotion.apply(tester, const SizedBox());
    await tester.pump();
    expect(find.textContaining('102'), findsNothing);
    expect(find.textContaining('98'), findsOneWidget);
  });
  for (final scale in [1.0, 2.0]) {
    testWidgets('document tile badge placement at ${scale}x', (tester) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          DocumentUploadTile(
            requirement: const DocumentRequirement(
              key: 'ktp',
              label: 'KTP',
              acceptedTypes: {'image/jpeg', 'image/png'},
              acceptedTypesLabel: 'JPG, PNG',
              maxBytes: 5 * 1024 * 1024,
            ),
            state: const DocumentSlotState.empty(),
            onPick: () {},
          ),
          scale,
        ),
      );
      final title = tester.getRect(find.text('KTP'));
      final badge = tester.getRect(find.byType(PaymentBadge));
      final limits = tester.getRect(find.textContaining('5 MB'));
      if (scale == 1) {
        // Beside the title, on its first line.
        expect(badge.left, greaterThan(title.right));
        expect(badge.top, lessThan(limits.top));
      } else {
        // Under the limits, as wide as it needs: no word breaks.
        expect(badge.top, greaterThanOrEqualTo(limits.bottom));
        expect(badge.left, title.left);
      }
    });
  }
  testWidgets('countdown keeps one width from 1:00:00 to 59:59', (
    tester,
  ) async {
    var now = DateTime(2026, 11, 1, 10);
    await tester.pumpWidget(
      host(
        Align(
          alignment: Alignment.topLeft,
          child: CountdownText(
            expiresAt: DateTime(2026, 11, 1, 11),
            clock: () => now,
          ),
        ),
        1,
      ),
    );
    expect(find.text('1:00:00'), findsOneWidget);
    final width = tester.getSize(find.byType(CountdownText)).width;
    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('59:59'), findsOneWidget);
    expect(tester.getSize(find.byType(CountdownText)).width, width);
  });
  testWidgets('skeleton rows are as tall as two-line list rows', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(
        host(
          const Column(
            children: [
              PaymentListItem(
                title: 'Groceries',
                secondaryTitle: 'Paid 2 days ago',
                icon: Icons.receipt_long_outlined,
              ),
              LoadingSkeleton(rows: 1),
            ],
          ),
          scale,
        ),
      );
      expect(
        tester.getSize(find.byType(LoadingSkeleton)).height,
        tester.getSize(find.byType(PaymentListItem)).height,
        reason: 'scale $scale',
      );
    }
  });
  group('AdaptiveNavShell', () {
    final sections = [
      const PaymentNavSection(
        items: [
          PaymentNavItem(id: 'a', label: 'Home', icon: Icons.home),
          PaymentNavItem(id: 'b', label: 'History', icon: Icons.history),
          PaymentNavItem(
            id: 'c',
            label: 'Limits',
            icon: Icons.speed,
            enabled: false,
            disabledReason: 'Verify first',
          ),
        ],
      ),
    ];

    Widget shell(ValueChanged<String> onSelected, {String selected = 'a'}) =>
        app(
          AdaptiveNavShell(
            title: const Text('Shell'),
            sections: sections,
            selectedId: selected,
            onSelected: (item) => onSelected(item.id),
            body: const Text('Body'),
          ),
        );

    testWidgets('narrow: drawer selects, closes and never offers disabled', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final picked = <String>[];
      await tester.pumpWidget(shell(picked.add));
      // Closed drawer items are not in the tree, so not tabbable.
      expect(find.text('History'), findsNothing);

      await tester.tap(find.byTooltip('Open navigation'));
      await tester.pumpAndSettle();
      expect(find.text('Verify first'), findsOneWidget);
      await tester.tap(find.text('Limits'));
      await tester.pumpAndSettle();
      expect(picked, isEmpty);

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(picked, ['b']);
      expect(find.text('History'), findsNothing);
    });

    testWidgets('narrow: Escape closes the drawer and focus returns', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(shell((_) {}));
      await tester.tap(find.byTooltip('Open navigation'));
      await tester.pumpAndSettle();
      expect(find.text('History'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('History'), findsNothing);
      final menu = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.menu),
      );
      expect(menu.focusNode!.hasFocus, isTrue);
    });

    testWidgets('wide: permanent sidebar marks the selected item', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(shell((_) {}, selected: 'b'));
      expect(find.byTooltip('Open navigation'), findsNothing);
      expect(
        tester.getSemantics(find.text('History')),
        isSemantics(isSelected: true, isButton: true),
      );
      handle.dispose();
    });

    testWidgets('app bar placement and split follow their own breakpoints', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      AdaptiveNavLayout? seen;
      Widget placed(AdaptiveNavAppBarPlacement placement) => app(
        AdaptiveNavShell(
          title: const Text('Kasir'),
          sections: sections,
          selectedId: 'a',
          onSelected: (_) {},
          appBarPlacement: placement,
          splitBreakpoint: 720,
          body: Builder(
            builder: (context) {
              seen = AdaptiveNavShell.layoutOf(context);
              return const Text('Body');
            },
          ),
        ),
      );

      // Landscape tablet with a 24 dp status bar and a 48 dp end inset: the
      // sidebar runs full height and takes the top inset once; the app bar
      // in the content column takes it once, and the body is below both.
      tester.view.padding = const FakeViewPadding(top: 24, right: 48);
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpWidget(placed(AdaptiveNavAppBarPlacement.content));
      final list = find.descendant(
        of: find.byType(NavSidebar),
        matching: find.byType(ListView),
      );
      expect(tester.getRect(list).top, 24);
      expect(tester.getRect(list).width, 280);
      expect(tester.getRect(find.byType(AppBar)).left, 281);
      expect(tester.getRect(find.byType(AppBar)).height, 80);
      expect(tester.getRect(find.text('Body')).top, 80);
      expect(seen, const AdaptiveNavLayout(sidebar: true, split: true));

      await tester.pumpWidget(placed(AdaptiveNavAppBarPlacement.none));
      expect(find.byType(AppBar), findsNothing);
      expect(find.text('Kasir'), findsNothing);
      expect(tester.getRect(list).top, 24);
      tester.view.resetPadding();

      // Upright tablet: drawer and full app bar with its menu, but split.
      tester.view.physicalSize = const Size(800, 1280);
      await tester.pumpWidget(placed(AdaptiveNavAppBarPlacement.none));
      expect(find.byTooltip('Open navigation'), findsOneWidget);
      expect(tester.getRect(find.byType(AppBar)).width, 800);
      expect(seen, const AdaptiveNavLayout(sidebar: false, split: true));

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpWidget(placed(AdaptiveNavAppBarPlacement.content));
      expect(seen, const AdaptiveNavLayout(sidebar: false, split: false));
    });

    testWidgets('by default the split follows the sidebar breakpoint', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1280);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      AdaptiveNavLayout? seen;
      await tester.pumpWidget(
        app(
          AdaptiveNavShell(
            title: const Text('Shell'),
            sections: sections,
            selectedId: 'a',
            onSelected: (_) {},
            body: Builder(
              builder: (context) {
                seen = AdaptiveNavShell.layoutOf(context);
                return const Text('Body');
              },
            ),
          ),
        ),
      );
      expect(seen, const AdaptiveNavLayout(sidebar: false, split: false));
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pump();
      expect(seen, const AdaptiveNavLayout(sidebar: true, split: true));
      // The default app bar still spans the window above the sidebar.
      expect(tester.getRect(find.byType(AppBar)).width, 1280);
      expect(tester.getRect(find.byType(NavSidebar)).top, 56);
    });

    testWidgets('a phone on its side keeps the compact layout (#430)', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      AdaptiveNavLayout? seen;
      Widget wideShell(AdaptiveNavCompactNavigation mode) => app(
        AdaptiveNavShell(
          title: const Text('Shell'),
          sections: sections,
          selectedId: 'a',
          onSelected: (_) {},
          compactNavigation: mode,
          railBreakpoint: 840,
          body: Builder(
            builder: (context) {
              seen = AdaptiveNavShell.layoutOf(context);
              return const Text('Body');
            },
          ),
        ),
      );

      // 915 × 412: past the 840 dp breakpoint but short. Bar mode gets the
      // rail, not the 280 dp sidebar.
      tester.view.physicalSize = const Size(915, 412);
      await tester.pumpWidget(wideShell(AdaptiveNavCompactNavigation.bar));
      expect(find.byType(NavSidebar), findsNothing);
      expect(tester.getRect(find.text('History')).right, lessThan(100));
      expect(tester.getRect(find.text('Body')).left, greaterThan(88));
      expect(seen!.sidebar, isFalse);

      // The default drawer mode keeps its menu button there too.
      await tester.pumpWidget(wideShell(AdaptiveNavCompactNavigation.drawer));
      expect(find.byType(NavSidebar), findsNothing);
      expect(find.byTooltip('Open navigation'), findsOneWidget);

      // A tablet on its side, 480 dp tall and taller, keeps the sidebar.
      for (final size in [const Size(1280, 800), const Size(915, 480)]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(wideShell(AdaptiveNavCompactNavigation.bar));
        expect(find.byType(NavSidebar), findsOneWidget);
        expect(find.byTooltip('Open navigation'), findsNothing);
        expect(seen!.sidebar, isTrue);
      }
    });

    testWidgets('bar mode: bottom bar on phones, rail when wide or short', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final handle = tester.ensureSemantics();
      final picked = <String>[];
      Widget barShell({double railBreakpoint = 600, double scale = 1}) =>
          MediaQuery(
            data: MediaQueryData.fromView(
              tester.view,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: app(
              AdaptiveNavShell(
                title: const Text('Shell'),
                sections: sections,
                selectedId: 'a',
                onSelected: (item) => picked.add(item.id),
                compactNavigation: AdaptiveNavCompactNavigation.bar,
                railBreakpoint: railBreakpoint,
                body: const Text('Body'),
              ),
            ),
          );

      // Phone: no menu button; every destination sits along the bottom.
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpWidget(barShell());
      expect(find.byTooltip('Open navigation'), findsNothing);
      for (final label in ['Home', 'History', 'Limits']) {
        expect(tester.getRect(find.text(label)).bottom, greaterThan(780));
      }
      expect(
        tester.getSemantics(find.bySemanticsLabel('Home')),
        isSemantics(isSelected: true, isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Limits, Verify first')),
        isSemantics(isButton: true, isEnabled: false, hasEnabledState: true),
      );
      final history = find.ancestor(
        of: find.text('History'),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(history).height, greaterThanOrEqualTo(48));
      await tester.tap(find.text('Limits'), warnIfMissed: false);
      await tester.tap(find.text('History'));
      expect(picked, ['b']);

      // Upright tablet and a phone on its side: a rail at the start edge.
      for (final size in [const Size(800, 1280), const Size(560, 360)]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(barShell());
        expect(tester.getRect(find.text('History')).right, lessThan(100));
        expect(tester.getRect(find.text('Body')).left, greaterThan(88));
      }
      await tester.tap(find.text('Home'));
      expect(picked, ['b', 'a']);

      // A rail breakpoint at the sidebar's keeps the bar on the upright
      // tablet; a short window still gets the rail.
      tester.view.physicalSize = const Size(800, 1280);
      await tester.pumpWidget(barShell(railBreakpoint: 840));
      expect(tester.getRect(find.text('History')).bottom, greaterThan(1200));

      // 200% text at 320 dp: labels fit their cells, nothing overflows.
      tester.view.physicalSize = const Size(320, 640);
      await tester.pumpWidget(barShell(scale: 2));
      expect(tester.takeException(), isNull);
      for (final label in ['Home', 'History', 'Limits']) {
        final rect = tester.getRect(find.text(label));
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(320));
      }
      handle.dispose();
    });

    testWidgets('bar mode: rail takes the notch once, labels wrap by word', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      EdgeInsets? bodyPadding;
      Widget barShell(List<PaymentNavItem> items) => app(
        AdaptiveNavShell(
          title: const Text('Shell'),
          sections: [PaymentNavSection(items: items)],
          selectedId: items.first.id,
          onSelected: (_) {},
          compactNavigation: AdaptiveNavCompactNavigation.bar,
          body: Builder(
            builder: (context) {
              bodyPadding = MediaQuery.paddingOf(context);
              return const Text('Body');
            },
          ),
        ),
      );

      // A phone on its side with the notch on the left.
      tester.view.physicalSize = const Size(800, 360);
      tester.view.padding = const FakeViewPadding(left: 44, bottom: 20);
      await tester.pumpWidget(barShell(sections.first.items));
      expect(bodyPadding!.left, 0);
      tester.view.resetPadding();

      // Five destinations at 320 dp: a two-word label wraps onto a second
      // line at full size instead of shrinking to fit one line.
      tester.view.physicalSize = const Size(320, 640);
      await tester.pumpWidget(
        barShell([
          for (final (id, label) in [
            ('a', 'Home'),
            ('b', 'Pay now'),
            ('c', 'Cards'),
            ('d', 'Help'),
            ('e', 'Me'),
          ])
            PaymentNavItem(id: id, label: label, icon: Icons.circle),
        ]),
      );
      expect(tester.takeException(), isNull);
      final payNow = tester.getRect(find.text('Pay now'));
      final cards = tester.getRect(find.text('Cards'));
      expect(payNow.height, greaterThanOrEqualTo(2 * 20));
      expect(payNow.right, lessThanOrEqualTo(cards.left));
    });

    testWidgets('body keeps state and scroll across bar, rail and sidebar', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Widget shell(AdaptiveNavAppBarPlacement placement) => app(
        AdaptiveNavShell(
          title: const Text('Shell'),
          sections: sections,
          selectedId: 'a',
          onSelected: (_) {},
          compactNavigation: AdaptiveNavCompactNavigation.bar,
          appBarPlacement: placement,
          body: const _NavBodyProbe(),
        ),
      );
      final bodyScroll = find.descendant(
        of: find.byType(_NavBodyProbe),
        matching: find.byType(Scrollable),
      );
      double offset() =>
          tester.state<ScrollableState>(bodyScroll).position.pixels;

      // Phone portrait: the bottom bar.
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpWidget(shell(AdaptiveNavAppBarPlacement.full));
      await tester.tap(find.text('taps 0'));
      await tester.pump();
      expect(find.text('taps 1'), findsOneWidget);
      tester.state<ScrollableState>(bodyScroll).position.jumpTo(200);
      await tester.pump();
      expect(offset(), closeTo(200, 0.5));

      // A phone on its side (rail), a tablet (sidebar), then back: the
      // body's own state and scroll offset survive every crossing.
      for (final size in [
        const Size(844, 390),
        const Size(1280, 800),
        const Size(390, 844),
      ]) {
        tester.view.physicalSize = size;
        await tester.pump();
        expect(offset(), closeTo(200, 0.5), reason: 'at $size');
        expect(find.text('taps 1'), findsOneWidget, reason: 'at $size');
      }

      // Moving the app bar beside the sidebar rebuilds nothing either.
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pump();
      await tester.pumpWidget(shell(AdaptiveNavAppBarPlacement.content));
      expect(offset(), closeTo(200, 0.5));
      expect(find.text('taps 1'), findsOneWidget);
    });

    testWidgets('count badge text is at least the 12 px tag size', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Scaffold(
            body: NavSidebar(
              sections: const [
                PaymentNavSection(
                  items: [
                    PaymentNavItem(
                      id: 'p',
                      label: 'Pending',
                      icon: Icons.schedule,
                      badge: '2',
                    ),
                  ],
                ),
              ],
              selectedId: 'p',
              onSelected: (_) {},
            ),
          ),
        ),
      );
      final badge = tester.widget<Text>(find.text('2'));
      expect(badge.style!.fontSize, greaterThanOrEqualTo(12));
    });
    testWidgets('selection shows weight and a start indicator; rows are 48', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Scaffold(
            body: NavSidebar(
              sections: const [
                PaymentNavSection(
                  items: [
                    PaymentNavItem(id: 'a', label: 'Home', icon: Icons.home),
                    PaymentNavItem(
                      id: 'b',
                      label: 'Payments',
                      icon: Icons.list,
                    ),
                  ],
                ),
              ],
              selectedId: 'a',
              onSelected: (_) {},
            ),
          ),
        ),
      );
      final selected = tester.widget<Text>(find.text('Home'));
      final other = tester.widget<Text>(find.text('Payments'));
      expect(selected.style!.fontWeight, FontWeight.w600);
      expect(other.style!.fontWeight, FontWeight.w400);
      final indicator = find.byKey(const ValueKey('nav-selected-indicator'));
      expect(indicator, findsOneWidget);
      final context = tester.element(indicator);
      expect(
        (tester.widget<DecoratedBox>(indicator).decoration as BoxDecoration)
            .color,
        PaymentTheme.of(context).accent,
      );
      expect(tester.getSize(indicator).width, 2);
      expect(
        tester.getTopLeft(indicator).dx,
        tester.getTopLeft(find.byType(InkWell).first).dx,
      );
      expect(
        tester.getTopLeft(find.text('Payments')).dy -
            tester.getTopLeft(find.text('Home')).dy,
        48,
      );
    });
  });

  group('Sheets', () {
    testWidgets('bottom sheet header and body use the 16 dp gutter', (
      tester,
    ) async {
      // Phone width, so the sheet spans the screen instead of centering at
      // its 640 dp maximum.
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showPaymentSheet<void>(
                  context: context,
                  builder: (_) => const PaymentSheet(
                    header: PaymentSheetHeader(title: 'Title'),
                    body: Text('Body'),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Body')).dx, 16);
      expect(tester.getTopLeft(find.text('Title')).dx, 16);
    });

    testWidgets('bounded contents scroll lazily above the keyboard at 200%', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final built = <int>{};
      const sectionCount = 60;

      Widget contents(BuildContext sheet) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 2,
        maxScaleFactor: 2,
        child: PaymentSheet.scrollable(
          height: 400,
          header: PaymentSheetHeader(
            title: 'Contents',
            onClose: () => Navigator.pop(sheet),
          ),
          body: ListView.builder(
            itemCount: sectionCount + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return PaymentTextField.search(
                  label: 'Find a section',
                  query: '',
                  onChanged: (_) {},
                );
              }
              built.add(index);
              return PaymentListItem(title: 'Section $index');
            },
          ),
          footer: PaymentButton(
            label: 'Done',
            onPressed: () => Navigator.pop(sheet),
          ),
        ),
      );

      await tester.pumpWidget(
        app(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    showPaymentSheet<void>(context: context, builder: contents),
                child: const Text('Open contents'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open contents'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.getSize(find.byType(PaymentSheet)).height, 400);
      expect(find.text('Section 1').hitTestable(), findsOneWidget);
      expect(built, isNot(contains(12)));

      final footer = find.bySemanticsLabel('Done');
      final body = find.byType(ListView);
      final originalFooter = tester.getRect(footer);
      final originalBody = tester.getSize(body).height;
      await tester.tap(find.byType(EditableText));
      tester.view.viewInsets = const FakeViewPadding(bottom: 220);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.testTextInput.isVisible, isTrue);
      expect(tester.getSize(body).height, lessThan(originalBody));
      expect(tester.getRect(footer).bottom, originalFooter.bottom - 220);
      expect(
        tester.getSemantics(find.text('Contents')).flagsCollection.isHeader,
        isTrue,
      );
      expect(find.byTooltip('Close panel').hitTestable(), findsOneWidget);

      final dockedFooter = tester.getRect(footer);
      final section = find.text('Section 12').hitTestable();
      await tester.scrollUntilVisible(
        section,
        75,
        scrollable: find.descendant(
          of: body,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          ),
        ),
      );
      await tester.pump();
      expect(section, findsOneWidget);
      expect(built, isNot(contains(sectionCount)));
      expect(tester.getRect(footer), dockedFooter);
      expect(tester.takeException(), isNull);
      await tester.tap(footer);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(PaymentSheet), findsNothing);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'landscape IME keeps the editor and Done visible at ${scale}x',
        (tester) async {
          tester.view.physicalSize = const Size(640, 360);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          String? query;

          await tester.pumpWidget(
            app(
              Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showPaymentSheet<void>(
                      context: context,
                      builder: (sheet) => MediaQuery.withClampedTextScaling(
                        minScaleFactor: scale,
                        maxScaleFactor: scale,
                        child: PaymentSheet.scrollable(
                          height: 400,
                          header: PaymentSheetHeader(
                            title: 'Contents',
                            onClose: () => Navigator.pop(sheet),
                          ),
                          body: ListView.builder(
                            itemCount: 61,
                            itemBuilder: (_, index) => index == 0
                                ? PaymentTextField.search(
                                    label: 'Find a section',
                                    query: '',
                                    onChanged: (value) => query = value,
                                  )
                                : PaymentListItem(title: 'Section $index'),
                          ),
                          footer: PaymentButton(
                            label: 'Done',
                            onPressed: () => Navigator.pop(sheet),
                          ),
                        ),
                      ),
                    ),
                    child: const Text('Open contents'),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Open contents'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
          final editor = find.byType(EditableText);
          await tester.tap(editor);
          await tester.pump();
          expect(tester.testTextInput.isVisible, isTrue);
          tester.view.viewInsets = const FakeViewPadding(bottom: 230);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));

          expect(tester.takeException(), isNull);
          final viewport = tester.getRect(find.byType(ListView));
          expect(editor.hitTestable(), findsOneWidget);
          final editorRect = tester.getRect(editor);
          expect(editorRect.top, greaterThanOrEqualTo(viewport.top));
          expect(editorRect.bottom, lessThanOrEqualTo(viewport.bottom));
          expect(tester.testTextInput.isVisible, isTrue);
          tester.testTextInput.enterText('Chapter');
          await tester.pump();
          expect(query, 'Chapter');

          final done = find.bySemanticsLabel('Done');
          expect(tester.getRect(done).bottom, lessThanOrEqualTo(130));
          await tester.tap(done.hitTestable());
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
          expect(find.byType(PaymentSheet), findsNothing);
        },
      );
    }

    testWidgets('Save stays locked when the landscape keyboard closes', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final pending = Completer<void>();
      var saves = 0;
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showPaymentSheet<void>(
                  context: context,
                  builder: (_) => PaymentSheet.scrollable(
                    height: 400,
                    header: const PaymentSheetHeader(title: 'Edit section'),
                    body: ListView(children: const [TextField()]),
                    footer: PaymentButton(
                      label: 'Save',
                      onPressed: () {
                        saves++;
                        return pending.future;
                      },
                    ),
                  ),
                ),
                child: const Text('Open editor'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open editor'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      tester.view.viewInsets = const FakeViewPadding(bottom: 230);
      await tester.pump();
      final save = find.byType(PaymentButton).hitTestable();
      expect(tester.getRect(save).bottom, lessThanOrEqualTo(130));
      await tester.tap(save);
      await tester.pump();
      await tester.tap(save);
      expect(saves, 1);

      FocusManager.instance.primaryFocus?.unfocus();
      tester.view.resetViewInsets();
      await tester.pump();
      expect(tester.getRect(save).top, greaterThan(130));
      await tester.tap(save);
      expect(saves, 1);

      pending.complete();
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(saves, 2);
    });
  });

  group('PaymentVideoPlayer', () {
    testWidgets('loading in background cannot trigger autoplay', (
      tester,
    ) async {
      final video = FakeVideo();
      video.value = const VideoPlaybackValue(phase: VideoPhase.loading);
      await tester.pumpWidget(
        app(
          Scaffold(
            body: PaymentVideoPlayer(
              controller: video,
              title: 'Demo',
              autoPlay: true,
            ),
          ),
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      video.value = video.value.copyWith(
        phase: VideoPhase.ready,
        duration: const Duration(seconds: 8),
      );
      await tester.pump();
      expect(video.calls, isNot(contains('play')));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(video.calls, isNot(contains('play')));
    });

    testWidgets('loads but never autoplays by default', (tester) async {
      final video = FakeVideo();
      await tester.pumpWidget(
        app(
          Scaffold(
            body: PaymentVideoPlayer(controller: video, title: 'Demo'),
          ),
        ),
      );
      await tester.pump();
      expect(video.calls, ['initialize']);
      await tester.tap(find.byTooltip('Play'));
      await tester.pump();
      expect(video.calls.last, 'play');
      await tester.tap(find.byTooltip('Mute'));
      await tester.pump();
      expect(video.calls.last, 'mute:true');
    });

    testWidgets('reduced motion blocks autoPlay', (tester) async {
      final video = FakeVideo();
      await tester.pumpWidget(
        app(
          Scaffold(
            body: PaymentVideoPlayer(
              controller: video,
              title: 'Demo',
              autoPlay: true,
            ),
          ),
          reduceMotion: true,
        ),
      );
      await tester.pump();
      expect(video.calls, isNot(contains('play')));
    });

    Future<FakeVideo> autoPlayUnder(
      WidgetTester tester,
      FakeAccessibilityFeatures features,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = features;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final video = FakeVideo();
      await tester.pumpWidget(
        app(
          Scaffold(
            body: PaymentVideoPlayer(
              controller: video,
              title: 'Demo',
              autoPlay: true,
            ),
          ),
        ),
      );
      await tester.pump();
      return video;
    }

    testWidgets('autoPlay starts when the platform allows it', (tester) async {
      final video = await autoPlayUnder(
        tester,
        const FakeAccessibilityFeatures(autoPlayVideos: true),
      );
      expect(video.calls, contains('play'));
    });

    testWidgets('iOS Reduce Motion blocks autoPlay (D65)', (tester) async {
      final video = await autoPlayUnder(
        tester,
        const FakeAccessibilityFeatures(
          reduceMotion: true,
          autoPlayVideos: true,
        ),
      );
      expect(video.calls, isNot(contains('play')));
    });

    testWidgets('Auto-Play Video Previews off blocks autoPlay (D65)', (
      tester,
    ) async {
      final video = await autoPlayUnder(
        tester,
        const FakeAccessibilityFeatures(),
      );
      expect(video.calls, isNot(contains('play')));
      await tester.tap(find.byTooltip('Play'));
      await tester.pump();
      expect(video.calls.last, 'play');
    });

    testWidgets('pauses on background, when hidden and when removed', (
      tester,
    ) async {
      final video = FakeVideo();
      var visible = true;
      late StateSetter set;
      await tester.pumpWidget(
        app(
          Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                set = setState;
                return TickerMode(
                  enabled: visible,
                  child: PaymentVideoPlayer(controller: video, title: 'Demo'),
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await video.play();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(video.calls.last, 'pause');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      // No automatic resume.
      expect(video.value.phase, VideoPhase.paused);

      await video.play();
      set(() => visible = false);
      await tester.pump();
      expect(video.calls.last, 'pause');

      await video.play();
      await tester.pumpWidget(app(const SizedBox()));
      expect(video.calls.last, 'pause');
    });

    testWidgets('pauses in an inactive IndexedStack tab', (tester) async {
      final video = FakeVideo();
      Widget tabs(int index) => app(
        Scaffold(
          body: IndexedStack(
            index: index,
            children: [
              PaymentVideoPlayer(controller: video, title: 'Demo'),
              const Text('Other tab'),
            ],
          ),
        ),
      );
      await tester.pumpWidget(tabs(0));
      await tester.pump();
      await video.play();
      await tester.pumpWidget(tabs(1));
      expect(video.calls.last, 'pause');
    });

    testWidgets('error offers retry that reloads', (tester) async {
      final video = FakeVideo()
        ..value = const VideoPlaybackValue(phase: VideoPhase.error);
      await tester.pumpWidget(
        app(
          Scaffold(
            body: PaymentVideoPlayer(controller: video, title: 'Demo'),
          ),
        ),
      );
      expect(find.text('Video can’t play'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(video.calls, ['retry', 'initialize']);
      expect(video.value.phase, VideoPhase.ready);
    });
  });

  group('Promotions', () {
    const sponsored = PromoContent(
      id: 'p1',
      kind: PromoKind.sponsored,
      advertiser: 'Bank Contoh',
      title: 'Cashback 10%',
      ctaLabel: 'See offer',
    );

    testWidgets('always labeled; CTA and dismiss go to the host', (
      tester,
    ) async {
      final events = <String>[];
      await tester.pumpWidget(
        app(
          Scaffold(
            body: PromoCard(
              content: sponsored,
              onAction: () => events.add('cta'),
              onDismiss: () => events.add('dismiss'),
            ),
          ),
        ),
      );
      expect(find.text('Sponsored'), findsOneWidget);
      expect(find.text('Bank Contoh'), findsOneWidget);
      await tester.tap(find.text('See offer'));
      await tester.tap(find.byTooltip('Dismiss: Cashback 10%'));
      expect(events, ['cta', 'dismiss']);
    });

    testWidgets('banner CTA keeps its intrinsic width beside the title', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The gallery's id copy. The test font draws every glyph 1 em wide, so
      // a short label keeps the check about layout, not glyph widths.
      const title = 'Ajak teman, sama-sama dapat Rp10.000';
      await tester.pumpWidget(
        app(
          Scaffold(
            body: PromoCard(
              content: const PromoContent(
                id: 'p2',
                kind: PromoKind.promotion,
                title: title,
                ctaLabel: 'Ajak',
              ),
              layout: PromoLayout.banner,
              onAction: () {},
              onDismiss: () {},
            ),
          ),
        ),
      );
      final card = tester.getSize(find.byType(PromoCard)).width;
      expect(tester.getSize(find.text(title)).width, greaterThan(0.6 * card));
    });

    testWidgets('empty and failed slots collapse by default', (tester) async {
      for (final state in [PromoSlotState.empty, PromoSlotState.error]) {
        await tester.pumpWidget(
          app(
            Scaffold(
              body: PromoSlot(state: state, onAction: (_) {}),
            ),
          ),
        );
        expect(find.byType(StateMessage), findsNothing);
      }
    });
  });

  group('Transactions', () {
    final now = DateTime(2026, 10, 30, 12);
    final records = [
      TransactionRecord(
        id: '1',
        title: 'Token listrik',
        merchant: 'PLN Contoh',
        amount: const Money.idr(101500),
        createdAt: now,
        status: null,
      ),
      TransactionRecord(
        id: '2',
        title: 'Pulsa',
        amount: const Money.idr(51000),
        createdAt: now,
        status: PaymentStatus.succeeded,
        refund: const RefundInfo(status: RefundStatus.partial),
      ),
      TransactionRecord(
        id: '3',
        title: 'Air',
        amount: const Money.idr(87300),
        createdAt: now,
        status: PaymentStatus.failed,
      ),
    ];

    testWidgets('failed amounts are struck through, refunded ones are not', (
      tester,
    ) async {
      TextDecoration? decorationOf(TransactionRecord record, String amount) {
        final text = tester.widget<Text>(
          find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is TransactionListItem && w.record.id == record.id,
            ),
            matching: find.text(amount),
          ),
        );
        return text.style?.decoration;
      }

      await tester.pumpWidget(
        app(
          Scaffold(
            body: ListView(
              children: [
                for (final r in records) TransactionListItem(record: r),
              ],
            ),
          ),
        ),
      );
      // A refund is separate from the original success: its amount stands.
      expect(
        decorationOf(records[1], 'Rp51,000'),
        isNot(TextDecoration.lineThrough),
      );
      expect(decorationOf(records[2], 'Rp87,300'), TextDecoration.lineThrough);
    });

    test('unknown outcome counts as in progress, never as failed', () {
      List<String> ids(TransactionFilter f) => [
        for (final r in TransactionRecord.where(records, filter: f)) r.id,
      ];
      expect(ids(TransactionFilter.inProgress), ['1']);
      expect(ids(TransactionFilter.unsuccessful), ['3']);
      expect(ids(TransactionFilter.refunds), ['2']);
      expect(TransactionRecord.where(records, query: 'pln').map((r) => r.id), [
        '1',
      ]);
    });

    testWidgets('no matches offers a reset; no data does not', (tester) async {
      String? query = 'zzz';
      TransactionFilter? filter;
      Widget history(bool narrowed) => app(
        Scaffold(
          body: SingleChildScrollView(
            child: TransactionHistory(
              records: const [],
              query: narrowed ? 'zzz' : '',
              filter: TransactionFilter.all,
              onQueryChanged: (q) => query = q,
              onFilterChanged: (f) => filter = f,
              onOpen: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpWidget(history(true));
      expect(find.text('No matches'), findsOneWidget);
      await tester.tap(find.text('Reset filters'));
      expect(query, '');
      expect(filter, TransactionFilter.all);

      await tester.pumpWidget(history(false));
      expect(find.text('No transactions yet'), findsOneWidget);
      expect(find.text('Reset filters'), findsNothing);
    });
  });

  for (final locale in const [Locale('en'), Locale('id')]) {
    testWidgets(
      'promo and KYC fit 320 dp at 200% text (${locale.languageCode})',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const promo = PromoContent(
          id: 'p1',
          kind: PromoKind.sponsored,
          advertiser: 'Bank Contoh Nusantara',
          title: 'Cashback 10% for your first top-up',
          message: 'Valid for transfers from Bank Contoh.',
          terms: 'Until 31 Dec. Min. purchase Rp50.000',
          ctaLabel: 'See offer',
        );
        const requirement = DocumentRequirement(
          key: 'ktp',
          label: 'Identity card (KTP)',
          acceptedTypes: {'image/jpeg', 'image/png'},
          acceptedTypesLabel: 'JPG or PNG',
          maxBytes: 5 * 1024 * 1024,
        );
        const file = DocumentFile(
          name: 'ktp_demo_retake_final_v2.png',
          mimeType: 'image/png',
          sizeBytes: 2400000,
        );
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            supportedLocales: const [Locale('en'), Locale('id')],
            localizationsDelegates: const [
              PaymentLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final layout in PromoLayout.values)
                      PromoCard(
                        content: promo,
                        layout: layout,
                        onAction: () {},
                        onDismiss: () {},
                        onAbout: () {},
                      ),
                    DocumentUploadTile(
                      requirement: requirement,
                      state: const DocumentSlotState.uploaded(
                        file,
                        requestId: 'r1',
                      ),
                      onPick: () {},
                    ),
                    VerificationReview(
                      fields: const [
                        IdentityFieldSpec(key: 'name', label: 'Full name'),
                      ],
                      values: const {'name': 'Siti Rahmawati'},
                      documents: const [
                        (
                          requirement,
                          DocumentSlotState.uploaded(file, requestId: 'r1'),
                        ),
                      ],
                      onSubmit: () async {},
                      onEditDetails: () {},
                      onEditDocuments: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('MiddleEllipsisText keeps the extension and the full label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        const Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              child: MiddleEllipsisText('ktp_demo_retake_final_v2.png'),
            ),
          ),
        ),
      ),
    );
    final shown = tester.widget<Text>(find.byType(Text)).data!;
    expect(shown, contains('…'));
    expect(shown, endsWith('.png'));
    expect(
      find.bySemanticsLabel('ktp_demo_retake_final_v2.png'),
      findsOneWidget,
    );
    handle.dispose();
  });
  testWidgets('state message action hugs its label inside the column', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        StateMessage(
          icon: Icons.cloud_off_outlined,
          title: 'Could not load transactions',
          message: 'Check your connection and try again.',
          actionLabel: 'Retry',
          onAction: () {},
        ),
        1,
      ),
    );
    final button = tester.getSize(find.byType(PaymentButton)).width;
    final column = tester.getSize(find.byType(Column).first).width;
    expect(button, lessThan(column));
    expect(button, greaterThanOrEqualTo(112));
  });
  for (final scale in [1.0, 2.0]) {
    testWidgets('stacked state message centres icon above text at $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          Center(
            child: StateMessage(
              icon: Icons.receipt_long_outlined,
              title: 'Order is empty',
              message: 'Tap a menu item to add it to this order.',
              layout: StateMessageLayout.stacked,
              actionLabel: 'Browse menu',
              onAction: () {},
            ),
          ),
          scale,
        ),
      );
      expect(tester.takeException(), isNull);
      final icon = tester.getRect(find.byIcon(Icons.receipt_long_outlined));
      final title = tester.getRect(find.text('Order is empty'));
      final button = tester.getRect(find.byType(PaymentButton));
      expect(icon.bottom, lessThanOrEqualTo(title.top));
      expect(icon.center.dx, moreOrLessEquals(160, epsilon: 0.5));
      expect(button.center.dx, moreOrLessEquals(160, epsilon: 0.5));
      final message = tester.widget<Text>(
        find.text('Tap a menu item to add it to this order.'),
      );
      expect(message.textAlign, TextAlign.center);
    });
  }
  testWidgets('a const step indicator still checks its range when built', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const PaymentStepIndicator(steps: ['Order', 'Pay'], current: 1), 1),
    );
    expect(find.text('2/2 · Pay'), findsOneWidget);
    await tester.pumpWidget(
      host(const PaymentStepIndicator(steps: ['Order'], current: 1), 1),
    );
    expect(tester.takeException(), isAssertionError);
  });
  testWidgets('privacy mask lock keeps its padding in a short strip', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          height: 48,
          width: 300,
          child: PrivacyMask(obscured: true, child: Text('8808 1234')),
        ),
        1,
      ),
    );
    expect(tester.takeException(), isNull);
    final mask = tester.getRect(find.byType(PrivacyMask));
    final lock = tester.getRect(find.byIcon(Icons.lock_outline));
    expect(lock.top - mask.top, greaterThanOrEqualTo(16));
    expect(mask.bottom - lock.bottom, greaterThanOrEqualTo(16));
    // Smaller, but still a legible lock rather than a dot.
    expect(lock.height, 16);
    await tester.pumpWidget(
      host(
        const SizedBox(
          height: 120,
          width: 300,
          child: PrivacyMask(obscured: true, child: Text('8808 1234')),
        ),
        1,
      ),
    );
    expect(tester.getSize(find.byIcon(Icons.lock_outline)).height, 48);
  });
}
