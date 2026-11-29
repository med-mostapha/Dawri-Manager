import 'package:flutter/material.dart';
import 'package:tournament_organizer/widgets/scrolling_text.dart';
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
import 'package:tournament_organizer/utils/search_filter.dart';
import 'package:tournament_organizer/widgets/search_line.dart';
import 'package:tournament_organizer/widgets/section_header.dart';
import 'package:tournament_organizer/pages/tabs/add_player_dialog.dart';

class PlayerPage extends StatefulWidget {
  final Team team;

  const PlayerPage({super.key, required this.team});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  bool _searchOpen = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// Opens the search, or closes it and shows every player again.
  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) {
        _searchController.clear();
        _searchFocus.unfocus();
      }
    });
  }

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
            ScrollingText(
              widget.team.name,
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
        (_, _, final players) => _buildPlayerList(players, viewModel),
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

  Widget _buildPlayerList(List<Player> players, PlayerViewModel viewModel) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final visible = filterPlayers(players, query: _searchController.text);

    return RefreshIndicator(
      onRefresh: () => viewModel.loadPlayers(widget.team.id!),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.fabClearance,
        ),
        children: [
          SectionHeader(title: s.playersTotal(players.length)),
          // The team name line turns into the search bar when 🔍 is tapped.
          SearchLine(
            open: _searchOpen,
            hintText: s.searchPlayers,
            controller: _searchController,
            focusNode: _searchFocus,
            onChanged: (_) => setState(() {}),
            onToggle: _toggleSearch,
            fieldKey: const ValueKey('playerSearchField'),
            toggleKey: const ValueKey('playerSearchToggle'),
            label: ScrollingText(
              widget.team.name,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (visible.isEmpty)
            EmptyState(
              key: const ValueKey('noPlayerMatches'),
              icon: Icons.search_off,
              title: s.noPlayerMatches,
            )
          else
            Card(
              child: Column(
                children: [
                  for (final (index, player) in visible.indexed) ...[
                    if (index > 0) const Divider(indent: 72),
                    _buildPlayerTile(player),
                  ],
                ],
              ),
            ),
        ],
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
      title: ScrollingText(
        player.name,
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
