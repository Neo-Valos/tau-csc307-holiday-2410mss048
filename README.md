# TAU-CSC 307 Holiday Practical — Flutter Apps

**Name:** Olusegun Philemon Omoyitola  
**Matric No.:** 24/10MSS048  
**Department:** Software Engineering  
**GitHub:** [@Neo-Valos](https://github.com/Neo-Valos)  
**Repository:** `tau-csc307-holiday-2410mss048`  
**Flutter version:** 3.50.4 (stable) • Dart 3.14.4  
**Platform used for screenshots:** Android 16 (API 36), Pixel 7 emulator (1080 × 2400)

This is the Software Engineering two-app submission for the TAU-CSC 307 holiday practical. It contains:

| # | App | Folder | Summary |
| --- | --- | --- | --- |
| 1 | **Student Digital ID & Profile Card** | [`app1_profile_card/`](app1_profile_card) | Responsive profile screen with avatar, student details, bio, contact cards and a light/dark mode toggle. |
| 2 | **Smart Unit & CGPA Calculator** | [`app2_unit_converter/`](app2_unit_converter) | Two-tab utility app: a 3-category unit converter and a CGPA calculator with validation. |

Each app is a standalone Flutter project with its own `pubspec.yaml`, default `.gitignore`, `lib/` folder, `test/` folder and `screenshots/` folder. Build output (`.dart_tool/`, `build/`) is not committed.

---

## App 1 — Student Digital ID & Profile Card

A clean digital student ID with a warm teal/amber palette, a gradient identity card and a working light/dark theme switch.

### Requirements covered

- Profile avatar (initials generated from the name), full name, matric number, department, level and a short bio.
- Contact section using `ListTile`-based rows for **email**, **phone** and **GitHub**. Tapping a row copies the value to the clipboard and confirms with a SnackBar.
- Light/dark mode toggle built with `ThemeData`, `ThemeMode` and `Theme.of(context).colorScheme`.
- Responsive layout: stacked on a phone, two-column bio/contact cards on screens 700 px and wider; content is capped at 840 px and scrolls with `SingleChildScrollView`. Tested at 320 px width with no overflow.
- Key widgets: `Scaffold`, `Column`/`Row`, `Container`/`Card`, `CircleAvatar` (with a custom gradient ring), `SingleChildScrollView`, `ThemeData`.

### Screenshots

| Light mode | Dark mode | Contact section (dark, scrolled) |
| --- | --- | --- |
| ![Profile in light mode](app1_profile_card/screenshots/profile_light.png) | ![Profile in dark mode](app1_profile_card/screenshots/profile_dark.png) | ![Contact section](app1_profile_card/screenshots/profile_contacts.png) |

### Run and test

```bash
cd app1_profile_card
flutter pub get
flutter run
flutter test
```

`flutter test` runs **4 widget tests** covering the identity card, bio/contact details, the theme switch and a narrow 320 px layout check.

### Where to edit personal details

Update the single `myProfile` object in [`app1_profile_card/lib/data/student_profile.dart`](app1_profile_card/lib/data/student_profile.dart). Full app notes are in [`app1_profile_card/README.md`](app1_profile_card/README.md).

---

## App 2 — Smart Unit & CGPA Calculator

A two-tab utility app with a deep-blue/warm-orange palette. Both tabs keep their state when you switch between them.

### Requirements covered

**Tab 1 — Unit Converter**

- **3 categories** with `SegmentedButton`: Temperature (°C ↔ °F, plus Kelvin), Length (m, ft, cm, km, in) and Weight (kg, lb, g, oz).
- Live conversion as you type **and** a button-triggered conversion with `Form` validation.
- Swap units and copy result.
- Validation prevents empty fields, non-numeric crashes, negative length/weight, and temperatures below absolute zero.

**Tab 2 — Quick CGPA Calculator**

- Add courses with an optional title, credit units and a grade from A–F.
- CGPA, total units and total quality points recalculate dynamically on every add/remove.
- Remove any course with its delete button.
- Input validation prevents empty fields, decimals, non-numeric input, negative/zero units and unrealistically high unit values.

```text
quality points = grade point × credit units
CGPA           = Σ quality points ÷ Σ credit units
Grade scale    = A 5.0, B 4.0, C 3.0, D 2.0, E 1.0, F 0.0
```

### Screenshots

| Temperature conversion | Length conversion | CGPA calculator |
| --- | --- | --- |
| ![Temperature converter](app2_unit_converter/screenshots/converter_temperature.png) | ![Length converter](app2_unit_converter/screenshots/converter_length.png) | ![CGPA calculator](app2_unit_converter/screenshots/cgpa_calculator.png) |

### Run and test

```bash
cd app2_unit_converter
flutter pub get
flutter run
flutter test
```

`flutter test` runs **35 tests**:

- 18 unit tests for conversion logic and number formatting (`test/unit_converter_test.dart`)
- 8 unit tests for the grade scale and CGPA logic (`test/cgpa_test.dart`)
- 9 widget tests for both tabs, validation and narrow-screen layout (`test/widget_test.dart`)

Full app notes are in [`app2_unit_converter/README.md`](app2_unit_converter/README.md).

---

## Repository structure

```text
tau-csc307-holiday-<matric-no>/
├── README.md                        # This file
├── .gitignore                       # Root OS/editor ignores
├── app1_profile_card/               # App 1 (standalone Flutter project)
│   ├── lib/
│   ├── test/
│   ├── screenshots/                 # 3 PNGs
│   ├── android/ · ios/ · web/
│   ├── pubspec.yaml
│   └── README.md
└── app2_unit_converter/             # App 2 (standalone Flutter project)
    ├── lib/
    ├── test/
    ├── screenshots/                 # 3 PNGs
    ├── android/ · ios/ · web/
    ├── pubspec.yaml
    └── README.md
```

## Testing summary

| App | Unit tests | Widget tests | Total |
| --- | ---: | ---: | ---: |
| App 1 — Profile Card | 0 | 4 | 4 |
| App 2 — Converter + CGPA | 26 | 9 | 35 |
| **Total** | **26** | **13** | **39** |

Bonus attempted: **unit and widget tests for App 2** (plus widget tests for App 1). Run them from each app folder with `flutter test`.

## Notes

- Both apps were built incrementally, with separate feature, fix, style, test and docs commits for each app.
- No external packages are needed beyond the Flutter SDK and the packages generated by `flutter create`; both apps work offline.
- Code comments and READMEs are written in a plain, hand-written style; the focus is on readable code and straightforward structure rather than over-engineering.
- The root folder of the submitted GitHub repository should be named `tau-csc307-holiday-<matric-no>` (all lowercase), matching the assignment naming rule.
