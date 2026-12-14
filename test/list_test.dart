import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rakit_ui/rakit_ui.dart';
import 'package:rakit_ui/src/foundation/tap_target.dart';
import 'first_line_test.dart' show host;

void main() {
  testWidgets('record body, trailing and footer are independent controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    final actions = <String>[];
    await tester.pumpWidget(
      host(
        Padding(
          padding: const EdgeInsets.all(16),
          child: PaymentRecordCard(
            title: const Text('Settlement statement'),
            metadata: const Text('November 2026'),
            leading: Semantics(
              label: 'Document thumbnail',
              child: const SizedBox(width: 240, height: 96),
            ),
            onOpen: () => actions.add('open'),
            trailing: PaymentIconButton(
              icon: Icons.delete_outline,
              tooltip: 'Remove statement',
              onPressed: () => actions.add('remove'),
            ),
            footer: PaymentLink(
              label: 'Download statement',
              onPressed: () => actions.add('download'),
            ),
          ),
        ),
        2,
      ),
    );
    final body = tester.getSemantics(
      find.bySemanticsLabel(
        RegExp('Settlement statement.*November 2026', dotAll: true),
      ),
    );
    final remove = find.semantics
        .byPredicate(
          (node) => node.getSemanticsData().tooltip == 'Remove statement',
        )
        .evaluate()
        .single;
    final download = tester.getSemantics(
      find.bySemanticsLabel('Download statement'),
    );
    expect({body.id, remove.id, download.id}, hasLength(3));
    expect(body.flagsCollection.isButton, isTrue);
    expect(body.rect.height, greaterThanOrEqualTo(48));
    expect(remove.flagsCollection.isButton, isTrue);
    expect(find.bySemanticsLabel('Document thumbnail'), findsNothing);
    expect(
      tester.getSize(find.text('Settlement statement')).width,
      greaterThan(0),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(actions, ['open']);
    await tester.tap(find.byType(PaymentIconButton));
    await tester.tap(find.text('Download statement'));
    await tester.tap(find.text('Settlement statement'));
    expect(actions, ['open', 'remove', 'download', 'open']);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a whole-card record opens from its amount, badge and gaps', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    var opened = 0;
    Widget card({required bool whole, String? openLabel}) => host(
      Padding(
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.topCenter,
          child: PaymentRecordCard(
            title: const Text('CS-0001'),
            metadata: const Text('Cash'),
            trailing: const AmountText(
              Money.idr(48000),
              variant: AmountTextVariant.total,
            ),
            footer: const PaymentBadge(
              tone: StatusTone.warning,
              label: 'Saved on device',
            ),
            openWholeCard: whole,
            openLabel: openLabel,
            onOpen: () => opened++,
          ),
        ),
      ),
      2,
    );

    // At 200% text the amount stacks below the body, leaving a band between.
    await tester.pumpWidget(card(whole: false));
    final title = tester.getRect(find.text('CS-0001'));
    final amount = tester.getRect(find.byType(AmountText));
    expect(amount.top, greaterThan(title.bottom));
    final band = Offset(amount.center.dx, amount.top - 4);
    await tester.tap(find.byType(AmountText), warnIfMissed: false);
    await tester.tap(find.byType(PaymentBadge), warnIfMissed: false);
    await tester.tapAt(band);
    expect(opened, 0);

    await tester.pumpWidget(card(whole: true));
    await tester.tap(find.byType(AmountText));
    await tester.tap(find.byType(PaymentBadge));
    await tester.tapAt(band);
    await tester.tap(find.text('CS-0001'));
    expect(opened, 4);

    // One focus stop and one button that speaks the amount and status.
    final button = find.semantics.byPredicate(
      (node) => node.getSemanticsData().flagsCollection.isButton,
    );
    final node = button.evaluate().single.getSemanticsData();
    expect(node.label, contains('CS-0001'));
    expect(node.label, contains('Saved on device'));
    expect(node.label, contains('48'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus?.rect,
      tester.getRect(find.byType(PaymentRecordCard)),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, 5);

    await tester.pumpWidget(card(whole: true, openLabel: 'Open sale CS-0001'));
    expect(
      button.evaluate().single.getSemanticsData().label,
      'Open sale CS-0001',
    );

    // The flag keeps the 48 dp target and the card's height.
    Widget compact({required bool whole}) => host(
      ListView(
        children: [
          PaymentRecordCard(
            title: const Text('CS-0002'),
            style: const PaymentRecordCardStyle(inset: 0),
            openWholeCard: whole,
            onOpen: () {},
          ),
        ],
      ),
      1,
    );
    await tester.pumpWidget(compact(whole: false));
    final bodyOnly = tester.getSize(find.byType(PaymentRecordCard)).height;
    await tester.pumpWidget(compact(whole: true));
    final wholeHeight = tester.getSize(find.byType(PaymentRecordCard)).height;
    expect(wholeHeight, bodyOnly);
    expect(wholeHeight, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a hugging trailing control gives unused width to the body', (
    tester,
  ) async {
    final actions = <String>[];
    Widget card({required bool hug}) => host(
      SizedBox(
        width: 320,
        child: PaymentRecordCard(
          title: const Text('Settlement statement.pdf'),
          hugTrailing: hug,
          onOpen: () => actions.add('open'),
          trailing: PaymentIconButton(
            icon: Icons.delete_outline,
            tooltip: 'Remove record',
            onPressed: () => actions.add('remove'),
          ),
        ),
      ),
      1,
    );
    final body = find.ancestor(
      of: find.text('Settlement statement.pdf'),
      matching: find.byType(InkWell),
    );
    final button = find.byType(IconButton);
    await tester.pumpWidget(card(hug: false));
    final defaultWidth = tester.getSize(body).width;
    await tester.pumpWidget(card(hug: true));
    expect(tester.getSize(body).width, greaterThan(defaultWidth));
    final target = tester.getRect(button);
    expect(target.width, greaterThanOrEqualTo(48));
    expect(target.height, greaterThanOrEqualTo(48));
    await tester.tapAt(target.centerLeft + const Offset(1, 0));
    await tester.tap(body);
    expect(actions, ['remove', 'open']);
  });

  testWidgets('a narrow record keeps a separate 48 dp trailing tap target', (
    tester,
  ) async {
    final actions = <String>[];
    for (final width in [168.0, 48.0]) {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: width,
            child: PaymentRecordCard(
              title: const Text('PDF'),
              hugTrailing: true,
              style: const PaymentRecordCardStyle(inset: 20),
              onOpen: () => actions.add('open'),
              trailing: PaymentIconButton(
                icon: Icons.delete_outline,
                tooltip: 'Remove record',
                onPressed: () => actions.add('remove'),
              ),
            ),
          ),
          1,
        ),
      );
      final button = find.byType(IconButton);
      final target = tester.getRect(button);
      expect(
        target.width,
        greaterThanOrEqualTo(48),
        reason: 'card width $width',
      );
      expect(target.height, greaterThanOrEqualTo(48));
      await tester.tapAt(target.centerLeft + const Offset(1, 0));
    }
    expect(actions, ['remove', 'remove']);
  });

  testWidgets('record body-only and footer widths keep their baselines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Widget card(double width, {required bool footer}) => host(
      Center(
        child: SizedBox(
          width: width,
          child: PaymentRecordCard(
            title: const Text('PDF'),
            onOpen: () {},
            footer: footer ? PaymentLink(label: 'Go', onPressed: () {}) : null,
          ),
        ),
      ),
      1,
    );
    final widths = <double>[];
    await tester.pumpWidget(card(320, footer: true));
    widths
      ..add(tester.getSemantics(find.bySemanticsLabel('PDF')).rect.width)
      ..add(tester.getSemantics(find.bySemanticsLabel('Go')).rect.width);
    await tester.pumpWidget(card(48, footer: false));
    widths.add(tester.getSemantics(find.bySemanticsLabel('PDF')).rect.width);
    await tester.pumpWidget(card(48, footer: true));
    widths.add(tester.getSemantics(find.bySemanticsLabel('Go')).rect.width);
    expect(widths, [
      closeTo(296, 0.01),
      closeTo(296, 0.01),
      closeTo(48, 0.01),
      closeTo(48, 0.01),
    ]);
    semantics.dispose();
  });

  testWidgets('a narrow record accepts edge and keyboard activation', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final actions = <String>[];
    await tester.pumpWidget(
      host(
        Center(
          child: SizedBox(
            width: 48,
            child: PaymentRecordCard(
              title: const Text('PDF'),
              onOpen: () => actions.add('open'),
              footer: PaymentLink(
                label: 'Go',
                onPressed: () => actions.add('footer'),
              ),
            ),
          ),
        ),
        1,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(actions, ['open']);

    final card = tester.getRect(find.byType(PaymentRecordCard));
    final body = tester.getRect(
      find.ancestor(of: find.text('PDF'), matching: find.byType(InkWell)),
    );
    final footer = tester.getRect(find.byType(MinTapTarget));
    await tester.tapAt(Offset(card.left + 1, body.center.dy));
    await tester.tapAt(Offset(card.right - 1, footer.center.dy));
    expect(actions, [
      'open',
      'open',
      'footer',
    ], reason: 'card=$card body=$body footer=$footer');
    semantics.dispose();
  });

  testWidgets('resizing a record does not unlock a busy trailing action', (
    tester,
  ) async {
    final write = Completer<void>();
    var calls = 0;
    Widget card(double width) => host(
      SizedBox(
        width: width,
        child: PaymentRecordCard(
          title: const Text('PDF'),
          hugTrailing: true,
          trailing: PaymentButton(
            label: 'Save',
            onPressed: () {
              calls++;
              return write.future;
            },
          ),
        ),
      ),
      1,
    );

    await tester.pumpWidget(card(240));
    final action = find.byType(PaymentButton);
    await tester.tap(action);
    await tester.pump();
    expect(calls, 1);
    await tester.pumpWidget(card(168));
    await tester.tap(action);
    expect(calls, 1);
    write.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('restyling a record does not unlock a busy Save', (tester) async {
    final write = Completer<void>();
    var calls = 0;
    late double defaultInset;
    Widget card(PaymentRecordCardStyle style) => host(
      Builder(
        builder: (context) {
          defaultInset = PaymentTheme.of(context).space(PaymentSpace.block);
          return SizedBox(
            width: 320,
            child: PaymentRecordCard(
              key: const ValueKey('record'),
              title: const Text('Statement'),
              style: style,
              trailing: PaymentButton(
                label: 'Save',
                onPressed: () {
                  calls++;
                  return write.future;
                },
              ),
            ),
          );
        },
      ),
      1,
    );

    await tester.pumpWidget(card(const PaymentRecordCardStyle()));
    final save = find.byType(PaymentButton);
    await tester.tap(save);
    await tester.pump();
    await tester.tap(save);
    expect(calls, 1);

    await tester.pumpWidget(card(PaymentRecordCardStyle(inset: defaultInset)));
    await tester.tap(save);
    expect(calls, 1);
    write.complete();
    await tester.pumpAndSettle();
    await tester.tap(save);
    expect(calls, 2);
    await tester.pumpAndSettle();
  });

  for (final (change, changeInset, sameKey) in [
    ('setting the inset', true, false),
    ('adding a trailing action', false, false),
    ('adding a trailing action with the same local key', false, true),
  ]) {
    testWidgets('$change does not unlock a busy footer Save', (tester) async {
      final actionKey = sameKey ? const ValueKey('action') : null;
      final write = Completer<void>();
      var calls = 0;
      Widget card({required bool changed}) => host(
        Builder(
          builder: (context) => SizedBox(
            width: 320,
            child: PaymentRecordCard(
              key: const ValueKey('record'),
              title: const Text('Statement'),
              style: PaymentRecordCardStyle(
                inset: changed && changeInset
                    ? PaymentTheme.of(context).space(PaymentSpace.block)
                    : null,
              ),
              trailing: changed && !changeInset
                  ? PaymentIconButton(
                      key: actionKey,
                      icon: Icons.delete_outline,
                      tooltip: 'Remove statement',
                      onPressed: () {},
                    )
                  : null,
              footer: PaymentButton(
                key: actionKey,
                label: 'Save',
                onPressed: () {
                  calls++;
                  return write.future;
                },
              ),
            ),
          ),
        ),
        1,
      );

      await tester.pumpWidget(card(changed: false));
      final save = find.byType(PaymentButton);
      await tester.tap(save);
      await tester.pump();
      await tester.tap(save);
      expect(calls, 1);

      await tester.pumpWidget(card(changed: true));
      expect(tester.takeException(), isNull);
      await tester.tap(save);
      expect(calls, 1);
      write.complete();
      await tester.pumpAndSettle();
      await tester.tap(save);
      expect(calls, 2);
      await tester.pumpAndSettle();
    });
  }

  testWidgets('a default footer-only record fits an intrinsic-width parent', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      host(
        Center(
          child: IntrinsicWidth(
            child: PaymentRecordCard(
              title: const Text('Statement'),
              footer: PaymentButton(label: 'Save', onPressed: () => calls++),
            ),
          ),
        ),
        1,
      ),
    );
    final card = find.byType(PaymentRecordCard);
    expect(
      tester.getSize(card).width,
      lessThan(tester.getSize(find.byType(Scaffold)).width),
    );
    await tester.tap(find.text('Save'));
    expect(calls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an intrinsic record keeps its square footer Save tappable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 240);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var calls = 0;
    await tester.pumpWidget(
      host(
        Center(
          child: IntrinsicWidth(
            child: PaymentRecordCard(
              title: const Text('Title'),
              footer: AspectRatio(
                aspectRatio: 1,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: PaymentButton(label: 'Save', onPressed: () => calls++),
                ),
              ),
            ),
          ),
        ),
        1,
      ),
    );
    final card = tester.getRect(find.byType(PaymentRecordCard));
    final save = find.byType(PaymentButton);
    final target = tester.getRect(save);
    expect(target.top, greaterThanOrEqualTo(card.top));
    expect(target.bottom, lessThanOrEqualTo(card.bottom));
    expect(target.height, greaterThanOrEqualTo(48));
    await tester.tap(save);
    expect(calls, 1);
  });

  testWidgets('a large inset leaves room for the title and action at 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var calls = 0;
    await tester.pumpWidget(
      host(
        PaymentRecordCard(
          title: const Text('Statement'),
          leading: const SizedBox.square(dimension: 40),
          style: const PaymentRecordCardStyle(inset: 132),
          trailing: PaymentIconButton(
            icon: Icons.delete_outline,
            tooltip: 'Remove statement',
            onPressed: () => calls++,
          ),
        ),
        2,
      ),
    );

    expect(
      tester.getSize(find.text('Statement')).width,
      greaterThanOrEqualTo(96),
    );
    final target = tester.getRect(find.byType(IconButton));
    expect(target.size.shortestSide, greaterThanOrEqualTo(48));
    await tester.tapAt(target.centerLeft + const Offset(1, 0));
    expect(calls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'list dispatches ids, overrides handlers, and leaves values read-only',
    (tester) async {
      final ids = <String>[];
      var calls = 0;
      await tester.pumpWidget(
        host(
          PaymentList(
            onAction: ids.add,
            children: [
              const PaymentListItem(id: 'history', title: 'History'),
              PaymentListItem(
                id: 'pin',
                title: 'PIN',
                onPressed: () => calls++,
              ),
              const PaymentListItem(title: 'Balance', value: Text('Rp250.000')),
              const PaymentListItem(
                title: 'Disabled',
                disabledReason: 'Managed by your bank',
              ),
            ],
          ),
          1,
        ),
      );
      await tester.tap(find.text('History'));
      await tester.tap(find.text('PIN'));
      await tester.tap(find.text('Balance'));
      expect(ids, ['history']);
      expect(calls, 1);
      final semantics = tester.ensureSemantics();
      expect(
        tester
            .getSemantics(find.byType(PaymentListItem).at(2))
            .flagsCollection
            .isButton,
        isFalse,
      );
      final disabled = tester.getSemantics(find.byType(PaymentListItem).at(3));
      expect(disabled.flagsCollection.isButton, isTrue);
      expect(disabled.flagsCollection.isEnabled, Tristate.isFalse);
      expect(disabled.label, contains('Managed by your bank'));
      semantics.dispose();
    },
  );
  testWidgets('RTL uses one directional forward glyph', (tester) async {
    await tester.pumpWidget(
      host(
        Directionality(
          textDirection: TextDirection.rtl,
          child: PaymentListItem(title: 'History', onPressed: () {}),
        ),
        1,
      ),
    );
    expect(find.byIcon(PaymentIcons.forward), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left), findsNothing);
  });
  testWidgets('large targets and keyboard activation', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      host(
        PaymentListItem(
          title: 'Bank',
          size: PaymentListItemSize.large,
          onPressed: () => calls++,
        ),
        1,
      ),
    );
    expect(
      tester.getSize(find.byType(PaymentListItem)).height,
      greaterThanOrEqualTo(64),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(calls, 1);
  });
  testWidgets('value and trailing cannot be combined', (tester) async {
    await tester.pumpWidget(
      host(
        const PaymentListItem(
          title: 'Balance',
          value: Text('5'),
          trailing: Text('Change'),
        ),
        1,
      ),
    );
    expect(tester.takeException(), isAssertionError);
  });
  testWidgets('large text keeps the amount at label size under the title', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(
        const PaymentList(
          children: [
            PaymentListItem(
              title: 'Groceries at the corner shop',
              secondaryTitle: 'Paid 2 days ago',
              value: AmountText(Money(250000, 'IDR')),
            ),
          ],
        ),
        2,
      ),
    );
    final title = tester.getRect(find.text('Groceries at the corner shop'));
    final amount = tester.getRect(find.byType(AmountText));
    expect(tester.takeException(), isNull);
    expect(amount.height, greaterThanOrEqualTo(40));
    expect(amount.top, greaterThanOrEqualTo(title.bottom));
  });
  testWidgets('a 48 dp trailing control keeps its size beside a title', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        PaymentListItem(
          title: 'Card ending 4242',
          trailing: PaymentButton(
            label: 'Change',
            variant: PaymentButtonVariant.quiet,
            size: PaymentSize.small,
            width: PaymentWidth.hug,
            onPressed: () {},
          ),
        ),
        1,
      ),
    );
    final button = tester.getRect(find.byType(PaymentButton));
    final title = tester.getRect(find.text('Card ending 4242'));
    expect(button.height, greaterThanOrEqualTo(48));
    expect(button.center.dy, moreOrLessEquals(title.center.dy, epsilon: 0.5));
  });
}
