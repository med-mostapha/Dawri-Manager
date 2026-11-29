import 'package:flutter/material.dart';

/// "home - away" placed so each score sits on the side of its team.
///
/// The teams of a match row are laid out by a [Row], which mirrors in
/// right-to-left languages (home on the right). The digits are drawn
/// left-to-right, so in RTL the away score must be written first to keep
/// the home score next to the home team.
class ScoreText extends StatelessWidget {
  const ScoreText({
    super.key,
    required this.homeScore,
    required this.awayScore,
    this.style,
  });

  final int homeScore;
  final int awayScore;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final (start, end) = rtl ? (awayScore, homeScore) : (homeScore, awayScore);
    return Text(
      '$start - $end',
      style: style,
      textDirection: TextDirection.ltr,
    );
  }
}
