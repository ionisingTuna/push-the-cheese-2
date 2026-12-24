# Push The Cheese 2

https://github.com/user-attachments/assets/b53aa85a-acf0-4512-940b-63f3aa53b9ef

[Watch the 8 second promo](promo/promo.mp4)

[![CI](https://github.com/ionisingTuna/push-the-cheese-2/actions/workflows/ci.yml/badge.svg)](https://github.com/ionisingTuna/push-the-cheese-2/actions/workflows/ci.yml)

Two players, one phone. Each player taps their own half of the screen to shove
the cheese toward the opponent's edge. Get the cheese past the edge to score.
The score is read aloud, red side first. First to 3 wins.

Built with [Solar2D](https://solar2d.com/) (the free, open-source successor to
the Corona SDK this project was originally written against).

## Screenshots

![Mid-match with the yellow cheese over the red and blue play areas, and red leading 2 to 1](./feature/screen01.jpg)

An original store-listing screenshot from the Solar2D game.

## Run it

1. Install the [Solar2D Simulator](https://solar2d.com/#download).
2. Open this folder as a project (Solar2D looks for `main.lua` in the project
   root).
3. Press the play button. The game is landscape-only.

Red is on the left, blue is on the right. Tap fast.

## Tests

From the project root, run `lua5.1 tests/game_test.lua`. The tests run
`main.lua` with stubbed Solar2D APIs, so no simulator is needed.

## Build

Solar2D builds for Android (APK/AAB) and iOS from the Simulator via
**File > Build**. `build.settings` and `config.lua` are already set up:
landscape-right orientation, the app icons in this folder, and the iOS
`Images.xcassets` asset catalog. The game needs no network permissions.

Compiled builds live outside the repo now; attach any you want to keep to a
GitHub Release instead of committing them. (The old committed APKs, including
some from unrelated apps, were removed in the revival — they're still in git
history if you need one back.)

## Project layout

- `main.lua` — the whole game (single file, no scenes)
- `config.lua`, `build.settings` — Solar2D project configuration
- `assets/` — art, the voice score readouts (`nil`, `one`, `two`, `oneAll`,
  `twoAll`, `redWins`, `blueWins`), and the bundled font
- `assets/proj/` — the REAPER project the voice lines were recorded with
  (excluded from builds)
- `feature/` — store-listing screenshots
- `Images.xcassets/`, `LaunchScreen.storyboardc/` — iOS icon/launch resources

## Web version

A browser port lives in the private repo
[`ionisingTuna/push-the-cheese-web`](https://github.com/ionisingTuna/push-the-cheese-web):
same rules and tap physics in plain HTML/JS, with the score read out by the
Web Speech API instead of the recorded voice lines.

## History

The repo held two half-finished things: a Corona shell whose `main.lua` jumped
straight into a `menu` scene that was never committed, and a complete Gideros
(a different Lua engine) prototype hidden in `assets/.main.lua`. The revival
ports the Gideros game logic — including the spoken score, read red-then-blue —
into a working Solar2D `main.lua`, so the project runs again. The original
prototype file was removed; it's in git history.

## Credits

- Font: [Major Mono Display](https://fonts.google.com/specimen/Major+Mono+Display)
  by Emre Parlak, licensed under the SIL Open Font License (`assets/OFL.txt`)
- Voice lines and sounds: the author (REAPER project in `assets/proj/`)

## Code architecture

```mermaid
flowchart TD
    Start["Solar2D runs main.lua"] --> Touch["Touch handler chooses a side"]
    Touch --> Push["Move the cheese toward the opposite edge"]
    Push --> Goal["Crossing an edge scores a goal"]
    Goal --> Score["Update scoreboard and announce the score"]
    Sound["Bundled score and victory audio"] --> Score
    Goal --> Win["First to three: play victory audio and show alert"]
    Win --> Reset["Reset after the alert"]
```

## Local setup

```mermaid
flowchart TD
    Repo["Clone this repository"] --> Sim["Open the project in the Solar2D Simulator"]
    Sim --> Play["Run main.lua in landscape"]
    Sim --> Build["Optional: use File > Build"]
    Settings["config.lua and build.settings"] --> Build
    Build --> Mobile["Android or iOS build"]
```
