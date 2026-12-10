# Architecture

Flutter (Material 3) single-app, layered by folder under `lib/`. The generated
Graphify map (`graphify-out/GRAPH_REPORT.md`, AST-only so far) is the navigable
structure; this doc records intent the graph can't. Refresh the map with
`graphify update .` after code changes.

## Layers

| Layer | Location | Role |
|---|---|---|
| Entry / routing | `lib/main.dart` | Seeds countries + activation flag on startup, picks initial route (`/login` vs `/principal`), holds the app `ThemeData` (see [STYLES.md](STYLES.md)). |
| Frames (screens) | `lib/frames/` | `login.dart`, `principal.dart`, `calculator.dart`, and `trip_frames/` (`new_trip_control`, `current_trip_control`, `update_trip_singleton`, `trip_data`, `trip_list`). Named routes are registered in `main.dart`. |
| Widgets | `lib/widgets/` | Reusable UI: `object_widgets/` (buttons, dialogs, dropdown search, info sheet, profitability), `frame_widgets/`, `compra_widgets/`, `gastos_widgets/`. |
| Methods (UI-logic glue) | `lib/methods/` | `compras_methods.dart`, `gastos_methods.dart` (dialog CRUD flows), `bar_message_method.dart` (snackbar notifications). |
| Providers | `lib/providers/json_provider.dart` | `JsonProvider` (`ChangeNotifier`, `provider` pkg): loads the login word/hash lists from `assets/json/`. Only wired into the `/login` route. |
| Models | `lib/models/` | `TripModel`, `CompraModel`, `GastoModel` (+ `IDElementModel` base). `toMap()` keys = SQLite columns; see [DB_DESIGN.md](DB_DESIGN.md). |
| Data access | `lib/db/` | `DB` facade in `db_general.dart` opens the DB and delegates to per-entity consults: `trip_consults.dart`, `compras_consults.dart`, `gastos_consults.dart`, `countries_consults.dart`. `initialize_db.dart` is the startup helper used by `main.dart`. |
| Utils | `lib/utils/` | `calculo_rentabilidad.dart` (profitability math), `enum_types.dart`, `tuple.dart`, `text_form_data_model.dart`, `pdf_actions.dart`. |

## Startup flow

1. `main()` loads `assets/json/country_names.json`, calls `initializeCountries`
   (seeds `pais` only when empty — note `hasCountries()` returns `true` when the
   table is empty) and reads the activation flag (`activate` table).
2. First run (`SharedPreferences.isFirstTime`) forces activation off → `/login`.
3. Otherwise initial route is `/principal` if activated, else `/login`.
4. Login: a word from `guayaba_words.json` is shown; the entered key's SHA-256 is
   checked against `sha_words.json` hashes (`lib/frames/login.dart`); success sets
   the activation flag and enters the app. Treat this as a shareware gate, not a
   security boundary — see [AUDIT.md](AUDIT.md).

## Platform data access

`DB._openDB()` branches: Android uses `sqflite` (`tripControl.db`); other platforms
(Linux desktop target exists) use `sqflite_common_ffi` (`testdb.db`). The
`onCreate` schema DDL is duplicated in both branches and must be kept in sync — see
[DB_DESIGN.md](DB_DESIGN.md).

## State and persistence

Local-only. SQLite via `sqflite`/`sqflite_common_ffi`; `shared_preferences` only for
the `isFirstTime` flag. No backend, no sync, no public API. God nodes per the graph:
`TripModel`/`CompraModel`/`GastoModel` (bridges between widgets and data layer) and
`DB` (single entry point to persistence).
