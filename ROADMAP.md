# OpenCareer Roadmap

OpenCareer is in early pre-alpha. Roadmap items are plans unless marked complete.

## 0.1.0 — Player Career System
- [x] Player creation and position-based attributes.
- [x] Overall rating calculation.
- [x] Basic training points and attribute progression.
- [x] Fictional starting clubs and initial contracts.
- [x] Local versioned JSON save/load and v1-to-v2 migration.

## 0.2.0 — Career Depth & Club Systems
- [x] Fictional club squads and squad-role data.
- [x] Six training plans: balanced, attacking, technical, defensive, fitness, recovery.
- [x] Age-dependent player growth curve.
- [x] Player condition: fitness, morale, form, and injury recovery state.
- [x] Basic low-fitness training injury risk and recovery timer.
- [x] Weekly career calendar and 38-week season rollover.
- [x] Contract renewal with basic wage expectations.
- [x] Transfer acceptance and transfer history.
- [x] Version 2 to version 3 save migration.
- [x] Safer save replacement with backup rollback.
- [x] Editable contract renewal terms and transfer confirmation.
- [x] Expanded regression coverage for invalid actions and season rollover.
- [x] Profile integrity validation and interrupted-save recovery.
- [x] Transfer offer calculation with role and wage checks.
- [x] Position-weight and growth-boundary regression checks.
- [x] Manual-only GitHub Actions workflow.
- [ ] User-run Godot runtime validation and regression testing.
- [x] Initial full-width UI/UX overhaul for the home screen and player dashboard.

## 0.3.0 — Global Career & Matchday Overhaul
- [x] Full-width home screen and player career dashboard.
- [x] Player condition, contract, season progress, and match-centre cards.
- [x] Deterministic weekly fixture and score simulation.
- [x] Player appearance selection based on squad role, fitness, and injury.
- [x] Match ratings, goals, assists, and recent form history.
- [x] Match simulation regression coverage.
- [ ] Expanded league schedule, standings, and season awards.

## 0.4.0 — Advanced Football Mechanics & Team AI
- [x] Full-size pitch geometry, penalty-area markings, stands, and floodlight towers.
- [x] 11-player squads per side: ten outfield players and one goalkeeper.
- [x] Tactical layouts for 4-4-2, 4-3-3, and 4-2-3-1 with in-match switching.
- [x] Exclusive ball possession and basic dribbling control.
- [x] Player tackles, interceptions, charged shots, ground passes, through balls, and crosses.
- [x] Player stamina drain/recovery and stamina HUD.
- [x] Basic team pressing, formation holding, attacking movement, and goalkeeper positioning.
- [x] Procedural player body parts and simple gait animation.
- [x] Throw-in, corner, and goal-kick restart placement based on last touch.
- [x] Match score, timer, restart, and formation HUD integration.
- [ ] Advanced tactical decision-making, pass combinations, and defensive line coordination.
- [ ] Complete set-piece rules, fouls, offside, referee logic, and restart ownership.
- [ ] Replace procedural placeholders with authored models, skeletons, and animation clips.
- [ ] Runtime validation, performance profiling, and gameplay balancing.

## 0.6.0 — Presentation, Localization & RPL Foundation
- [x] Rebuild the main menu with a game-style shell, sidebar navigation, featured home screen, and club directory.
- [x] Add Russian and English interface languages with Russian as the default.
- [x] Add persistent graphics and display settings, including render scale, FXAA, shadows, pitch/model/animation detail, VSync, resolution, FPS cap, and FPS counter.
- [x] Add all 16 Russian Premier League participants for the 2026/27 season.
- [x] Keep legacy fictional club IDs available for older career saves.
- [x] Introduce an improved procedural footballer model and club-colour kits.
- [ ] Add verified real-world player rosters and properly licensed club crests.
- [ ] Validate the UI at common desktop resolutions and profile graphics settings in a Windows playtest.
- [ ] Replace procedural player placeholders with authored skeletal models and animation clips.

## 0.6.0 — Match AI & Career Integration
- [ ] Teammate and opponent positioning.
- [ ] Team tactics and role instructions.
- [ ] Match events and performance evaluation.
- [ ] Connect match results to career progression.
- [ ] Improve animation, camera, and audio feedback.

## 0.7.0 — Cooperative Architecture
- [ ] Define the 2–4 player cooperative career experience.
- [ ] Choose authoritative session and persistence model.
- [ ] Define versioned network messages and stable entity IDs.
- [ ] Implement lobby, invitations, and session lifecycle.
- [ ] Synchronize player inputs and authoritative match state.
- [ ] Handle disconnect, reconnect, and late join safely.

## 0.8.0 — Cooperative Career Prototype
- [ ] Shared two-player career session.
- [ ] Expand to four players.
- [ ] Shared fixtures and match progression.
- [ ] Independent player profiles and progression.
- [ ] Validate save consistency and reconnect behavior.

## 0.9.0+ — Content, Polish & Release Preparation
- [ ] Expand leagues and competitions using original or properly licensed data.
- [ ] Improve stadiums, animation, audio, accessibility, localization, and controllers.
- [ ] Performance and stability testing.
- [ ] Windows packaging and public beta.


## 0.4.0 — Match Realism & Career Integration
- [x] Add portable offside, discipline, and player-rating rule helpers.
- [x] Track live match statistics and persist them to career saves.
- [x] Apply career attributes to live match control.
- [ ] Complete referee, free-kick, penalty, and restart state machines.
- [ ] Add advanced animation rigs and full player movement sets.
- [ ] Validate gameplay through repeated Windows playtests.
