import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// One line of text that never cuts a long value with "…".
///
/// - Fits: a normal [Text].
/// - Too long: waits, slides like a news ticker until the last letter is
///   fully visible, waits, jumps straight back to the start, and repeats.
///   Arabic (RTL) starts from the right.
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

  /// Wait at the start and at the end.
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

  /// Which edges currently hide text, and so get a soft fade.
  ({bool start, bool end}) _fades = (start: false, end: true);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateFades);
    _schedule(_slideToEnd);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _schedule(void Function() step) {
    _timer?.cancel();
    _timer = Timer(widget.pause, step);
  }

  void _updateFades() {
    if (!_controller.hasClients) return;

    final fades = edgeFades(
      _controller.position.pixels,
      _controller.position.maxScrollExtent,
    );
    if (fades != _fades) setState(() => _fades = fades);
  }

  Future<void> _slideToEnd() async {
    if (!mounted || !_controller.hasClients) return;

    final position = _controller.position;
    final distance = position.maxScrollExtent - position.pixels;

    if (distance > 0) {
      await _controller.animateTo(
        position.maxScrollExtent,
        duration: Duration(
          milliseconds: (distance / widget.velocity * 1000).round(),
        ),
        curve: Curves.easeInOut,
      );
    }

    if (!mounted) return;
    _schedule(_backToStart);
  }

  /// No backwards slide: show the beginning again straight away.
  void _backToStart() {
    if (!mounted || !_controller.hasClients) return;

    _controller.jumpTo(0);
    _schedule(_slideToEnd);
  }

  @override
  Widget build(BuildContext context) {
    final opaque = Theme.of(context).colorScheme.onSurface;
    final clear = opaque.withValues(alpha: 0);

    // Soft edge only where text is hidden, so the first letters (at the
    // start) and the last letters (at the end) are never under the fade.
    // Only the alpha matters for BlendMode.dstIn.
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: AlignmentDirectional.centerStart.resolve(
          Directionality.of(context),
        ),
        end: AlignmentDirectional.centerEnd.resolve(Directionality.of(context)),
        colors: [
          _fades.start ? clear : opaque,
          opaque,
          opaque,
          _fades.end ? clear : opaque,
        ],
        stops: const [0, 0.08, 0.92, 1],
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

/// Which edges of a sliding text hide letters: the start edge once it has
/// moved, the end edge until the last letter is reached.
@visibleForTesting
({bool start, bool end}) edgeFades(double pixels, double maxScrollExtent) {
  const tolerance = 0.5;
  return (start: pixels > tolerance, end: pixels < maxScrollExtent - tolerance);
}
