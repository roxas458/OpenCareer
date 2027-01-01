# OpenCareer

**Open-source football career simulator built with Godot.**

OpenCareer is an independent football project focused on the journey of an individual footballer: developing a player, earning a place in a team, progressing through a career, and eventually playing together with friends in a cooperative career.

> Early pre-alpha. Roadmap features are plans unless explicitly marked implemented.

## Current development
**Milestone:** 0.4.0 — Advanced Football Mechanics & Team AI  
**Engine:** Godot 4.x · **Language:** GDScript · **Initial target:** Windows x64 · **Current test milestone:** 0.4.0

The interface now uses a full-width career dashboard, player overview, condition metrics, two-column attribute cards, contract summary, season progress, and a match centre with recent form.

Weekly career progression generates deterministic fictional league fixtures and player statistics. The 3D match prototype now creates two 11-player sides (10 outfield players and a goalkeeper), with selectable 4-4-2, 4-3-3, and 4-2-3-1 layouts. It includes a possession-based ball carrier, dribbling, tackles, charged shots, ground passes, through balls, crosses, stamina, basic attacking/pressing AI, simple procedural player models with gait animation, throw-in/corner/goal-kick restart placement, a full-size pitch, stands, and floodlights. Runtime balancing and validation are still pending; no Godot build or match playtest has been run for this milestone.

The career prototype includes:
- Player creation and position-based attributes.
- Fictional clubs with squad members, positions, ratings, and roles.
- Six training plans and age-dependent development.
- Fitness, morale, form, and basic injury recovery state.
- A 38-week career calendar and season rollover.
- Contract renewal with editable terms, calculated transfer wages and squad-role offers, confirmation before transfers, and transfer history.
- Versioned local JSON saves (schema v4) with validation, interrupted-write backup recovery, backward-compatible migration, and persisted live-match statistics.

Career-system regression tests cover position-weight totals, age-dependent growth, interrupted-save recovery, invalid profile data, contract renewal, transfer offers, and season rollover. Gameplay rule tests cover discipline thresholds and performance-rating boundaries. Offside detection for user-directed passes, a basic foul/card progression, live match statistics, and attribute-driven player control are experimental prototype mechanics. Full referee simulation, penalty/free-kick flow, professional animation, and online multiplayer are not implemented yet.

## Engine portability
Godot is the current engine, not a permanent architectural dependency. See [README-ENGINE-PORTABILITY.md](README-ENGINE-PORTABILITY.md) before adding major gameplay systems. Career rules and persistent data must remain independent from Godot scene APIs.

## Match controls
- `WASD` — move.
- `Shift` — sprint.
- Hold/release `Space` — charge and shoot.
- `E` — pass to a teammate.
- `V` — through ball.
- `C` — cross.
- `F` — tackle.
- `Q` — first touch / directional control.
- `1`, `2`, `3` — select 4-4-2, 4-3-3, or 4-2-3-1.
- `R` — restart after full time.

Open a career dashboard and choose **PLAY MATCH** to enter the 3D prototype. The match can also be opened directly from `scenes/match.tscn`.

## Getting started
1. Install a compatible Godot 4.x stable release.
2. Clone this repository.
3. Open the repository folder in Godot Project Manager.
4. Run the project with F6/F5 or the Play button.

## Repository structure
~~~text
OpenCareer/
├── README-ENGINE-PORTABILITY.md
├── docs/ENGINE_PORTABILITY.md
├── scenes/main.tscn
├── scenes/match.tscn
├── scripts/gameplay/
│   ├── footballer_controller.gd
│   ├── football_ball.gd
│   ├── opponent_ai.gd
│   ├── goalkeeper_ai.gd
│   ├── team_tactics.gd
│   └── match_scene.gd
├── scripts/app/
│   ├── career_rules.gd
│   ├── career_service.gd
│   ├── club_catalog.gd
│   └── profile_store.gd
├── scripts/ui/main_menu.gd
├── tests/smoke_test.gd
├── tests/formation_test.gd
├── project.godot
├── CHANGELOG.md
├── ROADMAP.md
└── LICENSE
~~~

## Build policy
GitHub Actions validation is manual-only. No automatic push or pull-request builds are configured. Do not trigger a workflow unless explicitly requested.

## License
MIT. See [LICENSE](LICENSE).

OpenCareer is independent and is not affiliated with any football league, club, governing body, or commercial football game publisher.
