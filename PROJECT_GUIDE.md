# Project Guide

## What this project is

This is a Flutter gallery of UI prototypes, not one single production app. The
gallery in [`lib/main.dart`](lib/main.dart) provides entry points to 19 designs
across areas such as healthcare, finance, shopping, weather, and fitness. Most
designs live in their own folder under `lib/`, with image assets under `images/`.

The current development focus is the Doctor Appointment experience. Other
gallery entries remain available, but are not part of the current polish work.

## How we work on the project

1. Choose one UI module and inspect its screens, assets, and navigation before
   changing it.
2. Keep changes scoped to that module unless a shared gallery, dependency, or
   platform configuration needs an update.
3. Build the interaction as well as the static screen: transitions, feedback,
   loading and completion states should feel intentional.
4. Add or update an entry in the gallery when introducing a new UI.
5. Add new assets to the relevant `images/` folder. Asset folders must be
   declared in `pubspec.yaml`.
6. Add focused widget tests for important interactions and narrow-screen
   layouts.
7. Format and validate the changes before considering the work complete.

## Current focus: Doctor Appointment

The module is in [`lib/doctor_appointment_UI/`](lib/doctor_appointment_UI/):

- `doctor_dashboard.dart` presents the doctor discovery dashboard.
- `doctor_search.dart` provides the animated search and specialty filtering.
- `doctor_detail.dart` contains the doctor profile, date/time selection, and
  appointment confirmation flow.
- `doctor_splash.dart` contains the module's intro screen.

The booking flow is a **mock for the UI prototype**; it does not contact a
server or persist appointments. The confirmation sheet shows a brief booking
and success state. After confirmation, an appointment icon flies to the
top-right indicator, which displays a count of `1`. The booked button remains
in the app's blue theme and shows a checkmark. The medical appointment artwork
is credited in the [README](README.md).

## Running and testing

From the repository root:

```sh
flutter run
```

Use the gallery to open Doctor Appointment. To run on a particular connected
device, pass its ID with `flutter run -d <device-id>`.

Run the focused UI tests with:

```sh
flutter test test/widget_test.dart
```

They cover the gallery, dashboard, search/filter interaction, and appointment
booking states, including a compact phone layout.

Format touched Dart files with `dart format <paths>`. When changing Android
build settings, keep the Gradle wrapper and Android/Kotlin Gradle plugin
versions compatible with the Java version selected by Flutter.

## Next steps

Continue polishing the Doctor Appointment interactions and visual details,
checking the result on both a compact test viewport and a connected device.
Once this module is in a good state, choose the next gallery UI to improve.
