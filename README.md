# OpenCareer

**Open-source football career simulator built with Godot.**

OpenCareer is an independent football project focused on the journey of an individual footballer: developing a player, earning a place in a team, progressing through a career, and eventually playing together with friends in a cooperative career.

> Early pre-alpha. Roadmap features are plans unless explicitly marked implemented.

## Current development
**Milestone:** 0.3.0 — Global Career & Matchday Overhaul  
**Engine:** Godot 4.x · **Language:** GDScript · **Initial target:** Windows x64

The interface now uses a full-width career dashboard, player overview, condition metrics, two-column attribute cards, contract summary, season progress, and a match centre with recent form.

Weekly career progression now generates a deterministic fictional league fixture, scoreline, player appearance, match rating, goals, assists, and a compact match history. This is an off-pitch career simulation; controllable real-time football matches are not implemented yet.

The career prototype includes:
- Player creation and position-based attributes.
- Fictional clubs with squad members, positions, ratings, and roles.
- Six training plans and age-dependent development.
- Fitness, morale, form, and basic injury recovery state.
- A 38-week career calendar and season rollover.
- Contract renewal with editable terms, calculated transfer wages and squad-role offers, confirmation before transfers, and transfer history.
- Versioned local JSON saves with schema validation, interrupted-write backup recovery, and migration from earlier profile schemas.

Career-system regression tests cover position-weight totals, age-dependent growth, interrupted-save recovery, invalid profile data, contract renewal, transfer offers, and season rollover. Match gameplay and online multiplayer are not implemented yet.

## Engine portability
Godot is the current engine, not a permanent architectural dependency. See [README-ENGINE-PORTABILITY.md](README-ENGINE-PORTABILITY.md) before adding major gameplay systems. Career rules and persistent data must remain independent from Godot scene APIs.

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
├── scripts/app/
│   ├── career_rules.gd
│   ├── career_service.gd
│   ├── club_catalog.gd
│   └── profile_store.gd
├── scripts/ui/main_menu.gd
├── tests/smoke_test.gd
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
