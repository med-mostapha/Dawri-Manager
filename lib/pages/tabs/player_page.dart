import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/viewmodels/player_view_model.dart';
import 'package:tournament_organizer/widgets/alert_dialog.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/widgets/empty_state.dart';
import 'package:tournament_organizer/widgets/error_state.dart';
import 'package:tournament_organizer/widgets/section_header.dart';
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
    final s = S.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.players),
            Text(
              widget.team.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: switch ((viewModel.isLoading, viewModel.error, viewModel.players)) {
        (true, _, _) => const Center(child: CircularProgressIndicator()),
        (_, final AppError error, _) => ErrorState(
          message: error.message(s),
          onRetry: () => viewModel.loadPlayers(widget.team.id!),
        ),
        (_, _, final players) when players.isEmpty => EmptyState(
          icon: Icons.person_outline,
          title: s.noPlayersYet,
        ),
        (_, _, final players) => RefreshIndicator(
          onRefresh: () => viewModel.loadPlayers(widget.team.id!),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.fabClearance,
            ),
            children: [
              SectionHeader(
                title: s.playersTotal(players.length),
                subtitle: widget.team.name,
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Column(
                  children: [
                    for (final (index, player) in players.indexed) ...[
                      if (index > 0) const Divider(indent: 72),
                      _buildPlayerTile(player),
                    ],
                  ],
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
        label: Text(s.addPlayer),
      ),
    );
  }

  Widget _buildPlayerTile(Player player) {
    final s = S.of(context);
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      key: ValueKey('player-${player.id}'),
      contentPadding: const EdgeInsetsDirectional.only(
        start: AppSpacing.md,
        end: AppSpacing.xs,
      ),
      leading: CircleAvatar(
        backgroundColor: colors.secondaryContainer,
        foregroundColor: colors.onSecondaryContainer,
        child: const Icon(Icons.person_outline),
      ),
      title: Text(
        player.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      subtitle: player.age == null
          ? null
          : Text('${s.playerAgeText}: ${player.age}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: s.editPlayer,
            onPressed: () => _editPlayer(player),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: s.deletePlayer,
            onPressed: () => _deletePlayer(player),
            icon: Icon(Icons.delete_outline, color: colors.error),
          ),
        ],
      ),
    );
  }

  void _editPlayer(Player player) {
    showDialog<void>(
      context: context,
      builder: (_) => AddPlayerDialog(teamId: widget.team.id!, player: player),
    );
  }
}
