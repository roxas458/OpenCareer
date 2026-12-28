# Engine Portability Strategy

OpenCareer currently uses Godot 4 for its application shell, interface, scene management, and prototype presentation. Godot is the first implementation platform, not a permanent architectural dependency.

## Objective
Keep football simulation and career rules portable so a future move to another engine — for example Bevy (Rust), Unreal Engine, or a custom renderer — does not require rewriting the entire game.

A future port is a substantial engineering project, not an automatic conversion. Assets, scenes, shaders, input, animation, physics integration, and platform code will need engine-specific implementations.

## Architectural boundaries

### 1. Domain layer — engine-independent
Owns rules and data:
- Player identity and attributes.
- Position-specific overall-rating calculation.
- Training progression and season/contract rules.
- Career progression, contracts, transfers, and season state.
- Match rules, score, clock, and event definitions.
- Team and competition data.
- Save schema and migration rules.

Prefer plain data structures and explicit interfaces. Core rules must not depend on Godot Node, Resource, SceneTree, signals, or other engine APIs.

### 2. Application layer
Coordinates use cases:
- Create or load a career.
- Train a player attribute.
- Advance a career season.
- Apply match results.
- Validate a transfer or contract decision.
- Serialize and migrate career data.

The application layer should depend on domain interfaces, not visual scenes.

### 3. Engine adapter layer — Godot-specific
Contains GDScript nodes and scenes, UI and input, rendering, animation, audio, physics, networking transport, and platform lifecycle integration.

This layer translates engine events into application commands and presents application state.

## Current implementation boundaries
- `career_rules.gd` contains position-based starting attributes, rating weights, and attribute training calculations as plain data operations.
- `career_service.gd` coordinates training, season advancement, and persistence.
- `club_catalog.gd` holds a small fictional club dataset.
- `profile_store.gd` owns versioned JSON persistence and migration.
- `main_menu.gd` is the Godot-specific UI adapter.

These boundaries are an initial foundation, not yet a complete clean architecture. Keep expanding them as gameplay systems are added.

## Data and interface rules
- Use versioned save data with an explicit schema_version.
- Keep persistent career data separate from scene state.
- Avoid storing references to scene nodes in save files.
- Define stable identifiers for players, clubs, competitions, and matches.
- Keep simulation time and match state explicit rather than relying on frame timing.
- Test domain rules independently of the scene tree.

## Future migration path
1. Stabilize domain data models and rules.
2. Add automated tests around career and match logic.
3. Define interfaces for persistence, clock, networking, and presentation.
4. Implement a second engine adapter while preserving domain contracts.
5. Port UI, rendering, animation, physics, and platform integrations.
6. Validate save compatibility and multiplayer protocol compatibility.
7. Only then consider retiring the Godot adapter.

## Current status
The career rules and progression services are now separated from the main menu, and profile saves use a versioned JSON schema. The project remains an early prototype; additional decoupling and tests are required before a real engine migration could be considered.
