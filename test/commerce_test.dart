import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rakit_ui/rakit_ui.dart';

import 'helpers/reduced_motion.dart';

Widget app(Widget child, {double width = 360, double scale = 1}) => MaterialApp(
  localizationsDelegates: const [PaymentLocalizations.delegate],
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: child),
    ),
  ),
);

double _scaleOf(WidgetTester tester, Finder of) => tester
    .widget<AnimatedScale>(
      find.descendant(of: of, matching: find.byType(AnimatedScale)).first,
    )
    .scale;

void main() {
  group('PaymentProductTile', () {
    testWidgets('adds on tap, shows and speaks the count', (tester) async {
      final semantics = tester.ensureSemantics();
      var quantity = 0;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => app(
            PaymentProductTile(
              name: 'Latte',
              price: const Money.idr(28000),
              icon: Icons.local_cafe_outlined,
              quantity: quantity,
              onPressed: () => setState(() => quantity++),
            ),
          ),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(AnimatedSwitcher),
          matching: find.text('1'),
        ),
        findsNothing,
      );
      expect(
        tester.getSemantics(find.byType(PaymentProductTile)),
        isSemantics(
          label:
              'Latte, ${const MoneyFormat('en').spoken(const Money.idr(28000))}',
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.byType(PaymentProductTile));
      await tester.pumpAndSettle();
      expect(quantity, 1);
      expect(
        find.descendant(
          of: find.byType(AnimatedSwitcher),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.byType(PaymentProductTile)).label,
        endsWith(', 1 in order'),
      );
      semantics.dispose();
    });

    testWidgets('a null onPressed disables the tile', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          const PaymentProductTile(
            name: 'Sold out cake',
            price: Money.idr(30000),
            onPressed: null,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(PaymentProductTile)),
        isSemantics(isButton: true, isEnabled: false),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PaymentProductTile)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(_scaleOf(tester, find.byType(PaymentProductTile)), 1);
      await gesture.up();
      semantics.dispose();
    });

    for (final icon in [null, Icons.local_cafe_outlined]) {
      testWidgets(
        'the first add never moves the layout (icon: ${icon != null})',
        (tester) async {
          Future<double> height(int quantity) async {
            await tester.pumpWidget(
              app(
                PaymentProductTile(
                  name: 'Latte',
                  price: const Money.idr(28000),
                  icon: icon,
                  quantity: quantity,
                  onPressed: () {},
                ),
              ),
            );
            await tester.pumpAndSettle();
            return tester.getSize(find.byType(PaymentProductTile)).height;
          }

          expect(await height(1), await height(0));
        },
      );
    }

    for (final layout in PaymentProductTileLayout.values) {
      testWidgets('fits 320 dp at 200% text (${layout.name})', (tester) async {
        await tester.pumpWidget(
          app(
            PaymentProductTile(
              name: 'Es kopi susu gula aren dengan extra shot',
              price: const Money.idr(1250000),
              icon: Icons.local_cafe_outlined,
              quantity: 12,
              layout: layout,
              onPressed: () {},
            ),
            width: 320,
            scale: 2,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(PaymentProductTile)).height,
          greaterThanOrEqualTo(48),
        );
      });
    }
  });

  group('PaymentProductTile options', () {
    testWidgets('the add button is its own 48 dp target and presses only '
        'itself', (tester) async {
      final semantics = tester.ensureSemantics();
      var pressed = 0, added = 0;
      Widget tile({bool enabled = true}) => app(
        PaymentProductTile(
          name: 'Latte',
          price: const Money.idr(28000),
          mediaAspectRatio: 1,
          onPressed: enabled ? () => pressed++ : null,
          onAdd: () => added++,
        ),
        width: 170,
      );
      await tester.pumpWidget(tile());
      final add = find.byType(IconButton);
      expect(tester.getSize(add).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(add).height, greaterThanOrEqualTo(48));
      // Two buttons for screen readers: the tile and, inside it, the add.
      expect(
        tester.getSemantics(add),
        isSemantics(
          tooltip: 'Add one Latte',
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.byType(PaymentProductTile)),
        isSemantics(
          label:
              'Latte, ${const MoneyFormat('en').spoken(const Money.idr(28000))}',
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );

      // Holding the add button does not press the tile.
      final tileScale = find
          .descendant(
            of: find.byType(PaymentProductTile),
            matching: find.byType(AnimatedScale),
          )
          .first;
      final gesture = await tester.startGesture(tester.getCenter(add));
      await tester.pump();
      expect(tester.widget<AnimatedScale>(tileScale).scale, 1);
      await gesture.up();
      await tester.pumpAndSettle();
      expect((pressed, added), (0, 1));

      await tester.tap(find.text('Latte'));
      await tester.pumpAndSettle();
      expect((pressed, added), (1, 1));

      await tester.pumpWidget(tile(enabled: false));
      expect(tester.widget<IconButton>(add).onPressed, isNull);
      semantics.dispose();
    });

    testWidgets('the add button keeps 48 dp under a compact host theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            visualDensity: VisualDensity.compact,
            iconButtonTheme: const IconButtonThemeData(
              style: ButtonStyle(visualDensity: VisualDensity.compact),
            ),
          ),
          localizationsDelegates: const [PaymentLocalizations.delegate],
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 170,
                child: PaymentProductTile(
                  name: 'Latte',
                  price: const Money.idr(28000),
                  mediaAspectRatio: 1,
                  onPressed: () {},
                  onAdd: () {},
                ),
              ),
            ),
          ),
        ),
      );
      final add = find.byType(IconButton);
      expect(tester.getSize(add).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(add).height, greaterThanOrEqualTo(48));
    });

    testWidgets('large media fills the content width at its aspect ratio', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          PaymentProductTile(
            name: 'Latte',
            price: const Money.idr(28000),
            icon: Icons.local_cafe_outlined,
            mediaAspectRatio: 4 / 3,
            quantity: 2,
            onPressed: () {},
          ),
          width: 200,
        ),
      );
      // 200 less the 1 dp edge and 12 dp padding on each side.
      expect(tester.getSize(find.byType(AspectRatio)), const Size(174, 130.5));
      // The badge sits inside the media area, so it adds no height.
      expect(
        tester.getRect(find.text('2')).bottom,
        lessThan(tester.getRect(find.byType(AspectRatio)).bottom),
      );
    });

    testWidgets('a short row name sits centred in its gridExtent cell', (
      tester,
    ) async {
      // Issue #432: 200% text in a 440 dp cell, sized for two name lines,
      // holding a name that takes one.
      late double extent;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) {
              extent = PaymentProductTile.gridExtent(
                context,
                width: 440,
                layout: PaymentProductTileLayout.row,
                add: true,
              );
              return SizedBox(
                height: extent,
                child: PaymentProductTile(
                  name: 'Latte',
                  price: const Money.idr(18000),
                  icon: Icons.local_cafe_outlined,
                  layout: PaymentProductTileLayout.row,
                  quantity: 1,
                  onPressed: () {},
                  onAdd: () {},
                ),
              );
            },
          ),
          width: 440,
          scale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
      final cell = tester.getRect(find.byType(PaymentProductTile));
      final text = tester
          .getRect(find.text('Latte'))
          .expandToInclude(tester.getRect(find.byType(AmountText)));
      // The cell keeps room for a second name line.
      expect(cell.height - text.height, greaterThan(60));
      for (final part in [
        text,
        tester.getRect(find.byIcon(Icons.local_cafe_outlined)),
        tester.getRect(find.byType(IconButton)),
      ]) {
        expect(part.center.dy, moreOrLessEquals(cell.center.dy, epsilon: 0.5));
      }
    });

    // Each case: layout, aspect ratio, add button, cell width.
    const cases = [
      (PaymentProductTileLayout.stacked, null, false, 170.0),
      (PaymentProductTileLayout.stacked, 1.0, true, 170.0),
      (PaymentProductTileLayout.stacked, 4 / 3, false, 300.0),
      (PaymentProductTileLayout.row, null, true, 320.0),
    ];
    for (final scale in [1.0, 2.0]) {
      for (final (layout, ratio, add, width) in cases) {
        testWidgets(
          'gridExtent is the tile height (${layout.name}, ratio $ratio, '
          'add $add, $width dp, ${scale}x)',
          (tester) async {
            late double extent;
            await tester.pumpWidget(
              app(
                Builder(
                  builder: (context) {
                    extent = PaymentProductTile.gridExtent(
                      context,
                      width: width,
                      layout: layout,
                      mediaAspectRatio: ratio,
                      add: add,
                    );
                    // Unbounded height, as in a scrolling list. The price
                    // fits at 200%, so it keeps its full line height.
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PaymentProductTile(
                          name:
                              'Es kopi susu gula aren dengan extra shot espresso',
                          price: const Money.idr(5),
                          icon: Icons.local_cafe_outlined,
                          layout: layout,
                          mediaAspectRatio: ratio,
                          onPressed: () {},
                          onAdd: add ? () {} : null,
                        ),
                      ],
                    );
                  },
                ),
                width: width,
                scale: scale,
              ),
            );
            expect(tester.takeException(), isNull);
            expect(
              tester.getSize(find.byType(PaymentProductTile)).height,
              moreOrLessEquals(extent, epsilon: 0.01),
            );
          },
        );
      }
    }
  });

  group('press, enter and page motion', () {
    testWidgets('a surface press scales to 0.98 and springs back', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const PaymentPressScale.surface(
            child: SizedBox.square(dimension: 160, child: Text('Tile')),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Tile')),
      );
      await tester.pump();
      expect(_scaleOf(tester, find.byType(PaymentPressScale)), 0.98);
      await gesture.up();
      await tester.pump();
      expect(_scaleOf(tester, find.byType(PaymentPressScale)), 1);
    });

    testWidgets('the compact press keeps its 0.96 default', (tester) async {
      await tester.pumpWidget(
        app(
          const PaymentPressScale(
            child: ColoredBox(
              color: Colors.white,
              child: SizedBox.square(dimension: 48),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PaymentPressScale)),
      );
      await tester.pump();
      expect(_scaleOf(tester, find.byType(PaymentPressScale)), 0.96);
      await gesture.up();
    });

    testWidgets('enter once rises in over 220 ms and does not replay', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            height: 300,
            child: ListView(
              children: [
                const PaymentEnterOnce(child: Text('New line')),
                const SizedBox(height: 2000),
                const Text('End'),
              ],
            ),
          ),
        ),
      );
      double opacity() => tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.text('New line'),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value;
      await tester.pump(const Duration(milliseconds: 40));
      expect(opacity(), inExclusiveRange(0, 1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(opacity(), 1);
      await tester.scrollUntilVisible(find.text('End'), 500);
      await tester.scrollUntilVisible(find.text('New line'), -500);
      await tester.pump();
      expect(opacity(), 1);
    });

    testWidgets('play: false shows the row at rest', (tester) async {
      await tester.pumpWidget(
        app(const PaymentEnterOnce(play: false, child: Text('Existing'))),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('page transition fades and rises in, then fades back', (
      tester,
    ) async {
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: key,
          theme: ThemeData(
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: PaymentPageTransitionsBuilder(),
              },
            ),
          ),
          home: const Text('Home'),
        ),
      );
      final push = key.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Text('Next')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      final mid = tester.getTopLeft(find.text('Next')).dy;
      expect(mid, greaterThan(0));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getTopLeft(find.text('Next')).dy, 0);
      key.currentState!.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      // Going back fades only: no rise.
      expect(tester.getTopLeft(find.text('Next')).dy, 0);
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text('Next'), findsNothing);
      await push;
    });

    for (final setup in ReducedMotion.values) {
      testWidgets('nothing moves under reduced motion (${setup.name})', (
        tester,
      ) async {
        final key = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          setup.apply(
            tester,
            MaterialApp(
              navigatorKey: key,
              theme: ThemeData(
                pageTransitionsTheme: const PageTransitionsTheme(
                  builders: {
                    TargetPlatform.android: PaymentPageTransitionsBuilder(),
                  },
                ),
              ),
              home: const Column(
                children: [
                  PaymentEnterOnce(child: Text('Line')),
                  PaymentPressScale.surface(
                    child: SizedBox.square(dimension: 160),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse);
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(PaymentPressScale)),
        );
        await tester.pump();
        expect(_scaleOf(tester, find.byType(PaymentPressScale)), 1);
        await gesture.up();
        final push = key.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const Text('Next')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        expect(tester.getTopLeft(find.text('Next')).dy, 0);
        expect(
          find.ancestor(
            of: find.text('Next'),
            matching: find.byWidgetPredicate(
              (w) => w is FadeTransition && w.opacity.value < 1,
            ),
          ),
          findsNothing,
        );
        await tester.pumpAndSettle();
        key.currentState!.pop();
        await tester.pumpAndSettle();
        await push;
      });
    }
  });

  group('PaymentAmountChoice', () {
    const options = [
      PaymentAmountOption(Money.idr(46000), label: 'Exact'),
      PaymentAmountOption(Money.idr(50000)),
      PaymentAmountOption(Money.idr(100000)),
      PaymentAmountOption(Money.idr(200000)),
    ];

    for (final (width, scale) in [(320.0, 2.0), (360.0, 1.0), (1280.0, 1.0)]) {
      testWidgets('keeps the given order at $width dp, ${scale}x text', (
        tester,
      ) async {
        await tester.pumpWidget(
          app(
            PaymentAmountChoice(
              options: options,
              selected: options[2],
              onSelected: (_) {},
            ),
            width: width,
            scale: scale,
          ),
        );
        expect(tester.takeException(), isNull);
        final labels = [
          for (final o in options)
            o.label ?? const MoneyFormat('en').format(o.amount),
        ];
        Rect rect(String label) => tester.getRect(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(AnimatedContainer),
          ),
        );
        for (var i = 1; i < labels.length; i++) {
          final before = rect(labels[i - 1]);
          final after = rect(labels[i]);
          final sameRow = (after.top - before.top).abs() < 1;
          expect(
            sameRow ? after.left > before.right : after.top > before.top,
            isTrue,
            reason: '${labels[i]} follows ${labels[i - 1]}',
          );
          expect(after.width, closeTo(before.width, 0.01));
          expect(
            tester.getSize(find.text(labels[i])).height,
            closeTo(tester.getSize(find.text(labels[0])).height, 0.01),
            reason: 'every label keeps one line',
          );
          expect(after.height, greaterThanOrEqualTo(48));
        }
      });
    }

    testWidgets('one option is checked and taps report the option', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      PaymentAmountOption? selected = options[1];
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => app(
            PaymentAmountChoice(
              options: options,
              selected: selected,
              onSelected: (m) => setState(() => selected = m),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Exact'));
      await tester.pumpAndSettle();
      expect(selected, options[0]);
      expect(selected!.amount, const Money.idr(46000));
      final spoken = const MoneyFormat('en').spoken(const Money.idr(46000));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Exact, $spoken')),
        isSemantics(
          isButton: true,
          isInMutuallyExclusiveGroup: true,

          isChecked: true,
        ),
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(
            const MoneyFormat('en').spoken(const Money.idr(50000)),
          ),
        ),
        isSemantics(isChecked: false),
      );
      semantics.dispose();
    });
  });

  testWidgets('a locked amount choice still shows the chosen amount', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        // An actual const call: the constructor must stay const-capable.
        const PaymentAmountChoice(
          options: [
            PaymentAmountOption(Money.idr(50000)),
            PaymentAmountOption(Money.idr(100000)),
          ],
          selected: PaymentAmountOption(Money.idr(50000)),
          onSelected: null,
        ),
      ),
    );
    Decoration? ring(String label) => tester
        .widget<AnimatedContainer>(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byType(AnimatedContainer),
              )
              .first,
        )
        .foregroundDecoration;
    Color? ink(String label) =>
        tester.widget<Text>(find.text(label)).style?.color;
    expect(ring('Rp50,000'), isNotNull);
    expect(ring('Rp100,000'), isNull);
    expect(ink('Rp50,000'), isNot(ink('Rp100,000')));
  });

  testWidgets('an exact total equal to a preset is still a single choice', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    const exact = PaymentAmountOption(Money.idr(50000), label: 'Exact');
    const round = PaymentAmountOption(Money.idr(50000));
    PaymentAmountOption? selected = exact;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => app(
          PaymentAmountChoice(
            options: const [exact, round],
            selected: selected,
            onSelected: (o) => setState(() => selected = o),
          ),
        ),
      ),
    );
    final spoken = const MoneyFormat('en').spoken(const Money.idr(50000));
    void expectChecked({required bool exactChecked}) {
      expect(
        tester.getSemantics(find.bySemanticsLabel('Exact, $spoken')),
        isSemantics(isChecked: exactChecked),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(spoken)),
        isSemantics(isChecked: !exactChecked),
      );
    }

    expectChecked(exactChecked: true);
    await tester.tap(find.text('Rp50,000'));
    await tester.pumpAndSettle();
    expect(selected, round);
    expectChecked(exactChecked: false);
    semantics.dispose();
  });

  group('PaymentQuantityStepper', () {
    Future<List<int>> pumpStepper(
      WidgetTester tester, {
      required int value,
      int? max,
      VoidCallback? onRemove,
    }) async {
      final changes = <int>[];
      await tester.pumpWidget(
        app(
          PaymentQuantityStepper(
            value: value,
            itemLabel: 'Latte',
            max: max,
            onRemove: onRemove,
            onChanged: changes.add,
          ),
        ),
      );
      return changes;
    }

    testWidgets('steps within min and max with 48 dp targets', (tester) async {
      var changes = await pumpStepper(tester, value: 1, max: 2);
      expect(
        tester
            .widget<PaymentIconButton>(
              find.widgetWithIcon(PaymentIconButton, Icons.remove),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.byTooltip('Add one Latte'));
      expect(changes, [2]);
      for (final button in find.byType(IconButton).evaluate()) {
        final size = tester.getSize(find.byWidget(button.widget));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
      changes = await pumpStepper(tester, value: 2, max: 2);
      expect(
        tester
            .widget<PaymentIconButton>(
              find.widgetWithIcon(PaymentIconButton, Icons.add),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.byTooltip('Decrease Latte'));
      expect(changes, [1]);
    });

    testWidgets('turns minus into remove at the minimum', (tester) async {
      final semantics = tester.ensureSemantics();
      var removed = false;
      await pumpStepper(tester, value: 1, onRemove: () => removed = true);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      await tester.tap(find.byTooltip('Remove Latte'));
      expect(removed, isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Latte quantity 1')),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
    });
  });

  testWidgets('sync badge speaks the full state under a short label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        const Column(
          children: [
            PaymentSyncBadge(PaymentSyncState.savedOnDevice, label: 'Offline'),
            PaymentSyncBadge(PaymentSyncState.needsAttention),
          ],
        ),
      ),
    );
    expect(find.text('Offline'), findsOneWidget);
    expect(find.bySemanticsLabel('Saved on device'), findsOneWidget);
    expect(find.text('Sync failed'), findsOneWidget);
    expect(find.byIcon(Icons.sync_problem), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('connection badge shows offline, online and pending', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var opened = 0;
    await tester.pumpWidget(
      app(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PaymentSyncBadge.connection(online: false),
            const PaymentSyncBadge.connection(online: false, pending: 2),
            const PaymentSyncBadge.connection(online: true),
            const PaymentSyncBadge.connection(online: true, syncing: true),
            PaymentSyncBadge.connection(
              key: const Key('status'),
              online: true,
              pending: 3,
              label: '3',
              onPressed: () => opened++,
            ),
          ],
        ),
      ),
    );
    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('Offline · 2 pending'), findsOneWidget);
    expect(find.text('Online · synced'), findsOneWidget);
    expect(find.text('Syncing'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_outlined), findsNWidgets(2));
    expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);
    // A badge without onPressed is not a button.
    expect(
      tester.getSemantics(find.bySemanticsLabel('Offline')),
      isSemantics(label: 'Offline', isButton: false),
    );
    // The short label shows; the full status is spoken on the button.
    final status = find.byKey(const Key('status'));
    expect(
      tester.getSemantics(status),
      isSemantics(
        label: 'Sync status: Online · 3 pending',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(tester.getSize(status).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(status).width, greaterThanOrEqualTo(48));
    await tester.tap(status);
    expect(opened, 1);
    semantics.dispose();
  });

  testWidgets('amount cells take the host key for each option', (tester) async {
    PaymentAmountOption? picked;
    const options = [
      PaymentAmountOption(Money.idr(50000), label: 'Exact'),
      PaymentAmountOption(Money.idr(50000)),
      PaymentAmountOption(Money.idr(100000)),
    ];
    await tester.pumpWidget(
      app(
        PaymentAmountChoice(
          options: options,
          selected: null,
          onSelected: (o) => picked = o,
          cellKey: (o) => ValueKey('${o.amount.minorUnits}-${o.label}'),
        ),
      ),
    );
    // Equal amounts stay two cells, each with its own key.
    await tester.tap(find.byKey(const ValueKey('50000-null')));
    expect(picked, options[1]);
    await tester.tap(find.byKey(const ValueKey('50000-Exact')));
    expect(picked, options[0]);
  });
}
