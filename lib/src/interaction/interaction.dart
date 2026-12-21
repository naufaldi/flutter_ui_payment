import '../controls/button_group.dart';
import '../foundation/table_grid.dart';
import '../layout/content.dart';
import '../controls/actions.dart';
import '../foundation/tap_target.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import '../foundation/footer_clearance.dart';

import '../foundation/focus_ring.dart';
import '../foundation/row_shell.dart';
import '../foundation/payment_icons.dart';
import '../foundation/payment_localizations.dart';
import '../foundation/payment_motion.dart';
import '../foundation/payment_theme.dart';
import '../foundation/payment_type.dart';
import '../foundation/payment_tokens.dart';
import '../foundation/token_resolvers.dart';
import '../foundation/primitives.dart';
import '../foundation/layout_rules.dart';
import '../foundation/first_line.dart';
import '../overlay/modal_presenters.dart';
import 'menu_key_handoff.dart';

/// A tappable row for settings, menus and action lists.
///
/// The row is flat: a plain outlined icon, a title and a muted detail line,
/// with no container. Put consecutive tiles in a [PaymentList] so they
/// are separated by hairlines.
///
/// Disabled rows stay visible; pass [disabledReason] so people know why.
/// [destructive] uses the danger tone for both icon and label, never color
/// alone: the label must already say what happens.
/// List item sizes. Both keep at least a 48 dp target.
enum PaymentListItemSize {
  /// Standard label row.
  standard,

  /// Heading row with a 64 dp minimum.
  large,
}

/// A payment list row with a host action, icon or image.
class PaymentListItem extends StatelessWidget {
  const PaymentListItem({
    super.key,
    required this.title,
    this.secondaryTitle,
    this.icon,
    this.image,
    this.trailing,
    this.value,
    this.id,
    this.size = PaymentListItemSize.standard,
    this.onPressed,
    this.destructive = false,
    this.disabledReason,
  });

  /// Host action identifier..
  final String? id;

  /// Trailing value, mutually exclusive with trailing..
  final Widget? value;

  /// Row size..
  final PaymentListItemSize size;

  /// Primary row label..
  final String title;

  /// Supporting row text..
  final String? secondaryTitle;

  /// Leading host image; mutually exclusive with icon.
  final PaymentImage? image;

  /// Leading decorative glyph..
  final IconData? icon;

  /// Defaults to a chevron when [onPressed] is set.
  final Widget? trailing;

  /// Host row action..
  final VoidCallback? onPressed;

  /// Use the danger foreground for the action..
  final bool destructive;

  /// Explanation when the action is unavailable..
  final String? disabledReason;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final type = PaymentType.of(context);
    assert(
      value == null || trailing == null,
      'PaymentListItem takes value or trailing, not both.',
    );
    assert(image == null || icon == null);
    final scope = context
        .dependOnInheritedWidgetOfExactType<_PaymentListScope>();
    final handler =
        onPressed ??
        (id != null && scope?.onAction != null
            ? () => scope!.onAction!(id!)
            : null);
    final enabled = handler != null;
    final disabled = !enabled && disabledReason != null;
    final danger = destructive && enabled;
    final foreground = disabled
        ? theme.textSecondary
        : danger
        ? theme.danger.foreground
        : theme.textPrimary;
    final detail = !enabled && disabledReason != null
        ? disabledReason
        : secondaryTitle;
    // Icon, value and trailing control centre on the title's first line,
    // not on the whole block, so multi-line rows keep them beside the title
    // (D56). At large text the value moves under the title and keeps its
    // size instead of shrinking beside it (#60).
    final large = PaymentType.isLarge(context);
    final valueText = value == null
        ? null
        : DefaultTextStyle.merge(
            style: type.label.copyWith(color: theme.textPrimary),
            textAlign: large ? TextAlign.start : TextAlign.end,
            child: value!,
          );
    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: (size == PaymentListItemSize.large ? type.heading : type.label)
              .copyWith(color: foreground),
        ),
        if (valueText != null && large) ...[
          SizedBox(height: theme.space(PaymentSpace.inline)),
          valueText,
        ],
        if (detail != null) Text(detail, style: type.caption),
      ],
    );
    final media = image != null
        ? SizedBox.square(
            dimension: size == PaymentListItemSize.large
                ? kMediaTile
                : PaymentIconSize.medium.resolve(context),
            child: image,
          )
        : icon != null
        ? PaymentIcon(
            icon,
            color: danger
                ? PaymentTextColor.danger
                : PaymentTextColor.secondary,
          )
        : null;
    final row = RowShell(
      onTap: handler,
      minHeight: size == PaymentListItemSize.large ? 64 : 48,
      child: FirstLineRow(
        leading: media,
        gap: theme.space(PaymentSpace.block),
        text: valueText == null || large
            ? titles
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: titles),
                  SizedBox(width: theme.space(PaymentSpace.group)),
                  Flexible(
                    flex: 2,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: PaymentType.firstLineHeight(context),
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: valueText,
                      ),
                    ),
                  ),
                ],
              ),
        trailingGap: theme.space(PaymentSpace.related),
        trailing:
            trailing ??
            (enabled
                ? const PaymentIcon(
                    PaymentIcons.forward,
                    color: PaymentTextColor.secondary,
                  )
                : null),
      ),
    );
    return enabled || disabled
        ? Semantics(button: true, enabled: enabled, child: row)
        : MergeSemantics(child: row);
  }
}

/// A list of [PaymentListItem]s (or other rows) separated by hairlines. There is
/// no box around the group: it sits on the page surface like a section.
class PaymentList extends StatelessWidget {
  const PaymentList({super.key, required this.children, this.onAction});
  final ValueChanged<String>? onAction;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return _PaymentListScope(
      onAction: onAction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const PaymentDivider(),
            child,
          ],
        ],
      ),
    );
  }
}

class _PaymentListScope extends InheritedWidget {
  const _PaymentListScope({required this.onAction, required super.child});
  final ValueChanged<String>? onAction;
  @override
  bool updateShouldNotify(_PaymentListScope oldWidget) =>
      onAction != oldWidget.onAction;
}

/// Deprecated alias of [PaymentList].
@Deprecated('Use PaymentList.')
typedef ActionTileGroup = PaymentList;

/// Deprecated wrapper: subtitle is secondaryTitle and onTap is onPressed.
@Deprecated('Use PaymentListItem.')
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.disabledReason,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// Defaults to a chevron when [onTap] is set.
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;
  final String? disabledReason;

  @override
  Widget build(BuildContext context) => PaymentListItem(
    title: title,
    secondaryTitle: subtitle,
    icon: icon,
    trailing: trailing,
    onPressed: onTap,
    destructive: destructive,
    disabledReason: disabledReason,
  );
}

/// One entry of a [PaymentMenu].
@immutable
abstract class PaymentMenuEntry {
  const PaymentMenuEntry._();
}

class PaymentMenuItem extends PaymentMenuEntry {
  const PaymentMenuItem({
    required this.label,
    this.onSelected,
    this.id,
    this.disabled = false,
    this.icon,
    this.destructive = false,
    this.semanticLabel,
    this.key,
  }) : super._();

  /// Key for the rendered entry, so a host can find it, for example with
  /// `find.byKey`. A page link that moves into the menu passes its own key.
  final Key? key;

  final String? id;
  final bool disabled;
  final String label;
  final IconData? icon;

  /// What screen readers announce instead of [label], when the visible
  /// label needs more context. Null announces [label].
  final String? semanticLabel;

  /// Null shows the entry disabled.
  final VoidCallback? onSelected;
  final bool destructive;
}

/// A titled run of menu actions, separated from neighboring groups.
class PaymentMenuGroup extends PaymentMenuEntry {
  const PaymentMenuGroup({this.title, required this.items}) : super._();
  final String? title;
  final List<PaymentMenuItem> items;
}

/// Overflow menu behind an icon button.
///
/// On tablets it is built on [MenuAnchor], so arrow keys move between
/// entries, Escape closes the menu and focus returns to the button; the panel
/// keeps 16 dp from the window edges. On phones (window shortest side under
/// 600 dp, so also in landscape; D92) the trigger opens a bottom action sheet instead (D55): full-width 48 dp rows,
/// group titles as captions, destructive items last after a divider, and a
/// full-width Cancel at the bottom. The sheet closes before the selection is
/// dispatched, and focus returns to the trigger. Opening is instant: a menu
/// used many times a day should not make people wait for it.
class PaymentMenu extends StatefulWidget {
  const PaymentMenu({
    super.key,
    required this.entries,
    this.onAction,
    this.icon = Icons.more_vert,
    this.tooltip,
    this.trigger,
  }) : assert(trigger == null || tooltip == null);

  /// Menu entries and groups.
  final List<PaymentMenuEntry> entries;

  /// Reports a selected entry identifier.
  final ValueChanged<String>? onAction;

  /// Default trigger glyph.
  final IconData icon;

  /// Spoken and shown on long-press; defaults to "More actions".
  final String? tooltip;

  /// Builds a button using toggle and focusNode for focus return.
  final Widget Function(VoidCallback toggle, FocusNode focusNode)? trigger;

  @override
  State<PaymentMenu> createState() => _PaymentMenuState();
}

class _PaymentMenuState extends State<PaymentMenu> {
  final _triggerFocus = FocusNode();
  bool _sheetOpen = false;
  @override
  void dispose() {
    _triggerFocus.dispose();
    super.dispose();
  }

  /// The entry's action, or null when it is disabled.
  VoidCallback? _actionOf(PaymentMenuItem entry) {
    final onAction = widget.onAction;
    if (entry.disabled) return null;
    return entry.onSelected ??
        (entry.id != null && onAction != null
            ? () => onAction(entry.id!)
            : null);
  }

  Future<void> _openSheet() async {
    if (_sheetOpen) return;
    _sheetOpen = true;
    final chosen = await showKitBottomSheet<PaymentMenuItem>(
      context: context,
      showDragHandle: false,
      builder: (context) =>
          _MenuSheet(entries: widget.entries, actionOf: _actionOf),
    );
    _sheetOpen = false;
    // The sheet has closed: dispatch once, then return focus to the trigger.
    if (chosen != null) _actionOf(chosen)?.call();
    if (mounted) _triggerFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries;
    final icon = widget.icon;
    final tooltip = widget.tooltip;
    final theme = PaymentTheme.of(context);
    final type = PaymentType.of(context);
    final l10n = PaymentLocalizations.of(context);
    final edge = theme.space(PaymentSpace.group);
    final iconColumn = entries.any(
      (e) =>
          e is PaymentMenuItem && e.icon != null ||
          e is PaymentMenuGroup && e.items.any((i) => i.icon != null),
    );
    Widget menuItem(PaymentMenuItem entry) => MenuItemButton(
      key: entry.key,
      // Items without an icon keep the icon column when a sibling has one,
      // so every label starts on the same edge (#61-1).
      leadingIcon: entry.icon == null
          ? (iconColumn
                ? SizedBox(width: PaymentIconSize.medium.resolve(context))
                : null)
          : PaymentIcon(
              entry.icon,
              color: entry.destructive
                  ? PaymentTextColor.danger
                  : PaymentTextColor.secondary,
            ),
      style: MenuItemButton.styleFrom(
        minimumSize: const Size(160, 48),
        maximumSize: Size(
          MediaQuery.sizeOf(context).width - 2 * edge,
          double.infinity,
        ),
        foregroundColor: entry.destructive
            ? theme.danger.foreground
            : theme.textPrimary,
        textStyle: type.label,
      ),
      onPressed: _actionOf(entry),
      semanticsLabel: entry.semanticLabel,
      child: Text(entry.label, softWrap: true),
    );
    // MenuAnchor clamps its panel flush to the window edge. The panel is a
    // transparent frame with a 16 dp side margin around the visible box, so
    // the box keeps 16 dp from the edges (#61-1); the offset puts the box,
    // not the frame, under the trigger's start edge.
    return MenuAnchor(
      childFocusNode: _triggerFocus,
      reservedPadding: EdgeInsets.zero,
      alignmentOffset: Offset(-edge, 0),
      style: const MenuStyle(
        alignment: AlignmentDirectional.bottomStart,
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        shadowColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(0),
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
        side: WidgetStatePropertyAll(BorderSide.none),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
      ),
      builder: (context, controller, _) {
        void toggle() {
          if (controller.isOpen) {
            controller.close();
          } else if (isCompact(context)) {
            _openSheet();
          } else {
            controller.open();
          }
        }

        final built =
            widget.trigger?.call(toggle, _triggerFocus) ??
            PaymentIconButton(
              focusNode: _triggerFocus,
              icon: icon,
              tooltip: tooltip ?? l10n.moreActions,
              onPressed: toggle,
            );
        assert(built is PaymentButton || built is PaymentIconButton);
        return built;
      },
      menuChildren: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: edge),
          child: Material(
            color: theme.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: theme.controlBorderRadius,
              side: BorderSide(color: theme.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: theme.space(PaymentSpace.related),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, entry) in entries.indexed) ...[
                    if (i > 0 &&
                        (entry is PaymentMenuGroup ||
                            entries[i - 1] is PaymentMenuGroup))
                      const PaymentDivider(),
                    if (entry is PaymentMenuGroup) ...[
                      if (entry.title != null)
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            theme.space(PaymentSpace.block),
                            theme.space(PaymentSpace.related),
                            theme.space(PaymentSpace.block),
                            theme.space(PaymentSpace.inline),
                          ),
                          child: Semantics(
                            header: true,
                            child: Text(entry.title!, style: type.caption),
                          ),
                        ),
                      for (final item in entry.items) menuItem(item),
                    ] else if (entry is PaymentMenuItem)
                      menuItem(entry),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The phone presentation of [PaymentMenu] (D55). Pops with the chosen item;
/// Cancel, the scrim, swipe down and Escape pop with null.
class _MenuSheet extends StatelessWidget {
  const _MenuSheet({required this.entries, required this.actionOf});
  final List<PaymentMenuEntry> entries;
  final VoidCallback? Function(PaymentMenuItem) actionOf;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final type = PaymentType.of(context);
    final l10n = PaymentLocalizations.of(context);
    final inset = theme.space(PaymentSpace.group);
    // Runs of safe items in host order (a group keeps its title); every
    // destructive item moves to one run at the end.
    final runs = <(String?, List<PaymentMenuItem>)>[];
    final danger = <PaymentMenuItem>[];
    var plain = false;
    for (final entry in entries) {
      if (entry is PaymentMenuItem) {
        if (entry.destructive) {
          danger.add(entry);
        } else if (plain) {
          runs.last.$2.add(entry);
        } else {
          runs.add((null, [entry]));
          plain = true;
        }
      } else if (entry is PaymentMenuGroup) {
        danger.addAll(entry.items.where((i) => i.destructive));
        final safe = entry.items.where((i) => !i.destructive).toList();
        if (safe.isNotEmpty) runs.add((entry.title, safe));
        plain = false;
      }
    }
    if (danger.isNotEmpty) runs.add((null, danger));
    final iconColumn = runs.any((r) => r.$2.any((i) => i.icon != null));
    Widget row(PaymentMenuItem item) {
      final enabled = actionOf(item) != null;
      // The sheet can outlive its header; it holds a GlobalKey until it
      // closes so the key never sits on two widgets (#163).
      return holdMenuSheetKey(
        item.key,
        MenuItemButton(
          key: item.key,
          leadingIcon: item.icon == null
              ? (iconColumn
                    ? SizedBox(width: PaymentIconSize.medium.resolve(context))
                    : null)
              : PaymentIcon(
                  item.icon,
                  color: item.destructive
                      ? PaymentTextColor.danger
                      : PaymentTextColor.secondary,
                ),
          style: MenuItemButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            padding: EdgeInsets.symmetric(horizontal: inset),
            foregroundColor: item.destructive
                ? theme.danger.foreground
                : theme.textPrimary,
            textStyle: type.label,
          ),
          onPressed: enabled ? () => Navigator.pop(context, item) : null,
          semanticsLabel: item.semanticLabel,
          // Long labels wrap inside the full-width row.
          overflowAxis: Axis.vertical,
          child: Text(item.label, softWrap: true),
        ),
      );
    }

    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(top: theme.space(PaymentSpace.related)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (title, items)) in runs.indexed) ...[
                    if (i > 0) const PaymentDivider(),
                    if (title != null)
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          inset,
                          theme.space(PaymentSpace.related),
                          inset,
                          theme.space(PaymentSpace.inline),
                        ),
                        child: Semantics(
                          header: true,
                          child: Text(title, style: type.caption),
                        ),
                      ),
                    for (final item in items) row(item),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              inset,
              theme.space(PaymentSpace.related),
              inset,
              0,
            ),
            child: PaymentButton(
              label: l10n.cancel,
              variant: PaymentButtonVariant.quiet,
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Deprecated alias of [PaymentMenu].
@Deprecated('Use PaymentMenu.')
typedef ActionMenu = PaymentMenu;

/// Deprecated alias of [PaymentMenuItem].
@Deprecated('Use PaymentMenuItem.')
typedef ActionMenuEntry = PaymentMenuItem;

/// Asks before an action that cannot be undone. Resolves to true only when
/// the person confirms; the scrim, swipe down, Back and Escape all resolve
/// to false.
///
/// On phones (window shortest side under 600 dp, so also in landscape; D92)
/// it is a bottom confirm sheet: title, message, then full-width actions
/// stacked top-down with the confirm action on top and Cancel below (D45).
/// On tablets it is a centred dialog
/// with one row of equal-width buttons, confirm trailing. Both use one 16 dp
/// inset at every text scale, so the layout never depends on label length.
///
/// For [destructive] actions the safe choice (cancel) receives focus first,
/// so Enter never confirms by accident.
Future<bool> showPaymentConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) => _showConfirm(
  context,
  builder: (context, compact) => _ConfirmContent(
    compact: compact,
    title: title,
    description: Text(message),
    confirmLabel: confirmLabel,
    cancelLabel: cancelLabel,
    destructive: destructive,
    onConfirm: () => Navigator.pop(context, true),
    onCancel: () => Navigator.pop(context, false),
  ),
);

/// Action labels for an open [showPaymentAsyncConfirmDialog].
class PaymentAsyncConfirmLabels {
  const PaymentAsyncConfirmLabels({
    required this.confirmLabel,
    this.pendingLabel,
  });

  /// Visible and spoken name of the confirm action.
  final String confirmLabel;

  /// Spoken status while the action is running. Defaults to localized working.
  final String? pendingLabel;
}

/// Presents confirmation with the same responsive layout and initial focus as
/// [showPaymentConfirmDialog], but keeps it open while the host runs [onConfirm].
///
/// [title] names the action. [description] is host content (including any
/// recovery message), with the kit's supporting body style by default.
/// [confirmLabel] names the operation and [cancelLabel] overrides localized
/// Cancel. [pendingLabel] is the spoken busy status; it defaults to the kit's
/// localized working label. For [destructive] actions, Cancel receives focus.
///
/// Pass [actionLabels] to update both labels while the prompt is open. Its
/// value takes precedence over the static labels, including a null pending
/// label. The host owns the listenable and must keep it alive until the
/// returned future completes. Updating labels does not invoke [onConfirm],
/// unlock the prompt, or change the action's variant.
///
/// Return `true` from [onConfirm] only when the host confirms success. Return
/// `false` to leave the prompt open and make the actions available again. The
/// host handles expected failures and decides whether another activation may
/// retry the operation or should only check its status. The kit never retries.
/// Unexpected exceptions are reported to Flutter and leave the prompt open.
///
/// The prompt uses the root navigator. While pending, repeat activation,
/// Cancel, scrim, Back and Escape cannot dismiss it. The async sheet does
/// not support swipe-to-dismiss.
/// The returned future is `true` only for confirmed success and `false` on
/// dismissal. A host that force-removes the route does not cancel the operation.
Future<bool> showPaymentAsyncConfirmDialog(
  BuildContext context, {
  required String title,
  required Widget description,
  required String confirmLabel,
  required Future<bool> Function() onConfirm,
  String? cancelLabel,
  String? pendingLabel,
  ValueListenable<PaymentAsyncConfirmLabels>? actionLabels,
  bool destructive = false,
}) => _showConfirm(
  context,
  enableDrag: false,
  useRootNavigator: true,
  builder: (context, compact) => _AsyncConfirm(
    builder: (pending, confirm, cancel) {
      Widget content(String label, String? busyLabel) => _ConfirmContent(
        compact: compact,
        title: title,
        description: description,
        confirmLabel: label,
        cancelLabel: cancelLabel,
        pendingLabel: busyLabel,
        destructive: destructive,
        pending: pending,
        onConfirm: confirm,
        onCancel: cancel,
      );

      return actionLabels == null
          ? content(confirmLabel, pendingLabel)
          : ValueListenableBuilder(
              valueListenable: actionLabels,
              builder: (_, labels, _) =>
                  content(labels.confirmLabel, labels.pendingLabel),
            );
    },
    onConfirm: onConfirm,
  ),
);

class _AsyncConfirm extends StatefulWidget {
  const _AsyncConfirm({required this.builder, required this.onConfirm});

  final Widget Function(
    bool pending,
    VoidCallback confirm,
    VoidCallback? cancel,
  )
  builder;
  final Future<bool> Function() onConfirm;

  @override
  State<_AsyncConfirm> createState() => _AsyncConfirmState();
}

class _AsyncConfirmState extends State<_AsyncConfirm>
    implements PopEntry<bool> {
  @override
  final ValueNotifier<bool> canPopNotifier = ValueNotifier(true);
  ModalRoute<bool>? _route;

  bool get _pending => !canPopNotifier.value;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of<bool>(context)!;
    if (route == _route) return;
    _route?.unregisterPopEntry(this);
    _route = route..registerPopEntry(this);
  }

  @override
  void dispose() {
    _route!.unregisterPopEntry(this);
    canPopNotifier.dispose();
    super.dispose();
  }

  @override
  void onPopInvoked(bool didPop) {}

  @override
  void onPopInvokedWithResult(bool didPop, bool? result) {}

  Future<void> _submit() async {
    final route = _route!;
    if (_pending || !route.isCurrent) return;
    // Lock Back and barrier taps before a rebuild (or host work) can happen.
    setState(() => canPopNotifier.value = false);
    final bool confirmed;
    try {
      confirmed = await widget.onConfirm();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'rakit_ui',
        ),
      );
      if (mounted && route.isActive) {
        setState(() => canPopNotifier.value = true);
      }
      return;
    }
    if (!mounted || !route.isActive) return;
    if (confirmed) {
      _close(true);
    } else {
      setState(() => canPopNotifier.value = true);
    }
  }

  void _cancel() {
    if (!_pending && _route!.isCurrent) {
      _close(false);
    }
  }

  void _close(bool result) {
    final route = _route!;
    final navigator = route.navigator!;
    // An ordinary pop could dismiss a covering route or consume local history.
    if (route.isCurrent && !route.willHandlePopInternally) {
      navigator.pop(result);
    } else {
      navigator.removeRoute(route, result);
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(_pending, _submit, _pending ? null : _cancel);
}

Future<bool> _showConfirm(
  BuildContext context, {
  required Widget Function(BuildContext context, bool compact) builder,
  bool enableDrag = true,
  bool useRootNavigator = false,
}) async {
  final bool? result;
  if (isCompact(context)) {
    result = await showKitBottomSheet<bool>(
      context: context,
      showDragHandle: false,
      enableDrag: enableDrag,
      reverseCurve: PaymentMotion.easeOut.flipped,
      useRootNavigator: useRootNavigator,
      builder: (context) {
        final theme = PaymentTheme.of(context);
        final inset = theme.space(PaymentSpace.group);
        return SafeArea(
          top: false,
          minimum: EdgeInsets.only(bottom: inset),
          child: Padding(
            padding: EdgeInsets.fromLTRB(inset, inset, inset, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (enableDrag) ...[
                  Container(
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: theme.tagBorderRadius,
                      color: theme.outline,
                    ),
                  ),
                  SizedBox(height: theme.space(PaymentSpace.block)),
                ],
                Flexible(child: builder(context, true)),
              ],
            ),
          ),
        );
      },
    );
  } else {
    // showDialog's mobile path, with a route that exits at `exit`.
    final navigator = Navigator.of(context, rootNavigator: true);
    result = await navigator.push(
      _ConfirmDialogRoute<bool>(
        context: context,
        motion: PaymentMotion.of(context),
        themes: InheritedTheme.capture(from: context, to: navigator.context),
        barrierColor:
            DialogTheme.of(context).barrierColor ??
            Theme.of(context).dialogTheme.barrierColor ??
            Colors.black54,
        builder: (context) {
          final theme = PaymentTheme.of(context);
          final inset = theme.space(PaymentSpace.group);
          return Dialog(
            backgroundColor: theme.surface,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: theme.sheetBorderRadius,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Padding(
                padding: EdgeInsets.all(inset),
                child: builder(context, false),
              ),
            ),
          );
        },
      ),
    );
  }
  return result ?? false;
}

class _ConfirmContent extends StatelessWidget {
  const _ConfirmContent({
    required this.compact,
    required this.title,
    required this.description,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
    required this.onConfirm,
    required this.onCancel,
    this.pending = false,
    this.pendingLabel,
  });

  final bool compact;
  final String title;
  final Widget description;
  final String confirmLabel;
  final String? cancelLabel;
  final bool destructive;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final bool pending;
  final String? pendingLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final type = PaymentType.of(context);
    final gap = theme.space(PaymentSpace.related);
    final confirm = PaymentButton(
      label: confirmLabel,
      variant: destructive
          ? PaymentButtonVariant.destructive
          : PaymentButtonVariant.primary,
      autofocus: !destructive,
      busy: pending,
      busyLabel: pendingLabel,
      onPressed: pending ? null : onConfirm,
    );
    final cancel = PaymentButton(
      label: cancelLabel ?? PaymentLocalizations.of(context).cancel,
      variant: PaymentButtonVariant.secondary,
      autofocus: destructive,
      onPressed: onCancel,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(header: true, child: Text(title, style: type.title)),
                SizedBox(height: theme.space(PaymentSpace.inline)),
                DefaultTextStyle.merge(
                  style: type
                      .bodyFor(context)
                      .copyWith(color: theme.textSecondary),
                  child: description,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: theme.space(PaymentSpace.section)),
        if (compact)
          PaymentButtonGroup(
            direction: Axis.vertical,
            children: [confirm, cancel],
          )
        else
          Row(
            children: [
              Expanded(child: cancel),
              SizedBox(width: gap),
              Expanded(child: confirm),
            ],
          ),
      ],
    );
  }
}

// The wide confirm dialog's route. The SDK's DialogRoute takes only the
// enter duration from its AnimationStyle and reuses it for the exit, so
// this one also overrides the exit. Both are zero under reduced motion.
class _ConfirmDialogRoute<T> extends DialogRoute<T> {
  _ConfirmDialogRoute({
    required super.context,
    required super.builder,
    required super.themes,
    required super.barrierColor,
    required PaymentMotion motion,
  }) : _exit = motion.exit,
       super(
         traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
         animationStyle: motion.reduced
             ? AnimationStyle.noAnimation
             : AnimationStyle(
                 duration: motion.enter,
                 reverseDuration: motion.exit,
                 curve: PaymentMotion.easeOut,
                 reverseCurve: PaymentMotion.easeOut.flipped,
               ),
       );

  final Duration _exit;

  @override
  Duration get reverseTransitionDuration => _exit;
}

/// Controls one toast from [showPaymentToast].
class PaymentToastController {
  PaymentToastController._(
    this._state,
    this._hasAction,
    this._waitForUser,
    this._messenger,
  );
  final ScaffoldMessengerState _messenger;
  final _done = Completer<void>();
  bool _superseded = false;
  bool _left = false;
  final ValueNotifier<_ToastState> _state;
  final bool _hasAction;
  final bool _waitForUser;
  late final ScaffoldFeatureController<SnackBar, SnackBarClosedReason> _feature;
  Timer? _timer;
  bool _visible = false;
  bool _closed = false;
  bool _dismissRequested = false;

  /// Completes when the toast leaves the screen, or when a newer toast or a
  /// motion change drops it before it shows.
  /// A host-cleared waiting toast completes when a later kit toast reaches the
  /// front. If the messenger is disposed while only host bars are mounted,
  /// waiting kit toasts have no disposal callback; their futures may stay open.
  Future<void> get closed => _done.future;

  /// Replaces the entire state in place and restarts its reading time.
  void update(
    String message, {
    StatusTone tone = StatusTone.neutral,
    bool pending = false,
  }) {
    if (_closed) return;
    _state.value = _ToastState(message, tone, pending);
    _schedule();
  }

  /// Safe before visibility, after closing, and when called repeatedly.
  void dismiss() {
    if (_closed) return;
    if (!_visible) {
      _dismissRequested = true;
      return;
    }
    _timer?.cancel();
    _feature.close();
  }

  void _dismissFromCloseIcon() {
    if (_closed) return;
    _timer?.cancel();
    _messenger.hideCurrentSnackBar(reason: SnackBarClosedReason.dismiss);
  }

  void _detach() {
    _timer?.cancel();
    _closed = true;
    // I5: closing and disposal may meet; complete exactly once.
    if (!_done.isCompleted) _done.complete();
  }

  void _supersede() {
    _superseded = true;
    _timer?.cancel();
    _closed = true;
  }

  void _leave() {
    if (_left || _done.isCompleted || !_messenger.mounted) return;
    _left = true;
    _messenger.removeCurrentSnackBar(reason: SnackBarClosedReason.hide);
  }

  void _onVisible() {
    if (_closed || _visible) return;
    // Reaching the front proves all older kit bars have left the SDK queue,
    // including waiting bars silently dropped by a host's clearSnackBars().
    final queue = _toastQueues[_messenger];
    if (queue != null) {
      final older = queue.open.takeWhile((toast) => toast != this).toList();
      for (final toast in older) {
        toast._detach();
        queue.open.remove(toast);
      }
    }
    _visible = true;
    if (_dismissRequested) {
      dismiss();
    } else {
      _schedule();
    }
  }

  void _schedule() {
    _timer?.cancel();
    if (_closed ||
        !_visible ||
        _state.value.pending ||
        (_hasAction && _waitForUser)) {
      return;
    }
    final words = _state.value.message.trim().split(RegExp(r'\s+')).length;
    final ms = (1000 + 300 * words).clamp(_hasAction ? 6000 : 4000, 10000);
    _timer = Timer(Duration(milliseconds: ms), dismiss);
  }
}

class _ToastState {
  const _ToastState(this.message, this.tone, this.pending);
  final String message;
  final StatusTone tone;
  final bool pending;
}

/// Short feedback after an action. Failures requiring a fix use [PaymentBanner].
/// Neutral, success, warning, or pending. Reading time is 4–10 seconds,
/// at least 6 with an action; pending and accessible actions never time out.
/// The newest toast wins: showing one replaces the kit toast on screen and
/// drops any kit toast still waiting (D77). When reduced motion changes, the
/// whole snack bar queue is cleared first, host snack bars included (D78).
/// The toast takes its look from the themes around [context]: themes scoped
/// below the [ScaffoldMessenger] are captured once when it shows, and app
/// themes above the messenger stay live only where no captured theme shadows
/// them; a captured Material Theme freezes its full ThemeData (D103).
PaymentToastController showPaymentToast(
  BuildContext context, {
  required String message,
  StatusTone tone = StatusTone.neutral,
  bool pending = false,
  String? actionLabel,
  VoidCallback? onAction,
}) => _showToast(
  context,
  message: message,
  tone: tone,
  pending: pending,
  actionLabel: actionLabel,
  onAction: onAction,
);

/// Deprecated wrapper of [showPaymentToast] returning the Material controller.
@Deprecated('Use showPaymentToast.')
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showPaymentSnackBar(
  BuildContext context, {
  required String message,
  StatusTone tone = StatusTone.neutral,
  String? actionLabel,
  VoidCallback? onAction,
}) => _showToast(
  context,
  message: message,
  tone: tone,
  actionLabel: actionLabel,
  onAction: onAction,
)._feature;

final _toastQueues = Expando<_ToastQueue>();

// The messenger's one snack bar animation under reduced motion (D89). At
// zero, hiding a bar dismisses it synchronously and starts the waiting bar,
// which completes before the SDK clears the old reading timer: debug builds
// fail `_snackBarTimer == null` (#126). Both directions need it, because the
// screen-reader hide jumps straight to zero. 1 µs is shorter than any frame,
// so no in-between value is ever painted.
const _reducedSnackBar = Duration(microseconds: 1);
const _reducedSnackBarStyle = AnimationStyle(
  duration: _reducedSnackBar,
  reverseDuration: _reducedSnackBar,
);

class _ToastQueue {
  final open = <PaymentToastController>[];
  bool? reduced;
}

PaymentToastController _showToast(
  BuildContext context, {
  required String message,
  StatusTone tone = StatusTone.neutral,
  bool pending = false,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final theme = PaymentTheme.of(context);
  final motion = PaymentMotion.of(context);
  final hasAction = actionLabel != null && onAction != null;
  final messenger = ScaffoldMessenger.of(context);
  final controller = PaymentToastController._(
    ValueNotifier(_ToastState(message, tone, pending)),
    hasAction,
    MediaQuery.maybeAccessibleNavigationOf(context) ?? false,
    messenger,
  );
  final queue = _toastQueues[messenger] ??= _ToastQueue();
  final older = List.of(queue.open);
  // I1: only the newest controller stays live on this messenger.
  for (final toast in older) {
    toast._supersede();
  }
  if (queue.reduced != motion.reduced) {
    // I3: empty the SDK queue before changing its shared animation style,
    // including the first kit style replacing the SDK default (D78).
    for (var i = 0; i < older.length; i++) {
      messenger.removeCurrentSnackBar(reason: SnackBarClosedReason.hide);
    }
    messenger
      ..clearSnackBars()
      ..removeCurrentSnackBar(reason: SnackBarClosedReason.hide);
    queue.open.clear();
    // I6: mark dropped bars done synchronously so a scheduled _leave cannot
    // remove the new toast. The SDK never completes dropped waiting bars.
    for (final toast in older) {
      toast._detach();
    }
  } else if (motion.reduced) {
    messenger.removeCurrentSnackBar(reason: SnackBarClosedReason.hide);
  } else {
    messenger.hideCurrentSnackBar();
  }
  queue.reduced = motion.reduced;
  // D95: a toast floats `group` above a pinned kit footer on screen instead
  // of covering its actions. The lift is only the overlap left after the
  // scaffold's own placement, read once, when the toast shows.
  final gap = theme.space(PaymentSpace.group);
  final lift = PinnedFooterRegistry.lift(messenger);
  // D103: the pill follows the themes where the toast was shown, like the
  // sheets. The messenger renders it outside any feature-scoped Theme, so the
  // themes between the caller and the messenger are captured once here. App
  // themes above the messenger stay live unless the captured ThemeData
  // shadows them, including any app values copied into that scope.
  final themes = InheritedTheme.capture(from: context, to: messenger.context);
  final callerMaterialTheme = _themeBetween(context, messenger.context);
  controller._feature = messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      persist: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      showCloseIcon: false,
      shape: const RoundedRectangleBorder(),
      margin: EdgeInsets.fromLTRB(gap, 0, gap, gap + lift),
      padding: EdgeInsets.zero,
      onVisible: controller._onVisible,
      content: themes.wrap(
        _ToastContent(
          controller: controller,
          callerMaterialTheme: callerMaterialTheme,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
      ),
    ),
    snackBarAnimationStyle: motion.reduced
        ? _reducedSnackBarStyle
        : AnimationStyle(duration: motion.enter, reverseDuration: motion.exit),
  );
  queue.open.add(controller);
  controller._feature.closed.then((_) {
    queue.open.remove(controller);
    controller._detach();
  });
  return controller;
}

// Whether a Material [Theme] sits between [from] and its messenger [to]. Its
// capture then replaces SnackBar's inverted Material 2 theme in the content.
bool _themeBetween(BuildContext from, BuildContext to) {
  var found = false;
  from.visitAncestorElements((element) {
    if (element == to) return false;
    if (element.widget is Theme) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}

class _ToastContent extends StatefulWidget {
  const _ToastContent({
    required this.controller,
    required this.callerMaterialTheme,
    this.actionLabel,
    this.onAction,
  });
  final PaymentToastController controller;
  final String? actionLabel;
  final VoidCallback? onAction;

  // The caller's uninverted Material theme was captured (D103).
  final bool callerMaterialTheme;
  @override
  State<_ToastContent> createState() => _ToastContentState();
}

class _ToastContentState extends State<_ToastContent>
    with WidgetsBindingObserver {
  // Keeps the row, and the action's state, when reduced motion turns on or
  // off and the AnimatedSize around it comes or goes.
  final _row = GlobalKey();
  late final bool _leave;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _leave = widget.controller._superseded;
    // A zero-duration entrance completes before SnackBar attaches its status
    // listener. Check the mounted bar too, so dismissal and reading time work.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // I2: a superseded waiting bar leaves before its first visible frame.
      if (_leave) {
        widget.controller._leave();
        return;
      }
      final bar = context.findAncestorWidgetOfExactType<SnackBar>();
      if (bar?.animation?.isCompleted ?? false) widget.controller._onVisible();
    });
  }

  // iOS Reduce Motion isn't part of MediaQueryData, so nothing above
  // rebuilds this when it turns on mid-update.
  @override
  void didChangeAccessibilityFeatures() => setState(() {});

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = widget.controller;
    // I4: one Scaffold copy disappearing must not detach a messenger's toast.
    // If only host bars were mounted at messenger disposal, no kit content
    // has a dispose callback. Waiting kit futures can remain open in that case.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!controller._messenger.mounted) {
        final queue = _toastQueues[controller._messenger];
        if (queue != null) {
          for (final toast in queue.open) {
            toast._detach();
          }
          queue.open.clear();
        }
      }
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_leave) {
      return const ExcludeSemantics(child: SizedBox.shrink());
    }
    final theme = PaymentTheme.of(context);
    final type = PaymentType.of(context);
    final motion = PaymentMotion.of(context);
    final iconSize = PaymentIconSize.medium.resolve(context);
    final snackBarTheme = SnackBarTheme.of(context);
    // The kit has no close-icon override; both SDK defaults are false.
    final showCloseIcon = snackBarTheme.showCloseIcon ?? false;
    final materialTheme = Theme.of(context);
    final endPadding = widget.controller._hasAction
        ? theme.space(PaymentSpace.related)
        : theme.space(PaymentSpace.group);
    return ValueListenableBuilder<_ToastState>(
      valueListenable: widget.controller._state,
      builder: (context, state, _) {
        final glyph = KeyedSubtree(
          key: ValueKey(state.pending ? null : state.tone),
          child: state.pending
              ? PaymentSpinner(size: PaymentSize.small, color: theme.surface)
              : Icon(
                  toneIcon(state.tone),
                  size: iconSize,
                  color: theme.surface,
                ),
        );
        // The themed close button stays in the first-line band, also when
        // the action wraps under the message (D80, D88).
        final close = showCloseIcon
            ? Padding(
                // Match SnackBar's explicit-padding close-icon margin.
                padding: EdgeInsets.symmetric(horizontal: endPadding / 12),
                child: IconButton(
                  key: StandardComponentType.closeButton.key,
                  icon: const Icon(Icons.close),
                  iconSize: 24,
                  color:
                      snackBarTheme.closeIconColor ??
                      (materialTheme.useMaterial3
                          ? materialTheme.colorScheme.onInverseSurface
                          // The SDK's M2 default is the uninverted
                          // onSurface: SnackBar's inverted surface, or a
                          // captured caller theme's own onSurface.
                          : widget.callerMaterialTheme
                          ? materialTheme.colorScheme.onSurface
                          : materialTheme.colorScheme.surface),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: widget.controller._dismissFromCloseIcon,
                ),
              )
            : null;
        final row = KeyedSubtree(
          key: _row,
          child: DefaultTextStyle(
            style: type.label.copyWith(color: theme.surface),
            // The message keeps 4 pt above and below, so the icon and the
            // action centre on its first line inside that padding (#46).
            child: FirstLineRow(
              line:
                  PaymentType.firstLineHeight(context) +
                  2 * theme.space(PaymentSpace.inline),
              gap: theme.space(PaymentSpace.block),
              trailingGap: theme.space(PaymentSpace.related),
              // At large text the action takes its own line under the
              // message when the message doesn't fit on one line beside it;
              // at any size it does so before a word would break (D88).
              wrap: PaymentType.isLarge(context)
                  ? FirstLineWrap.whenTextWraps
                  : FirstLineWrap.whenWordsBreak,
              end: close,
              leading: ExcludeSemantics(
                child: SizedBox.square(
                  dimension: iconSize,
                  child: Center(
                    // The glyph holds no state, so reduced motion drops the
                    // switcher, and with it a cross-fade already running.
                    child: motion.reduced
                        ? glyph
                        : AnimatedSwitcher(
                            duration: motion.quick,
                            transitionBuilder: PaymentMotion.fadeScale,
                            child: glyph,
                          ),
                  ),
                ),
              ),
              text: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: theme.space(PaymentSpace.inline),
                ),
                child: Text(state.message),
              ),
              trailing: widget.actionLabel != null && widget.onAction != null
                  ? PaymentFocusRing(
                      radius: theme.controlBorderRadius,
                      color: theme.surface,
                      child: TextButton(
                        onPressed: () {
                          widget.controller.dismiss();
                          widget.onAction!();
                        },
                        style: PaymentFocusRing.withoutFocusFill(
                          TextButton.styleFrom(
                            foregroundColor: theme.surface,
                            textStyle: type.label.copyWith(
                              fontWeight: type.heading.fontWeight,
                            ),
                            minimumSize: const Size(48, 48),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.standard,
                            padding: EdgeInsets.symmetric(
                              horizontal: theme.space(PaymentSpace.block),
                            ),
                          ),
                        ),
                        child: Text(widget.actionLabel!),
                      ),
                    )
                  : null,
            ),
          ),
        );
        // AnimatedSize can't run at zero duration (it re-dirties its own
        // layout), so reduced motion leaves it out and the height changes
        // at once.
        final content = motion.reduced
            ? row
            : AnimatedSize(
                duration: motion.enter,
                curve: PaymentMotion.easeInOut,
                alignment: Alignment.topCenter,
                child: row,
              );
        return Material(
          color: theme.textPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: theme.controlBorderRadius,
          ),
          clipBehavior: Clip.hardEdge,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              theme.space(PaymentSpace.group),
              theme.space(PaymentSpace.related),
              endPadding,
              theme.space(PaymentSpace.related),
            ),
            child: content,
          ),
        );
      },
    );
  }
}

/// A titled section whose body can be shown or hidden.
///
/// Works uncontrolled ([initiallyExpanded]) or controlled ([expanded] plus
/// [onExpandedChanged]). Hidden content is removed from the tree, so it is
/// never reachable by Tab or a screen reader. Do not hide fees here: the
/// payment summary keeps every fee visible by design.
class PaymentAccordionItem extends StatefulWidget {
  const PaymentAccordionItem({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    @Deprecated('Use media: PaymentIcon(icon).') this.leading,
    this.media,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpandedChanged,
    this.actions = const [],
  });

  /// actions for this section.
  final List<Widget> actions;

  /// title for this section.
  final String title;

  /// subtitle for this section.
  final String? subtitle;

  /// Header icon or image.
  final Widget? media;

  /// Legacy header glyph; use media.
  @Deprecated('Use media: PaymentIcon(icon).')
  final IconData? leading;

  /// child for this section.
  final Widget child;

  /// Controlled state. When null the section keeps its own state.
  final bool? expanded;

  /// initiallyExpanded for this section.
  final bool initiallyExpanded;

  /// onExpandedChanged for this section.
  final ValueChanged<bool>? onExpandedChanged;

  @override
  State<PaymentAccordionItem> createState() => _PaymentAccordionItemState();
}

class _PaymentAccordionItemState extends State<PaymentAccordionItem>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late bool _expanded = widget.initiallyExpanded;

  // One controller drives the height and the fade, so the content leaves
  // the way it came and a tap mid-collapse turns it around. Its value is the
  // displayed reveal itself, not a linear progress a curve sits on, so a
  // reversal can carry the visible velocity into a spring (D126).
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(vsync: this, value: _isExpanded ? 1 : 0)
      ..addStatusListener(_onStatus);
  }

  // iOS Reduce Motion isn't part of MediaQueryData, so nothing above
  // rebuilds this when it turns on mid-animation.
  @override
  void didChangeAccessibilityFeatures() => setState(() {});

  @override
  void didUpdateWidget(PaymentAccordionItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.expanded ?? _expanded) != _isExpanded) _animate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  // The content leaves the tree once it is fully closed.
  void _onStatus(AnimationStatus status) {
    if (status.isDismissed && mounted) setState(() {});
  }

  // Same trade the SDK's fling makes: end on position alone, then snap the
  // last percent exactly, so the ticker stops when the motion is already
  // invisible instead of trailing an asymptotic tail.
  static const _kReversalTolerance = Tolerance(
    distance: 0.01,
    velocity: double.infinity,
  );

  // Opens at enter and closes at exit; jumps under reduced motion (D66).
  // From rest the reveal plays the same curves as before: easeOut going in,
  // the flipped easeOut going out. Interrupting a running reveal reverses
  // through a critically damped spring that keeps the displayed velocity, so
  // the height and fade slow, turn and settle as one movement instead of
  // snapping to a new speed (D126). The spring takes the matching enter or
  // exit duration, so a reversal settles inside the same 300 ms budget.
  void _animate() {
    final motion = PaymentMotion.of(context);
    if (motion.reduced) {
      _controller.value = _isExpanded ? 1 : 0;
      return;
    }
    final target = _isExpanded ? 1.0 : 0.0;
    if (_controller.isAnimating) {
      final spring = SpringSimulation(
        SpringDescription.withDurationAndBounce(
          duration: target == 1 ? motion.enter : motion.exit,
          bounce: 0,
        ),
        _controller.value,
        target,
        _controller.velocity,
        snapToEnd: true,
      )..tolerance = _kReversalTolerance;
      if (target == 1) {
        _controller.animateWith(spring);
      } else {
        _controller.animateBackWith(spring);
      }
      return;
    }
    if (target == 1) {
      _controller.animateTo(
        1,
        duration: motion.enter * (1 - _controller.value),
        curve: PaymentMotion.easeOut,
      );
    } else {
      _controller.animateBack(
        0,
        duration: motion.exit * _controller.value,
        curve: PaymentMotion.easeOut.flipped,
      );
    }
  }

  // ignore: deprecated_member_use_from_same_package
  Widget? get _media =>
      widget.media ??
      (widget.leading == null
          ? null
          : PaymentIcon(widget.leading!, color: PaymentTextColor.secondary));

  bool get _isExpanded => widget.expanded ?? _expanded;

  void _toggle() {
    final next = !_isExpanded;
    if (widget.expanded == null) {
      setState(() => _expanded = next);
      _animate();
    }
    widget.onExpandedChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.actions.where((a) => a is! PaymentMenu).length <= 2 &&
          widget.actions.whereType<PaymentMenu>().length <= 1 &&
          widget.actions.every(
            (a) =>
                a is PaymentMenu ||
                (a is PaymentButton &&
                    a.size == PaymentSize.small &&
                    a.width == PaymentWidth.hug),
          ),
      'Accordion actions need up to two small hug buttons and one menu.',
    );
    final theme = PaymentTheme.of(context);
    final l10n = PaymentLocalizations.of(context);
    final motion = PaymentMotion.of(context);
    final type = PaymentType.of(context);
    // ignore: deprecated_member_use_from_same_package
    assert(widget.media == null || widget.leading == null);
    assert(
      widget.media == null ||
          widget.media is PaymentIcon ||
          widget.media is PaymentImage,
    );
    final open = _isExpanded;
    // Reduced motion turned on mid-animation: end it now.
    if (motion.reduced && _controller.isAnimating) {
      _controller.value = open ? 1 : 0;
    }
    const chevron = PaymentIcon(
      Icons.expand_more,
      color: PaymentTextColor.secondary,
    );
    // Flat: no box, only a hairline under the section, so consecutive
    // sections read as one ruled list.
    final header = Semantics(
      button: true,
      expanded: open,
      hint: open ? l10n.collapse : l10n.expand,
      child: PaymentFocusRing(
        radius: BorderRadius.zero,
        child: InkWell(
          focusColor: Colors.transparent,
          onTap: _toggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: theme.space(PaymentSpace.block),
              ),
              // Media and chevron centre on the title's first line, so a
              // header that wraps at large text keeps them beside it (#61).
              child: FirstLineRow(
                leading: _media is PaymentImage
                    ? SizedBox.square(dimension: kMediaTile, child: _media)
                    : _media,
                gap: theme.space(PaymentSpace.block),
                text: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: type.heading),
                    if (widget.subtitle != null)
                      Text(widget.subtitle!, style: type.caption),
                  ],
                ),
                trailingGap: theme.space(PaymentSpace.related),
                // Rotation is a transform: no layout, no repaint of the
                // row. 150 ms, the same as other state changes. A turn
                // already running would finish at its old speed, so under
                // reduced motion the chevron turns at once.
                trailing: motion.reduced
                    ? RotatedBox(quarterTurns: open ? 2 : 0, child: chevron)
                    : AnimatedRotation(
                        turns: open ? 0.5 : 0,
                        duration: motion.quick,
                        curve: PaymentMotion.easeOut,
                        child: chevron,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.outline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.actions.isEmpty)
            header
          else
            // A button row: quiet actions keep their centred labels (#65).
            TextActionEdge.none(
              child: LayoutBuilder(
                builder: (context, box) =>
                    box.maxWidth < 400 || PaymentType.isLarge(context)
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header,
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: theme.space(PaymentSpace.related),
                            ),
                            child: Wrap(
                              spacing: theme.space(PaymentSpace.related),
                              runSpacing: theme.space(PaymentSpace.related),
                              children: widget.actions,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: header),
                          SizedBox(width: theme.space(PaymentSpace.related)),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final (i, action)
                                  in widget.actions.indexed) ...[
                                if (i > 0)
                                  SizedBox(
                                    width: theme.space(PaymentSpace.related),
                                  ),
                                action,
                              ],
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          // The height eases so the content below does not jump, and the
          // content fades with it. It stays while it collapses, out of
          // reach of taps, Tab and screen readers, and leaves the tree once
          // closed. The tree keeps one shape in every mode, so turning
          // reduced motion on keeps the content's state.
          if (!_controller.isDismissed)
            ExcludeFocus(
              excluding: !open,
              child: ExcludeSemantics(
                excluding: !open,
                child: IgnorePointer(
                  ignoring: !open,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) => ClipRect(
                      // Clipped only while it moves, so focus rings show
                      // at rest.
                      clipBehavior: _controller.value < 1
                          ? Clip.hardEdge
                          : Clip.none,
                      child: Align(
                        alignment: Alignment.topCenter,
                        heightFactor: _controller.value,
                        child: child,
                      ),
                    ),
                    child: FadeTransition(
                      opacity: _controller,
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: theme.space(PaymentSpace.group),
                        ),
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A ruled list of disclosure items; items own their hairlines.
class PaymentAccordion extends StatelessWidget {
  const PaymentAccordion({super.key, required this.children});
  final List<PaymentAccordionItem> children;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: children,
  );
}

/// Deprecated alias of [PaymentAccordionItem].
@Deprecated('Use PaymentAccordionItem.')
typedef ExpandableSection = PaymentAccordionItem;

/// Placeholder blocks shaped like the content that is loading.
///
/// Deliberately static: a shimmer repaints every frame for as long as the
/// load takes and says nothing a still placeholder doesn't. Announced once as
/// "Loading" instead of as empty boxes.
class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton({
    super.key,
    this.rows = 3,
    this.leading = true,
    this.semanticLabel,
  }) : columns = null;

  /// Table placeholders collapse to list rows on narrow surfaces.
  const LoadingSkeleton.table({
    super.key,
    this.rows = 5,
    this.columns = 3,
    this.semanticLabel,
  }) : leading = false,
       assert(columns != null && columns >= 2);

  /// Table column count, or null for a list placeholder.
  final int? columns;

  /// Number of placeholder rows.
  final int rows;

  /// Shows a small square before each row, where a row's icon would be.
  final bool leading;

  /// Spoken loading description, defaulting to localized Loading.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final type = PaymentType.of(context);
    final l10n = PaymentLocalizations.of(context);
    // The outline tone stays visible on the page surface in light and dark
    // (#61-4).
    final fill = theme.outline;
    Widget bar(double widthFactor, double height) => FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: theme.tagBorderRadius,
        ),
      ),
    );
    if (columns != null) {
      return LayoutBuilder(
        builder: (context, k) {
          if (tableIsNarrow(context, k)) {
            return LoadingSkeleton(
              rows: rows,
              leading: false,
              semanticLabel: semanticLabel,
            );
          }
          final height =
              PaymentType.firstLineHeight(context) +
              2 * theme.space(PaymentSpace.block);
          return Semantics(
            label: semanticLabel ?? l10n.loading,
            container: true,
            child: ExcludeSemantics(
              child: Column(
                children: [
                  for (var r = 0; r <= rows; r++)
                    Container(
                      height: height < 48 ? 48 : height,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: theme.outline),
                        ),
                      ),
                      child: Row(
                        children: [
                          for (var c = 0; c < columns!; c++)
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.all(
                                  theme.space(PaymentSpace.related),
                                ),
                                child: bar(0.5, r == 0 ? 10 : 14),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    }
    return Semantics(
      label: semanticLabel ?? l10n.loading,
      container: true,
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (var i = 0; i < rows; i++)
              // The geometry of a two-line PaymentListItem: block padding,
              // a 20 dp icon on the first line, bars centred in the label
              // and caption lines, so text does not move on load (#46).
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: theme.space(PaymentSpace.block),
                ),
                child: FirstLineRow(
                  leading: leading
                      ? Container(
                          width: PaymentIconSize.medium.resolve(context),
                          height: PaymentIconSize.medium.resolve(context),
                          decoration: BoxDecoration(
                            color: fill,
                            borderRadius: theme.tagBorderRadius,
                          ),
                        )
                      : null,
                  gap: theme.space(PaymentSpace.block),
                  text: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: lineHeightOf(context, type.label),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: bar(i.isEven ? 0.7 : 0.55, 14),
                        ),
                      ),
                      SizedBox(
                        height: lineHeightOf(context, type.caption),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: bar(0.4, 10),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Empty, error and "nothing matches" states: what happened, one line on
/// why, and at most one way forward. Compact and left-aligned, so it reads
/// as part of the list it replaces rather than as an illustration.
/// Padded by `group` (16) above and below.
///
/// [StateMessageLayout.stacked] centres a larger icon above the text, for a
/// panel that holds nothing else, such as an empty order on a tablet.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.tone = StatusTone.neutral,
    this.actionLabel,
    this.onAction,
    this.layout = StateMessageLayout.inline,
  });

  /// Inline (the default) reads as part of a list; stacked fills a panel.
  final StateMessageLayout layout;

  final IconData icon;
  final String title;
  final String? message;

  /// [StatusTone.danger] announces the message when it appears. The headline
  /// carries the meaning, so the icon stays muted in every tone.
  final StatusTone tone;
  final String? actionLabel;
  final FutureOr<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final type = PaymentType.of(context);
    final stacked = layout == StateMessageLayout.stacked;
    final align = stacked ? TextAlign.center : null;
    final text = <Widget>[
      Text(title, style: type.heading, textAlign: align),
      if (message != null) ...[
        SizedBox(height: theme.space(PaymentSpace.inline)),
        Text(
          message!,
          textAlign: align,
          style: type.bodyFor(context).copyWith(color: theme.textSecondary),
        ),
      ],
      // Inside a module the action hugs its label (D59, #61-5).
      if (actionLabel != null && onAction != null) ...[
        SizedBox(height: theme.space(PaymentSpace.block)),
        PaymentButton(
          label: actionLabel!,
          variant: PaymentButtonVariant.secondary,
          width: PaymentWidth.hug,
          onPressed: onAction,
        ),
      ],
    ];
    if (stacked) {
      return Semantics(
        container: true,
        liveRegion: tone == StatusTone.danger,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: theme.space(PaymentSpace.group),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: PaymentIcon(
                  icon,
                  size: PaymentIconSize.large,
                  color: PaymentTextColor.secondary,
                ),
              ),
              SizedBox(height: theme.space(PaymentSpace.block)),
              ...text,
            ],
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      liveRegion: tone == StatusTone.danger,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: theme.space(PaymentSpace.group),
        ),
        child: FirstLineRow(
          leading: ExcludeSemantics(
            child: PaymentIcon(icon, color: PaymentTextColor.secondary),
          ),
          gap: theme.space(PaymentSpace.block),
          text: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: text,
          ),
        ),
      ),
    );
  }
}

/// How a [StateMessage] arranges its icon and text.
enum StateMessageLayout {
  /// Icon beside start-aligned text, as part of the list it replaces.
  inline,

  /// A larger icon centred above centred text, for an otherwise empty panel.
  stacked,
}
