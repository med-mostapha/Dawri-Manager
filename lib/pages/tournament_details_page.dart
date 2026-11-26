import 'dart:io';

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

/// Shares an exported file. Injectable so tests don't hit the platform.
typedef ShareExportedFile = Future<void> Function(File file, String subject);

Future<void> _shareWithSystemSheet(File file, String subject) async {
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path)], subject: subject),
  );
}

class TournamentDetailsPage extends StatefulWidget {
  final Tournament tournament;
  final TournamentExporter? exporter;
  final ShareExportedFile share;

  const TournamentDetailsPage({
    super.key,
    required this.tournament,
    this.exporter,
    this.share = _shareWithSystemSheet,
  });

  @override
  State<TournamentDetailsPage> createState() => _TournamentDetailsPageState();
}

class _TournamentDetailsPageState extends State<TournamentDetailsPage> {
  bool _isExporting = false;

  Tournament get tournament => widget.tournament;

  Future<void> _exportTournament() async {
    if (_isExporting) return;

    setState(() => _isExporting = true);

    try {
      final exporter = widget.exporter ?? TournamentExporter();
      final zipFile = await exporter.exportTournament(tournament.id!);

      await widget.share(zipFile, tournament.name);
    } catch (error) {
      debugPrint('Tournament export error: $error');

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(S.of(context).exportFailed)));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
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
            if (_isExporting)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: S.of(context).exporting,
                  ),
                ),
              )
            else
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'export') {
                    _exportTournament();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'export',
                    child: Row(
                      children: [
                        const Icon(Icons.file_download_outlined),
                        const SizedBox(width: 8),
                        // Flexible: long translations or a large system font
                        // size must not overflow the menu.
                        Flexible(
                          child: Text(
                            S.of(context).exportTournament,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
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
