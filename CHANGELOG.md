# Changelog

All notable OpenCareer changes are documented here.

## [0.1.0] — Player Career System

### Added
- Position-based player attributes and overall rating calculation.
- Fictional starting club selection.
- Basic two-year contracts with weekly wage and expiry status.
- Career hub showing player information, attributes, season, and contract.
- Training points and attribute training.
- Season progression with age advancement and training-point refresh.
- Local career save and load flows with versioned JSON.
- Version 1 to version 2 save migration.
- Automated career-system smoke-test script and GitHub Actions validation workflow.
- Scrollable career interface for smaller window heights.

### Notes
- This is a career-management prototype, not yet a playable football match.
- Training and season advancement are prototype progression actions; match appearances, goals, and assists are not yet simulated.
- Online multiplayer is not implemented.
- The Godot validation workflow must pass before this milestone can be considered runtime-verified.
