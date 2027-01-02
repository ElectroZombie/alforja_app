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
- [x] 2026-12-29 — Roadmap elements #2-#4: `TripModel` edge-case tests (setCoin1Price/setCoin2Price/deleteCompra, force-unwrap guard), `sqflite_common_ffi` moved to `dependencies`, `CountriesConsults.hasCountries` inverted logic fixed. Suite now 10 tests, `flutter analyze` clean.

## Unaccomplished

- [ ] Run a Graphify semantic pass (docs/images) and keep the map refreshed per commit (currently AST-only)
- [ ] Visually confirm user-guide flows and theme contrast against the running app
- [ ] Address remaining findings in [AUDIT.md](AUDIT.md): TripModel `deleteCompra`-to-zero-kilos division edge, `activate` table lacks PK/uniqueness, `hasCountries` naming consistency
- [ ] Decide on backup/export of local data (currently device-local only)

## Mejoras propuestas (ver PROPUESTAS_MEJORA.md)

### Críticas (ejecutar primero)

- [ ] #1 Force-unwrap en `TripModel` (`coin1Price!`, `kilosTotales!`, …) puede lanzar `Error` en runtime
- [ ] #2 División por cero en `_actualizarRentabilidad` cuando `gastoTotal == 0` → `Infinity`/`NaN`
- [ ] #3 `double.parse`/`int.parse` sin `try/catch` en widgets de compra/viaje → `FormatException`
- [ ] #4 Tabla `activate` sin `PRIMARY KEY` ni unicidad → `getAct()` lee fila no determinista
- [ ] #5 `_updateTrip(trip)` llamado dentro de `build()` en `trip_data.dart` → `setState` durante build

### Migración a BLOC

- [ ] Migrar estado reactivo (`provider`/`JsonProvider`) a `flutter_bloc`+`bloc` (`lib/bloc/login_bloc.dart`, `main.dart`, `login.dart`)

### Medias / bajas

- [ ] #6 Lógica duplicada de `endTrip` en `current_trip_control.dart` y `update_trip_singleton.dart`
- [ ] #7 Verificar CI workflow en GitHub Actions
- [ ] #8 Estados de carga en `FutureBuilder` de `trip_list.dart`
- [ ] #9 Alinear versión `pubspec.yaml` (1.5.18) con tags git (v1.5.22)
- [ ] #10 `id_pais` basado en índice de bucle en `insertCountries`
- [ ] #11 Internacionalización (i18n/l10n)
- [ ] #12 Export PDF comentado / sin verificar
