# Missing elements

By priority. Roadmap owner is [TODO.md](TODO.md); this doc owns the gaps/blockers.
Reviewed together at the end of every work session.

## High

- **LICENSE file** — docs state all-rights-reserved (owner decision, 2026-12-10) but no
  `LICENSE` exists in the repo root yet. See [CONTRIBUTING.md](CONTRIBUTING.md#legal--licensing).
- **Automated tests** — no `test/` directory. First targets: `calculoRentabilidad`
  (`lib/utils/calculo_rentabilidad.dart`), `TripModel` profitability setters, DB consults
  via `sqflite_common_ffi`. No CI exists either.
- **Visual confirmation pending** — [GUIDELINES.md](GUIDELINES.md) flows and
  [STYLES.md](STYLES.md) palette were derived from code, not from running the app.
  Confirm labels/layout/contrast on a device before treating them as verified.

## Medium

- **Graphify semantic extraction** — current map is AST-only (532 nodes / 676 edges,
  2026-12-10); docs and images were not semantically extracted. Run a full
  `/graphify .` pass when depth is wanted.
- **DB schema hardening** — no FK constraints/cascades/indexes, no `onUpgrade`
  (version 1), duplicated DDL for Android vs FFI, manual id allocation. See
  [DB_DESIGN.md](DB_DESIGN.md) and [AUDIT.md](AUDIT.md).
- **Accessibility** — no contrast/screen-reader pass; several theme color pairs are
  low-alpha (see [STYLES.md](STYLES.md)).

## Low

- **Root `README.md` cleanup** — legacy blurb with stale version (1.5.15) and build
  specs; canonical docs are in `docs/`. Reduce it to a pointer when convenient.
- **Backup/export** — no user-facing export of the local database (PDF action code
  exists in `lib/utils/pdf_actions.dart` but is unverified).
- **API/SaaS docs** — intentionally absent (no public API, no SaaS); create
  `API.md`/`SAAS.md` only if that changes.
