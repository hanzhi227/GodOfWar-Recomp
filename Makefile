# God of War on Recomp-Framework (framework/, target win64): a 64-bit Windows game recompiled to native arm64 macOS.
#   make gen           translate orig.exe -> gen/*.c
#   make -j8 build     build build/boot
#   make package       build/GodofWar.app
#   make runtime       compile the framework's runtime and src/ without the game (a quick check)
FW        = framework
BUILD     = build
GAME_EXE  = orig.exe
# the game's Direct3D 11 goes to Metal through DXMT (make dxmt, once, before the first build)
D3D11_BACKEND = dxmt
DXMT_LLVM_DIR = $(FW)/dxmt/external/llvm-15-release
# the game's DLSS setting, drawn by MetalFX (rt_game.ngx_functions in src/game.c)
DXMT_NVNGX = 1
APP_NAME  = GodofWar
APP_DISPLAY = God of War
APP_FLAGS = --game-mode
BUNDLE_ID = com.example.god-of-war-recomp
GAME_SRC  = src/game.c
NATIVE    = native.txt
PATCHES   = patches.txt
# the game has a few AVX instructions: they are translated, but CPUID keeps reporting no AVX (rt_game.cpu_avx2)
RECOMP_AVX = 1
# calls and returns store only the registers something reads: 3 to 5% less CPU in game (needs `make gen` when changed)
RECOMP_LIVE_REGS = 1
# the game's DLLs that are translated with it: written by `recomp modules`
-include modules.mk
# the movie decoder's inner loops, without x86's memory order: the 4K intro is too slow with it
bink2w64_OPTS += --plain-memory bink_plain_memory.txt
# libScePad on macOS' GameController instead of the game's DLL, which finds no controllers without Windows' HID
FW_OPTIONAL = scepad
include $(FW)/win64/win64.mk
# without it the linker marks the app as needing the macOS it was built on
LDFLAGS += -mmacosx-version-min=$(MACOS_MIN)

# Bink's XAudio2 2.8 backend plays the movies' sound (patches.txt)
$(BUILD)/fw/xaudio2.o: CFLAGS += -DRT_XAUDIO2_8

build: $(BUILD)/boot
package: app
.PHONY: build package
