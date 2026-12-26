# God of War (GodofWar-Recomp)

A static recompilation of God of War to native arm64 macOS on
[Recomp-Framework](https://github.com/NightSightProductions/Recomp-Framework) by NightSightProductions (`framework/`,
target `win64`, from [a fork](https://github.com/hanzhi227/Recomp-Framework/tree/god-of-war) with the changes this game
needs). Its Direct3D 11 runs on Metal through [DXMT](https://github.com/3Shain/dxmt).

Nothing from the game is stored here: the app is built from your own copy of the Steam release, and it checks with
Steam that you own the game. This is a fan project, not affiliated with Sony Interactive Entertainment, Santa Monica
Studio or Valve.

## State

The opening plays, from the axe scene to the boat, with HDR on or off. Later areas, controllers and long sessions are
untested.

Average frames per second on an M5 Pro (16 GPU cores) at 3024x1890, FSR Performance, HDR off, against the Windows game
in GameHub 0.8.613:

| Preset | Scene | GameHub | This port |
|---|---|---|---|
| Original | Axe scene | 86.4 | 94.0 |
| Original | Standing in the forest | 75.7 | 81.0 |
| Original | Walking to the boat | 77.8 | 86.6 |
| High | Axe scene | 73.6 | 77.3 |
| High | Standing in the forest | 61.4 | 65.5 |
| High | Walking to the boat | 64.3 | 68.8 |

## Build

Needs an Apple Silicon Mac with Xcode and Homebrew, and the game's Windows files.

```
brew install ninja cmake python@3.13
xcodebuild -downloadComponent MetalToolchain
git clone --recurse-submodules=framework https://github.com/hanzhi227/GodOfWar-Recomp.git
cd GodOfWar-Recomp
scripts/build.sh "/path/to/GodOfWar"
```

Without a path, the script looks in the Steam library (`steamapps/common/GodOfWar`). It checks the game,
translates its code to C, compiles it and packages the app in `build/`. The first build also builds DXMT and the parts
of LLVM it needs, which takes a while.

## Layout

| Path | |
|---|---|
| `Makefile` | The project's settings; the build rules come from `framework/win64/win64.mk` |
| `src/` | The game's settings for the runtime and any native code of the project's own |
| `native.txt`, `patches.txt` | Guest functions and instructions the project replaces with C |
| `recomp.json` | Describes the project to the framework's recomp check (`framework/tests/recomps/check.py`) |
