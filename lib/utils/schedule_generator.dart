import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/tournament.dart';

import 'dart:math';

class ScheduleGenerator {
  /// A knockout bracket needs 2, 4, 8, 16… teams (a power of two).
  static bool isValidKnockoutTeamCount(int teamCount) =>
      teamCount >= 2 && (teamCount & (teamCount - 1)) == 0;

  static List<Match> generate({
    required int tournamentId,
    required List<int> teamIds,
    required MatchType matchType,
  }) {
    if (teamIds.length < 2) {
      throw ArgumentError('At least two teams are required.');
    }

    if (matchType == MatchType.knockout) {
      throw ArgumentError(
        'Use generateKnockoutDraw() for knockout tournaments.',
      );
    }

    if (teamIds.toSet().length != teamIds.length) {
      throw ArgumentError('Team IDs must be unique.');
    }

    final teams = List<int>.from(teamIds);
    final hasOddTeams = teams.length.isOdd;

    if (hasOddTeams) {
      teams.add(-1);
    }

    final teamCount = teams.length;
    final roundsPerLeg = teamCount - 1;
    final matchesPerRound = teamCount ~/ 2;

    final firstLeg = <Match>[];
    final rotation = List<int>.from(teams);

    for (int round = 0; round < roundsPerLeg; round++) {
      for (int i = 0; i < matchesPerRound; i++) {
        final first = rotation[i];
        final second = rotation[teamCount - 1 - i];

        if (first == -1 || second == -1) {
          continue;
        }

        final homeTeamId = round.isEven ? first : second;
        final awayTeamId = round.isEven ? second : first;

        firstLeg.add(
          Match(
            tournamentId: tournamentId,
            homeTeamId: homeTeamId,
            awayTeamId: awayTeamId,
            roundNumber: round + 1,
          ),
        );
      }

      final lastTeam = rotation.removeLast();
      rotation.insert(1, lastTeam);
    }

    if (matchType == MatchType.singleRound) {
      return firstLeg;
    }

    final secondLeg = firstLeg.map((match) {
      return Match(
        tournamentId: tournamentId,
        homeTeamId: match.awayTeamId,
        awayTeamId: match.homeTeamId,
        roundNumber: match.roundNumber + roundsPerLeg,
      );
    }).toList();

    return [...firstLeg, ...secondLeg];
  }

  static List<Match> generateKnockoutDraw({
    required int tournamentId,
    required List<int> teamIds,
  }) {
    if (teamIds.length < 2) {
      throw ArgumentError('At least two teams are required.');
    }

    if (!isValidKnockoutTeamCount(teamIds.length)) {
      throw ArgumentError('Team count must be a power of two.');
    }

    if (teamIds.toSet().length != teamIds.length) {
      throw ArgumentError('Team IDs must be unique.');
    }

    final shuffledTeams = List<int>.from(teamIds);
    shuffledTeams.shuffle(Random());

    final matches = <Match>[];

    for (int i = 0; i < shuffledTeams.length; i += 2) {
      matches.add(
        Match(
          tournamentId: tournamentId,
          homeTeamId: shuffledTeams[i],
          awayTeamId: shuffledTeams[i + 1],
          roundNumber: 1,
        ),
      );
    }

    return matches;
  }
}
