# Alforja — developer entry point

**Alforja** (`pubspec.yaml` name: `alforja`, version 1.5.18) is a Flutter app that
supports buying trips abroad: it tracks trips, purchases and extra expenses, converts
between two currencies, and computes profitability per trip/purchase.

> The repository-root `README.md` is the legacy project blurb (version/build specs
> there are stale). This `docs/` set is canonical from the 2026-12-10 init.

## Setup, build, run, test

Prereqs: Flutter SDK satisfying `pubspec.yaml` (`sdk: ">=3.0.6 <4.0.0"`), Android SDK
for Android builds, Linux desktop toolchain only for the Linux target (`linux/`).

```bash
flutter pub get
flutter run                  # Android device/emulator or Linux desktop
flutter analyze              # flutter_lints, see analysis_options.yaml
flutter test                 # no test/ suite exists yet — see MISSING_ELEMENTS.md
flutter build apk            # Android release build
```

## Where things live

| Topic | Owning doc |
|---|---|
| End-user install/usage/FAQ | [GUIDELINES.md](GUIDELINES.md) |
| Layers, routing, data flow | [ARCHITECTURE.md](ARCHITECTURE.md) |
| SQLite schema and models | [DB_DESIGN.md](DB_DESIGN.md) |
| Visual theme and widget style | [STYLES.md](STYLES.md) |
| Roadmap | [TODO.md](TODO.md) ↔ [MISSING_ELEMENTS.md](MISSING_ELEMENTS.md) |
| Security/correctness findings | [AUDIT.md](AUDIT.md) |
| Conventions, workflow, licensing | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Agent instructions (ElectroZombie harness) | [AGENTS.md](AGENTS.md) |
| Codebase map (generated, git-ignored) | `graphify-out/GRAPH_REPORT.md` — rebuild with `graphify update .` |

No `API.md`: the app exposes no programmatic/public API. No `SAAS.md`: no third-party
SaaS integration; all data is local (SQLite + SharedPreferences). Create either only
if that changes.

## Licensing

All rights reserved — see the legal owner, [CONTRIBUTING.md](CONTRIBUTING.md#legal--licensing).
