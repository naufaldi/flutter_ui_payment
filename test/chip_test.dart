import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rakit_ui/rakit_ui.dart';
import 'first_line_test.dart' show host;

void main() {
  testWidgets('large text chips wrap at phone width', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: PaymentChipList(
            children: [
              PaymentChip(
                label: 'Method',
                values: const ['Transfer', 'QRIS', 'Card'],
                onDropdown: () {},
              ),
              PaymentChip(label: 'Date', value: '1–31 Oct', onClose: () {}),
            ],
          ),
        ),
        2,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('remove target is separate and at least 48 dp', (tester) async {
    var removed = 0, opened = 0;
    await tester.pumpWidget(
      host(
        PaymentChip(
          label: 'Date',
          value: '1–31 Oct',
          onClose: () => removed++,
          onDropdown: () => opened++,
        ),
        1,
      ),
    );
    expect(find.bySemanticsLabel('Date: 1–31 Oct'), findsOneWidget);
    final close = find.byType(PaymentIconButton);
    expect(tester.getSize(close).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(close).height, greaterThanOrEqualTo(48));
    await tester.tap(find.byTooltip('Remove Date'));
    await tester.pump();
    expect(removed, 1);
    expect(opened, 0);
  });
  testWidgets('promo uses removable chip and applied announcement', (
    tester,
  ) async {
    var removed = false;
    await tester.pumpWidget(
      host(
        PromoCodeInput(
          status: PromoCodeStatus.applied,
          appliedCode: 'HEMAT10',
          onRemove: () => removed = true,
          onApply: (_) async {},
        ),
        1,
      ),
    );
    expect(find.text('HEMAT10'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.liveRegion == true &&
            w.properties.label == 'HEMAT10 applied',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Remove Promo code'));
    expect(removed, isTrue);
  });
  testWidgets('a long chip at 2x wraps inside a rounded box', (tester) async {
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(
        Padding(
          padding: const EdgeInsets.all(16),
          child: PaymentChip(
            label: 'Method',
            value: 'Transfer from a bank account',
            onClose: () {},
          ),
        ),
        2,
      ),
    );
    expect(tester.takeException(), isNull);
    final close = find.byType(PaymentIconButton);
    expect(tester.getSize(close).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(close).height, greaterThanOrEqualTo(48));
    final shapes = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(PaymentChip),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((b) => b.decoration)
        .whereType<ShapeDecoration>()
        .map((d) => d.shape);
    expect(shapes.whereType<StadiumBorder>(), isEmpty);
    expect(shapes.whereType<RoundedRectangleBorder>(), isNotEmpty);
  });

  group('PaymentCategoryChips', () {
    const categories = [
      PaymentCategory('All', count: 24),
      PaymentCategory('Coffee', count: 12),
      PaymentCategory('Pastry', count: 1),
    ];

    testWidgets('one chip is checked; taps and keys report the index', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final picked = <int>[];
      await tester.pumpWidget(
        host(
          PaymentCategoryChips(
            categories: categories,
            selectedIndex: 1,
            onSelected: picked.add,
          ),
          1,
        ),
      );
      expect(
        tester.getSemantics(find.text('Coffee')),
        isSemantics(
          label: 'Coffee, 12 items',
          isButton: true,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
          isEnabled: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('Pastry')),
        isSemantics(
          label: 'Pastry, 1 item',
          isButton: true,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
          hasTapAction: true,
          isEnabled: true,
        ),
      );
      await tester.tap(find.text('Pastry'));
      expect(picked, [2]);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(picked, [2, 1]);
      semantics.dispose();
    });

    testWidgets('chipKey keys each chip so a test taps it by key', (
      tester,
    ) async {
      final picked = <int>[];
      await tester.pumpWidget(
        host(
          PaymentCategoryChips(
            categories: categories,
            selectedIndex: 0,
            onSelected: picked.add,
            chipKey: (i, c) => ValueKey('$i-${c.label}'),
          ),
          1,
        ),
      );
      await tester.tap(find.byKey(const ValueKey('2-Pastry')));
      await tester.tap(find.byKey(const ValueKey('1-Coffee')));
      expect(picked, [2, 1]);
    });

    testWidgets('a one-letter chip with no count is still 48 dp wide', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 170,
            child: PaymentCategoryChips(
              categories: const [PaymentCategory('A')],
              selectedIndex: 0,
              onSelected: (_) {},
            ),
          ),
          1,
        ),
      );
      final chip = find.ancestor(
        of: find.text('A'),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(chip).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(chip).height, greaterThanOrEqualTo(48));
    });

    testWidgets('wraps at 320 dp and 200% text with 48 dp chips', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: PaymentCategoryChips(
              categories: const [
                ...categories,
                PaymentCategory('Non-coffee drinks', count: 108),
              ],
              selectedIndex: 0,
              onSelected: (_) {},
            ),
          ),
          2,
        ),
      );
      expect(tester.takeException(), isNull);
      for (final label in ['All', 'Non-coffee drinks']) {
        final chip = find.ancestor(
          of: find.text(label),
          matching: find.byType(InkWell),
        );
        expect(tester.getSize(chip).height, greaterThanOrEqualTo(48));
        expect(tester.getRect(chip).right, lessThanOrEqualTo(320));
      }
    });
  });
}
