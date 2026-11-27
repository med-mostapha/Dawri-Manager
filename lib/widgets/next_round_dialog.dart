import 'package:flutter/material.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:provider/provider.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/viewmodels/tournament_view_model.dart';

/// Proposes the next knockout round for the winners of [round], asks the
/// user to confirm the matchups, and saves them.
///
/// Used both right after the last match of a round is finished and from the
/// "Create next round" button on the matches tab, so the flow can always be
/// restarted if the user cancels it.
///
/// Returns `true` when the next round was created.
Future<bool> showNextRoundFlow(
  BuildContext context,
  Tournament tournament,
  int round,
) async {
  final viewModel = context.read<TournamentViewModel>();
  final messenger = ScaffoldMessenger.of(context);
  final strings = S.of(context);

  void showMessage(String message) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  try {
    final nextMatches = await viewModel.generateNextKnockoutRound(
      tournament,
      round,
    );

    if (!context.mounted) return false;

    if (nextMatches == null) {
      showMessage(strings.nextRoundCreationFailed);
      return false;
    }

    // Only one winner is left: the tournament is over.
    if (nextMatches.isEmpty) {
      showMessage(strings.tournamentCompleted);
      return false;
    }

    final teams = await DatabaseHelper.instance.getTeamsByTournament(
      tournament.id!,
    );

    if (!context.mounted) return false;

    final teamNames = {for (final team in teams) team.id!: team.name};
    final matchups = <String>[];

    for (final match in nextMatches) {
      final homeTeam = teamNames[match.homeTeamId];
      final awayTeam = teamNames[match.awayTeamId];

      if (homeTeam == null || awayTeam == null) {
        showMessage(strings.nextRoundCreationFailed);
        return false;
      }

      matchups.add('$homeTeam  ${strings.vs}  $awayTeam');
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.nextRoundTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.nextRoundMessage),
            const SizedBox(height: AppSpacing.md),
            for (final matchup in matchups)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Text(
                  matchup,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return false;

    final success = await viewModel.confirmNextKnockoutRound(
      tournament,
      round,
      nextMatches,
    );

    showMessage(
      success ? strings.nextRoundCreated : strings.nextRoundCreationFailed,
    );

    return success;
  } catch (error) {
    debugPrint('Failed to create the next knockout round: $error');
    showMessage(strings.nextRoundCreationFailed);
    return false;
  }
}
