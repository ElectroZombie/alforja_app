# Agent instructions — Alforja

## ElectroZombie basics (always)
Load the `electrozombie-basics` skill at the start of every user request, before any other action.

## Foundation (from that skill)
1. **Ponytail** — smallest complete change; reuse before writing; never cut validation at trust boundaries, error handling that prevents data loss, security, accessibility, or anything the user asked for; end replies with what was skipped/not checked and the risk.
2. **Graphify** — consult `graphify-out/graph.json` / `graphify-out/GRAPH_REPORT.md` (via `graphify query|path|explain`) before reading files wholesale. Refresh with `graphify update .` after code changes. The map is generated and git-ignored; rebuild it, don't hand-edit it.

## Project rules
- Canonical docs live in `docs/` (see `README.md` index). Each fact has one owning doc; link, don't duplicate.
- Keep docs updated in the same logical step as the code change.
- Commit each logical step with the user's global git identity. Tag only completed roadmap milestones (see `TODO.md`).
- Mobile/desktop UI is in Spanish; keep user-facing labels in Spanish unless asked otherwise.
- Database schema source of truth is `lib/db/db_general.dart` (`_openDB` / `onCreate`); mirror changes in `DB_DESIGN.md`.
- Visual/theme source of truth is `ThemeData` in `lib/main.dart`; mirror design changes in `STYLES.md`.
