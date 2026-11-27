import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tournament_organizer/widgets/scrolling_text.dart';
import 'package:provider/provider.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/add_tournament_dialog.dart';
import 'package:tournament_organizer/pages/tournament_details_page.dart';

import 'package:tournament_organizer/viewmodels/tournament_view_model.dart';
import 'package:tournament_organizer/widgets/alert_dialog.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/utils/date_utils.dart';
import 'package:tournament_organizer/widgets/empty_state.dart';
import 'package:tournament_organizer/widgets/entity_card.dart';
import 'package:tournament_organizer/widgets/error_state.dart';
import 'package:tournament_organizer/widgets/language_menu_button.dart';
import 'package:tournament_organizer/utils/user_storage.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<Locale> onLanguageChanged;

  /// Called with the mode the user switched to (light or dark).
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  /// The name given in the onboarding; no greeting when `null`.
  final String? userName;

  /// Called with the new (trimmed) name when the user edits it.
  final ValueChanged<String>? onUserNameChanged;

  const HomePage({
    super.key,
    required this.title,
    required this.onLanguageChanged,
    this.onThemeModeChanged,
    this.userName,
    this.onUserNameChanged,
  });

  final String title;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TournamentViewModel>().loadTournaments();
    });
  }

  void _deleteTournament(Tournament t) {
    showDeleteDialog(
      context: context,
      title: S.of(context).deleteTournamentTitle(t.name),
      message: S.of(context).confirmDeleteMessage,
      onConfirm: () =>
          context.read<TournamentViewModel>().deleteTournament(t.id!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TournamentViewModel>();
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          LanguageMenuButton(onLanguageChanged: widget.onLanguageChanged),
          _themeButton(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog<void>(
            context: context,
            builder: (_) => const AddTournamentDialog(null),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(s.createTournament),
      ),
      body: Column(
        children: [
          if (widget.userName case final name?)
            _Greeting(
              name: name,
              onEdit: widget.onUserNameChanged == null
                  ? null
                  : () => _editUserName(name),
            ),
          Expanded(child: _tournamentsBody(viewModel)),
        ],
      ),
    );
  }

  Future<void> _editUserName(String current) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: current),
    );

    if (name != null) widget.onUserNameChanged?.call(name);
  }

  Widget _tournamentsBody(TournamentViewModel viewModel) {
    final s = S.of(context);

    return switch ((
      viewModel.isLoading,
      viewModel.error,
      viewModel.tournaments,
    )) {
      // Full-screen spinner on the first load only: on a pull to refresh
      // the list stays and the pull spinner shows.
      (true, _, final tournaments) when tournaments.isEmpty => const Center(
        child: CircularProgressIndicator(),
      ),
      (_, final AppError e, _) => ErrorState(
        message: e.message(s),
        retryLabel: s.reloadTournaments,
        onRetry: () => viewModel.loadTournaments(),
      ),
      (_, _, final tournaments) when tournaments.isEmpty => RefreshIndicator(
        onRefresh: viewModel.loadTournaments,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: AppSpacing.xl * 2),
            EmptyState(
              icon: Icons.emoji_events_outlined,
              title: s.noTournamentYet,
            ),
          ],
        ),
      ),
      (_, _, final tournaments) => RefreshIndicator(
        onRefresh: viewModel.loadTournaments,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.fabClearance,
          ),
          itemCount: tournaments.length + 1,
          separatorBuilder: (_, index) =>
              SizedBox(height: index == 0 ? AppSpacing.md : AppSpacing.sm),
          itemBuilder: (context, index) => index == 0
              ? _TournamentsSummary(count: tournaments.length)
              : _tournamentCard(tournaments[index - 1]),
        ),
      ),
    };
  }

  /// Switches to the opposite of what is on screen now (which may come
  /// from the phone's setting until the user picks one).
  Widget _themeButton() {
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IconButton(
      key: const ValueKey('themeModeButton'),
      tooltip: isDark ? s.switchToLightMode : s.switchToDarkMode,
      onPressed: widget.onThemeModeChanged == null
          ? null
          : () => widget.onThemeModeChanged!(
              isDark ? ThemeMode.light : ThemeMode.dark,
            ),
      icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    );
  }

  Widget _tournamentCard(Tournament tournament) {
    final s = S.of(context);
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();

    return EntityCard(
      key: ValueKey('tournament-${tournament.id}'),
      icon: Icons.emoji_events,
      title: tournament.name,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => TournamentDetailsPage(tournament: tournament),
          ),
        );
      },
      onLongPress: () => _editTournament(tournament),
      // One row that never wraps, so every card looks the same.
      subtitle: Row(
        key: ValueKey('tournamentMeta-${tournament.id}'),
        children: [
          const Icon(Icons.calendar_today_outlined, size: 14),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              formatStoredDate(tournament.createdAt, locale),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(child: _FormatChip(type: tournament.matchType)),
        ],
      ),
      trailing: [
        IconButton(
          tooltip: s.deleteChampionship,
          onPressed: () => _deleteTournament(tournament),
          icon: Icon(Icons.delete_outline_rounded, color: colors.error),
        ),
      ],
    );
  }

  void _editTournament(Tournament tournament) {
    showDialog<void>(
      context: context,
      builder: (_) => AddTournamentDialog(tournament),
    );
  }
}

/// "Your tournaments · N tournaments", at the top of the list.
class _TournamentsSummary extends StatelessWidget {
  const _TournamentsSummary({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      key: const ValueKey('tournamentsSummary'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            // primaryContainer is the brand green in both light and dark.
            Icon(
              Icons.stadium_outlined,
              color: colors.primaryContainer,
              size: 28,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.yourTournaments,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    s.tournamentsCount(count),
                    style: theme.textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // A brand-green pill: small green text would be too faint on
            // the dark card, white on brand green reads well in both modes.
            Flexible(
              child: DecoratedBox(
                key: const ValueKey('readyForPitch'),
                decoration: ShapeDecoration(
                  color: colors.primaryContainer,
                  shape: const StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    s.readyForPitch,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small pill with the tournament format's icon and name.
class _FormatChip extends StatelessWidget {
  const _FormatChip({required this.type});

  final MatchType type;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final (icon, label) = switch (type) {
      MatchType.singleRound => (Icons.looks_one_outlined, s.singleRound),
      MatchType.homeAndAway => (Icons.sync_rounded, s.homeAndAway),
      MatchType.knockout => (Icons.account_tree_outlined, s.knockout),
    };

    return DecoratedBox(
      decoration: ShapeDecoration(
        // color: Colors.red,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: colors.onSurfaceVariant),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: ScrollingText(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Hello, Ahmed" with a button to change the name.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.name, this.onEdit});

  final String name;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      key: const ValueKey('userGreeting'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.xs,
        0,
      ),
      child: Row(
        children: [
          Icon(Icons.waving_hand_outlined, color: colors.primaryContainer),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ScrollingText(
              s.greetingUser(name),
              style: theme.textTheme.titleMedium,
            ),
          ),
          if (onEdit != null)
            IconButton(
              key: const ValueKey('editUserNameButton'),
              tooltip: s.editUserName,
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
    );
  }
}

/// Asks for a new name; pops it trimmed, or `null` on cancel.
class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final _controller = TextEditingController(text: widget.initialName);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();

    if (name.isEmpty) {
      setState(() => _error = S.of(context).userNameRequired);
      return;
    }

    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return AlertDialog(
      title: Text(s.editUserName),
      content: TextField(
        key: const ValueKey('editUserNameField'),
        controller: _controller,
        autofocus: true,
        inputFormatters: [
          LengthLimitingTextInputFormatter(UserStorage.maxNameLength),
        ],
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: s.yourName, errorText: _error),
        onChanged: (value) {
          if (_error != null && value.trim().isNotEmpty) {
            setState(() => _error = null);
          }
        },
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(s.saveChanges)),
      ],
    );
  }
}
