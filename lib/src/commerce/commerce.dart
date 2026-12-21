import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controls/actions.dart';
import '../foundation/focus_ring.dart';
import '../foundation/money.dart';
import '../foundation/payment_localizations.dart';
import '../foundation/payment_motion.dart';
import '../foundation/payment_theme.dart';
import '../foundation/payment_tokens.dart';
import '../foundation/payment_type.dart';
import '../foundation/primitives.dart';

/// Where a record stands between this device and the host's server.
///
/// The host decides the state; the kit only names and draws it.
enum PaymentSyncState {
  /// Kept on this device only, waiting to upload.
  savedOnDevice,

  /// Uploading now.
  syncing,

  /// Stored on the server.
  synced,

  /// The upload failed and needs the person or the host to act.
  needsAttention,
}

/// A [PaymentBadge] for a [PaymentSyncState], with a fixed tone and icon for
/// each state so every screen says the same thing the same way.
///
/// [PaymentSyncBadge.connection] shows the device's connection instead, for
/// an app bar: offline or online, with the number of records waiting to
/// upload, or syncing.
///
/// [label] shows a shorter text, such as "Offline" on a narrow app bar; the
/// full state is always the spoken label. With [onPressed], such as opening
/// a sync details sheet, the badge is a button with a 48 dp target.
class PaymentSyncBadge extends StatelessWidget {
  const PaymentSyncBadge(
    PaymentSyncState this.state, {
    super.key,
    this.label,
    this.onPressed,
  }) : online = null,
       pending = 0,
       syncing = false;

  /// The connection state: [online] or offline, how many records are
  /// [pending] upload, and whether they are [syncing] now (shown only while
  /// online). The host owns all three.
  const PaymentSyncBadge.connection({
    super.key,
    required bool this.online,
    this.pending = 0,
    this.syncing = false,
    this.label,
    this.onPressed,
  }) : state = null,
       assert(pending >= 0, 'pending must not be negative');

  /// The record's state. Null for [PaymentSyncBadge.connection].
  final PaymentSyncState? state;

  /// Whether the device is connected. Null for a record's [state].
  final bool? online;

  /// Records waiting to upload. Connection badges only.
  final int pending;

  /// Records are uploading now. Connection badges only.
  final bool syncing;

  /// Short visible text. Defaults to the full label.
  final String? label;

  /// Makes the badge a button, such as one that opens sync details.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = PaymentLocalizations.of(context);
    final state = this.state;
    final online = this.online;
    final (tone, icon, full) = switch (state) {
      PaymentSyncState.savedOnDevice => (
        StatusTone.warning,
        Icons.phone_android,
        l10n.syncState(state!),
      ),
      PaymentSyncState.syncing => (
        StatusTone.info,
        Icons.sync,
        l10n.syncState(state!),
      ),
      PaymentSyncState.synced => (
        StatusTone.success,
        Icons.cloud_done_outlined,
        l10n.syncState(state!),
      ),
      PaymentSyncState.needsAttention => (
        StatusTone.danger,
        Icons.sync_problem,
        l10n.syncState(state!),
      ),
      null when online != true => (
        StatusTone.warning,
        Icons.cloud_off_outlined,
        l10n.syncConnection(online: false, pending: pending),
      ),
      null when syncing => (
        StatusTone.info,
        Icons.sync,
        l10n.syncState(PaymentSyncState.syncing),
      ),
      null => (
        pending == 0 ? StatusTone.success : StatusTone.warning,
        pending == 0 ? Icons.cloud_done_outlined : Icons.cloud_upload_outlined,
        l10n.syncConnection(online: true, pending: pending),
      ),
    };
    final badge = PaymentBadge(tone: tone, icon: icon, label: label ?? full);
    final pressed = onPressed;
    if (pressed == null) {
      return Semantics(label: full, excludeSemantics: true, child: badge);
    }
    final theme = PaymentTheme.of(context);
    final radius = theme.tagBorderRadius;
    return Semantics(
      button: true,
      label: l10n.syncStatusLabel(full),
      onTap: pressed,
      excludeSemantics: true,
      child: PaymentFocusRing(
        radius: radius,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: pressed,
            focusColor: Colors.transparent,
            // The badge stays compact; the target around it is 48 dp (B5).
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Center(widthFactor: 1, child: badge),
            ),
          ),
        ),
      ),
    );
  }
}

/// Minus, the quantity and plus, each control a 48 dp target.
///
/// Minus is disabled at [min] and plus at [max]. With [onRemove], minus turns
/// into a delete action at [min], so the last item leaves the order from the
/// same place. A null [onChanged] disables the stepper.
class PaymentQuantityStepper extends StatelessWidget {
  const PaymentQuantityStepper({
    super.key,
    required this.value,
    required this.itemLabel,
    required this.onChanged,
    this.min = 1,
    this.max,
    this.onRemove,
  }) : assert(max == null || max >= min),
       assert(value >= min && (max == null || value <= max));

  /// The current quantity, owned by the host.
  final int value;

  /// What is counted, read in the controls' spoken labels ("Add one Latte").
  final String itemLabel;

  /// Reports the next quantity; null disables both controls.
  final ValueChanged<int>? onChanged;

  /// Lowest quantity. Default 1.
  final int min;

  /// Highest quantity, or no limit.
  final int? max;

  /// Removes the item; shown in place of minus at [min].
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = PaymentLocalizations.of(context);
    final type = PaymentType.of(context);
    final change = onChanged;
    final atMin = value <= min;
    final remove = atMin && onRemove != null && change != null;
    final theme = PaymentTheme.of(context);
    final material = Theme.of(context);
    Widget action(Widget button, Color fill) => Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
        ),
        button,
      ],
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        action(
          Theme(
            data: remove
                ? material.copyWith(
                    extensions: [
                      ...material.extensions.values,
                      theme.copyWith(textSecondary: theme.danger.foreground),
                    ],
                  )
                : material,
            child: PaymentIconButton(
              icon: remove ? Icons.delete_outline : Icons.remove,
              tooltip: remove
                  ? l10n.removeItem(itemLabel)
                  : l10n.decreaseQuantity(itemLabel),
              onPressed: remove
                  ? onRemove
                  : change == null || atMin
                  ? null
                  : () => change(value - 1),
            ),
          ),
          remove ? theme.danger.container : theme.surfaceMuted,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 32),
          child: Semantics(
            label: l10n.quantityValue(itemLabel, value),
            liveRegion: true,
            excludeSemantics: true,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: type.tabular(type.heading),
            ),
          ),
        ),
        action(
          PaymentIconButton(
            icon: Icons.add,
            tooltip: l10n.increaseQuantity(itemLabel),
            variant: PaymentIconButtonVariant.accent,
            onPressed: change == null || (max != null && value >= max!)
                ? null
                : () => change(value + 1),
          ),
          theme.surfaceMuted,
        ),
      ],
    );
  }
}

/// How a [PaymentProductTile] arranges its parts.
enum PaymentProductTileLayout {
  /// Media and count on top, then the name and price: a grid cell.
  stacked,

  /// Media, name and price, and count side by side: a short list row, for
  /// phones in landscape and large text.
  row,
}

/// A product in a menu or catalog: media, name, price and how many are
/// already in the order. Tapping it reports [onPressed], usually "add one".
///
/// The tile sizes to its content. For a grid, give every row the height
/// [gridExtent] returns for the tiles' options and the cell width, rather
/// than a fixed aspect ratio, so two name lines fit at any text size.
/// While held it scales to [PaymentMotion.surfacePressedScale]; a selected
/// outline fades in when [quantity] rises above zero, painted over the tile
/// so the layout never moves, and the count badge enters with
/// [PaymentMotion.fadeScale]. All of it is instant under reduced motion.
///
/// [mediaAspectRatio] turns the 48 dp media square into a large picture
/// area, and [onAdd] adds a trailing "+" button with its own 48 dp target.
///
/// Give it a bounded width, such as a grid cell or a fixed-width box in a
/// horizontal strip.
class PaymentProductTile extends StatelessWidget {
  const PaymentProductTile({
    super.key,
    required this.name,
    required this.price,
    required this.onPressed,
    this.media,
    this.icon,
    this.tint,
    this.quantity = 0,
    this.layout = PaymentProductTileLayout.stacked,
    this.nameMaxLines = 2,
    this.mediaAspectRatio,
    this.onAdd,
    this.addLabel,
  }) : assert(quantity >= 0),
       assert(nameMaxLines > 0),
       assert(
         mediaAspectRatio == null ||
             (mediaAspectRatio > 0 && mediaAspectRatio < double.infinity),
         'mediaAspectRatio must be finite and positive',
       );

  final String name;
  final Money price;

  /// Host action, such as adding one to the order; null disables the tile.
  final VoidCallback? onPressed;

  /// Picture of the product, such as a [PaymentImage]. Clipped to the
  /// control radius in a square slot, or filling the large media area when
  /// [mediaAspectRatio] is set. Wins over [icon].
  final Widget? media;

  /// Glyph drawn on a [tint] block when there is no [media].
  final IconData? icon;

  /// Block color behind [icon], and behind [media] in the large media area,
  /// such as a category color. Defaults to [PaymentTheme.surfaceMuted].
  final Color? tint;

  /// How many are in the order. Zero hides the badge and the outline.
  final int quantity;

  final PaymentProductTileLayout layout;

  /// Lines the name may take before it ends with an ellipsis.
  final int nameMaxLines;

  /// Width over height of a large media area, such as 1 for a square photo
  /// or 4 / 3. The area fills the tile's content width above the name, on a
  /// [tint] block, with the count badge in its top corner. Null keeps the
  /// 48 dp square. Applies to the stacked layout; the row layout keeps its
  /// 40 dp square.
  final double? mediaAspectRatio;

  /// Host action for a trailing "+" button beside the price, such as adding
  /// one to the order. It is its own 48 dp target and its own button for
  /// screen readers and the keyboard; pressing it does not press the tile.
  /// Null, the default, shows no button. Disabled with the tile.
  final VoidCallback? onAdd;

  /// Spoken label and tooltip of the [onAdd] button. Defaults to "Add one"
  /// and the name.
  final String? addLabel;

  /// The height of a tile [width] wide with these options, at the text
  /// scale, type scale and theme of [context], so a grid can give every row
  /// the same extent, such as
  /// `SliverGridDelegateWithFixedCrossAxisCount.mainAxisExtent`. It assumes
  /// the name takes all [nameMaxLines] lines and keeps room for the count
  /// badge, so no tile with these options is taller; a tile whose name is
  /// shorter, or whose price shrinks to fit a narrow cell at large text,
  /// gets the spare height. The row layout centres its content in that
  /// height. Pass the options the grid's tiles use; [media] says whether
  /// they show [PaymentProductTile.media] or an icon, and [add] whether they
  /// have an [onAdd] button. Recompute it when the width or text scale
  /// changes, for example in a `LayoutBuilder`.
  static double gridExtent(
    BuildContext context, {
    required double width,
    PaymentProductTileLayout layout = PaymentProductTileLayout.stacked,
    double? mediaAspectRatio,
    bool media = true,
    bool add = false,
    int nameMaxLines = 2,
  }) {
    assert(nameMaxLines > 0);
    final theme = PaymentTheme.of(context);
    final type = PaymentType.of(context);
    final base = DefaultTextStyle.of(context).style;
    double height(TextStyle style, int lines) {
      final painter = TextPainter(
        text: TextSpan(
          text: List.filled(lines, 'Ag').join('\n'),
          style: base.merge(style),
        ),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
        maxLines: lines,
      )..layout();
      final h = painter.height;
      painter.dispose();
      return h;
    }

    final gap = theme.space(PaymentSpace.block);
    final inline = theme.space(PaymentSpace.inline);
    final nameHeight = height(type.label, nameMaxLines);
    final priceHeight = height(_amountStyle(context), 1);
    final badgeHeight = height(type.tabular(type.heading), 1) + inline;
    // Price line beside the 48 dp add button.
    final priceRow = add ? math.max(priceHeight, 48.0) : priceHeight;
    final double content = switch (layout) {
      PaymentProductTileLayout.row => [
        if (media) 40.0,
        nameHeight + priceHeight,
        badgeHeight,
        if (add) 48.0,
      ].reduce(math.max),
      PaymentProductTileLayout.stacked =>
        (mediaAspectRatio != null
                ? (width - 2 - gap * 2) / mediaAspectRatio + gap
                : math.max(media ? 48.0 : 0.0, badgeHeight) + gap) +
            nameHeight +
            inline +
            priceRow,
    };
    // Padding on both sides, at least the 48 dp target, and the 1 dp edge.
    return math.max(content + gap * 2, 48) + 2;
  }

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final type = PaymentType.of(context);
    final l10n = PaymentLocalizations.of(context);
    final motion = PaymentMotion.of(context);
    final enabled = onPressed != null;
    final selected = quantity > 0;
    final stacked = layout == PaymentProductTileLayout.stacked;
    final large = stacked && mediaAspectRatio != null;
    final radius = theme.borderRadius;
    final gap = theme.space(PaymentSpace.block);
    final ink = enabled ? theme.textPrimary : theme.textSecondary;

    final addButton = onAdd == null
        ? null
        : claimPress(
            _AddButton(
              label: addLabel ?? l10n.increaseQuantity(name),
              onPressed: enabled ? onAdd : null,
            ),
          );
    // With an add button the tile keeps its children's semantics so the
    // button stays its own node; everything else speaks through [spoken].
    Widget quiet(Widget child) =>
        addButton == null ? child : ExcludeSemantics(child: child);

    final mediaSize = stacked ? 48.0 : 40.0;
    final Widget? picture = large
        ? AspectRatio(
            aspectRatio: mediaAspectRatio!,
            child: ClipRRect(
              borderRadius: theme.controlBorderRadius,
              child: ColoredBox(
                color: tint ?? theme.surfaceMuted,
                child: media != null
                    ? SizedBox.expand(child: media)
                    : icon == null
                    ? null
                    : FractionallySizedBox(
                        widthFactor: 1 / 3,
                        heightFactor: 1 / 3,
                        child: FittedBox(child: Icon(icon, color: ink)),
                      ),
              ),
            ),
          )
        : media != null
        ? ClipRRect(
            borderRadius: theme.controlBorderRadius,
            child: SizedBox.square(dimension: mediaSize, child: media),
          )
        : icon == null
        ? null
        : Container(
            width: mediaSize,
            height: mediaSize,
            decoration: BoxDecoration(
              color: tint ?? theme.surfaceMuted,
              borderRadius: theme.controlBorderRadius,
            ),
            child: Icon(icon, size: mediaSize / 2, color: ink),
          );
    final slot = picture == null ? null : quiet(picture);
    final nameText = quiet(
      Text(
        name,
        maxLines: nameMaxLines,
        overflow: TextOverflow.ellipsis,
        style: type.label.copyWith(color: ink),
      ),
    );
    final priceText = quiet(
      AmountText(
        price,
        style: enabled ? null : TextStyle(color: theme.textSecondary),
      ),
    );
    final badge = quiet(
      AnimatedSwitcher(
        duration: motion.enter,
        reverseDuration: motion.exit,
        transitionBuilder: PaymentMotion.fadeScale,
        child: selected
            ? _CountBadge(
                key: const ValueKey(true),
                quantity: quantity,
                enabled: enabled,
              )
            : const SizedBox.shrink(key: ValueKey(false)),
      ),
    );
    // The price, with the add button at the end of its line.
    final priceLine = addButton == null
        ? priceText
        : Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: priceText,
                ),
              ),
              SizedBox(width: theme.space(PaymentSpace.related)),
              addButton,
            ],
          );
    final inline = SizedBox(height: theme.space(PaymentSpace.inline));

    final Widget content = large
        // In a taller grid cell the price line sits at the bottom.
        ? Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      slot!,
                      PositionedDirectional(
                        top: theme.space(PaymentSpace.related),
                        end: theme.space(PaymentSpace.related),
                        child: badge,
                      ),
                    ],
                  ),
                  SizedBox(height: gap),
                  nameText,
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [inline, priceLine],
              ),
            ],
          )
        : stacked
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The row always keeps the badge's height, so the first add
              // never moves the layout, with or without media.
              Padding(
                padding: EdgeInsets.only(bottom: gap),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ?slot,
                    const Spacer(),
                    Stack(
                      alignment: AlignmentDirectional.topEnd,
                      children: [
                        Visibility.maintain(
                          visible: false,
                          child: _CountBadge(
                            quantity: quantity == 0 ? 1 : quantity,
                            enabled: enabled,
                          ),
                        ),
                        badge,
                      ],
                    ),
                  ],
                ),
              ),
              nameText,
              inline,
              priceLine,
            ],
          )
        : Row(
            children: [
              if (slot != null) ...[slot, SizedBox(width: gap)],
              Expanded(
                // Sized to the text, so in a taller grid cell it centres
                // with the media and buttons instead of starting at the top.
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [nameText, priceText],
                ),
              ),
              SizedBox(width: theme.space(PaymentSpace.related)),
              badge,
              if (addButton != null) ...[
                SizedBox(width: theme.space(PaymentSpace.related)),
                addButton,
              ],
            ],
          );

    // Keyboard-driven changes land at once, like the method row (D127).
    final keyboard =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final spoken = [
      name,
      l10n.moneyFormat.spoken(price),
      if (selected) l10n.quantityInOrder(quantity),
    ].join(', ');
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: spoken,
      onTap: onPressed,
      excludeSemantics: addButton == null,
      child: PaymentPressScale.surface(
        enabled: enabled,
        child: PaymentFocusRing(
          radius: radius,
          child: AnimatedContainer(
            duration: keyboard ? Duration.zero : motion.quick,
            curve: PaymentMotion.easeOut,
            decoration: BoxDecoration(
              color: theme.surface,
              borderRadius: radius,
              border: Border.all(color: theme.cardBorder),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: !selected
                    ? theme.accent.withValues(alpha: 0)
                    : enabled
                    ? theme.accent
                    : theme.textSecondary,
                width: 2,
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                focusColor: Colors.transparent,
                // The tile's own node already carries the tap; a second tap
                // here would split off an unlabeled node beside the add
                // button.
                excludeFromSemantics: true,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(padding: EdgeInsets.all(gap), child: content),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The product tile's trailing "+": a 36 dp filled circle in a 48 dp target.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    return PaymentFocusRing(
      radius: BorderRadius.circular(24),
      child: PaymentPressScale(
        enabled: onPressed != null,
        child: IconButton(
          tooltip: label,
          onPressed: onPressed,
          // A host's compact density must not shrink the 48 dp target (B5).
          visualDensity: VisualDensity.standard,
          icon: const Icon(Icons.add, size: 24),
          style: PaymentFocusRing.withoutFocusFill(
            IconButton.styleFrom(
              backgroundColor: theme.accent,
              foregroundColor: theme.onAccent,
              disabledBackgroundColor: theme.surfaceMuted,
              disabledForegroundColor: theme.disabled,
              fixedSize: const Size.square(36),
              minimumSize: const Size.square(36),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.padded,
              visualDensity: VisualDensity.standard,
            ),
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({super.key, required this.quantity, required this.enabled});

  final int quantity;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final type = PaymentType.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 28),
      padding: EdgeInsets.symmetric(
        horizontal: theme.space(PaymentSpace.related),
        vertical: theme.space(PaymentSpace.inline) / 2,
      ),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: theme.tagBorderRadius,
      ),
      child: Text(
        '$quantity',
        textAlign: TextAlign.center,
        style: type
            .tabular(type.heading)
            .copyWith(color: enabled ? theme.textPrimary : theme.textSecondary),
      ),
    );
  }
}

/// One amount in a [PaymentAmountChoice].
///
/// Two options are equal when both the amount and the label match, so an
/// "Exact" option and a round preset of the same amount stay two choices.
@immutable
class PaymentAmountOption {
  const PaymentAmountOption(this.amount, {this.label});

  final Money amount;

  /// Visible text in place of the formatted amount, such as "Exact". The
  /// spoken label keeps the amount.
  final String? label;

  @override
  bool operator ==(Object other) =>
      other is PaymentAmountOption &&
      other.amount == amount &&
      other.label == label;

  @override
  int get hashCode => Object.hash(amount, label);
}

/// Pick one amount from a few, such as quick cash amounts at a register.
///
/// Options keep the order given at every width and text size: they share one
/// cell width, sized to the longest label, and wrap into as many rows as
/// they need. [PaymentButtonGroup] is for actions; this is for a value.
///
/// Each option is a 48 dp radio-like target in one mutually exclusive group.
/// The selected fill changes over [PaymentMotion.quick], or at once from the
/// keyboard and under reduced motion. With a null [onSelected] the chosen
/// amount keeps a ring so a locked choice still shows what was picked.
///
/// Needs a bounded width.
class PaymentAmountChoice extends StatelessWidget {
  const PaymentAmountChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.cellKey,
  });

  /// At least one option. Give each a distinct amount or label.
  final List<PaymentAmountOption> options;

  /// The chosen option, or none. Only one cell is ever checked: if the list
  /// repeats an equal option, the first one is.
  final PaymentAmountOption? selected;

  /// Reports the tapped option; read its [PaymentAmountOption.amount]. Null
  /// disables the options.
  final ValueChanged<PaymentAmountOption>? onSelected;

  /// Key for each option's cell, such as `(o) => ValueKey(o.amount)`, so a
  /// test can tap one amount with `find.byKey`. Return distinct keys. Null
  /// leaves the cells unkeyed.
  final Key Function(PaymentAmountOption option)? cellKey;

  @override
  Widget build(BuildContext context) {
    assert(options.isNotEmpty, 'PaymentAmountChoice needs at least one option');
    assert(
      options.toSet().length == options.length,
      'PaymentAmountChoice options must differ in amount or label',
    );
    final selectedIndex = selected == null ? -1 : options.indexOf(selected!);
    final theme = PaymentTheme.of(context);
    final l10n = PaymentLocalizations.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final style = _amountStyle(context);
    final gap = theme.space(PaymentSpace.related);
    final pad = theme.space(PaymentSpace.block);
    String text(PaymentAmountOption o) =>
        o.label ?? l10n.moneyFormat.format(o.amount);
    var widest = 0.0;
    for (final option in options) {
      final painter = TextPainter(
        text: TextSpan(text: text(option), style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    // Padding on both sides plus the 1 dp border on both sides.
    final cellMin = widest.ceilToDouble() + pad * 2 + 2;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = ((width + gap) / (cellMin + gap)).floor().clamp(
          1,
          options.length,
        );
        final cell = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (index, option) in options.indexed)
              SizedBox(
                width: cell,
                child: _AmountCell(
                  key: cellKey?.call(option),
                  text: text(option),
                  spoken: option.label == null
                      ? l10n.moneyFormat.spoken(option.amount)
                      : '${option.label}, '
                            '${l10n.moneyFormat.spoken(option.amount)}',
                  selected: index == selectedIndex,
                  onTap: onSelected == null ? null : () => onSelected!(option),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AmountCell extends StatelessWidget {
  const _AmountCell({
    super.key,
    required this.text,
    required this.spoken,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final String spoken;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final motion = PaymentMotion.of(context);
    final enabled = onTap != null;
    final radius = theme.controlBorderRadius;
    final keyboard =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final color = !enabled
        ? (selected ? theme.textSecondary : theme.disabled)
        : selected
        ? theme.onAccent
        : theme.accent;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      enabled: enabled,
      label: spoken,
      onTap: onTap,
      excludeSemantics: true,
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
              color: selected && enabled ? theme.accent : theme.border,
            ),
          ),
          // A locked choice still shows which amount was picked: a 2 dp
          // ring painted over the cell, so the label never moves.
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
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: theme.space(PaymentSpace.block),
                    vertical: theme.space(PaymentSpace.related),
                  ),
                  child: Center(
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: _amountStyle(context).copyWith(color: color),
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

// The amount role [AmountText] uses, so quick amounts match totals nearby.
TextStyle _amountStyle(BuildContext context) => PaymentType.of(
  context,
).label.tabular.copyWith(fontFamily: PaymentTheme.of(context).amountFontFamily);
