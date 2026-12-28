# OpenCareer Roadmap

OpenCareer is in early pre-alpha. Roadmap items are plans, not claims that features already exist.

## 0.1.0 — Player Career System
- [x] Player attributes and position-based starting profiles.
- [x] Overall rating calculated from position-specific weights.
- [x] Training points and attribute progression.
- [x] Player age and season progression.
- [x] Fictional starting club selection.
- [x] Basic two-year player contracts and expiry state.
- [x] Local JSON save and career loading.
- [x] Version 1 to version 2 profile migration.
- [ ] Run and validate project in the Godot editor.
- [ ] Add automated validation and regression checks.

## 0.2.0 — Career Depth & Club Systems
- [ ] Club squad data and player roles.
- [ ] Contract negotiation, renewal, and transfer offers.
- [ ] Training plans and attribute growth curves by age.
- [ ] Player form, morale, fitness, and injuries.
- [ ] Calendar, fixtures, and season objectives.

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
