import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/team.dart';

/// How the Teams tab orders its list.
enum TeamSort {
  /// The order the teams were added in (the default).
  added,

  /// Teams with the most players first.
  mostPlayers,

  /// Teams with the fewest players first.
  fewestPlayers,
}

/// The teams whose name contains [query], ordered by [sort].
///
/// Matching ignores case, surrounding spaces and the Arabic letter
/// variants people type interchangeably (أ/إ/آ/ا, ة/ه, ى/ي), so "احمد"
/// finds "أحمد". Equal player counts keep the order the teams were added.
List<Team> filterTeams(
  List<Team> teams, {
  String query = '',
  TeamSort sort = TeamSort.added,
  required int Function(Team team) playerCount,
}) {
  final needle = normalizeForSearch(query);
  final result = needle.isEmpty
      ? [...teams]
      : [
          for (final team in teams)
            if (normalizeForSearch(team.name).contains(needle)) team,
        ];

  if (sort == TeamSort.added) return result;

  final position = {for (var i = 0; i < result.length; i++) result[i]: i};
  result.sort((a, b) {
    final byPlayers = sort == TeamSort.mostPlayers
        ? playerCount(b).compareTo(playerCount(a))
        : playerCount(a).compareTo(playerCount(b));
    return byPlayers != 0 ? byPlayers : position[a]!.compareTo(position[b]!);
  });
  return result;
}

/// The players whose name contains [query] (see [matchesSearch]), in the
/// order they were given.
List<Player> filterPlayers(List<Player> players, {String query = ''}) {
  final needle = normalizeForSearch(query);
  if (needle.isEmpty) return [...players];
  return [
    for (final player in players)
      if (normalizeForSearch(player.name).contains(needle)) player,
  ];
}

/// Whether [name] contains [query], ignoring case, spaces, diacritics and
/// Arabic letter variants. An empty [query] matches everything.
bool matchesSearch(String name, String query) =>
    normalizeForSearch(name).contains(normalizeForSearch(query));

final _alef = RegExp('[أإآٱ]');
final _diacritics = RegExp('[ً-ْـ]'); // harakat + tatweel

/// [text] lowercased, trimmed, without Arabic diacritics and with the
/// Arabic letter variants folded together.
String normalizeForSearch(String text) => text
    .trim()
    .toLowerCase()
    .replaceAll(_diacritics, '')
    .replaceAll(_alef, 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي');
