// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(teamName) => "Champion: ${teamName}";

  static String m1(amount) => "Decrease by ${amount}";

  static String m2(teamName) => "Delete ${teamName}?";

  static String m3(name) => "Delete ${name}?";

  static String m4(count) => "${count} goals";

  static String m5(name) => "Hello, ${name}";

  static String m6(amount) => "Increase by ${amount}";

  static String m7(count) =>
      "Knockout needs 2, 4, 8, 16… teams (now ${count}).";

  static String m8(count) => "${count} teams: ready for the knockout draw.";

  static String m9(count) =>
      "${Intl.plural(count, one: '1 match', other: '${count} matches')}";

  static String m10(page, total) => "Page ${page} of ${total}";

  static String m11(age) => "Age: ${age}";

  static String m12(count) => "Players (${count})";

  static String m13(count) =>
      "${Intl.plural(count, one: '1 player', other: '${count} players')}";

  static String m14(number) =>
      "Round ${number} is finished. The winners are ready for the next round.";

  static String m15(number) => "Round ${number}";

  static String m16(count) => "Teams (${count})";

  static String m17(count) =>
      "${Intl.plural(count, one: '1 team', other: '${count} teams')}";

  static String m18(count) =>
      "${Intl.plural(count, one: '1 tournament', other: '${count} tournaments')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addChampionship": MessageLookupByLibrary.simpleMessage("Add Championship"),
    "addGoal": MessageLookupByLibrary.simpleMessage("Add Goal"),
    "addPlayer": MessageLookupByLibrary.simpleMessage("Add Player"),
    "addPlayerFailed": MessageLookupByLibrary.simpleMessage(
      "Can\'t add player. Please try again.",
    ),
    "addTeam": MessageLookupByLibrary.simpleMessage("Add Team"),
    "addTeamsAndFinishMatches": MessageLookupByLibrary.simpleMessage(
      "Add teams and finish matches to see the standings.",
    ),
    "addTwoTeamsToGenerateSchedule": MessageLookupByLibrary.simpleMessage(
      "Add at least two teams to generate the schedule.",
    ),
    "atLeastTwoTeamsRequired": MessageLookupByLibrary.simpleMessage(
      "At least two teams are required.",
    ),
    "bracket": MessageLookupByLibrary.simpleMessage("Bracket"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cannotDeletePlayer": MessageLookupByLibrary.simpleMessage(
      "Cannot delete player",
    ),
    "cannotModifyTeamsAfterSchedule": MessageLookupByLibrary.simpleMessage(
      "You cannot add, edit, or delete teams after generating the schedule.",
    ),
    "cannotReopenMatchLaterRoundFinished": MessageLookupByLibrary.simpleMessage(
      "You cannot reopen this match because at least one match in a later round has already finished.",
    ),
    "cannotSaveTournament": MessageLookupByLibrary.simpleMessage(
      "Cannot save tournament",
    ),
    "championBanner": m0,
    "championshipName": MessageLookupByLibrary.simpleMessage(
      "Championship name",
    ),
    "changeLanguage": MessageLookupByLibrary.simpleMessage("Change language"),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Clear"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeSearch": MessageLookupByLibrary.simpleMessage("Close search"),
    "columnSettings": MessageLookupByLibrary.simpleMessage("Column settings"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmDeleteGoal": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete this goal?",
    ),
    "confirmDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete?",
    ),
    "confirmDeletePlayer": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete this player?",
    ),
    "confirmDeleteTeam": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete this team?",
    ),
    "confirmDraw": MessageLookupByLibrary.simpleMessage("Confirm Draw"),
    "couldNotFindBothTeams": MessageLookupByLibrary.simpleMessage(
      "Could not find both teams.",
    ),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "createNextRound": MessageLookupByLibrary.simpleMessage(
      "Create next round",
    ),
    "createTournament": MessageLookupByLibrary.simpleMessage(
      "Create tournament",
    ),
    "decreaseBy": m1,
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteChampionship": MessageLookupByLibrary.simpleMessage(
      "Delete championship",
    ),
    "deleteGoal": MessageLookupByLibrary.simpleMessage("Delete goal"),
    "deleteGoalFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to delete goal.",
    ),
    "deleteGoalTitle": MessageLookupByLibrary.simpleMessage("Delete Goal?"),
    "deletePlayer": MessageLookupByLibrary.simpleMessage("Delete player"),
    "deleteTeamTitle": m2,
    "deleteTournamentTitle": m3,
    "drawn": MessageLookupByLibrary.simpleMessage("Drawn"),
    "duplicateTeamName": MessageLookupByLibrary.simpleMessage(
      "A team with this name may already exist in this tournament.",
    ),
    "editChampionship": MessageLookupByLibrary.simpleMessage(
      "Edit Championship",
    ),
    "editGoal": MessageLookupByLibrary.simpleMessage("Edit Goal"),
    "editPlayer": MessageLookupByLibrary.simpleMessage("Edit Player"),
    "editTeam": MessageLookupByLibrary.simpleMessage("Edit Team"),
    "editUserName": MessageLookupByLibrary.simpleMessage("Change your name"),
    "enterChampionshipName": MessageLookupByLibrary.simpleMessage(
      "Please enter a championship name.",
    ),
    "errorDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Could not delete. Please try again.",
    ),
    "errorDrawAlreadyConfirmed": MessageLookupByLibrary.simpleMessage(
      "The knockout draw has already been confirmed.",
    ),
    "errorFormatLocked": MessageLookupByLibrary.simpleMessage(
      "You cannot change the match format after generating the schedule.",
    ),
    "errorInvalidDraw": MessageLookupByLibrary.simpleMessage(
      "The draw no longer matches the teams. Please draw again.",
    ),
    "errorLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load the data. Please try again.",
    ),
    "errorMatchFinished": MessageLookupByLibrary.simpleMessage(
      "This match is finished. Reopen it to change its goals.",
    ),
    "errorNextRoundExists": MessageLookupByLibrary.simpleMessage(
      "The next round already exists.",
    ),
    "errorNotFound": MessageLookupByLibrary.simpleMessage(
      "This item no longer exists. Please refresh.",
    ),
    "errorPlayerNotInTeam": MessageLookupByLibrary.simpleMessage(
      "The selected player does not play for this team.",
    ),
    "errorRoundNotFinished": MessageLookupByLibrary.simpleMessage(
      "All matches in this round must be finished first.",
    ),
    "errorSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Could not save. Please try again.",
    ),
    "errorTeamCountNotPowerOfTwo": MessageLookupByLibrary.simpleMessage(
      "A knockout tournament needs 2, 4, 8, 16… teams.",
    ),
    "errorWinnerMissing": MessageLookupByLibrary.simpleMessage(
      "A winner must be selected for this match.",
    ),
    "exportFailed": MessageLookupByLibrary.simpleMessage(
      "Export failed. Please try again.",
    ),
    "exportTournament": MessageLookupByLibrary.simpleMessage(
      "Export Tournament",
    ),
    "exporting": MessageLookupByLibrary.simpleMessage("Exporting…"),
    "failedGenerateSchedule": MessageLookupByLibrary.simpleMessage(
      "Failed to generate the schedule.",
    ),
    "failedToLoadPlayers": MessageLookupByLibrary.simpleMessage(
      "Failed to load players.",
    ),
    "failedToLoadTeams": MessageLookupByLibrary.simpleMessage(
      "Failed to load teams.",
    ),
    "failedToSaveGoal": MessageLookupByLibrary.simpleMessage(
      "Failed to save the goal.",
    ),
    "finish": MessageLookupByLibrary.simpleMessage("Finish"),
    "finishMatchMessage": MessageLookupByLibrary.simpleMessage(
      "The result will count in the standings and top scorers.",
    ),
    "finishMatchTitle": MessageLookupByLibrary.simpleMessage("Finish Match?"),
    "finished": MessageLookupByLibrary.simpleMessage("Finished"),
    "generateDraw": MessageLookupByLibrary.simpleMessage("Generate Draw"),
    "generateSchedule": MessageLookupByLibrary.simpleMessage(
      "Generate Schedule",
    ),
    "generating": MessageLookupByLibrary.simpleMessage("Generating..."),
    "goalDifference": MessageLookupByLibrary.simpleMessage("Difference"),
    "goals": MessageLookupByLibrary.simpleMessage("Goals"),
    "goalsAgainst": MessageLookupByLibrary.simpleMessage("Against"),
    "goalsCount": m4,
    "goalsFor": MessageLookupByLibrary.simpleMessage("For"),
    "greetingUser": m5,
    "homeAndAway": MessageLookupByLibrary.simpleMessage("Home and away"),
    "homeAndAwayEnglish": MessageLookupByLibrary.simpleMessage("Home and away"),
    "increaseBy": m6,
    "invalidMatchId": MessageLookupByLibrary.simpleMessage("Invalid match ID."),
    "invalidPlayerAge": MessageLookupByLibrary.simpleMessage(
      "Age must be between 1 and 99.",
    ),
    "knockout": MessageLookupByLibrary.simpleMessage("Knockout"),
    "knockoutDrawPreview": MessageLookupByLibrary.simpleMessage(
      "Knockout Draw Preview",
    ),
    "knockoutTeamCountHint": m7,
    "knockoutTeamCountReady": m8,
    "leader": MessageLookupByLibrary.simpleMessage("Leader"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading..."),
    "lost": MessageLookupByLibrary.simpleMessage("Lost"),
    "matchDetails": MessageLookupByLibrary.simpleMessage("Match Details"),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Match finished."),
    "matchFormat": MessageLookupByLibrary.simpleMessage("Match format"),
    "matchIdMissing": MessageLookupByLibrary.simpleMessage(
      "The match ID is missing.",
    ),
    "matchReopened": MessageLookupByLibrary.simpleMessage("Match reopened."),
    "matchStatusNotChanged": MessageLookupByLibrary.simpleMessage(
      "Match status was not changed. Please refresh.",
    ),
    "matches": MessageLookupByLibrary.simpleMessage("Matches"),
    "matchesCount": m9,
    "matchesPlayed": MessageLookupByLibrary.simpleMessage("Matches played"),
    "minute": MessageLookupByLibrary.simpleMessage("Minute"),
    "nextRoundCreated": MessageLookupByLibrary.simpleMessage(
      "The next round has been created successfully.",
    ),
    "nextRoundCreationFailed": MessageLookupByLibrary.simpleMessage(
      "Could not create the next round.",
    ),
    "nextRoundMessage": MessageLookupByLibrary.simpleMessage(
      "The following teams have qualified. Do you want to create these matches?",
    ),
    "nextRoundTitle": MessageLookupByLibrary.simpleMessage("Next Round"),
    "noGoalsRecordedYet": MessageLookupByLibrary.simpleMessage(
      "No goals recorded yet.",
    ),
    "noGoalsScoredYet": MessageLookupByLibrary.simpleMessage(
      "No goals scored yet.",
    ),
    "noMatchesYet": MessageLookupByLibrary.simpleMessage("No matches yet"),
    "noPlayerMatches": MessageLookupByLibrary.simpleMessage(
      "No player matches your search",
    ),
    "noPlayersYet": MessageLookupByLibrary.simpleMessage("No players yet"),
    "noStandingsYet": MessageLookupByLibrary.simpleMessage("No standings yet"),
    "noTeamMatches": MessageLookupByLibrary.simpleMessage(
      "No team matches your search",
    ),
    "noTeamYet": MessageLookupByLibrary.simpleMessage("No Teams Yet"),
    "noTournamentYet": MessageLookupByLibrary.simpleMessage(
      "No tournament yet!",
    ),
    "ok": MessageLookupByLibrary.simpleMessage("OK"),
    "onboardingBack": MessageLookupByLibrary.simpleMessage("Back"),
    "onboardingFormatsBody": MessageLookupByLibrary.simpleMessage(
      "Run a league (single round or home and away) or a knockout cup. Add your teams and the match schedule is created for you.",
    ),
    "onboardingFormatsTitle": MessageLookupByLibrary.simpleMessage(
      "Leagues and cups",
    ),
    "onboardingNameBody": MessageLookupByLibrary.simpleMessage(
      "We\'ll use it to greet you. You can change it later from the Home screen.",
    ),
    "onboardingNameTitle": MessageLookupByLibrary.simpleMessage(
      "What\'s your name?",
    ),
    "onboardingNext": MessageLookupByLibrary.simpleMessage("Next"),
    "onboardingPageLabel": m10,
    "onboardingSkip": MessageLookupByLibrary.simpleMessage("Skip"),
    "onboardingStart": MessageLookupByLibrary.simpleMessage("Get started"),
    "onboardingStatsBody": MessageLookupByLibrary.simpleMessage(
      "Record scores and goal scorers. The standings table, the bracket and the top scorers update by themselves.",
    ),
    "onboardingStatsTitle": MessageLookupByLibrary.simpleMessage(
      "Results and stats",
    ),
    "onboardingWelcomeBody": MessageLookupByLibrary.simpleMessage(
      "Organize your football tournaments in a few taps. Everything stays on your phone and works without internet.",
    ),
    "onboardingWelcomeTitle": MessageLookupByLibrary.simpleMessage(
      "Welcome to Dawri Manager",
    ),
    "oneLeg": MessageLookupByLibrary.simpleMessage("One leg"),
    "pageHomeTitle": MessageLookupByLibrary.simpleMessage("Dawri Manager"),
    "played": MessageLookupByLibrary.simpleMessage("Played"),
    "player": MessageLookupByLibrary.simpleMessage("Player"),
    "playerAge": m11,
    "playerAgeOptional": MessageLookupByLibrary.simpleMessage("Age (optional)"),
    "playerAgeText": MessageLookupByLibrary.simpleMessage("Age"),
    "playerHasGoals": MessageLookupByLibrary.simpleMessage(
      "This player has recorded goals and cannot be deleted.",
    ),
    "playerName": MessageLookupByLibrary.simpleMessage("Player name"),
    "playerNameRequired": MessageLookupByLibrary.simpleMessage(
      "Player name is required.",
    ),
    "players": MessageLookupByLibrary.simpleMessage("Players"),
    "playersCount": m12,
    "playersTotal": m13,
    "pleaseSelectPlayer": MessageLookupByLibrary.simpleMessage(
      "Please select a player.",
    ),
    "pleaseSelectTeam": MessageLookupByLibrary.simpleMessage(
      "Please select a team.",
    ),
    "pleaseTryAgain": MessageLookupByLibrary.simpleMessage("Please try again."),
    "points": MessageLookupByLibrary.simpleMessage("Points"),
    "refresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "reloadTournaments": MessageLookupByLibrary.simpleMessage(
      "Reload tournaments",
    ),
    "reopen": MessageLookupByLibrary.simpleMessage("Reopen"),
    "reopenMatchBeforeAddingGoals": MessageLookupByLibrary.simpleMessage(
      "Reopen the match before adding goals.",
    ),
    "reopenMatchMessage": MessageLookupByLibrary.simpleMessage(
      "This match will become editable again.",
    ),
    "reopenMatchTitle": MessageLookupByLibrary.simpleMessage("Reopen Match?"),
    "reopenMatchWithLaterRoundsMessage": MessageLookupByLibrary.simpleMessage(
      "Reopening this match will delete all scheduled matches in later rounds, including their recorded goals and scores. Do you want to continue?",
    ),
    "reshuffle": MessageLookupByLibrary.simpleMessage("Reshuffle"),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "reviewFirstRound": MessageLookupByLibrary.simpleMessage(
      "Review the first round matches before confirming the draw.",
    ),
    "roundCompleted": MessageLookupByLibrary.simpleMessage("Completed"),
    "roundFinishedReadyForNext": m14,
    "roundInProgress": MessageLookupByLibrary.simpleMessage("In progress"),
    "roundTitle": m15,
    "roundUpcoming": MessageLookupByLibrary.simpleMessage("Upcoming"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Save Changes"),
    "saveGoal": MessageLookupByLibrary.simpleMessage("Save Goal"),
    "scheduleAlreadyGenerated": MessageLookupByLibrary.simpleMessage(
      "Schedule already generated",
    ),
    "scheduled": MessageLookupByLibrary.simpleMessage("Scheduled"),
    "searchPlayers": MessageLookupByLibrary.simpleMessage("Search players"),
    "searchTeams": MessageLookupByLibrary.simpleMessage("Search teams"),
    "searchTeamsHint": MessageLookupByLibrary.simpleMessage(
      "Search or sort teams",
    ),
    "selectPlayer": MessageLookupByLibrary.simpleMessage("Select a player"),
    "selectTeamFirst": MessageLookupByLibrary.simpleMessage(
      "Select a team first",
    ),
    "selectWinnerMessage": MessageLookupByLibrary.simpleMessage(
      "The match is tied. Select the team that qualifies for the next round.",
    ),
    "selectWinnerTitle": MessageLookupByLibrary.simpleMessage(
      "Select the winner",
    ),
    "singleRound": MessageLookupByLibrary.simpleMessage("Single round"),
    "sortAdded": MessageLookupByLibrary.simpleMessage("Order added"),
    "sortFewestPlayers": MessageLookupByLibrary.simpleMessage(
      "Fewest players first",
    ),
    "sortMostPlayers": MessageLookupByLibrary.simpleMessage(
      "Most players first",
    ),
    "sortTeams": MessageLookupByLibrary.simpleMessage("Sort"),
    "standings": MessageLookupByLibrary.simpleMessage("Standings"),
    "standingsLegend": MessageLookupByLibrary.simpleMessage(
      "P: Played  W: Won  D: Drawn  L: Lost\nGF: Goals For  GA: Goals Against  GD: Goal Difference  PTS: Points",
    ),
    "standingsTable": MessageLookupByLibrary.simpleMessage("Standings table"),
    "switchToDarkMode": MessageLookupByLibrary.simpleMessage(
      "Switch to dark mode",
    ),
    "switchToLightMode": MessageLookupByLibrary.simpleMessage(
      "Switch to light mode",
    ),
    "team": MessageLookupByLibrary.simpleMessage("Team"),
    "teamName": MessageLookupByLibrary.simpleMessage("Team name"),
    "teamNameRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter a team name.",
    ),
    "teams": MessageLookupByLibrary.simpleMessage("Teams"),
    "teamsCount": m16,
    "teamsTapHint": MessageLookupByLibrary.simpleMessage(
      "Tap a team to see its players",
    ),
    "teamsTotal": m17,
    "topScorerTitle": MessageLookupByLibrary.simpleMessage("Top scorer"),
    "topScorers": MessageLookupByLibrary.simpleMessage("Top Scorers"),
    "tournamentCompleted": MessageLookupByLibrary.simpleMessage(
      "The tournament is completed!",
    ),
    "tournamentIdMissing": MessageLookupByLibrary.simpleMessage(
      "Tournament ID is missing.",
    ),
    "tournamentsCount": m18,
    "unexpectedError": MessageLookupByLibrary.simpleMessage(
      "An unexpected error occurred.",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "unknownPlayer": MessageLookupByLibrary.simpleMessage("Unknown player"),
    "unknownTeam": MessageLookupByLibrary.simpleMessage("Unknown team"),
    "updateGoal": MessageLookupByLibrary.simpleMessage("Update Goal"),
    "updateMatchStatusFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to update match status.",
    ),
    "updatePlayerFailed": MessageLookupByLibrary.simpleMessage(
      "Can\'t update player. Please try again.",
    ),
    "userNameRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter your name.",
    ),
    "vs": MessageLookupByLibrary.simpleMessage("VS"),
    "won": MessageLookupByLibrary.simpleMessage("Won"),
    "yourName": MessageLookupByLibrary.simpleMessage("Your name"),
    "yourTournaments": MessageLookupByLibrary.simpleMessage("Your tournaments"),
  };
}
