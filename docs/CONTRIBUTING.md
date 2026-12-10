# Contributing

## Workflow

1. Load the `electrozombie-basics` skill first (see [AGENTS.md](AGENTS.md)), then work
   Ponytail-style: smallest complete change, reuse before writing.
2. Consult the Graphify map (`graphify-out/GRAPH_REPORT.md`; refresh with
   `graphify update .`) before reading files wholesale.
3. Make the change; update the owning doc in `docs/` in the same logical step
   (schema → [DB_DESIGN.md](DB_DESIGN.md), theme → [STYLES.md](STYLES.md),
   architecture → [ARCHITECTURE.md](ARCHITECTURE.md); each fact has exactly one owner).
4. Verify (`flutter analyze`, `flutter test` once tests exist); for visual changes,
   get the user to confirm on screen before calling it done.
5. Commit the logical step with your global git identity
   (`git config user.name` / `user.email` — never set project-local overrides).
   Tag only completed roadmap milestones from [TODO.md](TODO.md) with semver tags
   (`git tag -a vX.Y.Z -m "release: …"`); never tag WIP/intermediate commits.

## Code conventions (as found in the codebase)

- Dart/Flutter with `flutter_lints` (`analysis_options.yaml`); run
  `flutter analyze` and `dart format` before committing.
- Layering by folder under `lib/`: `frames/` (screens + named routes) → `widgets/`
  → `methods/`/`providers/` → `models/` → `db/` (`DB` facade + per-entity consults)
  → `utils/`. See [ARCHITECTURE.md](ARCHITECTURE.md).
- Domain identifiers are Spanish (`viaje`, `compra`, `gasto`, `precio_M1`); UI text is
  Spanish. Keep both consistent with existing naming.
- Persisted fields go through model `toMap()` ↔ SQLite columns (see
  [DB_DESIGN.md](DB_DESIGN.md)); derived profitability stays unpersisted in `TripModel`.
- Reuse `lib/widgets/object_widgets/` components and theme colors from
  `Theme.of(context).colorScheme` instead of inline styling (see [STYLES.md](STYLES.md)).

## Legal — licensing

Owner decision (2026-12-10): **all rights reserved**. This project is proprietary
software by Eric Michel Villavicencio Reyes; no license is granted to copy,
modify, redistribute, or sublicense it without the owner's written permission.
No `LICENSE` file exists in the repository yet — creating one that matches this
model is tracked in [MISSING_ELEMENTS.md](MISSING_ELEMENTS.md) and [TODO.md](TODO.md).

Third-party dependencies (`pubspec.yaml`: Flutter SDK, `sqflite`,
`shared_preferences`, `provider`, `dropdown_search`, `crypto`, `url_launcher`,
`path`, plus dev-only `flutter_lints`/`sqflite_common_ffi`) remain under their own
open-source licenses. If Alforja is distributed, keep those licenses/notices
intact and comply with their attribution terms; this doc does not relicense them.
Update this section whenever licensing, dependencies, or distribution terms change.
