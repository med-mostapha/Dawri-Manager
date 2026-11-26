import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';

extension AppErrorMessage on AppError {
  /// The localized, user-facing message for this error.
  ///
  /// The switch is exhaustive: adding an [AppError] value without a message
  /// is a compile error.
  String message(S s) => switch (this) {
    AppError.loadFailed => s.errorLoadFailed,
    AppError.saveFailed => s.errorSaveFailed,
    AppError.deleteFailed => s.errorDeleteFailed,
    AppError.notFound => s.errorNotFound,
    AppError.unexpected => s.unexpectedError,
    AppError.notEnoughTeams => s.atLeastTwoTeamsRequired,
    AppError.scheduleAlreadyGenerated => s.scheduleAlreadyGenerated,
    AppError.formatLockedAfterSchedule => s.errorFormatLocked,
    AppError.teamCountNotPowerOfTwo => s.errorTeamCountNotPowerOfTwo,
    AppError.drawAlreadyConfirmed => s.errorDrawAlreadyConfirmed,
    AppError.invalidKnockoutDraw => s.errorInvalidDraw,
    AppError.roundNotFinished => s.errorRoundNotFinished,
    AppError.winnerMissing => s.errorWinnerMissing,
    AppError.nextRoundExists => s.errorNextRoundExists,
    AppError.laterRoundFinished => s.cannotReopenMatchLaterRoundFinished,
    AppError.duplicateTeamName => s.duplicateTeamName,
    AppError.teamsLocked => s.cannotModifyTeamsAfterSchedule,
    AppError.playerHasGoals => s.playerHasGoals,
    AppError.matchFinishedReopenFirst => s.errorMatchFinished,
    AppError.playerNotInTeam => s.errorPlayerNotInTeam,
  };
}

/// Maps any caught error to an [AppError]: typed business-rule errors keep
/// their code, anything else becomes [fallback].
AppError appErrorFrom(Object error, AppError fallback) =>
    error is AppException ? error.error : fallback;
