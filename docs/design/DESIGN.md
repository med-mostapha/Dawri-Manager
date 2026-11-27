---
name: Pitchside M3
colors:
  surface: '#f6faf6'
  surface-dim: '#d7dbd7'
  surface-bright: '#f6faf6'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f0f5f0'
  surface-container: '#ebefeb'
  surface-container-high: '#e5e9e5'
  surface-container-highest: '#dfe4e0'
  on-surface: '#181d1a'
  on-surface-variant: '#3f4a3e'
  inverse-surface: '#2d312f'
  inverse-on-surface: '#edf2ee'
  outline: '#6f7a6d'
  outline-variant: '#becaba'
  surface-tint: '#006e2b'
  primary: '#006b2a'
  on-primary: '#ffffff'
  primary-container: '#15863a'
  on-primary-container: '#f7fff2'
  inverse-primary: '#75dc84'
  secondary: '#406657'
  on-secondary: '#ffffff'
  secondary-container: '#c2ecd8'
  on-secondary-container: '#466c5d'
  tertiary: '#785600'
  on-tertiary: '#ffffff'
  tertiary-container: '#986d00'
  on-tertiary-container: '#fffbff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#91f99e'
  primary-fixed-dim: '#75dc84'
  on-primary-fixed: '#002108'
  on-primary-fixed-variant: '#00531f'
  secondary-fixed: '#c2ecd8'
  secondary-fixed-dim: '#a6d0bd'
  on-secondary-fixed: '#002116'
  on-secondary-fixed-variant: '#284e40'
  tertiary-fixed: '#ffdea6'
  tertiary-fixed-dim: '#f7bd48'
  on-tertiary-fixed: '#271900'
  on-tertiary-fixed-variant: '#5d4200'
  background: '#f6faf6'
  on-background: '#181d1a'
  surface-variant: '#dfe4e0'
  status-finished: '#1B8A3D'
  status-error: '#BA1A1A'
  leader-gold: '#B8860B'
typography:
  display-sm:
    fontFamily: Rubik
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 44px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Rubik
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Rubik
    fontSize: 26px
    fontWeight: '600'
    lineHeight: 34px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Rubik
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  headline-sm:
    fontFamily: Rubik
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  title-lg:
    fontFamily: Roboto Flex
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  title-md:
    fontFamily: Roboto Flex
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 22px
  title-sm:
    fontFamily: Roboto Flex
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  body-lg:
    fontFamily: Roboto Flex
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Roboto Flex
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Roboto Flex
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Roboto Flex
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Roboto Flex
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Roboto Flex
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.03em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

This design system powers **Dawri Manager (مدير الدوري)**, an offline-first Android application for organizing amateur football tournaments. The visual language combines **Material 3 (Corporate / Modern)** structure with **Minimalism**, stripping away decorative clutter in favor of fast, legible, and reliable tournament management on the pitchside.

- **Target Audience:** Amateur football organizers, captains, and referees managing leagues and knockout cups directly from their phones without internet access.
- **Emotional Response:** Crisp, energetic, trustworthy, and effortless—evoking the clarity of a freshly lined football pitch and a referee's whistle.
- **Visual Constraints:** 100% text- and icon-driven. No team logos, player photos, or network assets are used; all hierarchy relies on Material 3 tonal surfaces, typography, and crisp Material Icons.
- **Localization:** Designed Arabic-first with native Right-to-Left (RTL) layout, seamlessly mirroring to Left-to-Right (LTR) for English.

## Colors

The palette is anchored by a fresh **pitch-green** primary (`#1B8A3D`), paired with a muted **turf-slate** secondary (`#3D6354`) and a **trophy-gold** tertiary (`#B8860B`) reserved for league leaders and champion highlights.

- **Unified Light & Dark Modes:** Both themes are generated from a single Material 3 `ColorScheme` seed. Hard-coded legacy values (such as `#F7EFF7`, `#B511CA`, `#F2F2F2`, and `black87`) are replaced with semantic `ColorScheme` roles (`surface`, `surfaceContainerLow`, `surfaceContainer`, `onSurface`, `onSurfaceVariant`).
- **Container Highlights:** `primaryContainer` and `onPrimaryContainer` are used for the Champion banner and winning team rows in the knockout bracket.
- **Semantic Status:** `status-finished` (`#1B8A3D`) marks completed matches, `status-error` (`#BA1A1A`) handles destructive actions (delete) and validation errors, and `leader-gold` (`#B8860B`) highlights the `#1` rank in standings. Neutral `onSurfaceVariant` is used for scheduled matches and legends.

## Typography

The type system pairs **Rubik** for geometric, sporty headlines and match scores with **Roboto Flex** for clean, highly legible body copy, tables, and UI labels.

- **Accessibility & Scaling:** All text containers must grow naturally with system font-size preferences; fixed-height text boxes are prohibited.
- **Truncation:** Long tournament, team, and player names use single-line ellipsis truncation (`maxLines: 1`, `overflow: TextOverflow.ellipsis`) inside cards and bracket rows.
- **Tabular Figures:** Match scores (`display-sm` / `headline-md`), standings columns, and goal counts use tabular numerals (`fontFeatures: [FontFeature.tabularFigures()]`) so columns align vertically.

## Layout & Spacing

The layout follows an **8pt spacing system** (`0.5rem` base unit) built for Android phones in portrait orientation, using a **4-column fluid grid** with `1rem` (16px) gutters and `1rem` (16px) outer margins. On tablets, the grid expands to **8 columns** with `1.5rem` (24px) margins.

- **RTL-First Mirroring:** All horizontal padding, margins, and directional icons use logical start/end properties (`EdgeInsetsDirectional`, `AlignmentDirectional`) so Arabic (RTL) and English (LTR) mirror cleanly.
- **FAB Clearance:** Scrollable lists include `100px` of bottom padding so Extended Floating Action Buttons never obscure the final list item.
- **Bracket Columns:** Horizontally scrolling knockout bracket rounds use a fixed `260px` column width with `1rem` (`space-md`) gaps between rounds.

## Elevation & Depth

Visual hierarchy relies on **Material 3 tonal layers** rather than heavy drop shadows:

- **Surface Tiers:** The app canvas sits on `surface`, while cards and grouped containers sit on `surfaceContainerLow` or `surfaceContainer`. Elevated modals, dialogs, and bottom sheets use `surfaceContainerHigh`.
- **Low-Contrast Outlines:** Outlined cards, bracket match cards, and table dividers use `1px` `outlineVariant` borders to separate content cleanly in both light and dark modes without visual noise.

## Shapes

This design system uses a **Rounded (`2`)** shape language (`0.5rem` / 8px base radius) to feel approachable and modern:

- **Cards & Banners:** `1rem` (16px) corner radius (`rounded-lg`) for tournament, team, and match cards.
- **Dialogs & Sheets:** `1.5rem` (24px) corner radius (`rounded-xl`).
- **Chips & Badges:** Full pill radius for status chips ("Finished", "Scheduled") and circular containers (`50%`) for team shield icons.

## Components

All components use crisp **Material Icons** only (no photos or logos) and adapt automatically to light/dark `ColorScheme` roles:

- **Buttons & Extended FABs:** Primary actions ("Create Tournament", "Add Team", "Add Player") use Extended FABs with a leading Material Icon. Secondary actions ("Reload", "Reshuffle", "Finish" / "Reopen") use `OutlinedButton` with `1px` `outline` borders. Destructive actions use `status-error`.
- **Cards:** Unified `surfaceContainerLow` cards with `1rem` padding (`space-md`) and `1rem` corner radius. Tournament cards display title, format icon (`1`, `sync`, or `tree`), creation date, and delete action. Team cards pair a circular `primaryContainer` shield icon with the team name.
- **Status Chips:** Compact pill-shaped chips using `primaryContainer` / `status-finished` for "Finished" matches and `surfaceContainerHighest` / `onSurfaceVariant` for "Scheduled" matches.
- **Lists:** Player rows use `ListTile` with a leading `person` icon, semi-bold name, trailing `edit` and `delete` actions, and `1px` `outlineVariant` dividers.
- **Tables (Standings & Top Scorers):** Full-width tables with `surfaceContainer` header rows, `label-md` column headers, and tabular numerals. The `#1` leader row in Standings displays a `leader-gold` trophy icon and bold text.
- **Knockout Bracket Cards:** `260px`-wide cards split by a `1px` `outlineVariant` horizontal divider between the two teams. The winning team row is highlighted with `primaryContainer` and `primary` bold text.
- **Inputs, Checkboxes & Radio Buttons:** Standard Material 3 `OutlinedTextField` for tournament/team/player forms, and `primary`-tinted checkboxes and radio buttons for match settings and standings column toggles.