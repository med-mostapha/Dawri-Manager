import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// One line of text that never cuts a long value with "…".
///
/// - Fits: a normal [Text].
/// - Too long: slides like a news ticker to show the end, pauses, slides
///   back, pauses, and repeats. Arabic (RTL) starts from the right.
/// - "Remove animations" on (accessibility): no movement, ellipsis instead.
///
/// Use it for values users type (tournament, team and player names) and
/// labels that can be long in some languages.
class ScrollingText extends StatelessWidget {
  const ScrollingText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.velocity = 30,
    this.pause = const Duration(milliseconds: 1500),
  });

  final String text;
  final TextStyle? style;

  /// Alignment when the text fits (e.g. centred team names).
  final TextAlign? textAlign;

  /// Sliding speed in logical pixels per second.
  final double velocity;

  /// Wait at each end before sliding again.
  final Duration pause;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);

    // LayoutBuilder can't report intrinsic sizes (IntrinsicHeight, dialogs),
    // so this wrapper answers them with the size of one line of text.
    return _OneLineIntrinsics(
      text: text,
      style: effectiveStyle,
      textDirection: direction,
      textScaler: scaler,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: effectiveStyle),
            textDirection: direction,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final textWidth = painter.width;
          painter.dispose();

          final fits =
              !constraints.hasBoundedWidth || textWidth <= constraints.maxWidth;

          if (fits) {
            return Text(
              text,
              style: style,
              textAlign: textAlign,
              maxLines: 1,
              softWrap: false,
            );
          }

          if (MediaQuery.disableAnimationsOf(context)) {
            return Text(
              text,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          }

          return _Marquee(
            // A new text or width restarts from the beginning.
            key: ValueKey('$text|${constraints.maxWidth}'),
            text: text,
            style: style,
            velocity: velocity,
            pause: pause,
          );
        },
      ),
    );
  }
}

/// Reports the size of [text] on one line for intrinsic and dry layout,
/// without running its child's layout callback.
class _OneLineIntrinsics extends SingleChildRenderObjectWidget {
  const _OneLineIntrinsics({
    required this.text,
    required this.style,
    required this.textDirection,
    required this.textScaler,
    required super.child,
  });

  final String text;
  final TextStyle style;
  final TextDirection textDirection;
  final TextScaler textScaler;

  @override
  _RenderOneLineIntrinsics createRenderObject(BuildContext context) =>
      _RenderOneLineIntrinsics(_measure());

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderOneLineIntrinsics renderObject,
  ) {
    renderObject.textSize = _measure();
  }

  Size _measure() {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }
}

class _RenderOneLineIntrinsics extends RenderProxyBox {
  _RenderOneLineIntrinsics(this._textSize);

  Size _textSize;

  set textSize(Size value) {
    if (value == _textSize) return;
    _textSize = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => _textSize.width;

  @override
  double computeMinIntrinsicHeight(double width) => _textSize.height;

  @override
  double computeMaxIntrinsicHeight(double width) => _textSize.height;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(_textSize);
}

class _Marquee extends StatefulWidget {
  const _Marquee({
    super.key,
    required this.text,
    required this.style,
    required this.velocity,
    required this.pause,
  });

  final String text;
  final TextStyle? style;
  final double velocity;
  final Duration pause;

  @override
  State<_Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<_Marquee> {
  final _controller = ScrollController();
  Timer? _timer;
  bool _towardsEnd = true;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(widget.pause, _slide);
  }

  Future<void> _slide() async {
    if (!mounted || !_controller.hasClients) return;

    final position = _controller.position;
    final target = _towardsEnd ? position.maxScrollExtent : 0.0;
    final distance = (target - position.pixels).abs();

    if (distance > 0) {
      await _controller.animateTo(
        target,
        duration: Duration(
          milliseconds: (distance / widget.velocity * 1000).round(),
        ),
        curve: Curves.easeInOut,
      );
    }

    if (!mounted) return;

    _towardsEnd = !_towardsEnd;
    _schedule();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final opaque = colors.onSurface;
    final clear = opaque.withValues(alpha: 0);

    // Soft edges instead of letters cut in half. Only the alpha matters.
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        colors: [clear, opaque, opaque, clear],
        stops: const [0, 0.06, 0.94, 1],
      ).createShader(bounds),
      child: SingleChildScrollView(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Text(
          widget.text,
          style: widget.style,
          maxLines: 1,
          softWrap: false,
        ),
      ),
    );
  }
}
