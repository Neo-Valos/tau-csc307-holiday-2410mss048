# App 2 — Smart Unit & CGPA Calculator

A two-tab student utility app with a Swiss Editorial identity: chalk paper, 2 px ink rules, flat Klein Blue result panels, a black CGPA summary and oversized Archivo numbers.

## Design

- **Palette ("Kunsthalle"):** Chalk `#F2F1EC`, Ink `#111111`, Klein Blue `#1F3BD8`, Signal Orange `#FF5A1F`, Concrete `#D8D5CC`, error red `#C22B1F`.
- **Type:** bundled Archivo (weights 400–900) with tabular figures for results, CGPA, units and quality points.
- **Shape:** zero radius, 2 px borders, no gradients, no shadows. Fields sit on a slightly lighter sheet (`#FAF9F5`); selected tabs and the Convert button are solid Ink blocks.

## Features

### Tab 1 — Unit Converter

- Three categories via a sharp `SegmentedButton`: **Temperature** (°C, °F, K), **Length** (m, ft, cm, km, in) and **Weight** (kg, lb, g, oz).
- Live conversion as you type, plus a **Convert** button that runs form validation.
- Orange swap-units button, copy-result button and sensible number formatting (up to 6 decimals, trailing zeros removed, scientific notation for very large/tiny values).
- Validation: empty input, non-numeric text, negative length/weight, and temperatures below absolute zero are rejected with clear messages.
- Result card is a flat Klein Blue block with a large tabular result, a hairline rule, the symbolic formula and the unit names. Empty state is a ruled "Waiting for a number" panel.

### Tab 2 — Quick CGPA Calculator

- Black CGPA summary panel: huge tabular CGPA, scale badge, and a ruled row of three stats (courses, total units, quality points).
- Add a course with an optional title, credit units and a grade from A–F (5.0 scale).
- CGPA, total credit units and total quality points recalculate immediately when a course is added or removed.
- Ruled course table with flat grade blocks (A/B in blue or ink, C in orange, D/E in concrete, F in error red) and square remove buttons. The list survives switching tabs (`AutomaticKeepAliveClientMixin`).
- Validation: empty credit units, decimals/non-numeric text, zero/negative units and units above 12 are rejected.

**Formula**

```text
quality points = grade point × credit units
CGPA           = Σ quality points ÷ Σ credit units

Grade points: A=5, B=4, C=3, D=2, E=1, F=0
```

## Screenshots

Captured on a Pixel 7 emulator (Android 16 / API 36, 1080 × 2400).

| Temperature conversion | Length conversion | CGPA summary | Course list (scrolled) |
| --- | --- | --- | --- |
| ![Temperature converter](screenshots/converter_temperature.png) | ![Length converter](screenshots/converter_length.png) | ![CGPA calculator](screenshots/cgpa_calculator.png) | ![CGPA course list](screenshots/cgpa_courses.png) |

The CGPA example: CSC 301 (3 units, A) + CSC 302 (3 units, B) + CSC 305 (2 units, A) + CSC 309 (4 units, C) = 49.0 quality points ÷ 12 units = **4.08**.

## Run it

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test
```

35 tests pass, split across:

- `test/unit_converter_test.dart` — 18 unit tests for the three categories, required units, conversion formulas, invalid category usage and number formatting.
- `test/cgpa_test.dart` — 8 unit tests for the grade scale, `Course` model and CGPA calculation (empty list, weighting, removal, all-F).
- `test/widget_test.dart` — 9 widget tests for the converter, CGPA form, validation messages, tab-state persistence and a 320 px narrow-screen overflow check.

## Folder structure

```text
assets/fonts/                    # Archivo 400–900 + OFL licence
lib/
├── main.dart                    # App entry point
├── models/
│   └── course.dart              # Grade enum (label + points) and Course model
├── screens/
│   ├── home_screen.dart         # Editorial masthead, square TAU mark, ruled TabBar
│   ├── unit_converter_tab.dart  # Converter form, dropdowns, result/empty panels
│   └── cgpa_tab.dart            # CGPA summary, course form, ruled course table
├── theme/
│   └── app_theme.dart           # Kunsthalle tokens + shared sharp field decoration
├── utils/
│   ├── unit_converter.dart      # Categories, units, convertValue(), formatNumber()
│   └── cgpa.dart                # calculateGpa(), totalCreditUnits(), totalQualityPoints()
└── widgets/
    └── course_tile.dart         # Course row with flat grade block + remove button
```

## Notes on the implementation

- **Why functions on `ConversionUnit`?** Each unit knows how to convert to/from its category's base unit (Celsius, metres, kilograms). `convertValue` just does `to.fromBase(from.toBase(value))`, which keeps temperature's offsets and the linear length/weight conversions in one simple pipeline.
- **Why a base unit?** Adding a new unit only needs two tiny functions, and every existing unit pairs with it automatically — no growing matrix of per-pair formulas.
- **Why symbols in the closed unit dropdown on phones?** The `_UnitDropdown` checks its width with `LayoutBuilder`; under 170 px it shows only the unit symbol (`°C`) in the closed field, while the menu always lists full names (`Celsius (°C)`). This avoids overflow at 320 px.
- **Why validate in the widget as well as the parser?** `double.tryParse` returns `null` for bad input and `int.tryParse` does the same for credit units, but the form still needs rules like "no negative length", "no units above 12" and "not below absolute zero". The input formatter also keeps `-` and `.` in the credit field so invalid entries can be explained rather than silently changed into a different number.
- **Why validate on submit for credits?** After a successful add the field is cleared; with `AutovalidateMode.onUserInteraction` that clear would immediately trigger "Enter credit units", so the form validates on submit instead. A widget test checks the error is absent after adding.
