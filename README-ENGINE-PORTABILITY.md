# OpenCareer — Engine Portability

This document is a permanent architectural requirement for the project: **OpenCareer must remain portable to another game engine.** Godot 4 is the current implementation engine, not a permanent lock-in.

## Long-term objective
Keep football rules, career progression, player data, contracts, competitions, match simulation, and save formats independent from Godot-specific APIs. This should make a future migration to Rust/Bevy, Unreal Engine, or a custom engine practical without rebuilding the entire game logic from scratch.

A migration is not automatic: scenes, rendering, UI, animation, physics, audio, input, and platform integrations will require engine-specific implementations.

## Required architecture

### 1. Engine-independent core
Owns plain data and deterministic rules:
- Player identity, position, attributes, and overall rating.
- Age, development curves, training, form, fitness, and injuries.
- Clubs, squads, contracts, wages, transfers, and competitions.
- Match rules, simulation state, fixtures, events, player performance, and results.
- Career progression and season/calendar logic.
- Save schema, migrations, and stable entity identifiers.

Core modules must not import or depend on Godot classes such as Node, Resource, SceneTree, signals, or scene paths. Prefer plain structures, explicit inputs/outputs, and deterministic functions.

### 2. Application/use-case layer
Coordinates operations through stable interfaces:
- Create, load, and save a career.
- Train an attribute and advance a season.
- Negotiate a contract or process a transfer.
- Start a match and apply its result.
- Validate career actions and progression.

This layer should call interfaces for persistence, clock, networking, and external services rather than directly calling engine APIs.

### 3. Engine adapter
Godot-specific code is an adapter:
- Scenes, UI, input, camera, rendering, animation, audio, and physics.
- Real-time match controllers, collision bodies, ball rigid-body behavior, goalkeeper/opponent scene logic, and current tactical formation presentation.
- Godot node lifecycle and signal wiring.
- Platform-specific packaging and engine networking transport.

A future engine should implement equivalent adapters without changing core football rules.

## Data portability rules
1. Use versioned, documented JSON or another documented engine-neutral format for career saves.
2. Never serialize node references, scene paths, engine object IDs, or transient UI state into career saves.
3. Use stable string/UUID identifiers for players, clubs, competitions, fixtures, and matches.
4. Keep units explicit (seconds, metres, kilograms, currency units) and avoid frame-dependent simulation rules.
5. Define network messages independently from Godot MultiplayerAPI so a future transport can implement the same protocol.
6. Keep assets in documented, replaceable formats and maintain source files where possible.

## Testing requirements
- Unit-test core calculations without launching the game engine.
- Test save/load and schema migration independently from the UI.
- Use deterministic seeds for simulation tests.
- Add regression tests for contracts, player growth, season transitions, and match outcomes.
- Treat engine migration as a staged adapter replacement, not a rewrite of the game design.

## Migration path
1. Stabilize the domain model and its public interfaces.
2. Move remaining career calculations out of UI scripts.
3. Add unit and regression tests for the engine-independent rules.
4. Define engine-neutral interfaces for persistence, clock, input commands, and networking.
5. Build a second engine adapter (for example Rust/Bevy) while retaining Godot as a reference implementation.
6. Compare simulation results and save compatibility between both adapters.
7. Only consider removing Godot after the alternative adapter reaches feature parity.

## Current implementation status
The current prototype is Godot-based. The career rules and services are separated into GDScript modules and use plain dictionaries, while the real-time match, physics, player controllers, and tactical formation presentation currently live in Godot gameplay adapters. This is an initial separation, not yet a fully engine-independent Rust/domain library. Before a future engine port, formation layouts, match commands, player stamina rules, possession transitions, and restart decisions should be extracted into engine-neutral data and deterministic rules modules.

## Non-negotiable project rule
**Do not introduce a Godot-only dependency into career, player, contract, match, or progression rules.** If an engine-specific feature is required, implement it in an adapter and expose a small stable interface to the core.
