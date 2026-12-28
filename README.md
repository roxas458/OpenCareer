# OpenCareer

**Open-source football career simulator built with Godot.**

OpenCareer is an independent football game project focused on the journey of an individual footballer: developing a player, earning a place in a team, progressing through a career, and eventually playing together with friends in a cooperative career.

> Early pre-alpha: roadmap features are planned unless explicitly marked implemented.

## Project goals
- A player-first career, from emerging prospect to established professional.
- Responsive football gameplay and meaningful decisions.
- Cooperative career for 2–4 players as a first-class game mode.
- Modular architecture that keeps football rules and career data independent from the rendering engine.
- Open development and clear documentation.

## Current development
**Milestone:** 0.1.0 — Player Career System  
**Engine:** Godot 4.x · **Language:** GDScript · **Initial target:** Windows x64

The current prototype includes player creation, position-based attributes, fictional starting clubs, a basic two-year contract, local JSON saves, career loading, training points, and season progression. Match gameplay and online multiplayer are not implemented yet.

## Getting started
1. Install a compatible Godot 4.x stable release.
2. Clone this repository.
3. Open the repository folder in Godot Project Manager.
4. Run the project with F6/F5 or the Play button.

## Repository structure
~~~text
OpenCareer/
├── docs/ENGINE_PORTABILITY.md
├── scenes/main.tscn
├── scripts/app/
│   ├── career_rules.gd
│   ├── career_service.gd
│   ├── club_catalog.gd
│   └── profile_store.gd
├── scripts/ui/main_menu.gd
├── project.godot
├── CHANGELOG.md
├── LICENSE
└── ROADMAP.md
~~~

## Design principles
- **Engine-independent domain:** career rules and player data should not depend directly on Godot nodes.
- **Authoritative multiplayer:** future cooperative sessions need a clear authority model and validated state changes.
- **Versioned data:** persistent career data uses explicit schemas and migration paths.
- **Incremental development:** each milestone should leave the project testable.

See [ROADMAP.md](ROADMAP.md) and [docs/ENGINE_PORTABILITY.md](docs/ENGINE_PORTABILITY.md).

## Contributing
Issues and pull requests are welcome. Keep changes focused, document gameplay or data-format changes, and avoid committing generated Godot cache or export files.

## License
OpenCareer is distributed under the MIT License. See [LICENSE](LICENSE).

OpenCareer is an independent project and is not affiliated with any football league, club, governing body, or commercial football game publisher.
