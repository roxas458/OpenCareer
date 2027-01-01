# Changelog

## [0.2.0] — Career Depth & Club Systems

### Added
- Fictional club squads with player positions, ratings, and squad roles.
- Career management screen with training, condition, squad, contracts, and transfer options.
- Six training plans and age-dependent development.
- Fitness, morale, form, and basic injury risk/recovery state.
- Weekly career calendar with 38-week season rollover.
- Contract renewal validation and wage expectations.
- Calculated transfer offers with role and wage estimates, minimum-wage validation, explicit acceptance, and transfer history.
- Save schema version 3 with migration from earlier profile versions.
- Expanded regression tests for position-weight totals, growth boundaries, backup recovery, invalid saves, transfer wage checks, and season rollover.
- Safer save replacement using a temporary file and rollback backup, including recovery when a process stops between file renames.
- Strict profile validation for player attributes, age, club identity, season state, and contract consistency.
- Migration regression coverage for both schema v1 and v2 saves.
- Training buttons display the actual age-adjusted attribute gain.
- Contract renewal now accepts editable years and wage; transfer actions require explicit confirmation.
- GitHub Actions changed to manual dispatch only; push and pull-request triggers removed.

### Notes
- Clubs and squad members are fictional prototype data.
- Weekly progression includes an off-pitch simulated fixture, scoreline, and individual player performance. The separate real-time 3D match prototype is under active development.
- Injuries are currently a basic training-fatigue prototype; match-based injury events are not implemented.
- No automatic builds are configured.


## Unreleased — Interface overhaul
- Replaced the narrow split-screen landing layout with a full-width application shell.
- Added a redesigned home screen with clear new-career and continue-career actions.
- Rebuilt the player dashboard with a player identity hero, overall rating, condition metrics, attribute cards, contract summary, and season progress.
- Improved spacing and scrolling by removing the cramped nested dashboard panel.


## Unreleased — Global Career & Matchday Overhaul
- Added deterministic weekly fixtures and fictional match score simulation.
- Added squad-role, fitness, and injury-aware player appearance selection.
- Added match ratings, player goals and assists, latest result, and recent form history.
- Integrated matchday progression into the existing weekly career advance action.
- Added persistent match history with backward-compatible defaults for existing schema-v3 careers.
- Expanded regression coverage for deterministic match results and career match history.
- Added a match-centre panel to the redesigned player dashboard.
- Kept the match simulation independent from Godot's built-in random-number generator to support the engine-portability goal.


## Unreleased — OpenCareer 0.4.0 Playable Match Foundation
- Added a procedural 3D training pitch and dedicated match scene.
- Added a controllable footballer with walking, sprinting, and collision.
- Added a physics-driven ball with shooting, passing, and directional first-touch controls.
- Added basic opponent pursuit and two goalkeeper controllers.
- Added goal-mouth sensors, score tracking, a three-minute match clock, full-time state, and match restart.
- Added match HUD controls and a PLAY MATCH entry point from the career dashboard.
- Removed a duplicate main-menu method definition found during source inspection.
- No build, export, or automated workflow was run; runtime validation remains pending.


## Unreleased — OpenCareer 0.4.0 Advanced Football Mechanics & Team AI
- Expanded the match prototype to 11 players per side: ten outfield players plus a goalkeeper.
- Added selectable 4-4-2, 4-3-3, and 4-2-3-1 team formations.
- Added exclusive ball possession, controlled dribbling, tackling, and interception behavior.
- Added charged shooting, teammate passing, through balls, and lofted crosses.
- Added player and AI stamina drain/recovery; exposed player stamina in the HUD.
- Improved basic AI pressing, formation positioning, and attacking movement.
- Added simple procedural player heads, torsos, legs, and stride animation.
- Added last-touch tracking and basic throw-in, corner, and goal-kick restart placement.
- Expanded the pitch to full-size proportions and added stands and floodlight towers.
- Improved camera framing and expanded match controls.
- Runtime tests, physics tuning, advanced football rules, and performance profiling remain pending. No build or workflow was run.


## [0.4.0] — Match Realism & Career Integration

### Added
- Added a portable match-rules module for offside decisions, disciplinary thresholds, and performance ratings.
- Added offside checks before user-directed passes using the second-last defender and ball position.
- Added foul and yellow/red-card progression for mistimed close-range tackles.
- Added shots on target, completed passes, assists, interceptions, fouls, cards, and offside counters.
- Added a performance rating based on attacking, passing, defensive, and disciplinary contributions.
- Applied career attributes to the live player's pace, dribbling, shooting, and passing.
- Persisted live match statistics in career profiles with schema v4 migration from earlier saves.
- Expanded regression coverage and updated the Windows x64 export artifact to 0.4.0.

### Notes
- Offside and foul handling are simplified gameplay prototypes, not a complete referee/rule simulation.
- Runtime behavior remains subject to playtesting.
