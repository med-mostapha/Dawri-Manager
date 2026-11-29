import 'package:flutter/material.dart';
import 'package:tournament_organizer/widgets/score_text.dart';
import 'package:tournament_organizer/widgets/scrolling_text.dart';
import 'package:provider/provider.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/goal.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/viewmodels/goal_view_model.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/theme/app_typography.dart';
import 'package:tournament_organizer/widgets/empty_state.dart';
import 'package:tournament_organizer/widgets/error_state.dart';
import 'package:tournament_organizer/widgets/status_chip.dart';
import 'package:tournament_organizer/pages/tabs/add_goal_dialog.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/widgets/next_round_dialog.dart';

class MatchDetailsPage extends StatefulWidget {
  final Match match;
  final Tournament tournament;

  /// Injectable for tests; the app uses [DatabaseHelper.instance].
  final DatabaseHelper? databaseHelper;

  const MatchDetailsPage({
    super.key,
    required this.match,
    required this.tournament,
    this.databaseHelper,
  });

  @override
  State<MatchDetailsPage> createState() => _MatchDetailsPageState();
}

class _MatchDetailsPageState extends State<MatchDetailsPage> {
  late final DatabaseHelper _databaseHelper =
      widget.databaseHelper ?? DatabaseHelper.instance;

  Team? _homeTeam;
  Team? _awayTeam;
  late MatchStatus _status;

  bool _isLoadingTeams = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    _status = widget.match.status;

    _loadTeams();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (widget.match.id != null) {
        context.read<GoalViewModel>().loadGoals(widget.match.id!);
      }
    });
  }

  Future<void> _loadTeams() async {
    try {
      final teams = await _databaseHelper.getTeamsByTournament(
        widget.match.tournamentId,
      );

      Team? homeTeam;
      Team? awayTeam;

      for (final team in teams) {
        if (team.id == widget.match.homeTeamId) {
          homeTeam = team;
        }

        if (team.id == widget.match.awayTeamId) {
          awayTeam = team;
        }
      }

      if (!mounted) return;

      setState(() {
        _homeTeam = homeTeam;
        _awayTeam = awayTeam;

        if (homeTeam == null || awayTeam == null) {
          _error = S.of(context).couldNotFindBothTeams;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = S.of(context).failedToLoadTeams;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingTeams = false;
        });
      }
    }
  }

  Future<void> _changeMatchStatus() async {
    final isFinished = _status == MatchStatus.finished;
    final isKnockout = widget.tournament.matchType == MatchType.knockout;
    final newStatus = isFinished ? MatchStatus.scheduled : MatchStatus.finished;

    final matchId = widget.match.id;

    if (matchId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.of(context).invalidMatchId)));
      return;
    }

    var hasScheduledLaterMatches = false;

    if (isFinished && isKnockout) {
      final laterMatches = await _databaseHelper.getLaterRoundMatches(
        widget.match.tournamentId,
        widget.match.roundNumber,
      );

      if (!mounted) return;

      final hasFinishedLaterMatch = laterMatches.any(
        (match) => match.status == MatchStatus.finished,
      );

      if (hasFinishedLaterMatch) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context).cannotReopenMatchLaterRoundFinished),
          ),
        );
        return;
      }

      hasScheduledLaterMatches = laterMatches.isNotEmpty;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isFinished
              ? S.of(context).reopenMatchTitle
              : S.of(context).finishMatchTitle,
        ),
        content: Text(
          isFinished
              ? (hasScheduledLaterMatches
                    ? S.of(context).reopenMatchWithLaterRoundsMessage
                    : S.of(context).reopenMatchMessage)
              : S.of(context).finishMatchMessage,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(S.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              isFinished ? S.of(context).reopen : S.of(context).finish,
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      int? winnerTeamId;

      if (!isFinished && isKnockout) {
        final goals = context.read<GoalViewModel>().goals.where(
          (goal) => goal.matchId == matchId,
        );

        final homeScore = goals
            .where((goal) => goal.teamId == widget.match.homeTeamId)
            .length;

        final awayScore = goals
            .where((goal) => goal.teamId == widget.match.awayTeamId)
            .length;

        if (homeScore > awayScore) {
          winnerTeamId = widget.match.homeTeamId;
        } else if (awayScore > homeScore) {
          winnerTeamId = widget.match.awayTeamId;
        } else {
          winnerTeamId = await showDialog<int>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(S.of(context).selectWinnerTitle),
              content: Text(S.of(context).selectWinnerMessage),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(null),
                  child: Text(S.of(context).cancel),
                ),
                FilledButton(
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(widget.match.homeTeamId),
                  child: Text(_homeTeam!.name),
                ),
                FilledButton(
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(widget.match.awayTeamId),
                  child: Text(_awayTeam!.name),
                ),
              ],
            ),
          );

          if (winnerTeamId == null || !mounted) return;
        }
      }

      final changedRows = isFinished
          ? await _databaseHelper.reopenMatch(matchId)
          : await _databaseHelper.finishMatch(
              matchId,
              winnerTeamId: winnerTeamId,
            );

      if (!mounted) return;

      if (changedRows == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).matchStatusNotChanged)),
        );
        return;
      }

      setState(() {
        _status = newStatus;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFinished
                ? S.of(context).matchReopened
                : S.of(context).matchFinished,
          ),
        ),
      );

      if (!isFinished && isKnockout) {
        await _checkKnockoutProgression();
      }
    } catch (e) {
      if (!mounted) return;

      debugPrint('Failed to change match status: $e');

      final message = e is AppException
          ? e.error.message(S.of(context))
          : S.of(context).updateMatchStatusFailed;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  /// After the last match of a round is finished, offer the next round.
  Future<void> _checkKnockoutProgression() async {
    try {
      final currentMatches = await _databaseHelper.getMatchesByRound(
        widget.match.tournamentId,
        widget.match.roundNumber,
      );

      if (!mounted) return;

      if (currentMatches.isEmpty ||
          currentMatches.any((match) => match.status != MatchStatus.finished)) {
        return;
      }

      await showNextRoundFlow(
        context,
        widget.tournament,
        widget.match.roundNumber,
      );
    } catch (e) {
      debugPrint('Failed to check knockout progression: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).nextRoundCreationFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final goalViewModel = context.watch<GoalViewModel>();

    final goals = goalViewModel.goals
        .where((goal) => goal.matchId == widget.match.id)
        .toList();

    final homeScore = goals
        .where((goal) => goal.teamId == widget.match.homeTeamId)
        .length;

    final awayScore = goals
        .where((goal) => goal.teamId == widget.match.awayTeamId)
        .length;

    return Scaffold(
      appBar: AppBar(title: Text(S.of(context).matchDetails)),
      body: _buildBody(
        goals: goals,
        homeScore: homeScore,
        awayScore: awayScore,
        goalViewModel: goalViewModel,
      ),
    );
  }

  Future<void> _openAddGoalDialog() async {
    if (_status == MatchStatus.finished) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).reopenMatchBeforeAddingGoals)),
      );
      return;
    }

    if (_homeTeam == null || _awayTeam == null) {
      return;
    }

    await showDialog<bool>(
      context: context,
      builder: (context) =>
          AddGoalDialog(match: widget.match, teams: [_homeTeam!, _awayTeam!]),
    );
  }

  Future<void> _openEditGoalDialog(Goal goal) async {
    if (_status != MatchStatus.scheduled) {
      return;
    }

    if (_homeTeam == null || _awayTeam == null) {
      return;
    }

    await showDialog<bool>(
      context: context,
      builder: (context) => AddGoalDialog(
        match: widget.match,
        teams: [_homeTeam!, _awayTeam!],
        goal: goal,
      ),
    );
  }

  Widget _buildBody({
    required List<Goal> goals,
    required int homeScore,
    required int awayScore,
    required GoalViewModel goalViewModel,
  }) {
    if (_isLoadingTeams) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _buildErrorState();
    }

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildScoreCard(homeScore, awayScore),
          const SizedBox(height: AppSpacing.md),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (_status == MatchStatus.scheduled)
                FilledButton.icon(
                  onPressed: _openAddGoalDialog,
                  icon: const Icon(Icons.add),
                  label: Text(S.of(context).addGoal),
                )
              else
                const SizedBox.shrink(),

              OutlinedButton.icon(
                onPressed: _changeMatchStatus,
                icon: Icon(
                  _status == MatchStatus.finished
                      ? Icons.lock_open
                      : Icons.flag,
                ),
                label: Text(
                  _status == MatchStatus.finished
                      ? S.of(context).reopen
                      : S.of(context).finish,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),
          _buildGoalsHeader(goals.length),
          const SizedBox(height: AppSpacing.sm),
          Expanded(child: _buildGoalsList(goals)),
        ],
      ),
    );
  }

  Widget _buildScoreCard(int homeScore, int awayScore) {
    final isFinished = _status == MatchStatus.finished;
    final theme = Theme.of(context);

    Widget teamName(String name) => Expanded(
      child: ScrollingText(
        name,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleMedium,
      ),
    );

    return Card(
      key: const ValueKey('scoreCard'),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        child: Column(
          children: [
            Row(
              children: [
                teamName(_homeTeam!.name),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: ScoreText(
                    homeScore: homeScore,
                    awayScore: awayScore,
                    style: theme.textTheme.displaySmall.tabular,
                  ),
                ),
                teamName(_awayTeam!.name),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            StatusChip(finished: isFinished),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalsHeader(int goalsCount) {
    return Row(
      children: [
        Text(
          S.of(context).goals,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const Spacer(),
        Text(
          S.of(context).goalsCount(goalsCount),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }

  Widget _buildGoalsList(List<Goal> goals) {
    if (goals.isEmpty) {
      return _buildEmptyGoalsState();
    }

    return ListView.builder(
      itemCount: goals.length,
      itemBuilder: (context, index) {
        return _buildGoalTile(goals[index]);
      },
    );
  }

  Widget _buildEmptyGoalsState() {
    return EmptyState(
      icon: Icons.sports_soccer_outlined,
      title: S.of(context).noGoalsRecordedYet,
    );
  }

  Widget _buildGoalTile(Goal goal) {
    final isHomeTeam = goal.teamId == widget.match.homeTeamId;
    final canEdit = _status == MatchStatus.scheduled;
    final s = S.of(context);
    final colors = Theme.of(context).colorScheme;

    // Names are loaded once with the goals; no query per row per rebuild.
    final playerName =
        context.read<GoalViewModel>().playerName(goal.playerId) ??
        s.unknownPlayer;

    final label = Flexible(
      child: ScrollingText(
        '$playerName ${goal.minute == null ? "—" : "(${goal.minute}′)"}',
      ),
    );
    final ball = Icon(Icons.sports_soccer, size: 16, color: colors.primary);

    // Visible actions while the match is open. No double-tap gesture here:
    // it would delay every tap on these buttons by the double-tap timeout.
    final actions = canEdit
        ? [
            IconButton(
              tooltip: s.editGoal,
              visualDensity: VisualDensity.compact,
              iconSize: 18,
              onPressed: () => _openEditGoalDialog(goal),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: s.deleteGoal,
              visualDensity: VisualDensity.compact,
              iconSize: 18,
              onPressed: () => _confirmDeleteGoal(goal),
              icon: Icon(Icons.delete_outline, color: colors.error),
            ),
          ]
        : const <Widget>[];

    // Home goals on the start side, away goals on the end side.
    return GestureDetector(
      key: ValueKey('goal-${goal.id}'),
      onLongPress: canEdit ? () => _confirmDeleteGoal(goal) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisAlignment: isHomeTeam
              ? MainAxisAlignment.start
              : MainAxisAlignment.end,
          children: isHomeTeam
              ? [ball, const SizedBox(width: AppSpacing.sm), label, ...actions]
              : [...actions, label, const SizedBox(width: AppSpacing.sm), ball],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteGoal(Goal goal) async {
    if (_status != MatchStatus.scheduled) {
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(S.of(context).deleteGoalTitle),
        content: Text(S.of(context).confirmDeleteGoal),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(S.of(context).cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(S.of(context).delete),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) {
      return;
    }

    final goalId = goal.id;
    final matchId = widget.match.id;

    if (goalId == null || matchId == null) {
      return;
    }

    final success = await context.read<GoalViewModel>().deleteGoal(
      goalId,
      matchId,
    );

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).deleteGoalFailed)));
    }
  }

  Widget _buildErrorState() {
    return ErrorState(message: _error!, onRetry: _loadTeams);
  }
}
