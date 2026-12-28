# Changelog

## [0.2.0] — Career Depth & Club Systems

### Added
- Fictional club squads with player positions, ratings, and squad roles.
- Career management screen with training, condition, squad, contracts, and transfer options.
- Six training plans and age-dependent development.
- Fitness, morale, form, and basic injury risk/recovery state.
- Weekly career calendar with 38-week season rollover.
- Contract renewal validation and wage expectations.
- Transfer acceptance, new contract terms, estimated squad role, and transfer history.
- Save schema version 3 with migration from earlier profile versions.
- Expanded regression tests for progression, invalid actions, save migration, and season rollover.
- Safer save replacement using a temporary file and rollback backup.
- Training buttons display the actual age-adjusted attribute gain.
- Contract renewal now accepts editable years and wage; transfer actions require explicit confirmation.
- GitHub Actions changed to manual dispatch only; push and pull-request triggers removed.

### Notes
- Clubs and squad members are fictional prototype data.
- Weekly progression is a career-management simulation, not a match simulation.
- Injuries are currently a basic training-fatigue prototype; match-based injury events are not implemented.
- No automatic builds are configured.
