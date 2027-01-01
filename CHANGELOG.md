# Changelog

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
