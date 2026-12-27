// God of War on Recomp-Framework's win64 target: the game's settings (see framework/win64/runtime/game.h). Every name
// the runtime needs for this game comes from here.
#include "game.h"
#include <stdlib.h>

const RtGame rt_game = {
    .name = "God of War",
    .exe = "GoW.exe",                         // the Windows executable in the game folder
    .win_dir = "C:\\Games\\GodofWar",     // where the game believes it is installed (no trailing backslash)
    .data_name = "god-of-war-recomp",                  // ~/Library/Application Support/god-of-war-recomp: other drives, saves, settings
    .log_name = "GodofWar-recomp",        // ~/Library/Logs/GodofWar-recomp.log
    .env_prefix = "GODOFWAR",           // GODOFWAR_GAME_DIR, GODOFWAR_STEAM_OFFLINE, GODOFWAR_CLOUD ...
    .steam_folder = "GodOfWar",       // steamapps/common/GodOfWar, for finding the game
    .steam_app_id = 1593500,         // the game's Steam app ID (0: no Steam)
    .relaunch_prefix = "GoW",        // the game starting an exe named GoW* relaunches the app
    .computer_name = "MAC",
    .exe_sha256 = "caebcb027980d7eac9203d190f9ee649eebc549f8defce138e2114dc91f40452",
    // GoW.exe's own entry point is in Steam's wrapper (.bind); this is the game's WinMainCRTStartup, and the runtime
    // checks with Steam that the player owns the game instead
    .entry = 0x1403ec680,
    .steam_require_ownership = 1,
    // Steam syncs Saved Games\God of War\<account number>\*.sav, one file; off until GODOFWAR_STEAM_SAVES=1
    .auto_cloud_folder = "God of War",
    .auto_cloud_account_save = "game.sav",
    // Two saves without progress (the game opens on "Select difficulty"), one written by this port and one by the
    // Windows game, had 110 and 111 bytes that aren't zero, the last at 0x106 of 32 MB. Rounded up to 512; the format
    // isn't known and no save with progress was compared, so this warns the player and never picks or replaces a save
    .auto_cloud_unstarted_size = 0x200,
    .tls_callbacks = 1,
    .windows_env = 1,
    .win32_cursors = 1,
    .borderless_fullscreen_space = 1,   // DisplayMode=Borderless; Game Mode needs it
    .exit_thread_signals_handle = 1,
    .decommit_within_host_pages = 1,
    // DLSS on MetalFX (DXMT_NVNGX in the Makefile): where the NGX library linked into GoW.exe keeps nvngx.dll's functions
    .ngx_functions = 0x14120e600,
    // the game expects to turn barriers off through NVAPI or AGS; DXVK's settings for it do the same
    .dxmt_options = "d3d11.relaxedBarriers=True;d3d11.pipelinePrewarm=True",
};

// Full screen draws at 1080p and macOS scales it up: a MacBook's own size costs four times the pixels. RT_DESKTOP=WxH
// in the environment sets another size
__attribute__((constructor)) static void lock_1080p(void) {
    setenv("RT_DESKTOP", "1920x1080", 0);
}
