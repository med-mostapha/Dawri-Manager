import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tabs/add_team_dialog.dart';
import 'package:tournament_organizer/utils/schedule_generator.dart';
import 'package:tournament_organizer/utils/search_filter.dart';
import 'package:tournament_organizer/viewmodels/team_view_model.dart';
import 'package:tournament_organizer/widgets/alert_dialog.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/widgets/empty_state.dart';
import 'package:tournament_organizer/widgets/entity_card.dart';
import 'package:tournament_organizer/widgets/error_state.dart';
import 'package:tournament_organizer/widgets/search_line.dart';
import 'package:tournament_organizer/widgets/section_header.dart';
import 'package:tournament_organizer/pages/tabs/player_page.dart';

class TeamPage extends StatefulWidget {
  final Tournament tournament;
  const TeamPage({required this.tournament, super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  bool _searchOpen = false;
  TeamSort _sort = TeamSort.added;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// Opens the search panel, or closes it and shows every team again.
  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) {
        _searchController.clear();
        _sort = TeamSort.added;
        _searchFocus.unfocus();
      }
    });
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TeamViewModel>().loadTeams(widget.tournament.id!);
    });
  }

  Future<void> _deleteTeam(Team team) async {
    if (!await _checkCanModifyTeams()) return;

    if (!mounted) return;

    showDeleteDialog(
      context: context,
      title: S.of(context).deleteTeamTitle(team.name),
      message: S.of(context).confirmDeleteTeam,
      onConfirm: () async {
        final viewModel = context.read<TeamViewModel>();
        final deleted = await viewModel.deleteTeam(team);

        if (!mounted || deleted > 0) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              (viewModel.actionError ?? AppError.deleteFailed).message(
                S.of(context),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool> _checkCanModifyTeams() async {
    final canModify = await context.read<TeamViewModel>().canModifyTeams(
      widget.tournament.id!,
    );

    if (!mounted) return false;

    if (!canModify) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(S.of(context).scheduleAlreadyGenerated),
          content: Text(S.of(context).cannotModifyTeamsAfterSchedule),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(S.of(context).ok),
            ),
          ],
        ),
      );

      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TeamViewModel>();
    final s = S.of(context);

    return Scaffold(
      body: switch ((viewModel.isLoading, viewModel.error, viewModel.teams)) {
        (true, _, _) => const Center(child: CircularProgressIndicator()),
        (_, final AppError error, _) => ErrorState(
          message: error.message(s),
          onRetry: () => viewModel.loadTeams(widget.tournament.id!),
        ),
        (_, _, final teams) when teams.isEmpty => EmptyState(
          icon: Icons.groups_outlined,
          title: s.noTeamYet,
        ),
        (_, _, final teams) => _buildTeamList(teams, viewModel),
      },
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addTeamButton(widget.tournament.id!),
        icon: const Icon(Icons.add),
        label: Text(s.addTeam),
      ),
    );
  }

  Widget _buildTeamList(List<Team> teams, TeamViewModel viewModel) {
    final s = S.of(context);
    final visible = filterTeams(
      teams,
      query: _searchController.text,
      sort: _sort,
      playerCount: (team) => viewModel.playerCount(team.id!),
    );

    return RefreshIndicator(
      onRefresh: () => viewModel.loadTeams(widget.tournament.id!),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.fabClearance,
        ),
        // The header (with the search field) stays even when no team
        // matches, so the search can be changed or closed.
        itemCount: visible.isEmpty ? 2 : visible.length + 1,
        separatorBuilder: (_, index) =>
            SizedBox(height: index == 0 ? AppSpacing.md : AppSpacing.sm),
        itemBuilder: (context, index) => switch (index) {
          0 => _buildTeamsHeader(teams.length),
          _ when visible.isEmpty => EmptyState(
            key: const ValueKey('noTeamMatches'),
            icon: Icons.search_off,
            title: s.noTeamMatches,
          ),
          _ => _buildTeamCard(visible[index - 1], viewModel),
        },
      ),
    );
  }

  Widget _buildTeamCard(Team team, TeamViewModel viewModel) {
    final s = S.of(context);
    final colors = Theme.of(context).colorScheme;

    return EntityCard(
      key: ValueKey('team-${team.id}'),
      icon: Icons.shield_outlined,
      iconShape: EntityIconShape.circle,
      title: team.name,
      subtitle: Row(
        children: [
          const Icon(Icons.groups_outlined),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              s.playersTotal(viewModel.playerCount(team.id!)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      onTap: () async {
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => PlayerPage(team: team)));

        if (!mounted) return;

        await viewModel.loadTeams(widget.tournament.id!);
      },
      onLongPress: () => _editTeam(team, widget.tournament.id!),
      trailing: [
        IconButton(
          tooltip: s.editTeam,
          onPressed: () => _editTeam(team, widget.tournament.id!),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: s.delete,
          onPressed: () => _deleteTeam(team),
          icon: Icon(Icons.delete_outline, color: colors.error),
        ),
      ],
    );
  }

  Widget _buildTeamsHeader(int count) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isKnockout = widget.tournament.matchType == MatchType.knockout;
    final hintStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: s.teamsTotal(count),
          subtitle: widget.tournament.name,
          trailing: Flexible(
            child: Text(
              s.teamsTapHint,
              textAlign: TextAlign.end,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        // The hint line (the knockout rule, so organizers see it before
        // the draw) turns into the search bar when 🔍 is tapped.
        SearchLine(
          open: _searchOpen,
          hintText: s.searchTeams,
          controller: _searchController,
          focusNode: _searchFocus,
          onChanged: (_) => setState(() {}),
          onToggle: _toggleSearch,
          fieldKey: const ValueKey('teamSearchField'),
          toggleKey: const ValueKey('teamSearchToggle'),
          label: isKnockout
              ? Text(
                  ScheduleGenerator.isValidKnockoutTeamCount(count)
                      ? s.knockoutTeamCountReady(count)
                      : s.knockoutTeamCountHint(count),
                  key: const ValueKey('knockoutTeamCountHint'),
                  style: hintStyle,
                )
              : Text(s.searchTeamsHint, style: hintStyle),
          actions: [
            PopupMenuButton<TeamSort>(
              key: const ValueKey('teamSortButton'),
              tooltip: s.sortTeams,
              initialValue: _sort,
              onSelected: (sort) => setState(() => _sort = sort),
              icon: Badge(
                // A dot tells that the list is not in the default order.
                isLabelVisible: _sort != TeamSort.added,
                backgroundColor: colors.primary,
                child: const Icon(Icons.swap_vert),
              ),
              itemBuilder: (_) => [
                for (final (sort, label) in [
                  (TeamSort.added, s.sortAdded),
                  (TeamSort.mostPlayers, s.sortMostPlayers),
                  (TeamSort.fewestPlayers, s.sortFewestPlayers),
                ])
                  CheckedPopupMenuItem(
                    value: sort,
                    checked: _sort == sort,
                    child: Text(label),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _addTeamButton(int tournamentId) async {
    if (!await _checkCanModifyTeams()) return;

    if (!mounted) return;

    showDialog<void>(
      context: context,
      builder: (_) => AddTeamDialog(null, tournamentId: tournamentId),
    );
  }

  Future<void> _editTeam(Team team, int tournamentId) async {
    showDialog<void>(
      context: context,
      builder: (_) => AddTeamDialog(team, tournamentId: tournamentId),
    );
  }
}
