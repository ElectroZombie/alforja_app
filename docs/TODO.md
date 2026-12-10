# Roadmap / TODO

Ordered by priority. Detail and blockers live in
[MISSING_ELEMENTS.md](MISSING_ELEMENTS.md) — each item there is cross-linked from here.
Tag completed milestones with semantic-version git tags; do not tag the docs-init commit.

## Accomplished

- [x] Core trip control: trips, purchases, expenses, activation login, calculator and profitability (app v1.5.18 per `pubspec.yaml`)
- [x] Android (`android/`) and Linux (`linux/`) targets, local SQLite persistence
- [x] 2026-12-10 — ElectroZombie init: canonical `docs/` set, Graphify map, git-ignored generated graph

## Unaccomplished

- [ ] Add a `LICENSE` file matching the all-rights-reserved model in [CONTRIBUTING.md](CONTRIBUTING.md#legal--licensing)
- [ ] Add automated tests (none exist) — start with profitability math + DB consults
- [ ] Run a Graphify semantic pass (docs/images) and keep the map refreshed per commit
- [ ] Visually confirm user-guide flows and theme contrast against the running app
- [ ] Address high/medium findings in [AUDIT.md](AUDIT.md) (schema sync, FKs/migrations, hardcoded index, dependency classification)
- [ ] Decide on backup/export of local data (currently device-local only)
