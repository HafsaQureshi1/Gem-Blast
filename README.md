# Gem Blast

A block puzzle with gem-like blocks, built with Flutter.
Drag pieces onto the board, fill whole rows or columns, and watch them burst.

<p align="center">
  <img src="screenshots/menu.png" width="260" alt="Gem Blast menu with the gem logo, best score and Continue button">
  <img src="screenshots/game.png" width="260" alt="A game in progress: half-filled board and three pieces in the tray">
</p>

## Features

- **Drag and drop**: pieces lift above your finger so you can see where they land, with a preview on the board.
- **Line preview**: rows and columns a piece would complete light up before you drop it.
- **Combos**: clear several lines at once, or clear on back-to-back moves, for bonus points.
- **Bursts**: cleared blocks shatter into small coloured sparks, with a "Nice / Great / Amazing" call-out.
- **Fair deals**: each new set of three pieces is chosen so at least one of them fits.
- **Continue where you left off**: the board, the tray and your combo are saved after every move.
- **High scores**: your ten best games are kept on the device.
- **Sound and haptics**: pick-up, place, clear and combo sounds plus phone vibration, with an on/off switch.
- **Premium look**: night-sky background, glossy blocks in bright colours, and an animated splash screen.

## How to play

1. Drag a piece from the tray onto the 8x8 board.
2. Fill a whole row or column and it clears.
3. When all three pieces are used, three new ones are dealt.
4. The game ends when none of the pieces left in the tray fit anywhere.

### Scoring

- Each block placed: 1 point.
- Lines cleared in one move: 10 x lines x lines (1 line = 10, 2 lines = 40, 3 lines = 90).
- Combo: clearing again on the next move adds 10 per step of the streak.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.38 or newer.

```bash
flutter pub get
flutter run
```

## Build an Android APK

```bash
flutter build apk --release
```

The file is written to `build/app/outputs/flutter-apk/app-release.apk`.
It is signed with Flutter's default debug key, which is fine for installing on your own phone.
Publishing to the Play Store needs your own release key.

## Project layout

| Path | What it holds |
|---|---|
| `lib/main.dart` | App setup, theme, and the game screen (board, pieces, dragging, clears, saving) |
| `lib/menu.dart` | Splash screen, menu, high scores, and how-to-play sheet |
| `lib/scores.dart` | Top-ten score list |
| `lib/sound.dart` | Sound effects and haptics |
| `assets/sounds/` | Sound effects (WAV) |
| `assets/icon/` | App icon source images |
| `screenshots/` | Images used in this README |
| `test/` | Widget tests, including dragging a piece onto the board, plus `snapshot_test.dart` that renders the screenshots |

## Built with

- Flutter and Dart
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) for saved games and scores
- [`audioplayers`](https://pub.dev/packages/audioplayers) for sound
- [`google_fonts`](https://pub.dev/packages/google_fonts) (Sora)
- [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) and [`flutter_native_splash`](https://pub.dev/packages/flutter_native_splash)

The sound effects and app icon were made for this game.

## Tests

```bash
flutter test
```
