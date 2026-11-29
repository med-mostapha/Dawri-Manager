import 'package:flutter/material.dart';
import 'package:tournament_organizer/widgets/scrolling_text.dart';

import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/theme/app_typography.dart';
import 'package:tournament_organizer/widgets/score_text.dart';
import 'package:tournament_organizer/widgets/status_chip.dart';

/// Which team won a finished (knockout) match, if any.
enum MatchWinner { home, away }

/// A match in a list: home | score or "VS" + status | away.
class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.homeName,
    required this.awayName,
    required this.isFinished,
    this.homeScore = 0,
    this.awayScore = 0,
    this.winner,
    this.onTap,
  });

  final String homeName;
  final String awayName;
  final bool isFinished;
  final int homeScore;
  final int awayScore;
  final MatchWinner? winner;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: _TeamName(
                  name: homeName,
                  isWinner: winner == MatchWinner.home,
                ),
              ),
              // Shrinks (never overflows) with very large system fonts.
              Flexible(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isFinished)
                          ScoreText(
                            homeScore: homeScore,
                            awayScore: awayScore,
                            style: theme.textTheme.headlineSmall.tabular
                                .copyWith(color: colors.onSurface),
                          )
                        else
                          Text(
                            S.of(context).vs,
                            style: theme.textTheme.headlineSmall.tabular
                                .copyWith(color: colors.onSurfaceVariant),
                          ),
                        const SizedBox(height: AppSpacing.xs),
                        StatusChip(finished: isFinished),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: _TeamName(
                  name: awayName,
                  isWinner: winner == MatchWinner.away,
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamName extends StatelessWidget {
  const _TeamName({required this.name, required this.isWinner});

  final String name;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScrollingText(
          name,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall?.copyWith(
            color: isWinner ? colors.primary : colors.onSurface,
          ),
        ),
        if (isWinner)
          Container(
            margin: const EdgeInsets.only(top: 2),
            width: 32,
            height: 2,
            color: colors.primary,
          ),
      ],
    );
  }
}

/// A match in the knockout bracket: two stacked team rows, the winner
/// highlighted, and a status footer. Read-only (no chevron).
class BracketMatchCard extends StatelessWidget {
  const BracketMatchCard({
    super.key,
    required this.homeName,
    required this.awayName,
    required this.isFinished,
    this.homeScore = 0,
    this.awayScore = 0,
    this.winner,
  });

  final String homeName;
  final String awayName;
  final bool isFinished;
  final int homeScore;
  final int awayScore;
  final MatchWinner? winner;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BracketRow(
            name: homeName,
            score: isFinished ? homeScore : null,
            isWinner: winner == MatchWinner.home,
          ),
          const Divider(),
          _BracketRow(
            name: awayName,
            score: isFinished ? awayScore : null,
            isWinner: winner == MatchWinner.away,
          ),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusChip(finished: isFinished),
            ),
          ),
        ],
      ),
    );
  }
}

class _BracketRow extends StatelessWidget {
  const _BracketRow({
    required this.name,
    required this.score,
    required this.isWinner,
  });

  final String name;
  final int? score;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = isWinner ? colors.onPrimaryContainer : colors.onSurface;

    return Container(
      color: isWinner ? colors.primaryContainer : null,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: isWinner
                ? Icon(Icons.arrow_forward, size: 16, color: color)
                : null,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ScrollingText(
              name,
              style: theme.textTheme.titleSmall?.copyWith(
                color: color,
                fontWeight: isWinner ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (score != null)
            Text(
              '$score',
              style: theme.textTheme.titleMedium.tabular.copyWith(color: color),
            ),
        ],
      ),
    );
  }
}
