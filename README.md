# OpenCareer

**Open-source football career simulator.**

OpenCareer is an independent football project about developing an individual footballer, earning a place in a team, progressing through a career, and eventually playing together with friends in a cooperative career.

> Early pre-alpha. Roadmap items are plans unless explicitly marked implemented.

## Project goals
- Player-first football career and meaningful progression.
- Cooperative career for 2–4 players as a first-class long-term goal.
- Modular architecture and portable career data.
- Open development and clear documentation.

## Current development
**Milestone:** 0.1.0 — Player Career System  
**Current engine:** Godot 4.x · **Language:** GDScript · **Initial target:** Windows x64

The prototype includes player creation, position-based attributes, fictional starting clubs, basic contracts, local JSON saves, career loading, training points, and season progression. Match gameplay and online multiplayer are not implemented yet.

## Engine portability — important
Godot is the current engine, not a permanent architectural dependency. Keeping the game portable to another engine (including a possible Rust/Bevy implementation) is a long-term project requirement.

Read **[README-ENGINE-PORTABILITY.md](README-ENGINE-PORTABILITY.md)** before adding major gameplay systems. It documents the engine-independent core, adapter boundaries, save/network portability rules, and migration path. New career and football rules must not become dependent on Godot nodes or scene APIs.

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
├── LICENSE
└── ROADMAP.md
~~~

## Design principles
- **Engine-independent domain:** football rules and career data stay outside engine-specific UI code.
- **Authoritative multiplayer:** future cooperative sessions need validated shared state.
- **Versioned data:** persistent career data uses explicit schemas and migration paths.
- **Incremental development:** each milestone should remain testable.

See [ROADMAP.md](ROADMAP.md) and [README-ENGINE-PORTABILITY.md](README-ENGINE-PORTABILITY.md).

## Contributing
Issues and pull requests are welcome. Keep changes focused, document gameplay or data-format changes, and avoid committing generated Godot cache or export files.

## License
OpenCareer is distributed under the MIT License. See [LICENSE](LICENSE).

OpenCareer is independent and is not affiliated with any football league, club, governing body, or commercial football game publisher.
