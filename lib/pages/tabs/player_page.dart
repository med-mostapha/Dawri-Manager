import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/viewmodels/player_view_model.dart';
import 'package:tournament_organizer/widgets/alert_dialog.dart';
import 'package:tournament_organizer/widgets/build_placeholder.dart';
import 'package:tournament_organizer/pages/tabs/add_player_dialog.dart';

class PlayerPage extends StatefulWidget {
  final Team team;

  const PlayerPage({super.key, required this.team});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<PlayerViewModel>().loadPlayers(widget.team.id!);
    });
  }

  void _deletePlayer(Player player) {
    showDeleteDialog(
      context: context,
      title: '${S.of(context).deletePlayer} ${player.name}?',
      message: S.of(context).confirmDeletePlayer,
      onConfirm: () async {
        final viewModel = context.read<PlayerViewModel>();
        final success = await viewModel.deletePlayer(player);

        if (!mounted || success) return;

        final message = (viewModel.actionError ?? AppError.unexpected).message(
          S.of(context),
        );

        showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(S.of(context).cannotDeletePlayer),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(S.of(context).ok),
              ),
            ],
          ),
        );
        viewModel.clearActionError();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PlayerViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.team.name} ${S.of(context).players}'),
      ),
      body: switch ((viewModel.isLoading, viewModel.error, viewModel.players)) {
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
              ElevatedButton.icon(
                onPressed: () => viewModel.loadPlayers(widget.team.id!),
                icon: const Icon(Icons.refresh),
                label: Text(S.of(context).refresh),
              ),
            ],
          ),
        ),
        (_, _, final players) when players.isEmpty => BuildPlaceholder(
          icon: Icons.person_outline,
          message: S.of(context).noPlayersYet,
        ),

        (_, _, final players) => RefreshIndicator(
          onRefresh: () => viewModel.loadPlayers(widget.team.id!),
          child: Column(
            children: [
              _buildPlayersCount(players.length),
              Expanded(
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: players.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, indent: 48),
                  itemBuilder: (context, index) {
                    final player = players[index];

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      leading: const CircleAvatar(
                        radius: 20,
                        child: Icon(Icons.person_outline),
                      ),
                      title: Text(
                        player.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: player.age == null
                          ? null
                          : Text(
                              '${S.of(context).playerAgeText}: ${player.age}',
                            ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: S.of(context).editPlayer,
                            onPressed: () => _editPlayer(player),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: S.of(context).deletePlayer,
                            onPressed: () => _deletePlayer(player),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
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
        onPressed: () {
          showDialog<void>(
            context: context,
            builder: (_) => AddPlayerDialog(teamId: widget.team.id!),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(S.of(context).addPlayer),
      ),
    );
  }

  void _editPlayer(Player player) {
    showDialog<void>(
      context: context,
      builder: (_) => AddPlayerDialog(teamId: widget.team.id!, player: player),
    );
  }

  Widget _buildPlayersCount(int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(
            S.of(context).playersCount(count),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
