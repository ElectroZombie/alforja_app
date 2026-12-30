# Missing elements

By priority. Roadmap owner is [TODO.md](TODO.md); this doc owns the gaps/blockers.
Reviewed together at the end of every work session.

Accomplished in the 2026-12-23 milestone (see [TODO.md](TODO.md)):
- `LICENSE` file (all rights reserved)
- Root `README.md` → pointer to `docs/`
- Automated tests: `test/calculo_rentabilidad_test.dart` (2 tests, `flutter analyze` clean)
- Graphify map refreshed after doc/code changes

Accomplished 2026-12-29:
- Fixed hardcoded `r.nextInt(147)` in `JsonProvider.loadJsons` → now uses `listG.length` with an empty-list guard (removes the `RangeError` crash risk).
- Added `test/trip_model_test.dart` covering `TripModel.addCompra` / `addGasto` / `deleteCompra` / `deleteGasto` / `setCoin1Price` / `setCoin2Price` plus force-unwrap edge cases (10 tests total, `flutter analyze` clean).
- Added CI: `.github/workflows/ci.yml` runs `flutter analyze` + `flutter test` on push/PR (Flutter pinned to 3.47.9).
- DB schema hardened (v2): deduplicated DDL (Android/FFI share one source), FK constraints + `ON DELETE CASCADE` on `compra`/`gasto`, `PRAGMA foreign_keys=ON`, indexes on `id_viaje`, `AUTOINCREMENT` ids, `onUpgrade` v1→2 with orphan cleanup + `foreign_key_check`. See [DB_DESIGN.md](DB_DESIGN.md).
- Moved `sqflite_common_ffi` from `dev_dependencies` to `dependencies` in `pubspec.yaml` (it is imported by shipped code).
- Fixed `CountriesConsults.hasCountries` inverted logic: now returns `true` when the `pais` table has rows; `initialize_db.dart` guard negated accordingly.

## High

- **Graphify semantic pass** — current map is AST-only (588 nodes / 760 edges, 2026-12-23); docs and images were not semantically extracted. Run a full `/graphify .` pass when depth is wanted.
- **Automated tests coverage** — `calculoRentabilidad` and `TripModel` (`addCompra`/`addGasto`/`deleteCompra`/`deleteGasto`/`setCoin1Price`/`setCoin2Price`) are tested, including force-unwrap edge cases; CI runs analyze+test. Next: DB consults via `sqflite_common_ffi`.

## Medium

- **Accessibility** — no contrast/screen-reader pass; several theme color pairs are low-alpha (see [STYLES.md](STYLES.md)).
## Low

- **Visual confirmation pending** — [GUIDELINES.md](GUIDELINES.md) flows and [STYLES.md](STYLES.md) palette were derived from code, not from running the app. Confirm labels/layout/contrast on a device before treating them as verified.
- **Backup/export** — no user-facing export of the local database (PDF action code exists in `lib/utils/pdf_actions.dart` but is unverified).
- **API/SaaS docs** — intentionally absent (no public API, no SaaS); create `API.md`/`SAAS.md` only if that changes.
