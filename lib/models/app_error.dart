/// Everything that can go wrong in a way the user should be told about.
///
/// View models expose an `AppError?` instead of a message, and the UI turns
/// it into localized text with `error.message(S.of(context))`
/// (see `lib/utils/app_error_l10n.dart`). Never put user-facing text in a
/// view model.
enum AppError {
  // Generic
  loadFailed,
  saveFailed,
  deleteFailed,
  notFound,
  unexpected,

  // Schedule
  notEnoughTeams,
  scheduleAlreadyGenerated,
  formatLockedAfterSchedule,

  // Knockout
  teamCountNotPowerOfTwo,
  drawAlreadyConfirmed,
  invalidKnockoutDraw,
  roundNotFinished,
  winnerMissing,
  nextRoundExists,
  laterRoundFinished,

  // Teams and players
  duplicateTeamName,
  teamsLocked,
  playerHasGoals,

  // Matches and goals
  matchFinishedReopenFirst,
  playerNotInTeam,
}

/// A business-rule violation, thrown by the data layer and turned into an
/// [AppError] by view models.
class AppException implements Exception {
  const AppException(this.error, [this.detail]);

  final AppError error;

  /// Technical detail for logs only. Never shown to the user.
  final String? detail;

  @override
  String toString() =>
      'AppException(${error.name}${detail == null ? '' : ': $detail'})';
}
