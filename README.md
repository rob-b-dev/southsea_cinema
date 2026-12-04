# Southsea Cinema

A Flutter app for booking tickets at Southsea Cinema & Arts Centre, built for the
Programming Applications and Programming Languages (M30235) coursework.

## Features

- **Film listings**: the home page loads films from `assets/data/movies.json`
  and shows each one as a card with its poster, synopsis and screening time.
- **Booking tickets**: **BOOK NOW** opens a film's listing page, where you pick
  1 to 5 tickets and add them to your basket.
- **Basket and checkout**: the basket shows each line and the total. You can
  remove lines, and **Checkout** saves a numbered booking (for example
  `Booking 1003 saved`) before emptying the basket. If saving fails, the
  basket is kept.
- **Past bookings**: listed under the basket, highest booking number first.
  Bookings are stored in a local SQLite database, so they survive closing the
  app.
- **Light and dark mode**: a switch on the settings page. The choice is saved
  with `shared_preferences` and restored when the app reopens.
- **Navigation drawer**: links to Home, My Basket and My Settings.

## Supported platforms

The app stores bookings with `sqflite`, which runs on **Android**, **iOS** and
**macOS**. In a **web browser** (Chrome), `main()` switches `sqflite` to the
WebAssembly version of SQLite from `sqflite_common_ffi_web`, using
`web/sqlite3.wasm`, and bookings are kept in the browser's storage. Windows and
Linux are not set up; on those targets the app shows a message explaining this
instead.

## Project structure

```text
lib/
  main.dart          App entry point, platform check, themes and routes
  constants.dart     App title, colours and text styles
  database/          CinemaDatabase (SQLite helper)
  models/            Movie, TicketItem and Booking
  repositories/      MovieRepository (JSON) and BasketRepository (basket)
  utils/             Price formatting
  views/             Home, movie listing, basket and settings pages
  widgets/           App bar, button, movie card and navigation drawer
test/                Mirrors the lib/ folders
```

## Getting started

```bash
flutter pub get
flutter run -d chrome
```

To run on an Android emulator or iOS simulator instead, replace `chrome` with
its id from `flutter devices`.

## Testing

The tests use an in-memory SQLite database and in-memory preferences, so they
do not need an emulator.

```bash
dart format lib test
dart analyze
flutter test
flutter test --coverage
```

`flutter test --coverage` writes `coverage/lcov.info`, which the Flutter
Coverage extension in VS Code displays per file. Checking that bookings and the
theme survive a full restart has to be done on a real device or simulator.
