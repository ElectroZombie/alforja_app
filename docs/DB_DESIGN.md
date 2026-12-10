# Database design

Source of truth: `onCreate` DDL in `lib/db/db_general.dart` (`DB._openDB`, duplicated
for Android `tripControl.db` and non-Android/FFI `testdb.db`), `version: 1`.
Model `toMap()` keys in `lib/models/` mirror these columns. Update this doc whenever
the schema changes.

## Tables

### `viaje` → `TripModel` (`lib/models/trip_model.dart`)
| Column | Type | Notes |
|---|---|---|
| `id_viaje` | INTEGER PK | Manually assigned (`getLastIDTrip` + 1 pattern in consults) |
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
| `id_compra` | INTEGER PK | Manual id (`getLastIDCompra`) |
| `id_viaje` | INTEGER | Parent trip (logical FK, no constraint declared) |
| `nombre_compra` | TEXT | Item name |
| `peso_total` | DOUBLE | Total weight (`pesoT`) |
| `cant_unidades` | INTEGER | Units (`cantU`) |
| `compra_precio` | DOUBLE | Purchase price |
| `ventaCUP` | DOUBLE | Sale price per unit in CUP (`ventaCUPXUnidad`) |

### `gasto` → `GastoModel` (`lib/models/gasto_model.dart`, extends `IDElementModel`)
| Column | Type | Notes |
|---|---|---|
| `id_gasto` | INTEGER PK | Manual id (`getLastIDGasto`) |
| `id_viaje` | INTEGER | Parent trip (logical FK, no constraint declared) |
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

- `viaje` 1—N `compra` via `compra.id_viaje` (queried by `CompraConsults.getComprasTrip`)
- `viaje` 1—N `gasto` via `gasto.id_viaje` (queried by `GastoConsults.getGastosTrip`)
- `pais` is a standalone lookup; `viaje.nombre_pais` stores its name as text.
- No FOREIGN KEY constraints, cascades, indexes, `onUpgrade`, or migrations (v1 only).

Data access is centralized in the static `DB` facade (`db_general.dart`), delegating
to `TripConsults` / `CompraConsults` / `GastoConsults` / `CountriesConsults`.
