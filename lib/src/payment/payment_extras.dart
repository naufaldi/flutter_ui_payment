import '../forms/chip.dart';
import '../foundation/payment_icons.dart';
import '../foundation/payment_tokens.dart';
import '../controls/text_field.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../foundation/button_copy.dart';
import '../foundation/money.dart';
import '../foundation/payment_localizations.dart';
import '../foundation/payment_motion.dart';
import '../foundation/payment_theme.dart';
import '../foundation/payment_type.dart';
import '../foundation/primitives.dart';
import '../foundation/view_frame.dart';

/// Pinned bottom bar with the total and the step's main action, so both
/// stay reachable however long the page is.
///
/// Place it in `Scaffold.bottomNavigationBar`. While [updating] the total
/// says so and the host should pass a disabled action.
class PaymentActionBar extends StatelessWidget {
  const PaymentActionBar({
    super.key,
    required this.action,
    this.total,
    this.totalLabel,
    this.updating = false,
    this.maxContentWidth = 640,
    this.totalStyle,
  });

  /// Main action; pass width: PaymentWidth.hug on PaymentButton. With no
  /// [total] the action fills the bar on phones and at large text, so pass
  /// a full-width button. From 600 dp of available footer width (632 dp of
  /// bar without side insets, with the default gutters) it hugs at the end
  /// edge of the [maxContentWidth] column, like other pinned footers (D59,
  /// D62). Side safe-area insets add to the 16 dp gutters, so the bar's
  /// content edges match a body in a `SafeArea` with the same gutters.
  final Widget action;
  final Money? total;
  final String? totalLabel;
  final bool updating;

  /// Widest column for the bar's content, centred like the page's: the
  /// 640 dp D53 column by default. Pass the cap of the content above the
  /// bar, e.g. 1040 when it shows two columns, so the action's end edge
  /// lines up with the content's (#84).
  final double maxContentWidth;

  /// Merged over the 20/28 total amount, as [AmountText.style]: for example
  /// a larger total on a tablet. It still follows text scaling only up to
  /// 1.6×.
  final TextStyle? totalStyle;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final l10n = PaymentLocalizations.of(context);
    final large = PaymentType.isLarge(context);
    final Widget? totalBlock = total == null
        ? null
        : _ActionBarTotal(
            total: total!,
            label: totalLabel ?? l10n.totalLabel,
            updating: updating,
            style: totalStyle,
          );
    // The bar sits beside the host's body, not inside it, so it still sees
    // the side safe-area insets. Its gutter goes on top of them, as a body
    // in a `SafeArea` adds its gutter inside them, so in phone landscape
    // both content edges line up (#88). The bottom keeps the larger of the
    // inset and `block`.
    final side = MediaQuery.paddingOf(context);
    return Material(
      color: theme.surface,
      // At 600 dp and wider the bar's content keeps the page's column
      // while the hairline spans the window (D53).
      child: PinnedFooter(
        maxContentWidth: maxContentWidth,
        padding: EdgeInsets.fromLTRB(
          theme.space(PaymentSpace.group) + side.left,
          theme.space(PaymentSpace.block),
          theme.space(PaymentSpace.group) + side.right,
          theme.space(PaymentSpace.block),
        ),
        // An action alone follows ViewFooter's rule: full width below 600 dp
        // of footer width (inside the padding) and at large text, hugging at
        // the end edge wider (#79). With a
        // total: side by side at normal text sizes; stacked when text is
        // large so the amount never shrinks to fit beside the button.
        child: totalBlock == null
            ? LayoutBuilder(
                builder: (context, k) => footerStacks(context, k.maxWidth)
                    ? action
                    : Align(
                        alignment: AlignmentDirectional.centerEnd,
                        heightFactor: 1,
                        child: switch (action) {
                          final PaymentButton button => hugButton(button),
                          _ => ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 112),
                            child: IntrinsicWidth(child: action),
                          ),
                        },
                      ),
              )
            : large
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  totalBlock,
                  SizedBox(height: theme.space(PaymentSpace.related)),
                  action,
                ],
              )
            : Row(
                children: [
                  Expanded(child: totalBlock),
                  SizedBox(width: theme.space(PaymentSpace.group)),
                  // The button hugs its label (up to 240) so it never
                  // wraps; the total takes the rest.
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 112,
                      maxWidth: 240,
                    ),
                    child: IntrinsicWidth(child: action),
                  ),
                ],
              ),
      ),
    );
  }
}

/// The action bar's total and its "Updating" caption, cross-faded.
class _ActionBarTotal extends StatefulWidget {
  const _ActionBarTotal({
    required this.total,
    required this.label,
    required this.updating,
    required this.style,
  });

  final Money total;
  final String label;
  final bool updating;
  final TextStyle? style;

  @override
  State<_ActionBarTotal> createState() => _ActionBarTotalState();
}

class _ActionBarTotalState extends State<_ActionBarTotal>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  // iOS Reduce Motion isn't part of MediaQueryData, so nothing above
  // rebuilds the bar when it turns on mid-fade (#318).
  @override
  void didChangeAccessibilityFeatures() => setState(() {});

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final l10n = PaymentLocalizations.of(context);
    final type = PaymentType.of(context);
    final large = PaymentType.isLarge(context);
    final motion = PaymentMotion.of(context);
    final amount = MergeSemantics(
      // Label above the amount beside the button; one baseline row when
      // stacked over a full-width button.
      child: Flex(
        direction: large ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: large
            ? CrossAxisAlignment.baseline
            : CrossAxisAlignment.start,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(widget.label, style: type.caption),
          if (large) SizedBox(width: theme.space(PaymentSpace.related)),
          // A step below the 32 px headline: the bar repeats the total,
          // it does not compete with it. Capped at 1.6x like other
          // display amounts; the clamp sits inside Flexible so the Flex
          // still gets its parent data.
          Flexible(
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.6,
              child: AmountText(
                widget.total,
                variant: AmountTextVariant.large,
                style: widget.style,
              ),
            ),
          ),
        ],
      ),
    );
    // The total stays laid out under the "Updating" caption, so the bar
    // keeps one height while the total refreshes (#46). Screen readers get
    // only the current state from its first frame, while it is still
    // fading in; the hidden one stays out (#299). Reduced motion swaps
    // the fades for static ones, so a fade already running ends at once.
    Widget fade(bool visible, Widget child) => ExcludeSemantics(
      excluding: !visible,
      child: motion.reduced
          ? Opacity(opacity: visible ? 1 : 0, child: child)
          : AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: motion.quick,
              curve: PaymentMotion.easeOut,
              alwaysIncludeSemantics: true,
              child: child,
            ),
    );
    // Same wrapper type and key in both roles, so the amount keeps its
    // element when it starts leaving; the leaving one is never read.
    Widget readable(Widget child, bool current) =>
        ExcludeSemantics(key: child.key, excluding: !current, child: child);
    final keyed = KeyedSubtree(key: ValueKey(widget.total), child: amount);
    return Semantics(
      liveRegion: true,
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          fade(
            !widget.updating,
            motion.reduced
                ? keyed
                : AnimatedSwitcher(
                    duration: motion.quick,
                    switchInCurve: PaymentMotion.easeOut,
                    switchOutCurve: PaymentMotion.easeOut,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      alwaysIncludeSemantics: true,
                      child: child,
                    ),
                    layoutBuilder: (incoming, previous) => Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [
                        for (final child in previous) readable(child, false),
                        if (incoming != null) readable(incoming, true),
                      ],
                    ),
                    child: keyed,
                  ),
          ),
          fade(widget.updating, Text(l10n.updatingTotal, style: type.caption)),
        ],
      ),
    );
  }
}

/// Who is being paid and for which order.
class MerchantHeader extends StatelessWidget {
  const MerchantHeader({
    super.key,
    required this.name,
    this.orderReference,
    this.category,
    this.verified = false,
    this.logo,
  });

  final String name;
  final String? orderReference;
  final String? category;

  /// Set only when the host has verified the merchant.
  final bool verified;

  /// Host-supplied logo. Defaults to the merchant's initials.
  final Widget? logo;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final l10n = PaymentLocalizations.of(context);
    final type = PaymentType.of(context);
    final initials = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w.characters.first.toUpperCase())
        .join();
    final detail = [
      ?category,
      if (orderReference != null) l10n.orderRef(orderReference!),
    ].join(' · ');
    final boxRadius = theme.controlBorderRadius;
    // Centers the 32 px mark on the first 15/20 name line once that line is
    // taller than the mark; zero at normal text sizes.
    final markInset = math.max(
      0.0,
      (PaymentType.firstLineHeight(context) - 32) / 2,
    );
    return MergeSemantics(
      // Top-aligned: when the name wraps at large text, the mark stays beside
      // the first line instead of floating in the middle of the block.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.only(top: markInset),
              child: SizedBox.square(
                dimension: 32,
                child: ClipRRect(
                  borderRadius: boxRadius,
                  child:
                      logo ??
                      ColoredBox(
                        color: theme.surfaceMuted,
                        // Initials shrink to the box at large text sizes; the
                        // name next to it carries the readable label.
                        child: Padding(
                          padding: EdgeInsets.all(
                            theme.space(PaymentSpace.related),
                          ),
                          child: Center(
                            child: FittedBox(
                              child: Text(
                                initials,
                                style: type.tag.copyWith(
                                  color: theme.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                ),
              ),
            ),
          ),
          SizedBox(width: theme.space(PaymentSpace.block)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The badge flows with the name, so it stays right after
                // the last word when a long name wraps.
                Text.rich(
                  TextSpan(
                    text: name,
                    children: [
                      if (verified)
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: theme.space(PaymentSpace.inline),
                            ),
                            child: PaymentIcon(
                              Icons.verified_outlined,
                              size: PaymentIconSize.small,
                              color: PaymentTextColor.accent,
                              semanticLabel: l10n.merchantVerified,
                            ),
                          ),
                        ),
                    ],
                  ),
                  style: type.heading,
                ),
                if (detail.isNotEmpty) Text(detail, style: type.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Where the customer is in a multi-step flow.
///
/// The bars are a visual aid; screen readers hear "Step 2 of 4: Checkout".
///
/// The constructor is const, so a fixed step list can be const too; the
/// upper bound of [current] is checked when the indicator builds.
class PaymentStepIndicator extends StatelessWidget {
  const PaymentStepIndicator({
    super.key,
    required this.steps,
    required this.current,
  }) : assert(current >= 0);

  final List<String> steps;

  /// Zero-based index of the active step.
  final int current;

  @override
  Widget build(BuildContext context) {
    // A list's length is not a constant, so this check cannot sit in the
    // const constructor's initializer list (#406).
    assert(current < steps.length, 'current must index into steps');
    final theme = PaymentTheme.of(context);
    final l10n = PaymentLocalizations.of(context);
    final type = PaymentType.of(context);
    final motion = PaymentMotion.of(context);
    return Semantics(
      label: l10n.stepOf(current + 1, steps.length, steps[current]),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) SizedBox(width: theme.space(PaymentSpace.inline)),
                Expanded(
                  child: AnimatedContainer(
                    duration: motion.quick,
                    curve: PaymentMotion.easeOut,
                    height: 3,
                    decoration: BoxDecoration(
                      color: i <= current ? theme.accent : theme.outline,
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: theme.space(PaymentSpace.related)),
          Text(
            '${current + 1}/${steps.length} · ${steps[current]}',
            style: type.caption.tabular,
          ),
        ],
      ),
    );
  }
}

/// Balance state as decided by the host for the current quote.
enum BalanceState { sufficient, insufficient, unavailable }

/// Wallet balance, whether it covers the payment, and limit usage.
///
/// The host decides [state] and [shortfall]; the widget never compares the
/// balance with a total itself, because holds, limits and pending debits are
/// only known to the backend.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.state,
    this.balance,
    this.title,
    this.shortfall,
    this.limitUsed,
    this.limitTotal,
    this.action,
  });

  final BalanceState state;
  final Money? balance;
  final String? title;
  final Money? shortfall;
  final Money? limitUsed;
  final Money? limitTotal;

  /// Optional host action such as "Top up".
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final l10n = PaymentLocalizations.of(context);
    final type = PaymentType.of(context);
    final fmt = l10n.moneyFormat;
    final limit = limitUsed != null && limitTotal != null
        ? (limitUsed!.minorUnits / limitTotal!.minorUnits).clamp(0.0, 1.0)
        : null;
    return PaymentSection(
      title: title ?? l10n.balanceTitle,
      trailing: action,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: theme.space(PaymentSpace.inline)),
          if (state == BalanceState.unavailable || balance == null)
            Text(
              l10n.balanceUnavailable,
              style: type.label.copyWith(color: theme.textSecondary),
            )
          else
            // The large amount, not the 32 px headline: the balance usually
            // shares a screen with the total, which owns the display size.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AmountText(balance!, variant: AmountTextVariant.large),
            ),
          if (state == BalanceState.insufficient) ...[
            SizedBox(height: theme.space(PaymentSpace.related)),
            PaymentBanner(
              tone: StatusTone.warning,
              icon: Icons.account_balance_wallet_outlined,
              title: l10n.balanceInsufficient,
              message: shortfall == null
                  ? null
                  : l10n.balanceShortfall(fmt.format(shortfall!)),
            ),
          ],
          if (limit != null) ...[
            SizedBox(height: theme.space(PaymentSpace.block)),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: limit,
                minHeight: 4,
                color: limit >= 0.9 ? theme.warning.foreground : theme.accent,
                backgroundColor: theme.surfaceMuted,
                semanticsLabel: l10n.limitUsed(
                  fmt.format(limitUsed!),
                  fmt.format(limitTotal!),
                ),
              ),
            ),
            SizedBox(height: theme.space(PaymentSpace.related)),
            ExcludeSemantics(
              child: Text(
                l10n.limitUsed(fmt.format(limitUsed!), fmt.format(limitTotal!)),
                style: type.caption,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Text scale above which the promo row stacks. It is earlier than the kit's
/// 1.5× large-text threshold because the field and the Apply button, or the
/// code tag and its discount, share one tight row.
const _stackAt = 1.3;

/// Host verdict on a promo code.
enum PromoCodeStatus { idle, checking, applied, rejected }

/// Promo code entry. The host validates the code and, if accepted, returns
/// a new quote with a discount line; this widget only collects the code and
/// shows the host's verdict. It never computes a discount.
class PromoCodeInput extends StatefulWidget {
  const PromoCodeInput({
    super.key,
    required this.status,
    required this.onApply,
    this.appliedCode,
    this.discount,
    this.message,
    this.onRemove,
  });

  final PromoCodeStatus status;
  final Future<void> Function(String code) onApply;
  final String? appliedCode;

  /// Discount the host applied, shown next to the applied code.
  final Money? discount;

  /// Host reason for a rejected code ("Code expired").
  final String? message;
  final VoidCallback? onRemove;

  @override
  State<PromoCodeInput> createState() => _PromoCodeInputState();
}

class _PromoCodeInputState extends State<PromoCodeInput> {
  final _controller = TextEditingController();
  bool _emptyTried = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final code = _controller.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _emptyTried = true);
      return;
    }
    setState(() => _emptyTried = false);
    await widget.onApply(code);
  }

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final l10n = PaymentLocalizations.of(context);
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 10 * _stackAt;
    if (widget.status == PromoCodeStatus.applied &&
        widget.appliedCode != null) {
      final code = Align(
        alignment: AlignmentDirectional.centerStart,
        child: PaymentChip(
          label: l10n.promoCodeLabel,
          value: widget.appliedCode,
          onClose: widget.onRemove,
        ),
      );
      final discount = widget.discount == null
          ? null
          // Ink, not green: the minus sign carries the meaning, and colored
          // money would compete with the total.
          : AmountText(widget.discount!);
      // The applied code is a small tag, as in a hosted checkout's summary;
      // the remove control beside it keeps a full 48 dp target. Large text
      // moves the discount under the code instead of squeezing both.
      return Semantics(
        label: l10n.promoApplied(widget.appliedCode!),
        liveRegion: true,
        container: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: discount == null
              ? code
              : stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    code,
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: discount,
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: code),
                    SizedBox(width: theme.space(PaymentSpace.related)),
                    discount,
                  ],
                ),
        ),
      );
    }
    final checking = widget.status == PromoCodeStatus.checking;
    final error = _emptyTried
        ? l10n.promoCodeEmpty
        : widget.status == PromoCodeStatus.rejected
        ? widget.message
        : null;
    final field = PaymentTextField(
      label: l10n.promoCodeLabel,
      controller: _controller,
      enabled: !checking,
      reference: true,
      textCapitalization: TextCapitalization.characters,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _apply(),
      onChanged: (_) {
        if (_emptyTried) setState(() => _emptyTried = false);
      },
      errorText: error,
      description: checking ? l10n.checkingCode : null,
    );
    final button = PaymentButton(
      label: l10n.apply,
      variant: PaymentButtonVariant.secondary,
      busy: checking,
      busyLabel: l10n.checkingCode,
      onPressed: checking ? null : _apply,
    );
    // Large text stacks the button under the field instead of squeezing it.
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          SizedBox(height: theme.space(PaymentSpace.related)),
          button,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: field),
        SizedBox(width: theme.space(PaymentSpace.related)),
        SizedBox(width: 112, child: button),
      ],
    );
  }
}
