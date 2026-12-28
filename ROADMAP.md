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

## 0.4.0 — Playable Football Match Prototype
- [x] Procedural 3D training pitch and goal geometry.
- [x] Third-person footballer controller with acceleration, sprinting, and collision.
- [x] Physics-driven football with kick impulses and collision.
- [x] Shooting, passing, and directional first-touch controls.
- [x] Basic opponent outfield AI.
- [x] Two goalkeepers with lateral positioning and incoming-ball clearances.
- [x] Goal detection, score tracking, match timer, full-time state, and restart.
- [x] Match HUD and career-dashboard entry point.
- [ ] Full small-sided team match with multiple outfield players per side.
- [ ] Fouls, throw-ins, corners, free kicks, and referee logic.
- [ ] Runtime validation and gameplay balancing.

## 0.5.0 — Match AI & Career Integration
- [ ] Teammate and opponent positioning.
- [ ] Team tactics and role instructions.
- [ ] Match events and performance evaluation.
- [ ] Connect match results to career progression.
- [ ] Improve animation, camera, and audio feedback.

## 0.6.0 — Cooperative Architecture
- [ ] Define the 2–4 player cooperative career experience.
- [ ] Choose authoritative session and persistence model.
- [ ] Define versioned network messages and stable entity IDs.
- [ ] Implement lobby, invitations, and session lifecycle.
- [ ] Synchronize player inputs and authoritative match state.
- [ ] Handle disconnect, reconnect, and late join safely.

## 0.7.0 — Cooperative Career Prototype
- [ ] Shared two-player career session.
- [ ] Expand to four players.
- [ ] Shared fixtures and match progression.
- [ ] Independent player profiles and progression.
- [ ] Validate save consistency and reconnect behavior.

## 0.8.0+ — Content, Polish & Release Preparation
- [ ] Expand leagues and competitions using original or properly licensed data.
- [ ] Improve stadiums, animation, audio, accessibility, localization, and controllers.
- [ ] Performance and stability testing.
- [ ] Windows packaging and public beta.
