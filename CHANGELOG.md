# Changelog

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
