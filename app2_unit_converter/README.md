# App 2 — Smart Unit & CGPA Calculator

A two-tab student utility app built with Flutter: a live unit converter and a quick CGPA calculator.

## Features

### Tab 1 — Unit Converter

- Three categories via `SegmentedButton`: **Temperature** (°C, °F, K), **Length** (m, ft, cm, km, in) and **Weight** (kg, lb, g, oz).
- Live conversion as you type, plus a **Convert** button that runs form validation.
- Swap-units button, copy-result button and sensible number formatting (up to 6 decimals, trailing zeros removed, scientific notation for very large/tiny values).
- Validation: empty input, non-numeric text, negative length/weight, and temperatures below absolute zero are rejected with clear messages.

### Tab 2 — Quick CGPA Calculator

- Add a course with an optional title, credit units and a grade from A–F (5.0 scale).
- CGPA, total credit units and total quality points recalculate immediately when a course is added or removed.
- Each course has a remove button, and the list survives switching tabs (`AutomaticKeepAliveClientMixin`).
- Validation: empty credit units, decimals/non-numeric text, zero/negative units and units above 12 are rejected.

**Formula**

```text
quality points = grade point × credit units
CGPA           = Σ quality points ÷ Σ credit units

Grade points: A=5, B=4, C=3, D=2, E=1, F=0
```

## Screenshots

Captured on a Pixel 7 emulator (Android 16 / API 36, 1080 × 2400).

| Temperature conversion | Length conversion | CGPA calculator |
| --- | --- | --- |
| ![Temperature converter](screenshots/converter_temperature.png) | ![Length converter](screenshots/converter_length.png) | ![CGPA calculator](screenshots/cgpa_calculator.png) |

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
lib/
├── main.dart                    # App entry point
├── models/
│   └── course.dart              # Grade enum (label + points) and Course model
├── screens/
│   ├── home_screen.dart         # AppBar, TabBar and TabBarView
│   ├── unit_converter_tab.dart  # Converter form, dropdowns and result card
│   └── cgpa_tab.dart            # CGPA summary, course form and course list
├── theme/
│   └── app_theme.dart           # Light theme + shared input decoration
├── utils/
│   ├── unit_converter.dart      # Categories, units, convertValue(), formatNumber()
│   └── cgpa.dart                # calculateGpa(), totalCreditUnits(), totalQualityPoints()
└── widgets/
    ├── panel.dart               # Shared white card shell
    └── course_tile.dart         # Course row with grade badge + remove button
```

## Notes on the implementation

- **Why functions on `ConversionUnit`?** Each unit knows how to convert to/from its category's base unit (Celsius, metres, kilograms). `convertValue` just does `to.fromBase(from.toBase(value))`, which keeps temperature's offsets and the linear length/weight conversions in one simple pipeline.
- **Why a base unit?** Adding a new unit only needs two tiny functions, and every existing unit pairs with it automatically — no growing matrix of per-pair formulas.
- **Why validate in the widget as well as the parser?** `double.tryParse` returns `null` for bad input and `int.tryParse` does the same for credit units, but the form still needs rules like "no negative length", "no units above 12" and "not below absolute zero". The input formatter also keeps `-` and `.` in the credit field so invalid entries can be explained rather than silently changed into a different number.
