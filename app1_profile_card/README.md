# App 1 — Student Digital ID & Profile Card

A Swiss Editorial take on a student digital ID: chalk paper, a 2 px ink frame, flat Klein Blue and Signal Orange blocks, oversized Archivo typography and a ruled contact list. The header carries a working light/dark switch.

## Design

- **Palette ("Kunsthalle"):** Chalk `#F2F1EC`, Ink `#111111`, Klein Blue `#1F3BD8`, Signal Orange `#FF5A1F`, Concrete `#D8D5CC`, error red `#C22B1F`.
- **Dark mode:** Ink background `#0F1012`, surface `#18191B`, Chalk text, lighter blue `#7C8CFF`, lighter orange `#FF7A45`, rules `#2E2F33`, error `#FF8A7A`.
- **Type:** bundled Archivo (weights 400–900), tight tracking on the name, tabular figures on the matric number.
- **Shape:** zero radius, 2 px rules, no gradients, no shadows. Flat colour blocks carry the hierarchy.

## Features

- Framed ID sheet with a `CircleAvatar` inside a flat blue initials tile (`OPO`), an orange level tag, the department, the full name set as a three-line headline and a blue matric band.
- "Profile" section with the bio set against a 4 px orange rule.
- Ruled "Contact" list built with `ListTile` rows for email, phone and GitHub. Tapping a row copies the value and shows a sharp, floating SnackBar.
- Light/dark mode toggle in the masthead, driven by `ThemeData` + `ThemeMode` (not hard-coded colour swaps).
- Responsive: stacked on phones; profile and contact sections sit side by side when the content area is 720 px or wider. The ID sheet widens at 680 px and scales its headline (64 px wide, 42 px phone, 37 px very narrow). Capped at 960 px and scrollable; no overflow at 320 px.

## Screenshots

Captured on a Pixel 7 emulator (Android 16 / API 36, 1080 × 2400).

| Light mode | Dark mode | Contact section (dark, scrolled) |
| --- | --- | --- |
| ![Profile in light mode](screenshots/profile_light.png) | ![Profile in dark mode](screenshots/profile_dark.png) | ![Contact section](screenshots/profile_contacts.png) |

## Run it

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test
```

There are 4 widget tests in `test/widget_test.dart` covering the identity sheet, profile/contact details, the theme toggle and a 320 px narrow-screen layout check.

## Personalise it

All profile text lives in one place: `lib/data/student_profile.dart`. Edit that object to change the name, matric number, department, level, bio, email, phone and GitHub handle. The avatar initials are generated from the first letter of up to three words in the full name.

## Folder structure

```text
assets/fonts/                  # Archivo 400–900 + OFL licence
lib/
├── main.dart                  # App entry point + ThemeMode state
├── data/
│   └── student_profile.dart   # The profile details (edit this)
├── models/
│   └── student.dart           # StudentProfile model + initials getter
├── screens/
│   └── profile_screen.dart    # Masthead, toggle, responsive page, copy SnackBar
├── theme/
│   └── app_theme.dart         # Kunsthalle tokens + light/dark ThemeData
└── widgets/
    ├── id_card.dart           # Framed editorial ID sheet
    └── contact_row.dart       # Ruled ListTile contact row
```

## How the theme toggle works

`ProfileCardApp` is a `StatefulWidget` that holds a single `bool _isDarkMode`. The `Switch` in the masthead calls `onToggleTheme`, which calls `setState` in the root widget. `MaterialApp.themeMode` switches between `ThemeMode.light` and `ThemeMode.dark`, and every widget reads its text/rule colours from `Theme.of(context).colorScheme` — so the whole screen updates at once. The flat print colours (blue, orange, chalk, ink) stay fixed in both themes so the blue initials tile and orange markers keep their poster contrast.
