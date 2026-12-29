# Roadmap / TODO

Ordered by priority. Detail and blockers live in
[MISSING_ELEMENTS.md](MISSING_ELEMENTS.md) — each item there is cross-linked from here.
Tag completed milestones with semantic-version git tags; do not tag the docs-init commit.

## Accomplished

- [x] Core trip control: trips, purchases, expenses, activation login, calculator and profitability (app v1.5.18 per `pubspec.yaml`)
- [x] Android (`android/`) and Linux (`linux/`) targets, local SQLite persistence
- [x] 2026-12-10 — ElectroZombie init: canonical `docs/` set, Graphify map, git-ignored generated graph
- [x] 2026-12-23 — Milestone: `LICENSE` file (all rights reserved), root `README.md` → `docs/` pointer, automated tests for `calculoRentabilidad` + `TripModel` profitability (`test/calculo_rentabilidad_test.dart`, 2 tests pass, `flutter analyze` clean), Graphify map refreshed (588 nodes · 760 edges · 35 communities)
- [x] 2026-12-29 — Fixed hardcoded `r.nextInt(147)` in `JsonProvider.loadJsons` (uses `listG.length` + empty guard); resolves the `RangeError` crash risk flagged in [AUDIT.md](AUDIT.md)
- [x] 2026-12-29 — Added `test/trip_model_test.dart` (addCompra/addGasto/deleteGasto); suite now 5 tests, `flutter analyze` clean
- [x] 2026-12-29 — Added CI (`.github/workflows/ci.yml`): `flutter analyze` + `flutter test` on push/PR, Flutter pinned to 3.47.9
- [x] 2026-12-29 — DB schema hardened to v2 (Opción 3 completa): deduplicated DDL, FK + `ON DELETE CASCADE`, `PRAGMA foreign_keys=ON`, indexes, `AUTOINCREMENT` ids, `onUpgrade` v1→2 with orphan cleanup + `foreign_key_check`. Widgets now use the id returned by `insertNew*`.

## Unaccomplished

- [ ] Run a Graphify semantic pass (docs/images) and keep the map refreshed per commit (currently AST-only)
- [ ] Visually confirm user-guide flows and theme contrast against the running app
- [ ] DB schema hardening: FK constraints/indexes, `onUpgrade` migration path, dedup DDL for Android vs FFI (data-migration risk — decide before implementing)
- [ ] Address remaining high/medium findings in [AUDIT.md](AUDIT.md) (dependency classification of `sqflite_common_ffi`)
- [ ] Decide on backup/export of local data (currently device-local only)
