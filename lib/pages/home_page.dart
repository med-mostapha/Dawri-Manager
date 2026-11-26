import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/add_tournament_dialog.dart';
import 'package:tournament_organizer/pages/tournament_details_page.dart';

import 'package:tournament_organizer/viewmodels/tournament_view_model.dart';
import 'package:tournament_organizer/widgets/alert_dialog.dart';
import 'package:tournament_organizer/widgets/build_placeholder.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<Locale> onLanguageChanged;

  const HomePage({
    super.key,
    required this.title,
    required this.onLanguageChanged,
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

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          PopupMenuButton<String>(
            tooltip: S.of(context).changeLanguage,
            icon: const Icon(Icons.language),
            onSelected: (language) {
              widget.onLanguageChanged(Locale(language));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'ar', child: Text('العربية')),
              const PopupMenuItem(value: 'en', child: Text('English')),
            ],
          ),
          IconButton(
            onPressed: () => viewModel.loadTournaments(),
            tooltip: S.of(context).refreshTournaments,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: _addTournamentButton(),
      body: Padding(
        padding: EdgeInsets.all(8.0),
        child: switch ((
          viewModel.isLoading,
          viewModel.error,
          viewModel.tournaments,
        )) {
          (true, _, _) => const Center(child: CircularProgressIndicator()),
          (_, final AppError e, _) => ListView(
            children: [
              const SizedBox(height: 100),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.redAccent,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      e.message(S.of(context)),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => viewModel.loadTournaments(),
                      icon: const Icon(Icons.refresh),
                      label: Text(S.of(context).reloadTournaments),
                    ),
                  ],
                ),
              ),
            ],
          ),
          (_, _, final tournament) when tournament.isEmpty => Center(
            child: BuildPlaceholder(
              icon: Icons.emoji_events,
              message: S.of(context).noTournamentYet,
            ),
          ),
          (_, _, final tournament) => ListView.builder(
            itemCount: tournament.length,
            itemBuilder: (context, index) {
              return _tournamentCard(tournament[index]);
            },
          ),
        },
      ),
    );
  }

  Widget _tournamentCard(Tournament tournament) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  TournamentDetailsPage(tournament: tournament),
            ),
          );
        },
        onLongPress: () => _editTournament(tournament),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: const Icon(
            Icons.emoji_events_rounded,
            color: Colors.amber,
            size: 28,
          ),
        ),
        title: Text(
          tournament.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      tournament.createdAt,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    switch (tournament.matchType) {
                      MatchType.singleRound => Icons.looks_one_outlined,
                      MatchType.homeAndAway => Icons.sync_rounded,
                      MatchType.knockout => Icons.account_tree_outlined,
                    },
                    size: 16,
                    color: Colors.blueGrey.shade700,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    switch (tournament.matchType) {
                      MatchType.singleRound => S.of(context).singleRound,
                      MatchType.homeAndAway => S.of(context).homeAndAway,
                      MatchType.knockout => S.of(context).knockout,
                    },
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.blueGrey.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        trailing: IconButton(
          tooltip: S.of(context).deleteChampionship,
          onPressed: () => _deleteTournament(tournament),
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: Colors.redAccent,
          ),
        ),
      ),
    );
  }

  Widget _addTournamentButton() {
    return FloatingActionButton(
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (_) => const AddTournamentDialog(null),
        );
      },
      child: const Icon(Icons.add),
    );
  }

  void _editTournament(Tournament tournament) {
    showDialog<void>(
      context: context,
      builder: (_) => AddTournamentDialog(tournament),
    );
  }
}
