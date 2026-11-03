import 'package:flutter/material.dart';

import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tabs/bracket_page.dart';
import 'package:tournament_organizer/pages/tabs/matches_page.dart';
import 'package:tournament_organizer/pages/tabs/team_page.dart';
import 'package:tournament_organizer/pages/tabs/top_scorers_page.dart';
import 'package:tournament_organizer/pages/tabs/standings_page.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/utils/tournament_exporter.dart';
import 'package:share_plus/share_plus.dart';

class TournamentDetailsPage extends StatelessWidget {
  final Tournament tournament;

  const TournamentDetailsPage({super.key, required this.tournament});

  Future<void> _exportTournament(BuildContext context) async {
    try {
      final exporter = TournamentExporter();

      final zipFile = await exporter.exportTournament(tournament.id!);

      await SharePlus.instance.share(
        ShareParams(files: [XFile(zipFile.path)], subject: tournament.name),
      );
    } catch (error) {
      debugPrint('Tournament export error: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isKnockout = tournament.matchType == MatchType.knockout;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(tournament.name),
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'export') {
                  _exportTournament(context);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'export',
                  child: Row(
                    children: [
                      const Icon(Icons.file_download_outlined),
                      const SizedBox(width: 8),
                      Text(S.of(context).exportTournament),
                    ],
                  ),
                ),
              ],
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            tabs: [
              Tab(icon: Icon(Icons.groups_outlined), text: S.of(context).teams),
              Tab(
                icon: Icon(Icons.calendar_month_outlined),
                text: S.of(context).matches,
              ),
              Tab(
                icon: Icon(
                  isKnockout
                      ? Icons.account_tree_outlined
                      : Icons.emoji_events_outlined,
                ),
                text: isKnockout
                    ? S.of(context).bracket
                    : S.of(context).standings,
              ),
              Tab(
                icon: Icon(Icons.sports_soccer_outlined),
                text: S.of(context).topScorers,
              ),
            ],
          ),
        ),
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          children: [
            TeamPage(tournament: tournament),
            MatchesPage(tournament: tournament),
            isKnockout
                ? BracketPage(tournament: tournament)
                : StandingsPage(tournament: tournament),
            TopScorersPage(tournament: tournament),
          ],
        ),
      ),
    );
  }
}
