// God of War on Recomp-Framework's win64 target: the game's settings (see framework/win64/runtime/game.h). Every name
// the runtime needs for this game comes from here.
#include "game.h"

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
    .tls_callbacks = 1,
    .windows_env = 1,
    .win32_cursors = 1,
    .exit_thread_signals_handle = 1,
    .decommit_within_host_pages = 1,
};
