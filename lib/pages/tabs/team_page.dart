import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tabs/add_team_dialog.dart';
import 'package:tournament_organizer/utils/schedule_generator.dart';
import 'package:tournament_organizer/viewmodels/team_view_model.dart';
import 'package:tournament_organizer/widgets/alert_dialog.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/widgets/empty_state.dart';
import 'package:tournament_organizer/widgets/entity_card.dart';
import 'package:tournament_organizer/widgets/error_state.dart';
import 'package:tournament_organizer/widgets/section_header.dart';
import 'package:tournament_organizer/pages/tabs/player_page.dart';

class TeamPage extends StatefulWidget {
  final Tournament tournament;
  const TeamPage({required this.tournament, super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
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
        (_, _, final teams) => RefreshIndicator(
          onRefresh: () => viewModel.loadTeams(widget.tournament.id!),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.fabClearance,
            ),
            itemCount: teams.length + 1,
            separatorBuilder: (_, index) =>
                SizedBox(height: index == 0 ? AppSpacing.md : AppSpacing.sm),
            itemBuilder: (context, index) => index == 0
                ? _buildTeamsHeader(teams.length)
                : _buildTeamCard(teams[index - 1], viewModel),
          ),
        ),
      },
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addTeamButton(widget.tournament.id!),
        icon: const Icon(Icons.add),
        label: Text(s.addTeam),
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
    final isKnockout = widget.tournament.matchType == MatchType.knockout;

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
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        // Tell knockout organizers the rule before they try the draw.
        if (isKnockout) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            ScheduleGenerator.isValidKnockoutTeamCount(count)
                ? s.knockoutTeamCountReady(count)
                : s.knockoutTeamCountHint(count),
            key: const ValueKey('knockoutTeamCountHint'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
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
