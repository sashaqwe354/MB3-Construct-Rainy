# MB3 — Construct Rainy | 3D Main Menu

A rainy rooftop scene for Garry's Mod's main menu: the camera stays still, your selected player model sits in a single pose, and the original Garry's Mod menu remains accessible.

- [Subscribe to MB3 on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3865830292)
- [Required map: gm_construct_rainy](https://steamcommunity.com/sharedfiles/filedetails/?id=3367068498)
- [Download the optional Windows installer](https://github.com/sashaqwe354/MB3-Construct-Rainy/raw/refs/heads/main/Loader.zip)
- [Review the installer and instructions](Loader/README.md)

Only the map is required. The player model shown in the screenshots is optional. No third-party maps or player models are bundled.

## First-time setup

1. Subscribe to MB3 and the required map. Wait for Steam to finish downloading both.
2. Launch Garry's Mod, start a single-player Sandbox map, and wait for the MB3 setup window.
3. Choose **Automatic setup (recommended)** or **Manual setup**. If the window is closed, hold **Q** and open **Utilities → User → MB3 → Open setup**.
4. Follow the instructions below, then restart Garry's Mod.

Subscribing alone cannot start the background before a map has been loaded. The local menu integration is a one-time step; it does not install a background service.

### Automatic setup (Windows)

1. Download and extract `Loader.zip`.
2. Close Garry's Mod completely.
3. Open the extracted folder. Right-click `Setup.ps1` and choose **Run with PowerShell**. On Windows 11, use **Show more options** if required.
4. Launch the game and allow the background map to load.

If Steam is installed in another location or Windows blocks scripts, see the [installer README](Loader/README.md). Do not change Windows security settings or install both setup methods.

### Manual setup (no extra download)

1. Select **Manual setup** in the MB3 window to copy the included menu code.
2. Close the game.
3. In Steam, right-click Garry's Mod → **Manage → Browse local files**.
4. Open `garrysmod/lua/menu/`, back up `menu.lua`, and review the copied block. Paste it once at the end of the file, save, then restart.

### Disable, uninstall, or troubleshoot

- In single-player Sandbox, open **Q → Utilities → User → MB3 → Disable background**, then restart.
- If the game cannot open, create `garrysmod/data/mb3_disabled.txt` with the single character `1` while the game is closed.
- For automatic setup, use `Setup.ps1 -Uninstall` from the extracted installer folder, with the same game path if required.
- For manual setup, remove only the block between `-- MB3 BEGIN` and `-- MB3 END`, then unsubscribe.
- Game updates may reset the menu integration. Keep a backup of the original file and check the setup state. Other addons can affect loading and performance.

## Compatibility and status

MB3 uses the player model configured in Sandbox. The previous visual test rendered 13 of 14 sampled player models without fallback. Unusual skeletons, tails and clothing may clip; unsupported models fall back to Kleiner. Menu labels follow the user's game language. The final two-button setup pane has not been independently retested in the live game.

## Source and build

The client addon is in `mb3/`; the optional menu loader is in `Loader/`. The provided `MB3.gma` contains the exact five Lua files in this source release. For development on Windows, use `Build.ps1` and an installed `gmad.exe` (see script parameters). The build script does not publish to Workshop.

Map credit: [gm_construct_rainy](https://steamcommunity.com/sharedfiles/filedetails/?id=3367068498). The map and optional player models belong to their respective authors.
