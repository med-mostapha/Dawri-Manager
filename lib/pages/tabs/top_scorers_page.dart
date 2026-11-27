import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';
import 'package:tournament_organizer/generated/l10n.dart';

import '../../models/top_scorer.dart';
import '../../models/tournament.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../viewmodels/top_scorers_view_model.dart';

class TopScorersPage extends StatefulWidget {
  final Tournament tournament;

  const TopScorersPage({super.key, required this.tournament});

  @override
  State<TopScorersPage> createState() => _TopScorersPageState();
}

class _TopScorersPageState extends State<TopScorersPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<TopScorersViewModel>().loadTopScorers(widget.tournament.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Consumer<TopScorersViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (viewModel.error != null) {
          return ErrorState(
            message: viewModel.error!.message(s),
            onRetry: () => viewModel.loadTopScorers(widget.tournament.id!),
          );
        }

        final scorers = viewModel.topScorers;

        if (scorers.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => viewModel.loadTopScorers(widget.tournament.id!),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: AppSpacing.xl * 2),
                EmptyState(
                  icon: Icons.sports_soccer_outlined,
                  title: s.noGoalsScoredYet,
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => viewModel.loadTopScorers(widget.tournament.id!),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              MediaQuery.of(context).padding.bottom + AppSpacing.fabClearance,
            ),
            children: [
              _TopScorerHero(scorer: scorers.first),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Column(
                    children: [
                      const _ScorerRow.header(),
                      for (final (index, scorer) in scorers.indexed)
                        _ScorerRow(rank: index + 1, scorer: scorer),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The #1 scorer: trophy, name, team and a green goals badge.
class _TopScorerHero extends StatelessWidget {
  const _TopScorerHero({required this.scorer});

  final TopScorer scorer;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      key: const ValueKey('topScorerHero'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              Icons.emoji_events,
              size: 36,
              color: context.statusColors.leaderGold,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.topScorerTitle,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    scorer.playerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall,
                  ),
                  Text(
                    scorer.teamName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${scorer.goals}',
                    style: theme.textTheme.headlineMedium.tabular.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    s.goals,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One row of the scorers table (or its header): rank, player, team, goals.
class _ScorerRow extends StatelessWidget {
  const _ScorerRow({required int this.rank, required TopScorer this.scorer});

  const _ScorerRow.header() : rank = null, scorer = null;

  final int? rank;
  final TopScorer? scorer;

  bool get _isHeader => scorer == null;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );

    final row = Row(
      children: [
        SizedBox(
          width: 28,
          child: _isHeader
              ? null
              : rank == 1
              ? Icon(
                  Icons.emoji_events,
                  size: 18,
                  color: context.statusColors.leaderGold,
                )
              : Text('$rank', style: labelStyle),
        ),
        Expanded(
          flex: 3,
          child: Text(
            _isHeader ? s.player : scorer!.playerName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _isHeader ? labelStyle : theme.textTheme.titleSmall,
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            _isHeader ? s.team : scorer!.teamName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _isHeader
                ? labelStyle
                : theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
          ),
        ),
        SizedBox(
          width: 56,
          child: Text(
            _isHeader ? s.goals : '${scorer!.goals}',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _isHeader ? labelStyle : theme.textTheme.titleLarge.tabular,
          ),
        ),
      ],
    );

    return Container(
      key: _isHeader ? null : ValueKey('scorer-${scorer!.playerId}'),
      margin: const EdgeInsets.all(AppSpacing.xs),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: _isHeader
            ? colors.surfaceContainer
            : colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: row,
    );
  }
}
