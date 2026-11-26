# Code Review: Dawri Manager (tournament_organizer)

- **Date:** 2026-11-26
- **Branch:** `feature/knockout-tournament` (compared with `main`)
- **Scope:** all handwritten code in `lib/` (generated l10n files were skipped), `test/`, and the Android release config

---

## 1. Verdict

**Not ready to deploy yet.** One blocker and two high-priority bugs need fixing first. The rest can wait for a later release.

| Check | Result |
|---|---|
| `flutter analyze` | ✅ 0 errors/warnings (20 infos, all in generated `lib/generated/intl/*`) |
| `flutter test` | ✅ 34/34 pass |
| Signing secrets | ✅ `key.properties`, `*.jks`, `*.keystore` are git-ignored and not committed |
| Upgrade from previous DB version | ❌ **Broken** (verified, see B1) |
| Knockout flow | ⚠️ Can get stuck (see H1) |

---

## 2. Blocker (must fix before deploying)

### B1. No database migration: users updating from the old version can't generate schedules

`lib/database/database_helper.dart:75`: the DB version went from `1` to `2` in commit `9b5c088`, but there is no `onUpgrade`.
sqflite only runs `onCreate` for **new** installs. On a phone that already has the v1 database, the version number becomes 2 but the tables keep the old schema:

- `tournaments.match_type` CHECK still only allows `'singleRound', 'homeAndAway'`
- `matches` has no `winner_team_id` column

**Verified with a test that created a v1 DB (from git history) and then opened it with the current code:**

```
insert league tournament   : OK
insert knockout tournament : FAIL  CHECK constraint failed: match_type IN ('singleRound', 'homeAndAway')
generate league schedule   : FAIL  table matches has no column named winner_team_id
```

So after updating, users **cannot create knockout tournaments and cannot generate any schedule, including for league tournaments**. Existing users would see this as a regression.

> If the v1 build never reached real users (only your own test phone), this becomes "uninstall the old build before testing". Still add the migration, because you'll need the pattern for every future schema change.

**How to fix (sketch, needs a test like the one above):**

SQLite can't change a `CHECK` constraint with `ALTER TABLE`, so the `tournaments` and `matches` tables must be rebuilt.
Watch out: `DROP TABLE tournaments` with `foreign_keys = ON` **cascade-deletes all teams**. `PRAGMA foreign_keys` can't be changed inside a transaction, and sqflite runs `onUpgrade` inside one. So turn foreign keys on in `onOpen` (which runs after the upgrade) instead of `onConfigure`:

```dart
openDatabase(
  path,
  version: 2,
  onCreate: _createV2Schema,
  onUpgrade: (db, oldVersion, newVersion) async {
    if (oldVersion < 2) {
      // 1. CREATE TABLE tournaments_new (... new CHECK ...);
      // 2. INSERT INTO tournaments_new SELECT id, name, created_at, match_type FROM tournaments;
      // 3. DROP TABLE tournaments;
      // 4. ALTER TABLE tournaments_new RENAME TO tournaments;
      // 5. Same steps for matches (add winner_team_id + its CHECK; copy NULL for it)
      // 6. Re-create the indexes on the rebuilt tables
      // 7. PRAGMA foreign_key_check;  -> must return no rows
    }
  },
  onOpen: (db) async => db.execute('PRAGMA foreign_keys = ON'),
);
```

Add a permanent test in `test/database_migration_test.dart` that writes a v1 DB with the v1 `CREATE TABLE` SQL, inserts a tournament/teams/players/matches/goals, opens it with the current `DatabaseHelper`, and checks that (a) all old data is still there and (b) knockout + schedule generation work.

---

## 3. High priority (fix before this release)

### H1. Knockout tournament can get stuck with no way to create the next round

The next round is only offered in one place: right after the **last match of a round is finished**, `match_details_page.dart:252` → `_checkKnockoutProgression()` shows a confirmation dialog.

If the user taps **Cancel** on that dialog, or leaves the page, or the save fails, nothing else in the app creates the next round:
- `matches_page.dart` only has "Generate draw" (round 1) and only shows it when there are no matches at all.
- The only workaround is to reopen a finished match and finish it again, which users won't figure out.

**Fix:** in `MatchesPage`/`BracketPage`, when the tournament is knockout, the latest round is fully finished, and it has more than one winner, show a **"Create next round"** button that calls the same `generateNextKnockoutRound` / `confirmNextKnockoutRound`. Also show a "Champion: X" banner when the final is finished.

### H2. Standings summary has nested `Expanded` (layout error)

`standings_page.dart:151-171` wraps `_SummaryItem` in `Expanded`, and `_SummaryItem.build` (`standings_page.dart:471`) **also** returns `Expanded`. That's an "Incorrect use of ParentDataWidget" error: a red error screen in debug and logged errors in release. It shows as soon as one match is finished.

**Fix:** have `_SummaryItem` return the `Card` directly. Keep only the outer `Expanded`.

### H3. Android package name is still `com.example.tournament_organizer`

`android/app/build.gradle.kts:20,30`. Google Play **rejects** `com.example.*` package names, and the ID can never change after publishing.
**Fix:** choose a real ID now, for example `com.<yourname>.dawri`, and set both `namespace` and `applicationId`. Also remove the outdated TODO comments in `buildTypes.release`, which still say "Signing with the debug keys".

> If you are only sharing the APK directly (not via Play Store) and the v1 APK is installed with this ID, changing it installs as a *separate app*. Decide this once, now.

---

## 4. Medium priority (next release)

| # | Where | Problem | Suggestion |
|---|---|---|---|
| M1 | `tournament_details_page.dart:27` | Export errors only go to `debugPrint`, so the user taps Export and nothing happens. | Show a SnackBar with a localized "Export failed" message. Show a progress indicator while exporting. |
| M2 | View models (`tournament_view_model.dart`, `team_view_model.dart`, …), `matches_page.dart:87,111,137,170` | ~40 user-visible error strings are **hardcoded English** in an app that defaults to **Arabic**. Examples: `'Team count must be a power of two (4, 8, 16, ...).'`, `'Failed to load matches.'`, `'VS'`, `'Column Settings'`, `'Change language'`. | View models should return an **error code/enum** (e.g. `TournamentError.teamCountNotPowerOfTwo`), and the page maps it to `S.of(context).xxx`. You already did this for `'playerHasGoals'`; apply it everywhere. |
| M3 | `goal_view_model.dart:46,60,74` | `_error = e.toString()` shows raw exceptions to the user, e.g. *"Bad state: Cannot modify goals of a finished match…"* | Same as M2: map to error codes. Never show `e.toString()` in the UI. |
| M4 | `add_team_dialog.dart:84` | Any failure shows "Duplicate team name", even when the real cause is "schedule already generated" or a DB error. | Look at the actual error. Catch `DatabaseException.isUniqueConstraintError()` for the duplicate case. |
| M5 | `matches_page.dart:59`, `bracket_page.dart:56`, `standings_view_model.dart:38`, `top_scorers_view_model.dart:37`, `tournament_exporter.dart:85` | **N+1 queries**: one `getGoalsByMatch` query per match. Home-and-away with 20 teams = 380 matches = 380 queries every time the tab opens. | Add `getGoalsByTournament(tournamentId)` using a single `JOIN matches` query, and group in Dart. Do the same for `getPlayersByTournament`. |
| M6 | `database_helper.dart:402-815` | Match/goal methods call `getDatabase()` (which calls `openDatabase` each time) instead of the cached `database` getter used by tournament/team/player methods. It works only because sqflite reuses single instances. | Use `await database` everywhere. Rename `getDatabase()` to `_openDatabase()` so it can't be called by mistake. |
| M7 | `match_details_page.dart:602` | `FutureBuilder(future: getPlayerById(...))` is created **inside build**, so every rebuild runs a new DB query per goal, and names flash "Loading…". | Load the player names once (a `Map<int, String>`) together with the goals. |
| M8 | Tests | No tests for: knockout draw/next round, `finishMatch`/`reopenMatch` (incl. deleting later rounds), goal validation (`_validateGoal`), CSV export, **DB migration**. That's the riskiest logic in the app. | Add DB-level tests with `sqflite_common_ffi` (you already have the setup in `test/database_helper_test.dart`). |

---

## 5. Low priority / nice to have

- **L1** `AndroidManifest.xml`: `INTERNET` permission isn't needed (fully offline app). Removing it means fewer permissions to explain in the store listing.
- **L2** `pubspec.yaml`: `description: "A new Flutter project."` should describe the app. `version: 1.0.0+1`: if a `1.0.0+1` build was already distributed, bump to `1.1.0+2` (Android won't install an update with the same or lower `versionCode`).
- **L3** `main.dart:27`: the selected language isn't saved, so the app goes back to Arabic on every launch. Save it with `shared_preferences`.
- **L4** `home_page.dart:200`: knockout tournaments show the `sync` icon (same as home-and-away). Add a separate icon such as `account_tree`.
- **L5** `top_scorers_view_model.dart:55`: `final playersById = {};` is `Map<dynamic, dynamic>`. Write `<int, Player>{}` so the compiler can help you.
- **L6** `add_goal_dialog.dart:175`: `_error = _error = ...` (duplicated assignment).
- **L7** Leftover noise: commented-out code (`database_helper.dart:10, 286-291`), `// ignore: avoid_print` with no print (`:238`), `//####` (`match_details_page.dart:573`).
- **L8** Hardcoded colors (`Colors.white`, `Colors.black87`, `Color.fromARGB(...)`) in `home_page.dart`, `team_page.dart`, `matches_page.dart:358`. These break if you add dark mode later. Prefer `Theme.of(context).colorScheme.*`.
- **L9** Knockout only supports 2/4/8/16… teams. That's fine for v1, but tell the user *before* they add teams, e.g. a hint in the Teams tab ("Knockout needs 4, 8, 16… teams"). "Byes" could be a future feature.
- **L10** `standings_page.dart`: the 8 nearly identical `CheckboxListTile`s can be generated from a list of `(key, label)` pairs, which removes ~100 lines.
- **L11** Untracked `claude.md` (empty) and `.vscode/` in the repo root: delete or git-ignore them.

---

## 6. What is already good 👍

- **Clear MVVM structure** (models / viewmodels / pages / utils), with `DatabaseHelper` injected into view models. This made the code easy to review and test.
- **Strong DB integrity:** foreign keys, `CHECK` constraints (home ≠ away, valid winner, valid status), `UNIQUE(tournament_id, name)`, indexes on all lookup columns.
- **Rules enforced in the DB layer inside transactions**, not only in the UI: e.g. goals can't be edited on a finished match, the scorer must belong to the team, reopening a knockout match is refused when a later round has finished. That's the correct place for them.
- **Async safety:** consistent `if (!mounted) return;` after `await`, and a request-ID guard against stale loads in `TeamViewModel.loadTeams`.
- **Double-submit protection** (`_isSaving`, `_isGenerating`) in dialogs.
- **Knockout draw is previewed before saving**, and is validated again server-side in `confirmKnockoutDraw`.
- Round-robin generator (circle method + bye) is correct and tested; CSV export with UTF-8 BOM so Excel opens Arabic correctly.
- Secrets handled correctly; release signing reads from an ignored `key.properties`.

---

## 7. Lessons for the future (habits worth keeping)

1. **Every time you change the DB schema, write `onUpgrade` and a migration test in the same commit.** Bumping `version:` alone is never enough. Before a release, ask: *"What happens to a user who already has the previous version installed?"*
2. **Every state the user can reach must have a way forward.** For each confirmation dialog, ask *"what if they press Cancel?"* If the action can't be triggered again from somewhere else, add a button for it (see H1).
3. **View models return error codes; the UI translates them.** Never put user-facing text or `e.toString()` in a view model. Your `'playerHasGoals'` approach is the right pattern; use it everywhere.
4. **Never swallow errors silently.** `catch (e) { debugPrint(...) }` with no user feedback looks to the user like the button is broken (M1).
5. **Avoid queries inside loops** (N+1). If you write `for (match in matches) await db.query(...)`, write one `JOIN`/`IN (...)` query instead.
6. **Don't create Futures inside `build()`.** Create them in `initState`/the view model and store the result.
7. **Write tests for the riskiest logic first:** state transitions (finish/reopen/next round) and migrations matter more than model `toMap` tests.
8. **Before the first public release, set the final app ID, app name, icon, and version.** Some of these (the package ID) can never be changed later.

---

## 8. Pre-deploy checklist

- [ ] B1: `onUpgrade` v1→v2 implemented + migration test passes
- [ ] H1: "Create next round" button available after a round finishes
- [ ] H2: nested `Expanded` removed from standings summary
- [ ] H3: real `applicationId` / `namespace` set
- [ ] Version bumped in `pubspec.yaml` (higher than any build already distributed)
- [ ] `flutter analyze` clean, `flutter test` green
- [ ] Manual test on a real device **with the previous version installed first, then updated**:
  - [ ] old tournaments still visible
  - [ ] create league → generate schedule → add goals → finish → standings
  - [ ] create knockout (4 teams) → draw → finish all → cancel next-round dialog → can still create next round → final → champion
  - [ ] reopen a match in knockout → later round removed correctly
  - [ ] export ZIP → open CSVs (check Arabic text)
  - [ ] switch language AR/EN on every screen and look for English-only text
- [ ] `flutter build appbundle --release` (or `apk`) succeeds with release signing
