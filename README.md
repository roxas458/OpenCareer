# OpenCareer

**Open-source football career simulator built with Godot 4.4.1.**

OpenCareer is an independent football project focused on the journey of an individual footballer: developing a player, earning a place in a team, progressing through a career, and eventually playing together with friends in a cooperative career.

> Early pre-alpha. Version 0.8.0 rebuilds the game shell for fullscreen play, removes nested scrolling from the core pages, and adds a runtime-verified 11v11 match with a full-pitch live-TV camera. Match simulation depth, animations, and career systems remain in active development.

## Current development

**Milestone:** 0.8.0 — Fullscreen UI & Matchday Overhaul  
**Engine:** Godot 4.4.1 · **Language:** GDScript · **Initial target:** Windows x64  
**Build policy:** GitHub Actions is manual-only.

The application now opens fullscreen by default, with a fixed left navigation rail and separate page workspaces. The overview, club directory, saved-career archive, creator, and settings are designed around fixed layouts instead of stacked scroll pages. The player creator has separate Identity, Physical, Attributes, and Starting Club tabs, plus a random English-name generator. The interface defaults to Russian; English can be selected in Settings. Club names and generated squad/staff names are displayed in English.

### Russian Premier League clubs

The club catalog contains the 16 clubs listed for the 2026/27 Russian Premier League season:

1. Akron Tolyatti — Tolyatti
2. Akhmat Grozny — Grozny
3. Baltika — Kaliningrad
4. Dynamo Makhachkala — Makhachkala
5. Dynamo Moscow — Moscow
6. Zenit — Saint Petersburg
7. Krasnodar — Krasnodar
8. Krylia Sovetov — Samara
9. Lokomotiv Moscow — Moscow
10. Orenburg — Orenburg
11. CSKA Moscow — Moscow
12. Rodina Moscow — Moscow
13. Rostov — Rostov-on-Don
14. Rubin Kazan — Kazan
15. Spartak Moscow — Moscow
16. Fakel Voronezh — Voronezh

The participant list follows the Russian Football Union's 2026/27 competition document: [РФС — регламент и участники сезона](https://www.rfs.ru/subject/1/documents/preview?documentId=2226).

**Data and licensing note:** club names are used to identify the real participating teams. The project does not bundle official club crests or player likenesses. The colored initials shown in the UI are original placeholders, not official badges. Squad members are generated placeholder players; their names, ratings, wages, and reputation values are not real-world roster or performance data. Real squad data and properly licensed imagery will be a separate content stage.

The five fictional clubs from 0.4.0 remain in the legacy catalog only so existing career saves can still load. New careers and transfer destinations use the RPL club catalog.

### Career system

- Four-tab player creator with identity, age, height, weight, preferred foot, shirt number, position, club and editable attributes.
- Position-weighted overall ratings and a 430-point creation budget.
- Player overall rating and training-point progression.
- Six training plans and age-dependent development.
- Fitness, morale, form, injury recovery, and a 38-week season calendar.
- Contract renewal, wage negotiation, transfers, and transfer history.
- Deterministic weekly fixtures and match-stat progression.
- Versioned local JSON saves (schema v5; v4 saves migrate automatically), validation, interrupted-write backup recovery, and backward-compatible migration.

### Match prototype

The playable 3D match uses an enlarged 76 × 112 metre pitch and explicit runtime-checked 11v11 line-ups: ten outfield players plus one goalkeeper on each side. Both keepers are instantiated before team links are built, and group membership is verified at runtime. A new scene-level test instantiates matches for outfield-player and goalkeeper careers and checks all three formations. AI teammates make support runs, hold width, stay goal-side while defending, mark different opponents, press the ball carrier, collect loose balls, and choose between forward passes, dribbling, and shots. Goalkeepers anticipate the ball's path and clear dangerous shots. The primary camera is a wide sideline live-TV view that frames the complete pitch on common aspect ratios and gently follows play. Telephoto, full-pitch Tactical, and Player Camera remain available with Tab. Match length is now four minutes.

The new procedural player model is assembled from a jersey, shorts, neck, head, arms, legs, socks, and boots. Team shirt colours follow the selected club palette. These models are still original procedural placeholders: they do not yet use professional skeletal rigs, motion-capture animation, or official player likenesses.

### Graphics and display settings

- 3D render scale: 50%, 67%, 75%, 85%, or 100%.
- FXAA or disabled anti-aliasing.
- Shadow quality.
- Pitch/stadium detail level.
- Player model detail.
- Procedural animation quality.
- Windowed or fullscreen mode.
- Window resolution: 1280×720, 1600×900, or 1920×1080.
- Vertical sync.
- FPS cap: 30, 60, 90, 120, 144, 240, or unlimited.
- Optional FPS counter in matches.

Settings are stored locally in the per-user settings file. The project currently uses Godot's GL Compatibility renderer; MSAA is not exposed as an option because it is not supported by that renderer.

## Match controls

- WASD — move.
- Shift — sprint.
- Hold/release Space — charge and shoot.
- E — pass to a teammate.
- V — through ball.
- C — cross.
- F — tackle.
- Q — first touch / directional control.
- 1, 2, 3 — select 4-4-2, 4-3-3, or 4-2-3-1.
- R — restart after full time.

Open a career dashboard and choose **СЫГРАТЬ МАТЧ / PLAY MATCH** to enter the 3D prototype.

## Getting started

1. Install Godot 4.4.1 stable or a compatible 4.4 release.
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
│   ├── player_model_factory.gd
│   ├── football_ball.gd
│   ├── opponent_ai.gd
│   ├── goalkeeper_ai.gd
│   ├── team_tactics.gd
│   └── match_scene.gd
├── scripts/app/
│   ├── career_rules.gd
│   ├── career_service.gd
│   ├── club_catalog.gd
│   ├── game_settings.gd
│   ├── game_localization.gd
│   └── profile_store.gd
├── scripts/ui/main_menu.gd
├── tests/smoke_test.gd
├── tests/formation_test.gd
├── project.godot
├── CHANGELOG.md
├── ROADMAP.md
└── LICENSE
~~~

## Validation status

The career regression suite, formation data checks, live match scene 11v11 runtime checks, and Godot headless script checks are defined in the manual Windows export workflow. The updated project still needs a windowed Windows playtest to assess camera framing, visual clarity, and how the match feels at runtime.

## Build policy

GitHub Actions validation and Windows packaging are manual-only. No automatic push or pull-request builds are configured. Do not trigger a workflow unless explicitly requested.

## License

MIT. See [LICENSE](LICENSE).

OpenCareer is independent and is not affiliated with any football league, club, governing body, or commercial football game publisher.
