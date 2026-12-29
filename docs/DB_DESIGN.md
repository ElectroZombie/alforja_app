# Database design

Source of truth: `DB._openDB` in `lib/db/db_general.dart` — a single DDL
(`_createStatements`) shared by Android (`tripControl.db`) and non-Android/FFI
(`testdb.db`), `version: 2`. Model `toMap()` keys in `lib/models/` mirror these
columns. Update this doc whenever the schema changes.

## Tables

### `viaje` → `TripModel` (`lib/models/trip_model.dart`)
| Column | Type | Notes |
|---|---|---|
| `id_viaje` | INTEGER PK | Auto-assigned by SQLite rowid (`insertNewTrip` returns it) |
| `nombre_viaje` | TEXT | Trip name |
| `activo` | INTEGER | 1 = active trip |
| `precio_M1` | DOUBLE | Coin-1 price (`coin1Price`) |
| `precio_M2` | DOUBLE | Coin-2 price (`coin2Price`) |
| `nombre_pais` | TEXT | Country name (lookup text, not a FK) |
| `fecha_inicio_viaje` | TEXT | Start date |
| `fecha_final_viaje` | TEXT | End date, null while open |

Derived-only fields on `TripModel` (calculator totals: `gastoTotal`, `otrosGastos`,
`gananciaComprasReal`, `rentabilidad`, per-kilo variants, …) are **not persisted**;
they are recomputed in memory (`addCompra`/`addGasto`/`_actualizarRentabilidad`).

### `compra` → `CompraModel` (`lib/models/compra_model.dart`, extends `IDElementModel`)
| Column | Type | Notes |
|---|---|---|
| `id_compra` | INTEGER PK AUTOINCREMENT | Auto-assigned by SQLite; `insertNewCompra` returns it |
| `id_viaje` | INTEGER | Parent trip (FK → `viaje.id_viaje`, ON DELETE CASCADE) |
| `nombre_compra` | TEXT | Item name |
| `peso_total` | DOUBLE | Total weight (`pesoT`) |
| `cant_unidades` | INTEGER | Units (`cantU`) |
| `compra_precio` | DOUBLE | Purchase price |
| `ventaCUP` | DOUBLE | Sale price per unit in CUP (`ventaCUPXUnidad`) |

### `gasto` → `GastoModel` (`lib/models/gasto_model.dart`, extends `IDElementModel`)
| Column | Type | Notes |
|---|---|---|
| `id_gasto` | INTEGER PK AUTOINCREMENT | Auto-assigned by SQLite; `insertNewGasto` returns it |
| `id_viaje` | INTEGER | Parent trip (FK → `viaje.id_viaje`, ON DELETE CASCADE) |
| `descripcion_gasto` | TEXT | Description |
| `gasto_money` | DOUBLE | Amount |

### `pais` (lookup, seeded from `assets/json/country_names.json`)
| Column | Type | Notes |
|---|---|---|
| `id_pais` | INTEGER PK | Index into the seeded list |
| `nombre_pais` | TEXT | Country name |

### `activate` (singleton flag)
| Column | Type | Notes |
|---|---|---|
| `act` | INTEGER | 0/1 activation; code keeps one row and reads the first |

## Relationships

- `viaje` 1—N `compra` via `compra.id_viaje` (FK, `ON DELETE CASCADE`, queried by `CompraConsults.getComprasTrip`)
- `viaje` 1—N `gasto` via `gasto.id_viaje` (FK, `ON DELETE CASCADE`, queried by `GastoConsults.getGastosTrip`)
- `pais` is a standalone lookup; `viaje.nombre_pais` stores its name as text.

## Migration & integrity

- `PRAGMA foreign_keys = ON` on every open (`onConfigure`).
- Indexes: `idx_compra_id_viaje`, `idx_gasto_id_viaje`.
- `onUpgrade`: v1→v2 recreates `compra`/`gasto` with FK + AUTOINCREMENT, copies data,
  drops orphaned rows (`id_viaje` not in `viaje`), runs `PRAGMA foreign_key_check`
  and throws on violations.
- `insertNew*` functions strip the id from `toMap()` before insert so SQLite assigns
  it, and return the assigned id; callers assign it back to the model.
- Data access is centralized in the static `DB` facade (`db_general.dart`), delegating
  to `TripConsults` / `CompraConsults` / `GastoConsults` / `CountriesConsults`.
