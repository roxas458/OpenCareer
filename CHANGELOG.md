# Changelog

## [0.9.0] — World Football & Career Season Overhaul

### Added
- Expanded the real-world club database from 16 to 148 teams across eight 2026/27 top-flight leagues: Russia, England, Spain, Germany, Italy, France, the Netherlands, and Portugal.
- Added league selectors to the club directory and career creator; club lists and transfer destinations are filtered by competition.
- Added deterministic double round-robin calendars with correct matchweek counts for 16-, 18-, and 20-team competitions.
- Replaced cross-league opponent selection with a competition-local fixture generator.
- Added full matchday simulation for the other clubs in the selected league and a persistent standings table with points, wins, draws, losses, goals, and goal difference.
- Added a League Table career-management tab and the latest player matchday result.
- Added manager trust; strong performances and team results improve confidence, poor performances reduce it, and trust influences selection probability and squad role.
- Added competition-aware season rollover, league table resets, and international transfers that move a career onto the destination league's calendar.
- Added a multi-league schedule regression suite and expanded career save schema to v6 with automatic migration from earlier saves.

### Data and compatibility
- Club identities/participant lists are sourced from published 2026/27 competition information. Ratings, wages, staff, and player squads remain game-balance placeholders.
- Existing saves remain loadable. The five fictional clubs from early prototypes are retained only for old-save compatibility.
- The Windows export and validation workflows remain manual-only.

## [0.8.0] — Fullscreen Interface & Matchday Rebuild

### Added
- Rebuilt the application shell as a fullscreen-first experience with fixed left navigation and dedicated page workspaces.
- Reworked the home screen, club directory, saved-career archive, player dashboard, and career management into compact card-based layouts.
- Removed nested scroll containers from the player creator and settings workspaces; creator and settings sections now use fixed tabs.
- Added a one-time display-settings migration so existing 0.7.x installs open fullscreen by default while preserving later user-selected display preferences.
- Rebuilt the match HUD as a broadcast score bug with live status, 11v11 indicator, stamina, player statistics, camera mode, and controls.
- Reworked lineup construction so both goalkeepers exist before formation and teammate/opponent links are built.
- Added explicit home/away player groups and runtime checks that require 11 players per team and 22 total players.
- Added a dedicated live-match regression scene that instantiates 11v11 matches for all formations and for both outfield-player and goalkeeper careers.
- Reworked the default camera into a full-pitch live-TV sideline view with aspect-ratio-aware framing and gentle action tracking; retained Telephoto, Tactical, and Player cameras.
- Increased player model scale slightly to improve visibility from the broadcast camera.

### Compatibility
- Existing career saves remain compatible; no career save schema change is required.
- Existing display settings are migrated once to fullscreen, and subsequent manual windowed/fullscreen choices are preserved.
- The Windows export workflow remains manual-only.

## [0.7.0] — 11v11 Match Gameplay & Broadcast Camera

### Added
- Expanded the playable pitch from 68 × 100 to 76 × 112 metres and resized field markings, corner flags, advertising boards, and technical areas to match.
- Added an explicit 11-player-per-side line-up check: ten outfield players plus a goalkeeper, including the user-controlled goalkeeper career.
- Reworked team AI around possession states: teammates make support runs, keep wide lanes, stagger their positions, and avoid crowding the ball carrier.
- Added defensive shape, goal-side marking assignments, coordinated pressing, loose-ball contests, and more decisive ball recovery.
- Improved AI possession decisions with pressure-aware passing, forward support selection, safer dribbling angles, and shots from realistic range.
- Improved goalkeeper anticipation of the ball trajectory and clearance response.
- Replaced the default behind-the-player camera with a wide orthographic sideline broadcast camera that tracks play along the pitch; retained Tele, Tactical, and Player Cam presets.
- Extended the playable match clock to four minutes and added regression checks for all three 11v11 formations.

### Compatibility
- Existing career saves remain compatible; no career save schema change is required.
- The Windows export workflow remains manual-only.

## [0.6.0] — Player Creator, English Squad Data & Match Presentation

### Added
- Replaced the basic player form with a four-tab creator: identity, physical profile, attributes, and starting club.
- Added a random English-name generator for the created footballer.
- Added age, height, weight, preferred foot, shirt number, editable core attributes, and a 430-point starting-attribute budget.
- Upgraded local career saves to schema v5 with automatic migration from existing v4 careers.
- Changed RPL club display names, cities, initials, generated squad members, and generated coaching staff to English.
- Expanded generated fictional squads to 22 players with shirt numbers, positions, age, body metrics, foot preference, and ratings.
- Added club manager and home-ground details to the club directory and career management screen.
- Added shirt-number/name decals and player body proportions to procedural footballer models.
- Improved stadium dressing with tiered stands, roof structures, LED boards, dugouts, technical areas, corner flags, and staff figures.
- Added four switchable match-camera presets, cycled with Tab.
- Connected physical and defending attributes to stamina economy and tackle reach.
- Added a controllable goalkeeper career role with goalkeeper kit, penalty-area movement limits, and attribute-scaled close-range ball claiming.

### Compatibility
- Existing v4 career saves are migrated with default physical details and shirt numbers.
- The Windows export workflow remains manual-only.
- Generated player names, managers, and stadium names are fictional gameplay data, not official rosters or staff.


## [0.5.0] — Presentation, Russian Localization & RPL Foundation

### Added
- Rebuilt the application shell with sidebar navigation, featured home screen, club directory, and dedicated settings pages.
- Added Russian as the default interface language and English as a selectable alternative.
- Added persistent display and graphics settings: render scale, FXAA, shadows, pitch detail, model detail, animation quality, fullscreen/windowed mode, window resolution, VSync, FPS cap, and optional FPS counter.
- Added the 16 real participants of the 2026/27 Russian Premier League to the club catalog.
- Added club-colour initials tiles without bundling official crests.
- Added generated placeholder squads for RPL clubs; generated names, ratings, reputation, and wage values are gameplay placeholders, not official player data.
- Added a reusable procedural footballer model with jersey, shorts, neck, head, arms, socks, legs, and boots.
- Matched player and AI kit colours to the selected club's palette.
- Made pitch striping, player detail, gait animation, shadowing, and render scale respond to settings.
- Added Russian match HUD labels and an optional live FPS display.
- Expanded regression coverage for all 16 RPL clubs and legacy club migration.

### Compatibility
- Retained the five fictional 0.4.0 clubs in the legacy lookup so existing saved careers remain loadable.
- New careers and transfer destinations use the RPL club catalog.
- Kept local career save schema v4; no save-version bump is required for this catalog/UI update.
- Kept the Windows export workflow manual-only.

### Notes
- Official club crests, real player names/rosters, player likenesses, skeletal rigs, and professional animation clips are not included.
- 0.5.0 has not yet been exported or runtime-tested. Visual and gameplay validation remains pending.
