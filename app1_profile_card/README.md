# App 1 — Student Digital ID & Profile Card

A clean, responsive student profile screen built with Flutter. It shows a digital ID card, a short bio and tappable contact cards, with a working light/dark mode switch.

## Features

- Avatar with initials, full name, matric number, department and level on a gradient ID card.
- "About me" card with a short bio.
- Contact section for email, phone and GitHub. Tapping a row copies the value and shows a floating SnackBar.
- Light/dark mode toggle in the header, driven by `ThemeData` + `ThemeMode` (not a hard-coded colour swap).
- Responsive layout: stacked on phones, a two-column bio/contact layout on screens 700 px and wider, and no overflow at 320 px width.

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

There are 4 widget tests in `test/widget_test.dart` covering the identity card, bio/contact details, the theme toggle, and a 320 px narrow-screen layout check.

## Personalise it

All profile text lives in one place: `lib/data/student_profile.dart`. Edit that object to change the name, matric number, department, level, bio, email, phone and GitHub handle. The avatar initials are generated automatically from the full name.

## Folder structure

```text
lib/
├── main.dart                  # App entry point + ThemeMode state
├── data/
│   └── student_profile.dart   # The profile details (edit this)
├── models/
│   └── student.dart           # StudentProfile model + initials getter
├── screens/
│   └── profile_screen.dart    # Page layout, contact copy, header + toggle
├── theme/
│   └── app_theme.dart         # Light and dark ThemeData
└── widgets/
    ├── id_card.dart           # Gradient identity card (responsive)
    ├── section_card.dart      # Shared rounded card shell
    └── contact_tile.dart      # ListTile-based contact row
```

## How the theme toggle works

`ProfileCardApp` is a `StatefulWidget` that holds a single `bool _isDarkMode`. The `Switch` in the header calls `onToggleTheme`, which calls `setState` in the root widget. `MaterialApp.themeMode` switches between `ThemeMode.light` and `ThemeMode.dark`, and every widget reads its colours from `Theme.of(context).colorScheme` — so the whole screen updates at once.
