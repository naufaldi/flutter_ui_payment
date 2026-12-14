import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controls/actions.dart';
import '../foundation/field_trigger.dart';
import '../foundation/payment_icons.dart';
import '../foundation/payment_localizations.dart';
import '../foundation/payment_theme.dart';
import '../foundation/payment_tokens.dart';
import '../foundation/payment_type.dart';
import '../foundation/focus_ring.dart';
import '../foundation/payment_motion.dart';
import '../foundation/token_resolvers.dart';

/// Compact value or filter; callbacks select removable, edit or suggested kind.
class PaymentChip extends StatelessWidget {
  const PaymentChip({
    super.key,
    required this.label,
    this.value,
    this.values,
    this.onClose,
    this.onDropdown,
    this.onAddSuggestion,
  }) : assert(value == null || values == null),
       assert(
         onAddSuggestion == null ||
             (value == null &&
                 values == null &&
                 onClose == null &&
                 onDropdown == null),
       );

  /// Visible name identifying this value or control.
  final String label;

  /// Current value of this applied filter.
  final String? value;

  /// Multiple values summarized by this applied filter.
  final List<String>? values;

  /// Removes this applied value through the host.
  final VoidCallback? onClose;

  /// Opens host choices for this filter.
  final VoidCallback? onDropdown;

  /// Accepts this suggested filter through the host.
  final VoidCallback? onAddSuggestion;
  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _chip(context, box.maxWidth));

  // Width of the chip's content on one line: padding, icons, gaps, both
  // texts and the close target.
  double _oneLineWidth(BuildContext context, String? shown) {
    final t = PaymentTheme.of(context);
    final style = PaymentType.of(context).caption;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double measure(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textScaler: scaler,
        textDirection: direction,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final icon = PaymentIconSize.small.resolve(context);
    final gap = t.space(PaymentSpace.inline);
    final parts = <double>[
      if (onAddSuggestion != null) icon,
      measure(label),
      if (shown != null) measure(shown),
      if (onDropdown != null) icon,
    ];
    return t.space(PaymentSpace.group) +
        parts.reduce((a, b) => a + b) +
        gap * (parts.length - 1) +
        (onClose == null ? t.space(PaymentSpace.group) : 48);
  }

  Widget _chip(BuildContext context, double maxWidth) {
    final t = PaymentTheme.of(context);
    final style = PaymentType.of(context).caption;
    final shown = value ?? (values == null ? null : joinLabels(values!));
    final action = onDropdown ?? onAddSuggestion;
    // A chip that wraps becomes a rounded rectangle, so text never runs
    // into the pill's curved ends (#48).
    final wraps = _oneLineWidth(context, shown) > maxWidth;
    final radius = wraps
        ? t.controlBorderRadius
        : const BorderRadius.all(Radius.circular(999));
    final shape = wraps
        ? RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: t.border),
          )
        : StadiumBorder(side: BorderSide(color: t.border));
    // Content centres in the 48 dp box; a wrapped chip keeps 12 above and
    // below so its lines clear the drawn border.
    Widget body = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            t.space(PaymentSpace.group),
            t.space(PaymentSpace.block),
            onClose == null ? t.space(PaymentSpace.group) : 0,
            t.space(PaymentSpace.block),
          ),
          child: Wrap(
            spacing: t.space(PaymentSpace.inline),
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (onAddSuggestion != null)
                const PaymentIcon(
                  Icons.add,
                  size: PaymentIconSize.small,
                  color: PaymentTextColor.secondary,
                ),
              Text(label, style: style),
              if (shown != null)
                Text(shown, style: style.copyWith(color: t.textPrimary)),
              if (onDropdown != null)
                const PaymentIcon(
                  Icons.expand_more,
                  size: PaymentIconSize.small,
                  color: PaymentTextColor.secondary,
                ),
            ],
          ),
        ),
      ),
    );
    body = Semantics(
      button: action != null,
      label: shown == null ? label : '$label: $shown',
      child: ExcludeSemantics(child: body),
    );
    if (action != null) {
      body = PaymentFocusRing(
        radius: radius,
        child: InkWell(
          onTap: action,
          customBorder: wraps
              ? RoundedRectangleBorder(borderRadius: radius)
              : const StadiumBorder(),
          splashFactory: NoSplash.splashFactory,
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: body,
        ),
      );
    }
    return PaymentPressScale(
      enabled: action != null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: t.space(PaymentSpace.related),
                ),
                child: onAddSuggestion != null
                    ? CustomPaint(
                        painter: _DashedStadiumPainter(
                          t.border,
                          wraps ? t.controlBorderRadius.topLeft.x : null,
                        ),
                      )
                    : DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: shape,
                          color: t.surface,
                        ),
                      ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(fit: FlexFit.loose, child: body),
                if (onClose != null)
                  PaymentIconButton(
                    icon: PaymentIcons.close,
                    tooltip: PaymentLocalizations.of(context).removeItem(label),
                    onPressed: onClose,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedStadiumPainter extends CustomPainter {
  _DashedStadiumPainter(this.color, this.radius);

  /// Stroke color resolved from the theme.
  final Color color;

  /// Corner radius; null draws a pill.
  final double? radius;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius ?? size.height / 2),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (var x = 0.0; x < metric.length; x += 7) {
        canvas.drawPath(
          metric.extractPath(x, (x + 4).clamp(0, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DashedStadiumPainter old) =>
      old.color != color || old.radius != radius;
}

/// Related chips with arrow-key focus traversal.
class PaymentChipList extends StatelessWidget {
  const PaymentChipList({
    super.key,
    required this.children,
    this.reverse = false,
  });

  /// Chips in host reading order.
  final List<PaymentChip> children;

  /// Places the chip row in reverse reading order.
  final bool reverse;
  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    child: Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowRight): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowLeft): PreviousFocusIntent(),
      },
      child: Wrap(
        spacing: PaymentTheme.of(context).space(PaymentSpace.related),
        textDirection: reverse
            ? (Directionality.of(context) == TextDirection.ltr
                  ? TextDirection.rtl
                  : TextDirection.ltr)
            : null,
        children: children,
      ),
    ),
  );
}

/// One category in [PaymentCategoryChips].
@immutable
class PaymentCategory {
  const PaymentCategory(this.label, {this.count})
    : assert(count == null || count >= 0);

  /// Visible and spoken name, such as "Coffee".
  final String label;

  /// How many items the category holds, shown in a badge and spoken after
  /// the label. Null shows no badge.
  final int? count;
}

/// Pick one category to filter a list, such as the menu at a register: each
/// chip shows a label and an optional count, and exactly one is highlighted.
///
/// [PaymentChip] is for applied filters and [PaymentTabs] switch views; this
/// is a single choice that narrows one list. Chips wrap in the given order
/// and keep a 48 dp target. Arrow keys move focus between them; Enter or
/// Space selects. Screen readers hear one mutually exclusive group with the
/// label, the count and whether the chip is checked. For one scrolling
/// line, put it in a horizontal `SingleChildScrollView`.
class PaymentCategoryChips extends StatelessWidget {
  const PaymentCategoryChips({
    super.key,
    required this.categories,
    required this.selectedIndex,
    required this.onSelected,
    this.chipKey,
  });

  /// Categories in reading order; at least one.
  final List<PaymentCategory> categories;

  /// Host-owned index of the highlighted category.
  final int selectedIndex;

  /// Reports the chosen index. Null disables the chips.
  final ValueChanged<int>? onSelected;

  /// Key for each chip, such as `(i, c) => ValueKey('category-${c.label}')`,
  /// so a test can tap one category with `find.byKey` instead of its label
  /// or spoken count. Return distinct keys. Null leaves the chips unkeyed.
  final Key Function(int index, PaymentCategory category)? chipKey;

  @override
  Widget build(BuildContext context) {
    assert(categories.isNotEmpty, 'PaymentCategoryChips needs a category');
    assert(
      selectedIndex >= 0 && selectedIndex < categories.length,
      'selectedIndex must point at a category',
    );
    final theme = PaymentTheme.of(context);
    return FocusTraversalGroup(
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowRight): NextFocusIntent(),
          SingleActivator(LogicalKeyboardKey.arrowLeft): PreviousFocusIntent(),
        },
        child: Wrap(
          spacing: theme.space(PaymentSpace.related),
          runSpacing: theme.space(PaymentSpace.related),
          children: [
            for (final (index, category) in categories.indexed)
              _CategoryChip(
                key: chipKey?.call(index, category),
                category: category,
                selected: index == selectedIndex,
                onTap: onSelected == null ? null : () => onSelected!(index),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final PaymentCategory category;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final type = PaymentType.of(context);
    final l10n = PaymentLocalizations.of(context);
    final motion = PaymentMotion.of(context);
    final enabled = onTap != null;
    final radius = theme.controlBorderRadius;
    final count = category.count;
    final keyboard =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final ink = !enabled
        ? (selected ? theme.textSecondary : theme.disabled)
        : selected
        ? theme.onAccent
        : theme.textPrimary;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      enabled: enabled,
      label: count == null
          ? category.label
          : '${category.label}, ${l10n.categoryCount(count)}',
      onTap: onTap,
      excludeSemantics: true,
      child: PaymentPressScale(
        enabled: enabled,
        child: PaymentFocusRing(
          radius: radius,
          child: AnimatedContainer(
            duration: keyboard ? Duration.zero : motion.quick,
            curve: PaymentMotion.easeOut,
            decoration: BoxDecoration(
              color: !selected
                  ? theme.surface
                  : enabled
                  ? theme.accent
                  : theme.surfaceMuted,
              borderRadius: radius,
              border: Border.all(
                color: selected && enabled ? theme.accent : theme.cardBorder,
              ),
            ),
            // A locked choice still shows which category was picked.
            foregroundDecoration: selected && !enabled
                ? BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(color: theme.textSecondary, width: 2),
                  )
                : null,
            child: Material(
              type: MaterialType.transparency,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                focusColor: Colors.transparent,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  // Content centres in the 48 dp box.
                  child: Align(
                    widthFactor: 1,
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        theme.space(PaymentSpace.block),
                        theme.space(PaymentSpace.related),
                        count == null
                            ? theme.space(PaymentSpace.block)
                            : theme.space(PaymentSpace.related),
                        theme.space(PaymentSpace.related),
                      ),
                      child: Wrap(
                        spacing: theme.space(PaymentSpace.related),
                        runSpacing: theme.space(PaymentSpace.inline),
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            category.label,
                            style: type.label.copyWith(
                              color: ink,
                              fontWeight: selected ? FontWeight.w600 : null,
                            ),
                          ),
                          if (count != null)
                            Container(
                              constraints: const BoxConstraints(minWidth: 24),
                              padding: EdgeInsets.symmetric(
                                horizontal:
                                    theme.space(PaymentSpace.inline) + 2,
                              ),
                              decoration: BoxDecoration(
                                color: selected && enabled
                                    ? theme.surface
                                    : theme.surfaceMuted,
                                borderRadius: theme.tagBorderRadius,
                              ),
                              child: Text(
                                '$count',
                                textAlign: TextAlign.center,
                                style: type
                                    .tabular(type.caption)
                                    .copyWith(
                                      color: selected && enabled
                                          ? theme.textPrimary
                                          : theme.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
