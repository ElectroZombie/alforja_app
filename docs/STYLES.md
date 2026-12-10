# Styles

Source of truth: `ThemeData` in `lib/main.dart` (`MainApp.build`). This doc is the
visual spec; change the theme there and mirror the change here. No separate design
system beyond reusable widgets in `lib/widgets/object_widgets/`.

## Theme

- Material 3 (`useMaterial3: true`), light `ColorScheme`, font family `Arial`.
- Palette (exact `Color.fromARGB` values from `main.dart`):

| Role | Value |
|---|---|
| `surface` | ARGB(246, 246, 248, 218) — pale warm background |
| `surfaceContainerHighest` | ARGB(235, 242, 242, 235) |
| `primary` | ARGB(106, 130, 175, 218) — soft blue |
| `primaryFixed` | ARGB(149, 10, 100, 142) |
| `secondary` | ARGB(153, 20, 46, 50) |
| `tertiary` | ARGB(255, 27, 59, 73) — deep teal, used for borders/cursors/accents |
| `onPrimaryFixedVariant` | ARGB(100, 120, 170, 200) — app-bar background on login |
| `onPrimary` / `onSurface` | near-black ARGB(255, 7, 8, 8) |
| `onSecondary` | ARGB(255, 195, 203, 203) |

## Conventions in widgets

- Screens read `Theme.of(context).colorScheme` into a local `colors` and style
  from it (see e.g. `lib/frames/login.dart`); don't hardcode colors per widget.
- Shared building blocks live in `lib/widgets/object_widgets/`: `ButtonWidget`
  (`buttonStyleWidget`), error dialog, info sheet, dropdown-search, modified list
  tile, profitability display. Reuse them instead of restyling inline.
- User-facing text is Spanish, mostly uppercase headings/labels (login: "INICIO DE
  SESIÓN", "INTRODUZCA LA CLAVE"); small text sizes (10–14) are common in forms.
- Form fields: filled `surface`, `tertiary` 1.75-width borders, 5–10px radii.
- Assets: `assets/images/logo.jpg` / `GuayabaLogo2.jpg` (declared in `pubspec.yaml`).

Pending: no dark mode, no accessibility/contrast audit yet — see
[MISSING_ELEMENTS.md](MISSING_ELEMENTS.md).
