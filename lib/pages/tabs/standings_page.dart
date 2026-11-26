import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/models/team_standing.dart';
import 'package:tournament_organizer/viewmodels/standings_view_model.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';
import 'package:tournament_organizer/generated/l10n.dart';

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

    if (viewModel.isLoading && viewModel.standings.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.error != null && viewModel.standings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 42,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              Text(
                viewModel.error!.message(S.of(context)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  viewModel.loadStandings(widget.tournament.id!);
                },
                icon: const Icon(Icons.refresh),
                label: Text(S.of(context).retry),
              ),
            ],
          ),
        ),
      );
    }

    if (viewModel.standings.isEmpty) {
      return RefreshIndicator(
        onRefresh: () {
          return viewModel.loadStandings(widget.tournament.id!);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 120),
            Icon(Icons.emoji_events_outlined, size: 56, color: Colors.grey),
            SizedBox(height: 16),
            Center(
              child: Center(
                child: Text(
                  S.of(context).noStandingsYet,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            SizedBox(height: 8),
            Center(
              child: Text(
                S.of(context).addTeamsAndFinishMatches,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () {
        return viewModel.loadStandings(widget.tournament.id!);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          12,
          12,
          12,
          MediaQuery.of(context).padding.bottom + 100,
        ),
        children: [
          _buildSummary(viewModel.standings),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                onPressed: _showColumnSettings,
                icon: const Icon(Icons.tune),
                tooltip: S.of(context).columnSettings,
              ),
            ],
          ),
          _buildStandingsTable(viewModel.standings),
          const SizedBox(height: 12),
          Text(
            S.of(context).standingsLegend,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(List<TeamStanding> standings) {
    final totalPlayed = standings.fold<int>(
      0,
      (total, team) => total + team.played,
    );
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: _SummaryItem(
            label: S.of(context).teams,
            value: '${standings.length}',
          ),
        ),
        Expanded(
          flex: 2,
          child: _SummaryItem(
            label: S.of(context).matchesPlayed,
            value: '$totalPlayed',
          ),
        ),
        Expanded(
          flex: 2,
          child: _SummaryItem(
            label: S.of(context).leader,
            value: standings.first.teamName,
          ),
        ),
      ],
    );
  }

  Widget _buildStandingsTable(List<TeamStanding> standings) {
    const headingStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Colors.black54,
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        horizontalMargin: 12,
        columnSpacing: 18,
        headingRowHeight: 44,
        dataRowMinHeight: 48,
        dataRowMaxHeight: 56,
        columns: [
          DataColumn(label: Text('#', style: headingStyle)),
          DataColumn(label: Text(S.of(context).team, style: headingStyle)),
          for (final column in _shownColumns)
            DataColumn(
              label: Text(column.label(S.of(context)), style: headingStyle),
              numeric: true,
            ),
        ],
        rows: List.generate(standings.length, (index) {
          final team = standings[index];
          final isLeader = index == 0;

          return DataRow(
            cells: [
              DataCell(
                SizedBox(
                  width: 22,
                  child: isLeader
                      ? const Icon(
                          Icons.emoji_events,
                          size: 19,
                          color: Color(0xFFB8860B),
                        )
                      : Text('${index + 1}'),
                ),
              ),
              DataCell(
                SizedBox(
                  width: 100,
                  child: Text(
                    team.teamName,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      fontWeight: isLeader ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
              for (final column in _shownColumns)
                DataCell(column.cell(team, isLeader)),
            ],
          );
        }),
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

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryItem({required this.label, required this.value});

  // The caller wraps this in Expanded; returning another Expanded here
  // would be an "Incorrect use of ParentDataWidget" error.
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ],
        ),
      ),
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
  final Widget Function(TeamStanding team, bool isLeader) cell;
  final bool visibleByDefault;
}

Widget _numberCell(int value) => Text('$value');

final List<_StatColumn> _statColumns = [
  _StatColumn(
    key: 'played',
    label: (s) => s.played,
    cell: (team, _) => _numberCell(team.played),
  ),
  _StatColumn(
    key: 'won',
    label: (s) => s.won,
    cell: (team, _) => _numberCell(team.won),
    visibleByDefault: false,
  ),
  _StatColumn(
    key: 'drawn',
    label: (s) => s.drawn,
    cell: (team, _) => _numberCell(team.drawn),
    visibleByDefault: false,
  ),
  _StatColumn(
    key: 'lost',
    label: (s) => s.lost,
    cell: (team, _) => _numberCell(team.lost),
    visibleByDefault: false,
  ),
  _StatColumn(
    key: 'goalsFor',
    label: (s) => s.goalsFor,
    cell: (team, _) => _numberCell(team.goalsFor),
  ),
  _StatColumn(
    key: 'goalsAgainst',
    label: (s) => s.goalsAgainst,
    cell: (team, _) => _numberCell(team.goalsAgainst),
  ),
  _StatColumn(
    key: 'goalDifference',
    label: (s) => s.goalDifference,
    cell: (team, _) => Text(
      team.goalDifference > 0
          ? '+${team.goalDifference}'
          : '${team.goalDifference}',
      style: TextStyle(
        color: team.goalDifference > 0
            ? Colors.green.shade700
            : team.goalDifference < 0
            ? Colors.red.shade700
            : null,
      ),
    ),
  ),
  _StatColumn(
    key: 'points',
    label: (s) => s.points,
    cell: (team, isLeader) => Text(
      '${team.points}',
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: isLeader ? Colors.green.shade700 : null,
      ),
    ),
  ),
];
