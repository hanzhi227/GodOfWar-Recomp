#!/bin/bash
#
# Builds God of War from YOUR copy of the game. Nothing from the game is stored in this repository.
#
# Usage: scripts/build.sh [path/to/GodOfWar]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
die() { echo "error: $*" >&2; exit 1; }
step() { echo "==> [$1/5] $2"; }

GAME_FILE="GoW.exe"
# SHA-256 of the release this project is written against; empty: any build is accepted
GAME_SHA256="caebcb027980d7eac9203d190f9ee649eebc549f8defce138e2114dc91f40452"

find_game() {
    local candidate="$HOME/Library/Application Support/Steam/steamapps/common/GodOfWar"
    [[ -f "$candidate/$GAME_FILE" ]] && echo "$candidate"
    return 0
}
GAME="${1:-$(find_game)}"
[[ -n "$GAME" ]] || die "the game was not found. Pass the folder that contains $GAME_FILE"

step 1 "Checking requirements"
for tool in clang make git; do
    command -v "$tool" >/dev/null 2>&1 || die "'$tool' was not found. Install them: xcode-select --install"
done
for tool in ninja cmake; do
    command -v "$tool" >/dev/null 2>&1 || die "'$tool' was not found. Install them: brew install ninja cmake"
done
# lief 0.16.6 has no build for a newer Python, and Meson needs 3.10
python="$(command -v python3.13 python3.12 python3.11 python3.10 | head -1 || true)"
[[ -n "$python" ]] || die "Python 3.10 to 3.13 was not found. Install it: brew install python@3.13"
xcrun -f metal >/dev/null 2>&1 || die "Metal's compiler was not found: xcodebuild -downloadComponent MetalToolchain"
[[ "$(uname -m)" == "arm64" ]] || die "this build targets Apple Silicon Macs"
[[ -f "$ROOT/framework/win64/win64.mk" ]] || git -C "$ROOT" submodule update --init framework

step 2 "Verifying your copy of the game"
[[ -f "$GAME/$GAME_FILE" ]] || die "$GAME/$GAME_FILE was not found"
if [[ -n "$GAME_SHA256" ]]; then
    sha="$(shasum -a 256 "$GAME/$GAME_FILE" | awk '{print $1}')"
    [[ "$sha" == "$GAME_SHA256" ]] || die "$GAME_FILE is not the supported release (SHA-256 $sha)"
fi

step 3 "Preparing the tools"
[[ -x "$ROOT/.venv/bin/python" ]] || "$python" -m venv "$ROOT/.venv"
"$ROOT/.venv/bin/python" -m pip install --quiet --disable-pip-version-check \
    "capstone==5.0.6" "lief==0.16.6" "meson==1.13.1"
export PATH="$ROOT/.venv/bin:$PATH"

cd "$ROOT"
ln -sf "$GAME/$GAME_FILE" orig.exe
step 4 "Translating the game's code to C"
make -s gen PYTHON=.venv/bin/python

step 5 "Compiling and packaging"
make -s -j"$(sysctl -n hw.ncpu)" build PYTHON=.venv/bin/python
make -s package PYTHON=.venv/bin/python
# another graphics choice builds into a folder of its own, which the SDK names in MAKEFLAGS (BUILD=build-<name>)
build_folder=build
for flag in ${MAKEFLAGS:-}; do
    case "$flag" in
    BUILD=*) build_folder="${flag#BUILD=}" ;;
    esac
done
echo "Done: the app is in $build_folder/"
