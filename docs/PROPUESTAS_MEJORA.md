# Plan de mejoras — Alforja

Generado a partir de la revisión completa del código, documentación y auditoría
(AUDIT.md, TODO.md, MISSING_ELEMENTS.md). Ordenado por prioridad de ejecución.

## Estado actual (verificado)

- Flutter 3.47.9, Dart 3.13.7, app v1.5.18 (`pubspec.yaml`)
- Tests: 10 pasando (`flutter analyze` limpio)
- CI: `.github/workflows/ci.yml` añadido, no verificado aún en GitHub Actions
- DB: esquema v2 con FK, `ON DELETE CASCADE`, `AUTOINCREMENT`, `onUpgrade` v1→2
- State management actual: `provider` (`JsonProvider` extends `ChangeNotifier`)
- Graphify: 617 nodos · 789 aristas · 37 comunidades (AST-only)

## Elementos críticos (ejecutar primero)

| # | Propuesta | Prioridad | Archivos afectados | Riesgo si no se hace |
|---|-----------|-----------|--------------------|----------------------|
| 1 | Force-unwrap en `TripModel` (`coin1Price!`, `kilosTotales!`, …) puede lanzar `Error` en runtime | Crítica | `lib/models/trip_model.dart` | Cierre inesperado de la app |
| 2 | División por cero en `_actualizarRentabilidad` cuando `gastoTotal == 0` → `Infinity`/`NaN` | Crítica | `lib/models/trip_model.dart` | Valores incorrectos mostrados al usuario |
| 3 | `double.parse`/`int.parse` sin `try/catch` en widgets de compra/viaje → `FormatException` | Crítica | `lib/widgets/compra_widgets/add_compra_widget.dart`, `lib/widgets/frame_widgets/new_trip_widget.dart`, `lib/widgets/gastos_widgets/add_gasto_dialog.dart` | Cierre de la app por entrada inválida |
| 4 | Tabla `activate` sin `PRIMARY KEY` ni unicidad → `getAct()` lee fila no determinista | Crítica | `lib/db/db_general.dart` | Flag de activación desincronizado |
| 5 | `_updateTrip(trip)` llamado dentro de `build()` en `trip_data.dart` → `setState` durante build | Media | `lib/frames/trip_frames/trip_data.dart` | Excepción de Flutter / comportamiento indeterminado |

## Elementos siguientes (pendientes)

| # | Propuesta | Prioridad |
|---|-----------|-----------|
| 6 | Lógica duplicada de `endTrip` en `current_trip_control.dart` y `update_trip_singleton.dart` | Media |
| 7 | Verificar CI workflow en GitHub Actions | Media |
| 8 | Estados de carga en `FutureBuilder` de `trip_list.dart` | Media |
| 9 | Alinear versión `pubspec.yaml` (1.5.18) con tags git (v1.5.22) | Baja |
| 10 | `id_pais` basado en índice de bucle en `insertCountries` | Baja |
| 11 | Internacionalización (i18n/l10n) | Baja |
| 12 | Export PDF comentado / sin verificar | Baja |

## Migración a BLOC (adicional solicitada)

Migrar la gestión de estado reactiva actual (`provider` + `ChangeNotifier` en `JsonProvider`) a `flutter_bloc` + `bloc`. Afecta a:
- `pubspec.yaml` (añadir `bloc`, `flutter_bloc`)
- `lib/bloc/login_bloc.dart` (nuevo)
- `lib/main.dart` (reemplazar `ChangeNotifierProvider` por `BlocProvider`)
- `lib/frames/login.dart` (reemplazar `Consumer`/`Provider.of` por `BlocBuilder`/`context.read`)

---

## Reglas de ejecución (ElectroZombie basics)

- Cada cambio lógico se commitea con la identidad global del usuario.
- Se verifica con `flutter analyze` y `flutter test` antes de commitear.
- Se etiqueta con semántica `vX.Y.Z` solo al completar un hito lógico.
- Se pushe a `https://github.com/ElectroZombie/alforja_app.git`.
- `graphify-out/` permanece git-ignorado; se refresca tras cambios de código.
