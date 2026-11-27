import 'dart:io';

import 'package:tournament_organizer/widgets/scrolling_text.dart';

import 'package:flutter/material.dart';

import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tabs/bracket_page.dart';
import 'package:tournament_organizer/pages/tabs/matches_page.dart';
import 'package:tournament_organizer/pages/tabs/team_page.dart';
import 'package:tournament_organizer/pages/tabs/top_scorers_page.dart';
import 'package:tournament_organizer/pages/tabs/standings_page.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/utils/tournament_exporter.dart';
import 'package:share_plus/share_plus.dart';

/// Shares an exported file. Injectable so tests don't hit the platform.
typedef ShareExportedFile = Future<void> Function(File file, String subject);

Future<void> _shareWithSystemSheet(File file, String subject) async {
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path)], subject: subject),
  );
}

/// The four sections of a tournament, in bottom-bar order.
/// [table] is the standings (league) or the bracket (knockout).
enum TournamentSection { teams, matches, table, scorers }

/// Builds the page of one section. Injectable so tests can use stand-ins.
typedef TournamentSectionBuilder = Widget Function(
  TournamentSection section,
  Tournament tournament,
);

Widget _buildSection(TournamentSection section, Tournament tournament) {
  return switch (section) {
    TournamentSection.teams => TeamPage(tournament: tournament),
    TournamentSection.matches => MatchesPage(tournament: tournament),
    TournamentSection.table =>
      tournament.matchType == MatchType.knockout
          ? BracketPage(tournament: tournament)
          : StandingsPage(tournament: tournament),
    TournamentSection.scorers => TopScorersPage(tournament: tournament),
  };
}

class TournamentDetailsPage extends StatefulWidget {
  final Tournament tournament;
  final TournamentExporter? exporter;
  final ShareExportedFile share;
  final TournamentSectionBuilder sectionBuilder;

  const TournamentDetailsPage({
    super.key,
    required this.tournament,
    this.exporter,
    this.share = _shareWithSystemSheet,
    this.sectionBuilder = _buildSection,
  });

  @override
  State<TournamentDetailsPage> createState() => _TournamentDetailsPageState();
}

class _TournamentDetailsPageState extends State<TournamentDetailsPage> {
  bool _isExporting = false;
  TournamentSection _section = TournamentSection.teams;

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

  String _sectionTitle(S s, bool isKnockout) => switch (_section) {
    TournamentSection.teams => s.teams,
    TournamentSection.matches => s.matches,
    TournamentSection.table => isKnockout ? s.bracket : s.standings,
    TournamentSection.scorers => s.topScorers,
  };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final isKnockout = tournament.matchType == MatchType.knockout;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_sectionTitle(s, isKnockout)),
            ScrollingText(
              tournament.name,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          if (_isExporting)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  semanticsLabel: s.exporting,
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
                      const SizedBox(width: AppSpacing.sm),
                      // Flexible: long translations or a large system font
                      // size must not overflow the menu.
                      Flexible(
                        child: Text(
                          s.exportTournament,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      // Only the selected section is built; switching sections rebuilds it,
      // so it always loads fresh data (as the old tabs did).
      body: KeyedSubtree(
        key: ValueKey(_section),
        child: widget.sectionBuilder(_section, tournament),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _section.index,
        onDestinationSelected: (index) {
          setState(() => _section = TournamentSection.values[index]);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.groups_outlined),
            selectedIcon: const Icon(Icons.groups),
            label: s.teams,
          ),
          NavigationDestination(
            icon: const Icon(Icons.sports_soccer_outlined),
            selectedIcon: const Icon(Icons.sports_soccer),
            label: s.matches,
          ),
          NavigationDestination(
            icon: Icon(
              isKnockout
                  ? Icons.account_tree_outlined
                  : Icons.leaderboard_outlined,
            ),
            selectedIcon: Icon(
              isKnockout ? Icons.account_tree : Icons.leaderboard,
            ),
            label: isKnockout ? s.bracket : s.standings,
          ),
          NavigationDestination(
            icon: const Icon(Icons.emoji_events_outlined),
            selectedIcon: const Icon(Icons.emoji_events),
            label: s.topScorers,
          ),
        ],
      ),
    );
  }
}
