import 'package:flutter/widgets.dart';

import 'motion_swap.dart';

/// Motion tokens shared by the kit.
///
/// Motion here is feedback only: a press was heard, a status changed, a step
/// moved forward. Durations stay under 300 ms, exits are faster than enters,
/// and everything collapses to [Duration.zero] when the platform or host asks
/// for reduced motion.
@immutable
class PaymentMotion {
  const PaymentMotion._(this.reduced);

  /// Reads reduced motion from both places it can come from:
  /// [MediaQueryData.disableAnimations] (a host override, or Android's
  /// "Remove animations") and [AccessibilityFeatures.reduceMotion], the only
  /// flag iOS sets for Reduce Motion. `MediaQueryData` doesn't carry the
  /// second one, so a widget sees an OS change on its next rebuild.
  factory PaymentMotion.of(BuildContext context) {
    final features = View.maybeOf(
      context,
    )?.platformDispatcher.accessibilityFeatures;
    // `??` binds looser than `||`, so both reads keep their parentheses.
    return PaymentMotion._(
      (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
          (features?.reduceMotion ?? false),
    );
  }

  /// True when animations should not play at all, under either flag.
  final bool reduced;

  /// Strong ease-out: movement starts immediately, so it reads as response.
  static const Curve easeOut = Cubic(0.23, 1, 0.32, 1);

  /// For elements already on screen that change size or position.
  static const Curve easeInOut = Cubic(0.77, 0, 0.175, 1);

  /// iOS-like drawer curve for sheets and side panels that travel further.
  static const Curve drawer = Cubic(0.32, 0.72, 0, 1);

  Duration _d(int ms) => reduced ? Duration.zero : Duration(milliseconds: ms);

  /// Press feedback and color changes.
  Duration get press => _d(100);

  /// Selection, hover-like and color/border changes.
  Duration get quick => _d(150);

  /// A status or content swap entering.
  Duration get enter => _d(220);

  /// The matching exit, roughly 30% faster than [enter].
  Duration get exit => _d(150);

  /// Bottom sheets and side panels: larger surfaces get a little longer.
  Duration get sheetEnter => _d(280);

  /// The matching sheet exit.
  Duration get sheetExit => _d(200);

  /// Scale applied while a compact control is held down. Full-width buttons
  /// do not scale.
  double get pressedScale => reduced ? 1 : 0.96;

  /// Scale applied while a card or tile, such as a product tile, is held
  /// down. Larger surfaces move less: at 0.98 a 160 dp tile's edges move
  /// about 1.6 dp, close to what [pressedScale] moves a 48 dp control.
  double get surfacePressedScale => reduced ? 1 : 0.98;

  /// Fade plus a slight scale-up from 0.95, never from nothing.
  static Widget fadeScale(Widget child, Animation<double> animation) {
    final curved = _eased(animation);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.95, end: 1).animate(curved),
        child: child,
      ),
    );
  }

  // AnimatedSwitcher runs its transitionBuilder on every child update. A
  // CurvedAnimation would add a status listener to the parent each time
  // (#116); a driven CurveTween registers listeners only while they're used.
  static Animation<double> _eased(Animation<double> animation) =>
      animation.drive(CurveTween(curve: easeOut));

  /// Fade plus a fixed 8 dp rise, on every screen size, used when a flow
  /// moves to its next step. Pass `back: true` when the flow moves back: the
  /// content fades only, with no rise, so going back never looks like going
  /// forward.
  static Widget fadeRise(
    Widget child,
    Animation<double> animation, {
    bool back = false,
  }) {
    final curved = _eased(animation);
    return FadeTransition(
      opacity: curved,
      child: AnimatedBuilder(
        animation: curved,
        builder: (context, child) => Transform.translate(
          offset: back ? Offset.zero : Offset(0, _rise * (1 - curved.value)),
          child: child,
        ),
        child: child,
      ),
    );
  }

  static const double _rise = 8;

  /// Swaps full-width content, such as a status header, with a fade only:
  /// [enter] in, [exit] out, and the height eased over [enter] on
  /// [easeInOut], so the content below glides instead of jumping. All of it
  /// is instant under reduced motion. Give each state's [child] its own key.
  ///
  /// It never scales: scaling a full-width slab moves its edges and reads as
  /// a lurch. Use [fadeScale] for compact elements only. The leaving child
  /// takes no taps and can't hold focus ([topLayout]). Painting is clipped
  /// to the eased height only while it grows; at rest nothing is clipped,
  /// focus rings included. If reduced motion turns on mid-swap, the swap
  /// ends on the next frame.
  Widget fullWidthSwap(Widget child) => MotionSwap(child: child);

  /// Layout for swaps: outgoing children keep painting while they fade but
  /// take no taps, are hidden from screen readers and are left out of
  /// keyboard focus, so a leaving "Pay" button can never be pressed. A
  /// control that has focus when it starts leaving loses it.
  static Widget topLayout(Widget? current, List<Widget> previous) => Stack(
    alignment: Alignment.topCenter,
    children: [
      for (final child in previous) _interactive(child, false),
      if (current != null) _interactive(current, true),
    ],
  );

  // Same wrapper types and key in both roles, so a child keeps its state
  // when it moves from current to previous.
  static Widget _interactive(Widget child, bool enabled) => IgnorePointer(
    key: child.key,
    ignoring: !enabled,
    child: ExcludeSemantics(
      excluding: !enabled,
      child: ExcludeFocus(excluding: !enabled, child: child),
    ),
  );
}

/// Page transitions that match the kit: the next page fades in and rises
/// 8 dp ([PaymentMotion.fadeRise]) over [PaymentMotion.enter] (220 ms); going
/// back only fades, over [PaymentMotion.exit] (150 ms). Under reduced
/// motion the page changes without moving or fading.
///
/// Register it for the platforms you ship in `ThemeData.pageTransitionsTheme`:
///
/// ```dart
/// pageTransitionsTheme: const PageTransitionsTheme(
///   builders: {
///     TargetPlatform.android: PaymentPageTransitionsBuilder(),
///     TargetPlatform.iOS: PaymentPageTransitionsBuilder(),
///   },
/// ),
/// ```
///
/// It replaces the iOS back-swipe transition on the platforms it is set for.
/// A pop during a push drops the remaining rise of up to 8 dp at once and
/// fades out, so going back never rises.
class PaymentPageTransitionsBuilder extends PageTransitionsBuilder {
  const PaymentPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const PaymentMotion._(false).enter;

  @override
  Duration get reverseTransitionDuration => const PaymentMotion._(false).exit;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (PaymentMotion.of(context).reduced) return child;
    return PaymentMotion.fadeRise(
      child,
      animation,
      back: animation.status == AnimationStatus.reverse,
    );
  }
}
