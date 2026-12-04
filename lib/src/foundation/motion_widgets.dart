import 'package:flutter/widgets.dart';

import 'payment_motion.dart';

/// Plays [PaymentMotion.fadeRise] once, when the child is first built: it
/// fades in and rises 8 dp over [PaymentMotion.enter].
///
/// Use it for a row the person just caused to appear, such as a new line in
/// an order. Don't wrap rows that are already there when the screen opens:
/// pass `play: false` for those, so only new rows move.
///
/// In a lazy list a playing row is kept alive, so scrolling it away and back
/// does not play the entrance again. Under reduced motion it shows at once.
class PaymentEnterOnce extends StatefulWidget {
  const PaymentEnterOnce({super.key, required this.child, this.play = true});

  final Widget child;

  /// False shows the child at rest with no entrance.
  final bool play;

  @override
  State<PaymentEnterOnce> createState() => _PaymentEnterOnceState();
}

class _PaymentEnterOnceState extends State<PaymentEnterOnce>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;

  @override
  // Only a row that plays needs keeping: a play: false row has nothing to
  // replay, so a long lazy list can still dispose it.
  bool get wantKeepAlive => widget.play;

  @override
  void didUpdateWidget(PaymentEnterOnce oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.play != widget.play) updateKeepAlive();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final duration = PaymentMotion.of(context).enter;
    if (!_started) {
      _started = true;
      _controller.duration = duration;
      if (!widget.play || duration == Duration.zero) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    } else if (duration == Duration.zero && _controller.isAnimating) {
      // Reduced motion turned on mid-entrance: finish now.
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return PaymentMotion.fadeRise(widget.child, _controller);
  }
}
