import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/models/team_standing.dart';
import 'package:tournament_organizer/viewmodels/standings_view_model.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/widgets/empty_state.dart';
import 'package:tournament_organizer/widgets/error_state.dart';
import 'package:tournament_organizer/widgets/section_header.dart';
import 'package:tournament_organizer/widgets/summary_card.dart';

class StandingsPage extends StatefulWidget {
  final Tournament tournament;

  const StandingsPage({super.key, required this.tournament});

  @override
  State<StandingsPage> createState() => _StandingsPageState();
}

class _StandingsPageState extends State<StandingsPage> {
  /// Which stat columns are shown, keyed by [_StatColumn.key].
  final Map<String, bool> _visibleColumns = {
    for (final column in _statColumns) column.key: column.visibleByDefault,
  };

  List<_StatColumn> get _shownColumns => [
    for (final column in _statColumns)
      if (_visibleColumns[column.key]!) column,
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<StandingsViewModel>().loadStandings(widget.tournament.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<StandingsViewModel>();
    final s = S.of(context);
    final theme = Theme.of(context);

    if (viewModel.isLoading && viewModel.standings.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.error != null && viewModel.standings.isEmpty) {
      return ErrorState(
        message: viewModel.error!.message(s),
        onRetry: () => viewModel.loadStandings(widget.tournament.id!),
      );
    }

    if (viewModel.standings.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => viewModel.loadStandings(widget.tournament.id!),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: AppSpacing.xl * 2),
            EmptyState(
              icon: Icons.leaderboard_outlined,
              title: s.noStandingsYet,
              hint: s.addTeamsAndFinishMatches,
            ),
          ],
        ),
      );
    }

    final round = viewModel.lastPlayedRound;

    return RefreshIndicator(
      onRefresh: () => viewModel.loadStandings(widget.tournament.id!),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          MediaQuery.of(context).padding.bottom + AppSpacing.fabClearance,
        ),
        children: [
          _buildSummary(viewModel.standings),
          const SizedBox(height: AppSpacing.lg),
          SectionHeader(
            title: s.standingsTable,
            subtitle: round > 0 ? s.roundTitle(round) : null,
            trailing: IconButton(
              onPressed: _showColumnSettings,
              icon: const Icon(Icons.tune),
              tooltip: s.columnSettings,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildStandingsTable(viewModel.standings),
          const SizedBox(height: AppSpacing.md),
          Text(
            s.standingsLegend,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(List<TeamStanding> standings) {
    final s = S.of(context);
    final totalPlayed = standings.fold<int>(
      0,
      (total, team) => total + team.played,
    );

    // Each match counts once per team.
    final matchesPlayed = totalPlayed ~/ 2;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SummaryCard(
              icon: Icons.groups_outlined,
              label: s.teams,
              value: '${standings.length}',
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: SummaryCard(
              icon: Icons.sports_soccer_outlined,
              label: s.matchesPlayed,
              value: '$matchesPlayed',
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            // Before any finished match every team has 0 points, so the
            // first team is not really leading.
            child: SummaryCard(
              key: const ValueKey('leaderCard'),
              icon: Icons.emoji_events,
              label: s.leader,
              value: totalPlayed == 0 ? '—' : standings.first.teamName,
              hint: totalPlayed == 0 ? s.leaderHint : null,
              highlight: totalPlayed > 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandingsTable(List<TeamStanding> standings) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          horizontalMargin: AppSpacing.md,
          columnSpacing: AppSpacing.md,
          headingRowHeight: 44,
          dataRowMinHeight: 48,
          dataRowMaxHeight: 56,
          columns: [
            const DataColumn(label: Text('#')),
            DataColumn(label: Text(s.team)),
            for (final column in _shownColumns)
              DataColumn(label: Text(column.label(s)), numeric: true),
          ],
          rows: [
            for (final (index, team) in standings.indexed)
              DataRow(
                key: ValueKey('standing-${team.teamId}'),
                color: index == 0
                    ? WidgetStatePropertyAll(
                        colors.primary.withValues(alpha: 0.08),
                      )
                    : null,
                cells: [
                  DataCell(
                    SizedBox(
                      width: 22,
                      child: index == 0
                          ? Icon(
                              Icons.emoji_events,
                              size: 19,
                              color: status.leaderGold,
                            )
                          : Text('${index + 1}'),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: 110,
                      child: Text(
                        team.teamName,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: index == 0
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  for (final column in _shownColumns)
                    DataCell(column.cell(context, team, index == 0)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _showColumnSettings() {
    showDialog(
      context: context,
      barrierDismissible: false,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: Text(S.of(context).close),
                ),
              ],
              title: Text(S.of(context).columnSettings),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Two columns of 4 checkboxes, in table order.
                        for (final half in [
                          _statColumns.sublist(0, 4),
                          _statColumns.sublist(4),
                        ])
                          Expanded(
                            child: Column(
                              children: [
                                for (final column in half)
                                  CheckboxListTile(
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                    title: Text(column.label(S.of(context))),
                                    value: _visibleColumns[column.key],
                                    onChanged: (value) {
                                      setDialogState(() {
                                        _visibleColumns[column.key] =
                                            value ?? false;
                                      });
                                      setState(() {});
                                    },
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// One optional stat column of the standings table. The table headers, the
/// cells and the settings checkboxes are all built from [_statColumns].
class _StatColumn {
  const _StatColumn({
    required this.key,
    required this.label,
    required this.cell,
    this.visibleByDefault = true,
  });

  final String key;
  final String Function(S s) label;
  final Widget Function(BuildContext context, TeamStanding team, bool isLeader)
  cell;
  final bool visibleByDefault;
}

Widget _numberCell(int value) => Text('$value');

final List<_StatColumn> _statColumns = [
  _StatColumn(
    key: 'played',
    label: (s) => s.played,
    cell: (_, team, _) => _numberCell(team.played),
  ),
  _StatColumn(
    key: 'won',
    label: (s) => s.won,
    cell: (_, team, _) => _numberCell(team.won),
    visibleByDefault: false,
  ),
  _StatColumn(
    key: 'drawn',
    label: (s) => s.drawn,
    cell: (_, team, _) => _numberCell(team.drawn),
    visibleByDefault: false,
  ),
  _StatColumn(
    key: 'lost',
    label: (s) => s.lost,
    cell: (_, team, _) => _numberCell(team.lost),
    visibleByDefault: false,
  ),
  _StatColumn(
    key: 'goalsFor',
    label: (s) => s.goalsFor,
    cell: (_, team, _) => _numberCell(team.goalsFor),
  ),
  _StatColumn(
    key: 'goalsAgainst',
    label: (s) => s.goalsAgainst,
    cell: (_, team, _) => _numberCell(team.goalsAgainst),
  ),
  _StatColumn(
    key: 'goalDifference',
    label: (s) => s.goalDifference,
    cell: (context, team, _) => Text(
      team.goalDifference > 0
          ? '+${team.goalDifference}'
          : '${team.goalDifference}',
      style: TextStyle(
        color: team.goalDifference > 0
            ? context.statusColors.positive
            : team.goalDifference < 0
            ? context.statusColors.negative
            : null,
      ),
    ),
  ),
  _StatColumn(
    key: 'points',
    label: (s) => s.points,
    cell: (context, team, _) => Text(
      '${team.points}',
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  ),
];
