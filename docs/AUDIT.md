# Audit log

Findings per development phase, customized for this stack (Flutter/Dart, SQLite via
sqflite, local-only data). Newest first. Severity: **H**igh / **M**edium / **L**ow.

## 2026-12-10 — Docs/graph init (initial pass, code-only audit, no runtime tests)

| Sev | Area | Finding |
|---|---|---|
| H | Security (activation) | Activation is a purely client-side gate: SHA-256 of the entered key is compared against hashes shipped in the APK (`assets/json/sha_words.json`, `lib/frames/login.dart:checkWord`), and the shown word comes from `guayaba_words.json`. Anyone with the APK can read both lists. Treat as shareware friction, **not** access control; never reuse it for real secrets. |
| M | Data integrity | No FK constraints, cascades, or indexes; `compra`/`gasto` link to `viaje` only by convention. Deleting a trip can orphan children unless consults clean up manually. See [DB_DESIGN.md](DB_DESIGN.md). **Resolved 2026-12-29:** FK constraints with `ON DELETE CASCADE` + `PRAGMA foreign_keys=ON`; `onUpgrade` v1→2 cleans orphans and runs `foreign_key_check`. |
| M | Schema drift | `onCreate` DDL is duplicated verbatim for Android (`tripControl.db`) and FFI (`testdb.db`) in `lib/db/db_general.dart`; edits must change both. DB `version: 1` with no `onUpgrade` — any future schema change needs a migration path. **Resolved 2026-12-29:** single DDL source (`_createStatements`) shared by both platforms; `version: 2`; `onUpgrade` v1→2 migrates existing DBs in place. |
| M | Correctness | `JsonProvider.loadJsons` picks `listG[r.nextInt(147)]` — hardcoded bound; crashes with `RangeError` if `guayaba_words.json` has ≤147 entries. **Resolved 2026-12-29:** now `listG[r.nextInt(listG.length)]` with an empty-list guard (`lib/providers/json_provider.dart`). |
| M | Correctness | `TripModel` profitability setters/`addCompra`/`deleteCompra` force-unwrap nullable fields (`coin1Price!`, `kilosTotales!`, …); a null (e.g. zero kilos after deleting the last purchase) can throw at runtime. **Partially addressed 2026-12-29:** `addCompra`/`addGasto`/`deleteCompra`/`deleteGasto`/`setCoin1Price`/`setCoin2Price` now have tests (`test/trip_model_test.dart`, 10 tests total), including a `setCoin1Price`-with-null-coin1Price case that documents the force-unwrap throw. The `deleteCompra`-to-zero-kilos division edge remains documented but unfixed. |
| L | Dependencies | `sqflite_common_ffi` is a `dev_dependency` but imported by shipped code (`main.dart`, `db_general.dart`, with `depend_on_referenced_packages` ignores). Works because imports are platform-gated, but the classification is fragile for release builds. **Resolved 2026-12-29:** moved to `dependencies` in `pubspec.yaml`. |
| L | Naming | `CountriesConsults.hasCountries` returns `true` when the table is *empty* (i.e. "needs seeding"); call sites rely on the inverted meaning. Rename or negate before refactoring. **Resolved 2026-12-29:** now returns `true` when rows exist; `initialize_db.dart` guard negated. |
| L | Data | `activate` table has no PK/uniqueness; `getAct` reads the first row, so duplicate rows would silently desync the flag. |
| L | Docs | Root `README.md` version (1.5.15) and build specs are stale vs `pubspec.yaml` (1.5.18). Canonical docs now live in `docs/` (see [README.md](README.md)). |
| L | Process | No tests, no CI, no LICENSE file (licensing model: all rights reserved — see [CONTRIBUTING.md](CONTRIBUTING.md#legal--licensing)). |

Clean: no network calls or remote endpoints found in `lib/` (local-only app);
all SQL goes through sqflite query/insert APIs with bound parameters in the
consults layer — no string-interpolated SQL spotted in the audited files.
`flutter analyze`/runtime behavior **not** executed during this init.
