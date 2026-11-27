import 'package:flutter/material.dart';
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

class HomePage extends StatefulWidget {
  final ValueChanged<Locale> onLanguageChanged;

  /// Called with the mode the user switched to (light or dark).
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  const HomePage({
    super.key,
    required this.title,
    required this.onLanguageChanged,
    this.onThemeModeChanged,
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
          PopupMenuButton<String>(
            tooltip: s.changeLanguage,
            icon: const Icon(Icons.translate),
            onSelected: (language) {
              widget.onLanguageChanged(Locale(language));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'ar', child: Text('العربية')),
              const PopupMenuItem(value: 'en', child: Text('English')),
            ],
          ),
          _themeButton(),
          IconButton(
            onPressed: () => viewModel.loadTournaments(),
            tooltip: s.refreshTournaments,
            icon: const Icon(Icons.refresh),
          ),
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
      body: switch ((
        viewModel.isLoading,
        viewModel.error,
        viewModel.tournaments,
      )) {
        (true, _, _) => const Center(child: CircularProgressIndicator()),
        (_, final AppError e, _) => ErrorState(
          message: e.message(s),
          retryLabel: s.reloadTournaments,
          onRetry: () => viewModel.loadTournaments(),
        ),
        (_, _, final tournaments) when tournaments.isEmpty => EmptyState(
          icon: Icons.emoji_events_outlined,
          title: s.noTournamentYet,
        ),
        (_, _, final tournaments) => ListView.separated(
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
      },
    );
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
