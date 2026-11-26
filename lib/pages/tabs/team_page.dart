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
import 'package:tournament_organizer/widgets/build_placeholder.dart';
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
    return Scaffold(
      body: switch ((viewModel.isLoading, viewModel.error, viewModel.teams)) {
        (true, _, _) => const Center(child: CircularProgressIndicator()),
        (_, final AppError error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                error.message(S.of(context)),
                style: const TextStyle(color: Colors.redAccent),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => viewModel.loadTeams(widget.tournament.id!),
                icon: const Icon(Icons.refresh),
                label: Text(S.of(context).retry),
              ),
            ],
          ),
        ),
        (_, _, final teams) when teams.isEmpty => BuildPlaceholder(
          icon: Icons.groups_outlined,
          message: S.of(context).noTeamYet,
        ),
        (_, _, final teams) => RefreshIndicator(
          onRefresh: () async {
            await viewModel.loadTeams(widget.tournament.id!);
          },
          child: Column(
            children: [
              _buildTeamsCount(teams.length),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    MediaQuery.of(context).padding.bottom + 100,
                  ),
                  itemCount: teams.length,
                  itemBuilder: (context, index) {
                    return Card(
                      elevation: 1,
                      color: Color.fromARGB(255, 247, 239, 247),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color.fromARGB(255, 247, 239, 247),
                          child: Icon(
                            Icons.shield_outlined,
                            color: Color.fromARGB(255, 181, 17, 202),
                          ),
                        ),
                        title: Text(
                          teams[index].name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${viewModel.playerCount(teams[index].id!)} ${S.of(context).players}',
                        ),
                        trailing: IconButton(
                          onPressed: () => _deleteTeam(teams[index]),
                          icon: Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                        ),
                        onLongPress: () =>
                            _editTeam(teams[index], widget.tournament.id!),
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  PlayerPage(team: teams[index]),
                            ),
                          );

                          if (!mounted) return;

                          await viewModel.loadTeams(widget.tournament.id!);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      },

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addTeamButton(widget.tournament.id!),
        icon: const Icon(Icons.add),
        label: Text(S.of(context).addTeam),
      ),
    );
  }

  Widget _buildTeamsCount(int count) {
    final isKnockout = widget.tournament.matchType == MatchType.knockout;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.of(context).teamsCount(count),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          // Tell knockout organizers the rule before they try the draw.
          if (isKnockout) ...[
            const SizedBox(height: 4),
            Text(
              ScheduleGenerator.isValidKnockoutTeamCount(count)
                  ? S.of(context).knockoutTeamCountReady(count)
                  : S.of(context).knockoutTeamCountHint(count),
              key: const ValueKey('knockoutTeamCountHint'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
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
