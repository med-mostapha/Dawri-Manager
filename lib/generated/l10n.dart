// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Dawri Manager`
  String get pageHomeTitle {
    return Intl.message(
      'Dawri Manager',
      name: 'pageHomeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Players`
  String get players {
    return Intl.message('Players', name: 'players', desc: '', args: []);
  }

  /// `Players ({count})`
  String playersCount(int count) {
    return Intl.message(
      'Players ($count)',
      name: 'playersCount',
      desc: '',
      args: [count],
    );
  }

  /// `Age: {age}`
  String playerAge(int age) {
    return Intl.message('Age: $age', name: 'playerAge', desc: '', args: [age]);
  }

  /// `Are you sure you want to delete this player?`
  String get confirmDeletePlayer {
    return Intl.message(
      'Are you sure you want to delete this player?',
      name: 'confirmDeletePlayer',
      desc: '',
      args: [],
    );
  }

  /// `No players yet`
  String get noPlayersYet {
    return Intl.message(
      'No players yet',
      name: 'noPlayersYet',
      desc: '',
      args: [],
    );
  }

  /// `Add Player`
  String get addPlayer {
    return Intl.message('Add Player', name: 'addPlayer', desc: '', args: []);
  }

  /// `Edit Player`
  String get editPlayer {
    return Intl.message('Edit Player', name: 'editPlayer', desc: '', args: []);
  }

  /// `Player name`
  String get playerName {
    return Intl.message('Player name', name: 'playerName', desc: '', args: []);
  }

  /// `Age (optional)`
  String get playerAgeOptional {
    return Intl.message(
      'Age (optional)',
      name: 'playerAgeOptional',
      desc: '',
      args: [],
    );
  }

  /// `Age`
  String get playerAgeText {
    return Intl.message('Age', name: 'playerAgeText', desc: '', args: []);
  }

  /// `Unknown`
  String get unknown {
    return Intl.message('Unknown', name: 'unknown', desc: '', args: []);
  }

  /// `Player name is required.`
  String get playerNameRequired {
    return Intl.message(
      'Player name is required.',
      name: 'playerNameRequired',
      desc: '',
      args: [],
    );
  }

  /// `Age must be between 1 and 99.`
  String get invalidPlayerAge {
    return Intl.message(
      'Age must be between 1 and 99.',
      name: 'invalidPlayerAge',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Create`
  String get create {
    return Intl.message('Create', name: 'create', desc: '', args: []);
  }

  /// `Save Changes`
  String get saveChanges {
    return Intl.message(
      'Save Changes',
      name: 'saveChanges',
      desc: '',
      args: [],
    );
  }

  /// `Can't add player. Please try again.`
  String get addPlayerFailed {
    return Intl.message(
      'Can\'t add player. Please try again.',
      name: 'addPlayerFailed',
      desc: '',
      args: [],
    );
  }

  /// `Can't update player. Please try again.`
  String get updatePlayerFailed {
    return Intl.message(
      'Can\'t update player. Please try again.',
      name: 'updatePlayerFailed',
      desc: '',
      args: [],
    );
  }

  /// `Delete player`
  String get deletePlayer {
    return Intl.message(
      'Delete player',
      name: 'deletePlayer',
      desc: '',
      args: [],
    );
  }

  /// `Teams ({count})`
  String teamsCount(int count) {
    return Intl.message(
      'Teams ($count)',
      name: 'teamsCount',
      desc: '',
      args: [count],
    );
  }

  /// `No Teams Yet`
  String get noTeamYet {
    return Intl.message('No Teams Yet', name: 'noTeamYet', desc: '', args: []);
  }

  /// `Add Team`
  String get addTeam {
    return Intl.message('Add Team', name: 'addTeam', desc: '', args: []);
  }

  /// `Edit Team`
  String get editTeam {
    return Intl.message('Edit Team', name: 'editTeam', desc: '', args: []);
  }

  /// `Team name`
  String get teamName {
    return Intl.message('Team name', name: 'teamName', desc: '', args: []);
  }

  /// `Please enter a team name.`
  String get teamNameRequired {
    return Intl.message(
      'Please enter a team name.',
      name: 'teamNameRequired',
      desc: '',
      args: [],
    );
  }

  /// `A team with this name may already exist in this tournament.`
  String get duplicateTeamName {
    return Intl.message(
      'A team with this name may already exist in this tournament.',
      name: 'duplicateTeamName',
      desc: '',
      args: [],
    );
  }

  /// `An unexpected error occurred.`
  String get unexpectedError {
    return Intl.message(
      'An unexpected error occurred.',
      name: 'unexpectedError',
      desc: '',
      args: [],
    );
  }

  /// `Delete {teamName}?`
  String deleteTeamTitle(String teamName) {
    return Intl.message(
      'Delete $teamName?',
      name: 'deleteTeamTitle',
      desc: '',
      args: [teamName],
    );
  }

  /// `Are you sure you want to delete this team?`
  String get confirmDeleteTeam {
    return Intl.message(
      'Are you sure you want to delete this team?',
      name: 'confirmDeleteTeam',
      desc: '',
      args: [],
    );
  }

  /// `Schedule already generated`
  String get scheduleAlreadyGenerated {
    return Intl.message(
      'Schedule already generated',
      name: 'scheduleAlreadyGenerated',
      desc: '',
      args: [],
    );
  }

  /// `You cannot add, edit, or delete teams after generating the schedule.`
  String get cannotModifyTeamsAfterSchedule {
    return Intl.message(
      'You cannot add, edit, or delete teams after generating the schedule.',
      name: 'cannotModifyTeamsAfterSchedule',
      desc: '',
      args: [],
    );
  }

  /// `OK`
  String get ok {
    return Intl.message('OK', name: 'ok', desc: '', args: []);
  }

  /// `No matches yet`
  String get noMatchesYet {
    return Intl.message(
      'No matches yet',
      name: 'noMatchesYet',
      desc: '',
      args: [],
    );
  }

  /// `Add at least two teams to generate the schedule.`
  String get addTwoTeamsToGenerateSchedule {
    return Intl.message(
      'Add at least two teams to generate the schedule.',
      name: 'addTwoTeamsToGenerateSchedule',
      desc: '',
      args: [],
    );
  }

  /// `Generating...`
  String get generating {
    return Intl.message(
      'Generating...',
      name: 'generating',
      desc: '',
      args: [],
    );
  }

  /// `Generate Schedule`
  String get generateSchedule {
    return Intl.message(
      'Generate Schedule',
      name: 'generateSchedule',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `{count, plural, =1{1 match} other{{count} matches}}`
  String matchesCount(int count) {
    return Intl.plural(
      count,
      one: '1 match',
      other: '$count matches',
      name: 'matchesCount',
      desc: '',
      args: [count],
    );
  }

  /// `Refresh`
  String get refresh {
    return Intl.message('Refresh', name: 'refresh', desc: '', args: []);
  }

  /// `Round {number}`
  String roundTitle(int number) {
    return Intl.message(
      'Round $number',
      name: 'roundTitle',
      desc: '',
      args: [number],
    );
  }

  /// `Unknown team`
  String get unknownTeam {
    return Intl.message(
      'Unknown team',
      name: 'unknownTeam',
      desc: '',
      args: [],
    );
  }

  /// `Finished`
  String get finished {
    return Intl.message('Finished', name: 'finished', desc: '', args: []);
  }

  /// `Scheduled`
  String get scheduled {
    return Intl.message('Scheduled', name: 'scheduled', desc: '', args: []);
  }

  /// `Reopen Match?`
  String get reopenMatchTitle {
    return Intl.message(
      'Reopen Match?',
      name: 'reopenMatchTitle',
      desc: '',
      args: [],
    );
  }

  /// `Finish Match?`
  String get finishMatchTitle {
    return Intl.message(
      'Finish Match?',
      name: 'finishMatchTitle',
      desc: '',
      args: [],
    );
  }

  /// `This match will become editable again.`
  String get reopenMatchMessage {
    return Intl.message(
      'This match will become editable again.',
      name: 'reopenMatchMessage',
      desc: '',
      args: [],
    );
  }

  /// `The result will count in the standings and top scorers.`
  String get finishMatchMessage {
    return Intl.message(
      'The result will count in the standings and top scorers.',
      name: 'finishMatchMessage',
      desc: '',
      args: [],
    );
  }

  /// `Reopen`
  String get reopen {
    return Intl.message('Reopen', name: 'reopen', desc: '', args: []);
  }

  /// `Finish`
  String get finish {
    return Intl.message('Finish', name: 'finish', desc: '', args: []);
  }

  /// `Invalid match ID.`
  String get invalidMatchId {
    return Intl.message(
      'Invalid match ID.',
      name: 'invalidMatchId',
      desc: '',
      args: [],
    );
  }

  /// `Match status was not changed. Please refresh.`
  String get matchStatusNotChanged {
    return Intl.message(
      'Match status was not changed. Please refresh.',
      name: 'matchStatusNotChanged',
      desc: '',
      args: [],
    );
  }

  /// `Match reopened.`
  String get matchReopened {
    return Intl.message(
      'Match reopened.',
      name: 'matchReopened',
      desc: '',
      args: [],
    );
  }

  /// `Match finished.`
  String get matchFinished {
    return Intl.message(
      'Match finished.',
      name: 'matchFinished',
      desc: '',
      args: [],
    );
  }

  /// `Failed to update match status.`
  String get updateMatchStatusFailed {
    return Intl.message(
      'Failed to update match status.',
      name: 'updateMatchStatusFailed',
      desc: '',
      args: [],
    );
  }

  /// `Match Details`
  String get matchDetails {
    return Intl.message(
      'Match Details',
      name: 'matchDetails',
      desc: '',
      args: [],
    );
  }

  /// `Reopen the match before adding goals.`
  String get reopenMatchBeforeAddingGoals {
    return Intl.message(
      'Reopen the match before adding goals.',
      name: 'reopenMatchBeforeAddingGoals',
      desc: '',
      args: [],
    );
  }

  /// `Add Goal`
  String get addGoal {
    return Intl.message('Add Goal', name: 'addGoal', desc: '', args: []);
  }

  /// `Goals`
  String get goals {
    return Intl.message('Goals', name: 'goals', desc: '', args: []);
  }

  /// `{count} goals`
  String goalsCount(Object count) {
    return Intl.message(
      '$count goals',
      name: 'goalsCount',
      desc: '',
      args: [count],
    );
  }

  /// `No goals recorded yet.`
  String get noGoalsRecordedYet {
    return Intl.message(
      'No goals recorded yet.',
      name: 'noGoalsRecordedYet',
      desc: '',
      args: [],
    );
  }

  /// `Loading...`
  String get loading {
    return Intl.message('Loading...', name: 'loading', desc: '', args: []);
  }

  /// `Unknown player`
  String get unknownPlayer {
    return Intl.message(
      'Unknown player',
      name: 'unknownPlayer',
      desc: '',
      args: [],
    );
  }

  /// `Delete Goal?`
  String get deleteGoalTitle {
    return Intl.message(
      'Delete Goal?',
      name: 'deleteGoalTitle',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete this goal?`
  String get confirmDeleteGoal {
    return Intl.message(
      'Are you sure you want to delete this goal?',
      name: 'confirmDeleteGoal',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `Failed to delete goal.`
  String get deleteGoalFailed {
    return Intl.message(
      'Failed to delete goal.',
      name: 'deleteGoalFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not find both teams.`
  String get couldNotFindBothTeams {
    return Intl.message(
      'Could not find both teams.',
      name: 'couldNotFindBothTeams',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load teams.`
  String get failedToLoadTeams {
    return Intl.message(
      'Failed to load teams.',
      name: 'failedToLoadTeams',
      desc: '',
      args: [],
    );
  }

  /// `Edit Goal`
  String get editGoal {
    return Intl.message('Edit Goal', name: 'editGoal', desc: '', args: []);
  }

  /// `Save Goal`
  String get saveGoal {
    return Intl.message('Save Goal', name: 'saveGoal', desc: '', args: []);
  }

  /// `Update Goal`
  String get updateGoal {
    return Intl.message('Update Goal', name: 'updateGoal', desc: '', args: []);
  }

  /// `Team`
  String get team {
    return Intl.message('Team', name: 'team', desc: '', args: []);
  }

  /// `Player`
  String get player {
    return Intl.message('Player', name: 'player', desc: '', args: []);
  }

  /// `Select a team first`
  String get selectTeamFirst {
    return Intl.message(
      'Select a team first',
      name: 'selectTeamFirst',
      desc: '',
      args: [],
    );
  }

  /// `Select a player`
  String get selectPlayer {
    return Intl.message(
      'Select a player',
      name: 'selectPlayer',
      desc: '',
      args: [],
    );
  }

  /// `Minute`
  String get minute {
    return Intl.message('Minute', name: 'minute', desc: '', args: []);
  }

  /// `Failed to load players.`
  String get failedToLoadPlayers {
    return Intl.message(
      'Failed to load players.',
      name: 'failedToLoadPlayers',
      desc: '',
      args: [],
    );
  }

  /// `Please select a team.`
  String get pleaseSelectTeam {
    return Intl.message(
      'Please select a team.',
      name: 'pleaseSelectTeam',
      desc: '',
      args: [],
    );
  }

  /// `Please select a player.`
  String get pleaseSelectPlayer {
    return Intl.message(
      'Please select a player.',
      name: 'pleaseSelectPlayer',
      desc: '',
      args: [],
    );
  }

  /// `The match ID is missing.`
  String get matchIdMissing {
    return Intl.message(
      'The match ID is missing.',
      name: 'matchIdMissing',
      desc: '',
      args: [],
    );
  }

  /// `Failed to save the goal.`
  String get failedToSaveGoal {
    return Intl.message(
      'Failed to save the goal.',
      name: 'failedToSaveGoal',
      desc: '',
      args: [],
    );
  }

  /// `Increase by {amount}`
  String increaseBy(int amount) {
    return Intl.message(
      'Increase by $amount',
      name: 'increaseBy',
      desc: '',
      args: [amount],
    );
  }

  /// `Decrease by {amount}`
  String decreaseBy(int amount) {
    return Intl.message(
      'Decrease by $amount',
      name: 'decreaseBy',
      desc: '',
      args: [amount],
    );
  }

  /// `No standings yet`
  String get noStandingsYet {
    return Intl.message(
      'No standings yet',
      name: 'noStandingsYet',
      desc: '',
      args: [],
    );
  }

  /// `Add teams and finish matches to see the standings.`
  String get addTeamsAndFinishMatches {
    return Intl.message(
      'Add teams and finish matches to see the standings.',
      name: 'addTeamsAndFinishMatches',
      desc: '',
      args: [],
    );
  }

  /// `Teams`
  String get teams {
    return Intl.message('Teams', name: 'teams', desc: '', args: []);
  }

  /// `Matches played`
  String get matchesPlayed {
    return Intl.message(
      'Matches played',
      name: 'matchesPlayed',
      desc: '',
      args: [],
    );
  }

  /// `Leader`
  String get leader {
    return Intl.message('Leader', name: 'leader', desc: '', args: []);
  }

  /// `P: Played  W: Won  D: Drawn  L: Lost\nGF: Goals For  GA: Goals Against  GD: Goal Difference  PTS: Points`
  String get standingsLegend {
    return Intl.message(
      'P: Played  W: Won  D: Drawn  L: Lost\nGF: Goals For  GA: Goals Against  GD: Goal Difference  PTS: Points',
      name: 'standingsLegend',
      desc: '',
      args: [],
    );
  }

  /// `Played`
  String get played {
    return Intl.message('Played', name: 'played', desc: '', args: []);
  }

  /// `Won`
  String get won {
    return Intl.message('Won', name: 'won', desc: '', args: []);
  }

  /// `Drawn`
  String get drawn {
    return Intl.message('Drawn', name: 'drawn', desc: '', args: []);
  }

  /// `Lost`
  String get lost {
    return Intl.message('Lost', name: 'lost', desc: '', args: []);
  }

  /// `For`
  String get goalsFor {
    return Intl.message('For', name: 'goalsFor', desc: '', args: []);
  }

  /// `Against`
  String get goalsAgainst {
    return Intl.message('Against', name: 'goalsAgainst', desc: '', args: []);
  }

  /// `Difference`
  String get goalDifference {
    return Intl.message(
      'Difference',
      name: 'goalDifference',
      desc: '',
      args: [],
    );
  }

  /// `Points`
  String get points {
    return Intl.message('Points', name: 'points', desc: '', args: []);
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `No goals scored yet.`
  String get noGoalsScoredYet {
    return Intl.message(
      'No goals scored yet.',
      name: 'noGoalsScoredYet',
      desc: '',
      args: [],
    );
  }

  /// `Matches`
  String get matches {
    return Intl.message('Matches', name: 'matches', desc: '', args: []);
  }

  /// `Standings`
  String get standings {
    return Intl.message('Standings', name: 'standings', desc: '', args: []);
  }

  /// `Top Scorers`
  String get topScorers {
    return Intl.message('Top Scorers', name: 'topScorers', desc: '', args: []);
  }

  /// `Are you sure you want to delete?`
  String get confirmDeleteMessage {
    return Intl.message(
      'Are you sure you want to delete?',
      name: 'confirmDeleteMessage',
      desc: '',
      args: [],
    );
  }

  /// `Reload tournaments`
  String get reloadTournaments {
    return Intl.message(
      'Reload tournaments',
      name: 'reloadTournaments',
      desc: '',
      args: [],
    );
  }

  /// `No tournament yet!`
  String get noTournamentYet {
    return Intl.message(
      'No tournament yet!',
      name: 'noTournamentYet',
      desc: '',
      args: [],
    );
  }

  /// `Single round`
  String get singleRound {
    return Intl.message(
      'Single round',
      name: 'singleRound',
      desc: '',
      args: [],
    );
  }

  /// `Home and away`
  String get homeAndAway {
    return Intl.message(
      'Home and away',
      name: 'homeAndAway',
      desc: '',
      args: [],
    );
  }

  /// `Knockout`
  String get knockout {
    return Intl.message('Knockout', name: 'knockout', desc: '', args: []);
  }

  /// `Delete championship`
  String get deleteChampionship {
    return Intl.message(
      'Delete championship',
      name: 'deleteChampionship',
      desc: '',
      args: [],
    );
  }

  /// `Delete {name}?`
  String deleteTournamentTitle(Object name) {
    return Intl.message(
      'Delete $name?',
      name: 'deleteTournamentTitle',
      desc: '',
      args: [name],
    );
  }

  /// `Add Championship`
  String get addChampionship {
    return Intl.message(
      'Add Championship',
      name: 'addChampionship',
      desc: '',
      args: [],
    );
  }

  /// `Edit Championship`
  String get editChampionship {
    return Intl.message(
      'Edit Championship',
      name: 'editChampionship',
      desc: '',
      args: [],
    );
  }

  /// `Championship name`
  String get championshipName {
    return Intl.message(
      'Championship name',
      name: 'championshipName',
      desc: '',
      args: [],
    );
  }

  /// `Match format`
  String get matchFormat {
    return Intl.message(
      'Match format',
      name: 'matchFormat',
      desc: '',
      args: [],
    );
  }

  /// `Cannot save tournament`
  String get cannotSaveTournament {
    return Intl.message(
      'Cannot save tournament',
      name: 'cannotSaveTournament',
      desc: '',
      args: [],
    );
  }

  /// `Please try again.`
  String get pleaseTryAgain {
    return Intl.message(
      'Please try again.',
      name: 'pleaseTryAgain',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a championship name.`
  String get enterChampionshipName {
    return Intl.message(
      'Please enter a championship name.',
      name: 'enterChampionshipName',
      desc: '',
      args: [],
    );
  }

  /// `One leg`
  String get oneLeg {
    return Intl.message('One leg', name: 'oneLeg', desc: '', args: []);
  }

  /// `Home and away`
  String get homeAndAwayEnglish {
    return Intl.message(
      'Home and away',
      name: 'homeAndAwayEnglish',
      desc: '',
      args: [],
    );
  }

  /// `Tournament ID is missing.`
  String get tournamentIdMissing {
    return Intl.message(
      'Tournament ID is missing.',
      name: 'tournamentIdMissing',
      desc: '',
      args: [],
    );
  }

  /// `At least two teams are required.`
  String get atLeastTwoTeamsRequired {
    return Intl.message(
      'At least two teams are required.',
      name: 'atLeastTwoTeamsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Failed to generate the schedule.`
  String get failedGenerateSchedule {
    return Intl.message(
      'Failed to generate the schedule.',
      name: 'failedGenerateSchedule',
      desc: '',
      args: [],
    );
  }

  /// `This player has recorded goals and cannot be deleted.`
  String get playerHasGoals {
    return Intl.message(
      'This player has recorded goals and cannot be deleted.',
      name: 'playerHasGoals',
      desc: '',
      args: [],
    );
  }

  /// `Cannot delete player`
  String get cannotDeletePlayer {
    return Intl.message(
      'Cannot delete player',
      name: 'cannotDeletePlayer',
      desc: '',
      args: [],
    );
  }

  /// `Select the winner`
  String get selectWinnerTitle {
    return Intl.message(
      'Select the winner',
      name: 'selectWinnerTitle',
      desc: '',
      args: [],
    );
  }

  /// `The match is tied. Select the team that qualifies for the next round.`
  String get selectWinnerMessage {
    return Intl.message(
      'The match is tied. Select the team that qualifies for the next round.',
      name: 'selectWinnerMessage',
      desc: '',
      args: [],
    );
  }

  /// `Generate Draw`
  String get generateDraw {
    return Intl.message(
      'Generate Draw',
      name: 'generateDraw',
      desc: '',
      args: [],
    );
  }

  /// `Knockout Draw Preview`
  String get knockoutDrawPreview {
    return Intl.message(
      'Knockout Draw Preview',
      name: 'knockoutDrawPreview',
      desc: '',
      args: [],
    );
  }

  /// `Review the first round matches before confirming the draw.`
  String get reviewFirstRound {
    return Intl.message(
      'Review the first round matches before confirming the draw.',
      name: 'reviewFirstRound',
      desc: '',
      args: [],
    );
  }

  /// `Reshuffle`
  String get reshuffle {
    return Intl.message('Reshuffle', name: 'reshuffle', desc: '', args: []);
  }

  /// `Confirm Draw`
  String get confirmDraw {
    return Intl.message(
      'Confirm Draw',
      name: 'confirmDraw',
      desc: '',
      args: [],
    );
  }

  /// `Reopening this match will delete all scheduled matches in later rounds, including their recorded goals and scores. Do you want to continue?`
  String get reopenMatchWithLaterRoundsMessage {
    return Intl.message(
      'Reopening this match will delete all scheduled matches in later rounds, including their recorded goals and scores. Do you want to continue?',
      name: 'reopenMatchWithLaterRoundsMessage',
      desc: '',
      args: [],
    );
  }

  /// `You cannot reopen this match because at least one match in a later round has already finished.`
  String get cannotReopenMatchLaterRoundFinished {
    return Intl.message(
      'You cannot reopen this match because at least one match in a later round has already finished.',
      name: 'cannotReopenMatchLaterRoundFinished',
      desc: '',
      args: [],
    );
  }

  /// `Next Round`
  String get nextRoundTitle {
    return Intl.message(
      'Next Round',
      name: 'nextRoundTitle',
      desc: '',
      args: [],
    );
  }

  /// `The following teams have qualified. Do you want to create these matches?`
  String get nextRoundMessage {
    return Intl.message(
      'The following teams have qualified. Do you want to create these matches?',
      name: 'nextRoundMessage',
      desc: '',
      args: [],
    );
  }

  /// `The next round has been created successfully.`
  String get nextRoundCreated {
    return Intl.message(
      'The next round has been created successfully.',
      name: 'nextRoundCreated',
      desc: '',
      args: [],
    );
  }

  /// `Could not create the next round.`
  String get nextRoundCreationFailed {
    return Intl.message(
      'Could not create the next round.',
      name: 'nextRoundCreationFailed',
      desc: '',
      args: [],
    );
  }

  /// `The tournament is completed!`
  String get tournamentCompleted {
    return Intl.message(
      'The tournament is completed!',
      name: 'tournamentCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Export Tournament`
  String get exportTournament {
    return Intl.message(
      'Export Tournament',
      name: 'exportTournament',
      desc: '',
      args: [],
    );
  }

  /// `Bracket`
  String get bracket {
    return Intl.message('Bracket', name: 'bracket', desc: '', args: []);
  }

  /// `Create next round`
  String get createNextRound {
    return Intl.message(
      'Create next round',
      name: 'createNextRound',
      desc: '',
      args: [],
    );
  }

  /// `Round {number} is finished. The winners are ready for the next round.`
  String roundFinishedReadyForNext(int number) {
    return Intl.message(
      'Round $number is finished. The winners are ready for the next round.',
      name: 'roundFinishedReadyForNext',
      desc: '',
      args: [number],
    );
  }

  /// `Champion: {teamName}`
  String championBanner(String teamName) {
    return Intl.message(
      'Champion: $teamName',
      name: 'championBanner',
      desc: '',
      args: [teamName],
    );
  }

  /// `Could not load the data. Please try again.`
  String get errorLoadFailed {
    return Intl.message(
      'Could not load the data. Please try again.',
      name: 'errorLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not save. Please try again.`
  String get errorSaveFailed {
    return Intl.message(
      'Could not save. Please try again.',
      name: 'errorSaveFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not delete. Please try again.`
  String get errorDeleteFailed {
    return Intl.message(
      'Could not delete. Please try again.',
      name: 'errorDeleteFailed',
      desc: '',
      args: [],
    );
  }

  /// `This item no longer exists. Please refresh.`
  String get errorNotFound {
    return Intl.message(
      'This item no longer exists. Please refresh.',
      name: 'errorNotFound',
      desc: '',
      args: [],
    );
  }

  /// `You cannot change the match format after generating the schedule.`
  String get errorFormatLocked {
    return Intl.message(
      'You cannot change the match format after generating the schedule.',
      name: 'errorFormatLocked',
      desc: '',
      args: [],
    );
  }

  /// `A knockout tournament needs 2, 4, 8, 16… teams.`
  String get errorTeamCountNotPowerOfTwo {
    return Intl.message(
      'A knockout tournament needs 2, 4, 8, 16… teams.',
      name: 'errorTeamCountNotPowerOfTwo',
      desc: '',
      args: [],
    );
  }

  /// `The knockout draw has already been confirmed.`
  String get errorDrawAlreadyConfirmed {
    return Intl.message(
      'The knockout draw has already been confirmed.',
      name: 'errorDrawAlreadyConfirmed',
      desc: '',
      args: [],
    );
  }

  /// `The draw no longer matches the teams. Please draw again.`
  String get errorInvalidDraw {
    return Intl.message(
      'The draw no longer matches the teams. Please draw again.',
      name: 'errorInvalidDraw',
      desc: '',
      args: [],
    );
  }

  /// `All matches in this round must be finished first.`
  String get errorRoundNotFinished {
    return Intl.message(
      'All matches in this round must be finished first.',
      name: 'errorRoundNotFinished',
      desc: '',
      args: [],
    );
  }

  /// `A winner must be selected for this match.`
  String get errorWinnerMissing {
    return Intl.message(
      'A winner must be selected for this match.',
      name: 'errorWinnerMissing',
      desc: '',
      args: [],
    );
  }

  /// `The next round already exists.`
  String get errorNextRoundExists {
    return Intl.message(
      'The next round already exists.',
      name: 'errorNextRoundExists',
      desc: '',
      args: [],
    );
  }

  /// `This match is finished. Reopen it to change its goals.`
  String get errorMatchFinished {
    return Intl.message(
      'This match is finished. Reopen it to change its goals.',
      name: 'errorMatchFinished',
      desc: '',
      args: [],
    );
  }

  /// `The selected player does not play for this team.`
  String get errorPlayerNotInTeam {
    return Intl.message(
      'The selected player does not play for this team.',
      name: 'errorPlayerNotInTeam',
      desc: '',
      args: [],
    );
  }

  /// `VS`
  String get vs {
    return Intl.message('VS', name: 'vs', desc: '', args: []);
  }

  /// `Column settings`
  String get columnSettings {
    return Intl.message(
      'Column settings',
      name: 'columnSettings',
      desc: '',
      args: [],
    );
  }

  /// `Change language`
  String get changeLanguage {
    return Intl.message(
      'Change language',
      name: 'changeLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Export failed. Please try again.`
  String get exportFailed {
    return Intl.message(
      'Export failed. Please try again.',
      name: 'exportFailed',
      desc: '',
      args: [],
    );
  }

  /// `Exporting…`
  String get exporting {
    return Intl.message('Exporting…', name: 'exporting', desc: '', args: []);
  }

  /// `Knockout needs 2, 4, 8, 16… teams (now {count}).`
  String knockoutTeamCountHint(int count) {
    return Intl.message(
      'Knockout needs 2, 4, 8, 16… teams (now $count).',
      name: 'knockoutTeamCountHint',
      desc: '',
      args: [count],
    );
  }

  /// `{count} teams: ready for the knockout draw.`
  String knockoutTeamCountReady(int count) {
    return Intl.message(
      '$count teams: ready for the knockout draw.',
      name: 'knockoutTeamCountReady',
      desc: '',
      args: [count],
    );
  }

  /// `Your tournaments`
  String get yourTournaments {
    return Intl.message(
      'Your tournaments',
      name: 'yourTournaments',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 tournament} other{{count} tournaments}}`
  String tournamentsCount(int count) {
    return Intl.plural(
      count,
      one: '1 tournament',
      other: '$count tournaments',
      name: 'tournamentsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Create tournament`
  String get createTournament {
    return Intl.message(
      'Create tournament',
      name: 'createTournament',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 team} other{{count} teams}}`
  String teamsTotal(int count) {
    return Intl.plural(
      count,
      one: '1 team',
      other: '$count teams',
      name: 'teamsTotal',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 player} other{{count} players}}`
  String playersTotal(int count) {
    return Intl.plural(
      count,
      one: '1 player',
      other: '$count players',
      name: 'playersTotal',
      desc: '',
      args: [count],
    );
  }

  /// `Tap a team to see its players`
  String get teamsTapHint {
    return Intl.message(
      'Tap a team to see its players',
      name: 'teamsTapHint',
      desc: '',
      args: [],
    );
  }

  /// `Search teams`
  String get searchTeams {
    return Intl.message(
      'Search teams',
      name: 'searchTeams',
      desc: '',
      args: [],
    );
  }

  /// `Close search`
  String get closeSearch {
    return Intl.message(
      'Close search',
      name: 'closeSearch',
      desc: '',
      args: [],
    );
  }

  /// `Clear`
  String get clearSearch {
    return Intl.message('Clear', name: 'clearSearch', desc: '', args: []);
  }

  /// `Sort`
  String get sortTeams {
    return Intl.message('Sort', name: 'sortTeams', desc: '', args: []);
  }

  /// `Order added`
  String get sortAdded {
    return Intl.message('Order added', name: 'sortAdded', desc: '', args: []);
  }

  /// `Most players first`
  String get sortMostPlayers {
    return Intl.message(
      'Most players first',
      name: 'sortMostPlayers',
      desc: '',
      args: [],
    );
  }

  /// `Fewest players first`
  String get sortFewestPlayers {
    return Intl.message(
      'Fewest players first',
      name: 'sortFewestPlayers',
      desc: '',
      args: [],
    );
  }

  /// `No team matches your search`
  String get noTeamMatches {
    return Intl.message(
      'No team matches your search',
      name: 'noTeamMatches',
      desc: '',
      args: [],
    );
  }

  /// `Search or sort teams`
  String get searchTeamsHint {
    return Intl.message(
      'Search or sort teams',
      name: 'searchTeamsHint',
      desc: '',
      args: [],
    );
  }

  /// `Search players`
  String get searchPlayers {
    return Intl.message(
      'Search players',
      name: 'searchPlayers',
      desc: '',
      args: [],
    );
  }

  /// `No player matches your search`
  String get noPlayerMatches {
    return Intl.message(
      'No player matches your search',
      name: 'noPlayerMatches',
      desc: '',
      args: [],
    );
  }

  /// `Completed`
  String get roundCompleted {
    return Intl.message(
      'Completed',
      name: 'roundCompleted',
      desc: '',
      args: [],
    );
  }

  /// `In progress`
  String get roundInProgress {
    return Intl.message(
      'In progress',
      name: 'roundInProgress',
      desc: '',
      args: [],
    );
  }

  /// `Upcoming`
  String get roundUpcoming {
    return Intl.message('Upcoming', name: 'roundUpcoming', desc: '', args: []);
  }

  /// `Delete goal`
  String get deleteGoal {
    return Intl.message('Delete goal', name: 'deleteGoal', desc: '', args: []);
  }

  /// `Standings table`
  String get standingsTable {
    return Intl.message(
      'Standings table',
      name: 'standingsTable',
      desc: '',
      args: [],
    );
  }

  /// `Top scorer`
  String get topScorerTitle {
    return Intl.message(
      'Top scorer',
      name: 'topScorerTitle',
      desc: '',
      args: [],
    );
  }

  /// `Switch to dark mode`
  String get switchToDarkMode {
    return Intl.message(
      'Switch to dark mode',
      name: 'switchToDarkMode',
      desc: '',
      args: [],
    );
  }

  /// `Switch to light mode`
  String get switchToLightMode {
    return Intl.message(
      'Switch to light mode',
      name: 'switchToLightMode',
      desc: '',
      args: [],
    );
  }

  /// `Welcome to Dawri Manager`
  String get onboardingWelcomeTitle {
    return Intl.message(
      'Welcome to Dawri Manager',
      name: 'onboardingWelcomeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Organize your football tournaments in a few taps. Everything stays on your phone and works without internet.`
  String get onboardingWelcomeBody {
    return Intl.message(
      'Organize your football tournaments in a few taps. Everything stays on your phone and works without internet.',
      name: 'onboardingWelcomeBody',
      desc: '',
      args: [],
    );
  }

  /// `Leagues and cups`
  String get onboardingFormatsTitle {
    return Intl.message(
      'Leagues and cups',
      name: 'onboardingFormatsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Run a league (single round or home and away) or a knockout cup. Add your teams and the match schedule is created for you.`
  String get onboardingFormatsBody {
    return Intl.message(
      'Run a league (single round or home and away) or a knockout cup. Add your teams and the match schedule is created for you.',
      name: 'onboardingFormatsBody',
      desc: '',
      args: [],
    );
  }

  /// `Results and stats`
  String get onboardingStatsTitle {
    return Intl.message(
      'Results and stats',
      name: 'onboardingStatsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Record scores and goal scorers. The standings table, the bracket and the top scorers update by themselves.`
  String get onboardingStatsBody {
    return Intl.message(
      'Record scores and goal scorers. The standings table, the bracket and the top scorers update by themselves.',
      name: 'onboardingStatsBody',
      desc: '',
      args: [],
    );
  }

  /// `What's your name?`
  String get onboardingNameTitle {
    return Intl.message(
      'What\'s your name?',
      name: 'onboardingNameTitle',
      desc: '',
      args: [],
    );
  }

  /// `We'll use it to greet you. You can change it later from the Home screen.`
  String get onboardingNameBody {
    return Intl.message(
      'We\'ll use it to greet you. You can change it later from the Home screen.',
      name: 'onboardingNameBody',
      desc: '',
      args: [],
    );
  }

  /// `Your name`
  String get yourName {
    return Intl.message('Your name', name: 'yourName', desc: '', args: []);
  }

  /// `Please enter your name.`
  String get userNameRequired {
    return Intl.message(
      'Please enter your name.',
      name: 'userNameRequired',
      desc: '',
      args: [],
    );
  }

  /// `Skip`
  String get onboardingSkip {
    return Intl.message('Skip', name: 'onboardingSkip', desc: '', args: []);
  }

  /// `Next`
  String get onboardingNext {
    return Intl.message('Next', name: 'onboardingNext', desc: '', args: []);
  }

  /// `Back`
  String get onboardingBack {
    return Intl.message('Back', name: 'onboardingBack', desc: '', args: []);
  }

  /// `Get started`
  String get onboardingStart {
    return Intl.message(
      'Get started',
      name: 'onboardingStart',
      desc: '',
      args: [],
    );
  }

  /// `Page {page} of {total}`
  String onboardingPageLabel(int page, int total) {
    return Intl.message(
      'Page $page of $total',
      name: 'onboardingPageLabel',
      desc: '',
      args: [page, total],
    );
  }

  /// `Hello, {name}`
  String greetingUser(String name) {
    return Intl.message(
      'Hello, $name',
      name: 'greetingUser',
      desc: '',
      args: [name],
    );
  }

  /// `Change your name`
  String get editUserName {
    return Intl.message(
      'Change your name',
      name: 'editUserName',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
