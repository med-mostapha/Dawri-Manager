# Dawri Manager – App Structure & UI Brief

A summary of the architecture, screens and navigation of the Flutter app **Dawri Manager** (مدير الدوري). It is meant as input for AI UI-design tools, so they can create a new, consistent visual design for every existing screen without changing what the app does.

Project: `tournament_organizer` · Android app ID `com.elmoustapha.dawri` · Branch `fix/code-review-findings` · November 2026

## Contents

1. Product overview
2. Design constraints (must keep)
3. Architecture
4. Data model
5. Navigation map
6. Screen-by-screen specification
7. Dialogs
8. Shared components and common states
9. Current visual problems to fix
10. Ready-to-use prompt for an AI UI tool

## 1. Product overview

An **offline** mobile app for organizing amateur **football (soccer) tournaments**. There are no accounts, no server and no internet; everything is stored on the phone in SQLite. The organizer:

1. creates a tournament and picks its format,
2. adds teams, and players for each team,
3. generates the match schedule (league) or the draw (knockout),
4. records goals (scorer + minute) and finishes each match,
5. follows the standings table or the knockout bracket, and the top-scorers list,
6. exports the tournament as a ZIP of CSV files and shares it.

| Format | English | Arabic | How it works |
|---|---|---|---|
| `singleRound` | Single round | ذهاب فقط | League; every team plays every other team once. Standings table. |
| `homeAndAway` | Home and away | ذهاب وإياب | League; every pair plays twice. Standings table. |
| `knockout` | Knockout | الإقصاء المباشر | Team count must be 2, 4, 8, 16, 32… Random draw with preview, round by round, until a champion. Bracket view instead of standings. |

Points: win = 3, draw = 1, loss = 0. Standings are sorted by points, then goal difference, then goals scored.

## 2. Design constraints (must keep)

- **Arabic is the default language, so the default layout is right-to-left (RTL).** English (LTR) is also supported and switchable at any time. Every design must work mirrored in both directions, and with Arabic text that can be longer or shorter than English.
- **Platform:** Android phones first (portrait). Built with Flutter, **Material 3** (`useMaterial3: true`).
- **Colours must come from one `ColorScheme`** (`Theme.of(context).colorScheme`), not hard-coded values. The design should give a **light and a dark** theme.
- Must survive large system font sizes (accessibility): no fixed-height text boxes, and long names cut off with an ellipsis.
- All text is localized (no hard-coded strings); designers should use the real labels listed in this document.
- The app works offline: there are no images from the network, avatars, logos or photos. Teams and players have only a name (and an optional age for players). Icons are Material Icons.
- Keep every existing action and screen. Behaviour and navigation stay the same; this brief is about the look.

## 3. Architecture

**MVVM** with the `provider` package. Data flows one way:

```
UI (pages / dialogs)  --calls-->  ViewModels (ChangeNotifier)  --calls-->  DatabaseHelper (sqflite)
        ^                                  |
        +------ notifyListeners() ---------+          utils/: pure logic (schedule, standings, export)
```

| Layer | Folder | Contents |
|---|---|---|
| Entry | `lib/main.dart` | Loads the saved language, creates the 6 view models in a `MultiProvider`, builds `MaterialApp` (theme from `ColorScheme.fromSeed(deepPurple)` today), home = `HomePage`. |
| Models | `lib/models/` | Plain data classes: Tournament, Team, Player, Match, Goal, TeamStanding, TopScorer, AppError. |
| View models | `lib/viewmodels/` | Tournament, Team, Player, Goal, Standings, TopScorers. Each exposes `isLoading`, `error` (load failure) and data lists; Team/Player also `actionError` (failed add/edit/delete). |
| Pages | `lib/pages/`, `lib/pages/tabs/` | Screens and dialogs (section 6–7). |
| Widgets | `lib/widgets/` | Shared: delete-confirm dialog, empty-state placeholder, next-round flow. |
| Database | `lib/database/database_helper.dart` | SQLite singleton; business rules enforced in transactions (who can score, finishing/reopening, knockout rounds). |
| Utils | `lib/utils/` | Schedule generator, standings calculator, CSV/ZIP exporter, saved language, error-message mapping. |
| Localization | `lib/l10n/intl_ar.arb`, `intl_en.arb` | All UI text; read with `S.of(context).key`. |

Navigation uses plain `Navigator.push(MaterialPageRoute)` (no named routes, no router package) and `showDialog` for dialogs. The tournament screen uses a `DefaultTabController` with 4 tabs; swiping between tabs is turned off (tap tabs only).

## 4. Data model

```
Tournament (id, name, createdAt, matchType: singleRound | homeAndAway | knockout)
 ├── Team (id, tournamentId, name)               names are unique inside a tournament
 │    └── Player (id, teamId, name, age?)
 └── Match (id, tournamentId, homeTeamId, awayTeamId, roundNumber,
      │     status: scheduled | finished, winnerTeamId?, scheduledAt?)
      └── Goal (id, matchId, playerId, teamId, minute? 1–130)

Computed (not stored):
 TeamStanding (teamName, played, won, drawn, lost, goalsFor, goalsAgainst, goalDifference, points)
 TopScorer    (playerName, teamName, goals)
```

#### Rules that shape the UI

- The score of a match = number of goals per team (there is no separate score field).
- Teams can't be added or deleted after the schedule/draw is generated (an alert explains why). Renaming is still allowed.
- Goals can be added, edited or deleted only while the match is *scheduled*. A finished match must be reopened first.
- Knockout: a draw (tie) needs the user to pick the winner. Reopening a match deletes the later rounds that were created from it, and is refused if a later round has a finished match.
- A player who scored goals can't be deleted.

## 5. Navigation map

```
HomePage (list of tournaments)
├─ FAB [+] ..................... dialog: Add tournament
├─ long-press card ............. dialog: Edit tournament
├─ delete icon on card ......... dialog: Confirm delete
├─ app bar: language menu (العربية / English), refresh
└─ tap card ─► TournamentDetailsPage   (app bar: name, ⋮ menu → Export & share)
   Tabs: [Teams] [Matches] [Standings | Bracket*] [Top scorers]
   │
   ├─ Teams tab
   │  ├─ FAB [+ Add team] ........ dialog: Add team
   │  │                            (or alert "schedule already generated")
   │  ├─ long-press team ......... dialog: Edit team
   │  ├─ delete icon ............. dialog: Confirm delete
   │  └─ tap team ─► PlayerPage (players of that team)
   │     ├─ FAB [+ Add player] ... dialog: Add player
   │     ├─ edit icon ............ dialog: Edit player
   │     └─ delete icon .......... dialog: Confirm delete
   │
   ├─ Matches tab
   │  ├─ empty: [Generate schedule] / [Generate draw]*
   │  │         * knockout → Draw preview (Reshuffle / Confirm draw)
   │  ├─ "Create next round" card* ... dialog: Next round (qualified matchups)
   │  └─ tap match ─► MatchDetailsPage
   │     ├─ [Add goal] ........... dialog: Add goal
   │     ├─ double-tap goal ...... dialog: Edit goal
   │     ├─ long-press goal ...... dialog: Delete goal
   │     └─ [Finish] / [Reopen] .. dialog: Confirm
   │        ├─ knockout tie* ..... dialog: Select winner
   │        └─ round complete* ... dialog: Next round
   │
   ├─ Standings tab (league) ── ⚙ icon ... dialog: Column settings
   │  Bracket tab* (knockout) ── read-only columns, one per round
   │
   └─ Top scorers tab (read-only table)

* = knockout tournaments only.
Going back from any pushed page reloads the page below it.
```

## 6. Screen-by-screen specification

For each screen: purpose, layout from top to bottom, states, and actions. Labels are given in English / العربية.

### 6.1 Home – tournaments list `HomePage`

**Purpose:** see all tournaments, create one, open one.

#### Layout

- **App bar:** title "Dawri Manager" / مدير الدوري. Actions: language icon (popup menu: العربية, English) and refresh icon.
- **Body:** vertical list of tournament cards. Each card:
  - leading trophy icon,
  - tournament name (large, one line, ellipsis),
  - creation date with calendar icon,
  - format with icon (single round = "1" icon, home and away = sync icon, knockout = tree icon) and label,
  - trailing delete icon (red).
- **FAB:** "+" (add tournament).

#### States

- Loading: centered spinner.
- Empty: trophy icon + "No tournament yet!" / لا توجد بطولات حتى الآن!
- Error: error icon, localized message, "Reload" outlined button.

#### Actions

Tap card → Tournament details. Long-press → edit dialog. Delete icon → confirm dialog (deletes the tournament and all its data).

### 6.2 Tournament details – tab container `TournamentDetailsPage`

- **App bar:** back arrow, centered tournament name, overflow menu (⋮) with one item "Export Tournament" / تصدير البطولة (download icon). While exporting, the menu is replaced by a small spinner; on failure a SnackBar shows "export failed". On success the Android share sheet opens with a ZIP file.
- **Tab bar** (scrollable, icon + text, centered):
  1. Teams / الفرق (groups icon)
  2. Matches / المباريات (calendar icon)
  3. League: Standings / الترتيب (trophy icon) — Knockout: Bracket / جدول المواجهات (tree icon)
  4. Top Scorers / الهدافون (football icon)
- Swipe between tabs is disabled; only tapping a tab switches.

### 6.3 Teams tab `TeamPage`

- **Header:** "N teams" (bold). For knockout tournaments, a small hint line below it:
  - invalid count: "Knockout needs 2, 4, 8, 16… teams (now 3)." / يحتاج خروج المغلوب إلى 2 أو 4 أو 8 أو 16… فرق (الآن 3).
  - valid count: "4 teams: ready for the knockout draw."
- **List of team cards:** shield icon in a circle, team name (semi-bold), subtitle "N players", trailing red delete icon.
- **FAB (extended):** "+ Add Team" / إضافة فريق.
- Pull to refresh.

#### States

Loading spinner · empty: groups icon + "no teams yet" · error: red message + Retry button · a failed delete shows a SnackBar and keeps the list.

#### Actions

Tap → PlayerPage. Long-press → edit dialog. Delete → confirm. Add/delete after the schedule exists → alert "Schedule already generated – teams can't be changed".

### 6.4 Players of a team `PlayerPage` (pushed page)

- **App bar:** "<Team name> Players".
- **Header:** "N players".
- **List** with dividers: person avatar, player name (semi-bold), optional subtitle "Age: 21", trailing edit icon and red delete icon.
- **FAB (extended):** "+ Add Player" / إضافة لاعب.

States: loading, empty ("no players yet", person icon), error with Refresh. Deleting a player who scored is refused with a message.

### 6.5 Matches tab `MatchesPage`

#### Empty state (no schedule yet)

Calendar icon, "No matches yet", helper text "add at least two teams to generate the schedule", and one filled button with a sparkle icon:

- league: "Generate Schedule" / إنشاء جدول المباريات,
- knockout: "Generate Draw" / إنشاء القرعة.

While working, the button shows a small spinner and "Generating…".

#### Knockout draw preview (before confirming)

Title "Knockout draw preview", text "review the first round", the list of first-round match cards, then an outlined "Reshuffle" / إعادة القرعة button (shuffle icon) and a filled "Confirm Draw" / تأكيد القرعة button (check icon).

#### Normal state

1. Header row: calendar icon, "N matches" (bold), refresh icon.
2. Knockout only, when the final is finished: **champion banner** (primary-container card, trophy icon) "Champion: <team>" / البطل: …
3. Knockout only, when a round is complete: a card "Round N is finished…" with filled button "Create next round" / إنشاء الدور التالي (arrow icon).
4. Matches grouped by round, each group titled "Round N" / الجولة N.
5. **Match card** (tappable, chevron at the end): home team name | centre: "VS" or score "2 - 1" with a status label below ("Scheduled" grey / "Finished" green) | away team name. In knockout the winner's name has a small underline.

Pull to refresh. Error state: message + Retry.

### 6.6 Match details `MatchDetailsPage` (pushed page)

- **App bar:** "Match Details".
- **Score card:** home name | big score "2 - 1" | away name; status below (Scheduled / Finished).
- **Action row:** filled "+ Add Goal" / إضافة هدف (only while scheduled) and outlined "Finish" / إنهاء (flag icon) or "Reopen" / إعادة فتح (unlock icon).
- **Goals header:** "Goals" + "N goals".
- **Goals list (timeline style):** home-team goals aligned to the start side, away-team goals to the end side; each row is a ball icon + "Player name (minute)" (or "—" if no minute).

#### Gestures and flows

- Double-tap a goal → edit; long-press → delete confirm (both only while scheduled). *These gestures are hidden today; a new design could make them visible, e.g. a row menu.*
- Finish → confirm dialog. Knockout with a tied score → "Select winner" dialog with one button per team. If it was the last match of the round → Next-round dialog.
- Reopen → confirm dialog (a warning if later knockout rounds will be deleted).

States: loading spinner, error ("could not find both teams") with Retry, empty goals placeholder "No goals recorded yet".

### 6.7 Standings tab (league only) `StandingsPage`

1. **Summary row** of 3 small cards: Teams (count) · Matches played · Leader (team name).
2. A tune icon button at the end → Column settings dialog.
3. **Standings table** (scrolls horizontally): # (the leader gets a gold trophy icon instead of "1") · Team · selectable numeric columns: Played, Won, Drawn, Lost, For, Against, Difference, Points. Won/Drawn/Lost are hidden by default. The leader's row is bold.
4. **Legend** in small grey text: "P: Played W: Won D: Drawn L: Lost GF … PTS: Points".

Empty: trophy icon, "No standings yet", "add teams and finish matches". Error with Retry. Pull to refresh.

### 6.8 Bracket tab (knockout only) `BracketPage`

- Header: tree icon, "Bracket", refresh icon.
- **Horizontally scrolling columns**, one per round ("Round 1", "Round 2", …), 260 px wide.
- Each match card: two team rows (name + score when finished) split by a divider; the winner row is highlighted (primary-container background, arrow icon, bold primary text); footer with a status icon and label (Scheduled / Finished).
- Read-only: cards are not tappable (but show a chevron, see section 9).

Empty: tree icon + "No matches yet". Error: Retry button only.

### 6.9 Top scorers tab `TopScorersPage`

A table with a light grey header row: Player · Team · Goals (centered, bold), sorted by goals. Empty: football icon + "No goals scored yet". Error with Retry. Pull to refresh.

## 7. Dialogs

| Dialog | Opened from | Content | Buttons |
|---|---|---|---|
| Add / Edit tournament | Home FAB / long-press | Text field "Championship name"; "Match format" with 3 radio options (Knockout, Single round, Home and away). Format can't be changed after the schedule exists (an error alert explains). | Cancel · Create / Save changes |
| Add / Edit team | Teams FAB / long-press | Text field "Team name". Inline error for empty or duplicate name. | Cancel · Create / Save changes |
| Add / Edit player | Player page FAB / edit icon | "Player name" field; "Age (optional)" number field. | Cancel · Create / Save changes |
| Add / Edit goal | Match details | Dropdown "Team" (the two teams), dropdown "Player" (players of the chosen team), "Minute" with a large number and stepper buttons −10, −1, +1, +10 (range 1–130). Saving spinner on the button. | Cancel · Save goal / Update goal |
| Confirm delete | Delete icons (tournament, team, player), goal long-press | Title "Delete <name>?" + warning text. | Cancel · Delete (red) |
| Finish / Reopen match | Match details | Explanation text. | Cancel · Finish / Reopen |
| Select winner | Finishing a tied knockout match | "Select the winner". | Cancel · <Home team> · <Away team> |
| Next round | Last match of a round finished, or "Create next round" card | "The following teams have qualified. Do you want to create these matches?" + list of the new matchups. | Cancel · Confirm |
| Schedule already generated | Add/delete team after the schedule | Explanation. | OK |
| Column settings | Standings tune icon | 8 checkboxes in two columns (Played, Won, Drawn, Lost / For, Against, Difference, Points). | Close |

## 8. Shared components and common states

These repeat on many screens and should become one reusable design each:

| Component | Used in | Notes |
|---|---|---|
| Empty-state placeholder (big grey icon + title + optional hint + optional button) | All lists and tabs | Exists as `BuildPlaceholder`, but several pages build their own version. |
| Error state (icon + message + Retry) | All screens | Built differently on each page today (red text, ElevatedButton, OutlinedButton…). |
| Loading spinner | All screens | Centered. |
| Count header ("N teams", "N matches", "N players") | Teams, Players, Matches | Some have a refresh icon. |
| Entity list card (icon, title, subtitle, trailing actions) | Home, Teams, Players | Three different styles today. |
| Match card (home \| score/VS + status \| away) | Matches, draw preview | Plus the bracket variant (two stacked rows). |
| Status label: Scheduled / Finished | Match cards, details, bracket | Grey / green today; should be theme colours (e.g. chips). |
| Round title "Round N" | Matches, bracket | Knockout could show names like "Final", "Semi-final" in a future version. |
| Extended FAB "+ Add …" | Teams, Players (Home uses a plain FAB) | Lists add 100 px bottom padding so the FAB never hides the last item. |
| SnackBar feedback | Everywhere | Short localized messages for success and failure. |

## 9. Current visual problems to fix

- **Hard-coded colours** ignore the theme and break dark mode: white tournament cards with `black87` text on Home; pink team cards `#F7EFF7` with purple icon `#B511CA`; `Colors.redAccent`/`green`/`grey` for errors and statuses; grey `#F2F2F2` table header; gold `#B8860B` leader icon; black winner underline.
- **No dark theme**; the seed colour is the default `deepPurple`, with no brand identity.
- **Inconsistent spacing and font sizes** written inline (12, 14, 16, 18, 20, 22 pt) instead of the Material text theme.
- Different card styles, error states and empty states on each page (see section 8).
- Hidden gestures: long-press to edit (tournament, team), double-tap/long-press on goals. No visual hint they exist.
- Bracket match cards show a chevron but can't be tapped.
- The Home FAB has no label, unlike the Teams and Players FABs.
- The tournament date is shown as a raw stored string.

## 10. Ready-to-use prompt for an AI UI tool

Copy this into the UI tool, together with this PDF:

```
Design a complete mobile UI (Android, portrait, Material 3) for "Dawri Manager"
(Arabic: مدير الدوري), an offline football tournament organizer.

Must:
- Arabic first: design every screen in RTL with real Arabic labels, and show the
  English (LTR) version of the key screens too.
- Provide a light AND a dark theme from ONE colour scheme (give the Material 3
  ColorScheme roles: primary, onPrimary, primaryContainer, secondary, tertiary,
  surface, surfaceContainer levels, error, outline...), plus a type scale and an
  8-pt spacing scale.
- Sporty, clean, friendly look; green-pitch or another football-inspired accent is
  welcome. No photos or logos (teams/players only have names).
- Keep exactly these screens and actions: Home (tournament list), Tournament
  details with 4 tabs (Teams, Matches, Standings or Bracket, Top scorers),
  Players page, Match details page, and the dialogs listed in section 7.
- Define reusable components: entity list card, match card (+ bracket variant),
  status chip (Scheduled/Finished), round header, count header, empty state,
  error state with Retry, extended FAB, champion banner, next-round card,
  standings table, top-scorers table.
- Show each screen in its loading, empty, error and filled states.
- Make hidden gestures visible (edit actions as icons or row menus).
- Work with large system fonts; long names truncate with an ellipsis.
Output: screen mockups + a design-token table that maps to Flutter ThemeData.
```

Generated from the source code of `lib/` on branch `fix/code-review-findings`. Screen and string names match the code, so the result can be implemented directly in Flutter.
