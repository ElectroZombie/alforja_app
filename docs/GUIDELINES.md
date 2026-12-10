# User guide — Alforja

For end users (not programmers). Developer setup is in [README.md](README.md).
Exact on-screen wording/flow should be visually confirmed against the running app —
see [MISSING_ELEMENTS.md](MISSING_ELEMENTS.md).

## What Alforja does

Alforja supports buying trips abroad: you register a trip (country, dates, currency
prices), record what you buy and what you spend, and the app calculates costs and
profitability per purchase and per trip. Everything is stored on your own device.

## Getting started

1. Install the Alforja APK (Android) or open the Linux build.
2. On first launch you must activate the app: the login screen
   ("INICIO DE SESIÓN") shows a word with a copy button — copy it, enter the key
   ("INTRODUZCA LA CLAVE") given to you by the provider, and tap "INICIAR SESIÓN".
   A green "Activación Completa" means success; "Clave Incorrecta" means the key
   didn't match — re-check for spaces/typos and try again.
3. After activation, future launches open the main screen directly.

## Using a trip

- **New trip** (`/new_trip_control`): name the trip, pick the country, set start
  date and the two currency prices (M1/M2). Only one trip can be active at a time.
- **Current trip** (`/current_trip_control`, `/update_trip_singleton`): add
  purchases and extra expenses to the active trip, edit/delete them, and close
  ("finalizar") the trip when done.
- **Purchases** (per item): name, number of units, total weight, purchase price,
  and sale price per unit (venta CUP). The app derives cost/profitability from these.
- **Expenses**: description and amount in money.
- **Trip list / trip data** (`/trip_list`, `/trip_data`): reopen past trips and see
  their recorded purchases, expenses and totals.
- **Calculator** (`/calculator`): standalone profitability calculation — units,
  total weight, purchase payment, sale price and the two exchange rates produce
  real and per-kilo profitability (plus percentage).
- **Profitability figures** on a trip combine purchase gains (coin 1) minus
  purchase + other expenses (coin 2), with per-kilo breakdowns. Changing a currency
  price on a trip recalculates them automatically.

## FAQ / troubleshooting

- **"Clave Incorrecta" every time** — the key must match exactly; copy the shown
  word carefully and don't add trailing spaces. If it persists, the bundled key
  list on your build may not include your key — contact the provider.
- **My trips disappeared** — data lives in a local SQLite database on the device;
  reinstalling/clearing app data deletes it. There is no cloud backup/sync.
- **A figure looks wrong** — check the two currency prices on the trip and each
  purchase's price/weight/units; all profitability math derives from those inputs.

## Support

Author: Eric Michel Villavicencio Reyes (see repository `README.md`). Licensing and
redistribution terms: [CONTRIBUTING.md](CONTRIBUTING.md#legal--licensing).
