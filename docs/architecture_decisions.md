# Architecture Decisions

## Freezed adoption

The stack includes `freezed` and `json_serializable`, but the first contracts are written manually because code generation could not be executed in the current environment. The models are immutable and serializable by hand so the slice remains understandable and can be migrated to generated models once Flutter/Dart tooling is available.

## Event-first communication

Systems communicate through event contracts. Minigames emit events and evidence but do not interpret skills, mutate world state directly, or calculate recommendations.

## Content before code

Regions, NPCs, quests, minigames, interpretation rules, and compass signals live under `assets/content`. The current loader is intentionally simple, but repositories isolate the rest of the game from storage details.
