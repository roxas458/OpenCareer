# OpenCareer Roadmap

OpenCareer is in early pre-alpha. Roadmap items are plans, not claims that features already exist.

## 0.1.0 — Foundation & Career Prototype
- [x] Create Godot 4 project configuration.
- [x] Add first main-menu interface.
- [x] Add player career creation form.
- [x] Save a basic local player profile as versioned JSON.
- [x] Document future engine-portability strategy.
- [ ] Run and validate project in the Godot editor.
- [ ] Add automated validation and regression checks.

## 0.2.0 — Player Data & Career Loop
- [ ] Formal player model and attribute system.
- [ ] Player development and progression.
- [ ] Career hub with season and player overview.
- [ ] Clubs, squads, and basic competition data.
- [ ] Load, update, and safely migrate career saves.
- [ ] First playable training activities.

## 0.3.0 — Football Gameplay Prototype
- [ ] Third-person footballer controller.
- [ ] Ball movement and collision model.
- [ ] Passing, shooting, and first-touch mechanics.
- [ ] Basic goalkeeper and opponent behavior.
- [ ] Small-sided playable match prototype.
- [ ] Match clock, score, fouls, and basic rules.

## 0.4.0 — Match AI & Career Integration
- [ ] Teammate and opponent positioning.
- [ ] Team tactics and role instructions.
- [ ] Match events and performance evaluation.
- [ ] Connect match results to career progression.
- [ ] Improve animation, camera, and audio feedback.

## 0.5.0 — Cooperative Architecture
- [ ] Define the 2–4 player cooperative career experience.
- [ ] Choose authoritative session and persistence model.
- [ ] Define versioned network messages and stable entity IDs.
- [ ] Implement lobby, invitations, and session lifecycle.
- [ ] Synchronize player inputs and authoritative match state.
- [ ] Handle disconnect, reconnect, and late join safely.
- [ ] Test latency, packet loss, and host migration requirements.

## 0.6.0 — Cooperative Career Prototype
- [ ] Play a shared career session with 2 players.
- [ ] Expand to 4 players.
- [ ] Shared fixtures and match progression.
- [ ] Independent player profiles and progression.
- [ ] Validate save consistency and reconnect behavior.

## 0.7.0+ — Content, Polish & Release Preparation
- [ ] Expand leagues, clubs, and competitions using original or properly licensed data.
- [ ] Improve presentation, stadiums, animation, and sound.
- [ ] Accessibility, localization, and controller support.
- [ ] Performance and stability testing.
- [ ] Windows release pipeline and packaging.
- [ ] Public beta.

## Long-term direction
- Keep career and match rules independent of Godot.
- Evaluate a second engine adapter only after the domain layer is stable and tested.
- Preserve save and network protocol compatibility where practical.
