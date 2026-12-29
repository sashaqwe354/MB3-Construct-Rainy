# MB3D | Random Construct Main Menu

A 3D Garry's Mod main-menu background featuring your selected player model. Each launch chooses a mounted Construct map; the character pose, camera and rooftop composition stay the same.

- [Subscribe to MB3 on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3865830292)
- [Download Loader.zip](https://github.com/sashaqwe354/MB3-Construct-Rainy/raw/refs/heads/main/Loader.zip)

## Setup

Subscribe, close the game, download Loader.zip and extract the included garrysmod folder into the Garry's Mod game root (Steam > Library > Garry's Mod > Manage > Browse local files). Accept replacing the menu entry file, then launch the game. No installer, EXE, DLL or PowerShell is included.

The current game menu realm does not officially support a Workshop-only startup hook: https://wiki.facepunch.com/gmod/States. The loader replaces the stock menu entry point. If you already have another menu modification, use the manual code option instead (Q > Utilities > User > MB3). A game update may restore the stock menu.

## Maps

MB3D chooses among mounted gm_construct remasters and avoids repeating the last one if another is available. If just one remaster is mounted, the original Construct alternates with it; with none, the original Construct is used.

The authored rooftop is fixed. The original, Rainy, Twilight, and Construct but drawn in paint have the same roof coordinates in the installed BSPs. Other remasters are accepted when the corresponding rooftop can be validated; the character is never randomly placed near a spawn point. No maps or player models are bundled, and no content is downloaded automatically. A failed scene returns to the ordinary menu.

Use your selected player model. Some unusual skeletons or materials may use the existing fallback model. The static camera and ordinary game menus are preserved.

## Turn off

In single-player Sandbox, open Q > Utilities > User > MB3 and select Disable background, then restart. For the unmodified stock menu, verify the game's files through Steam.

## Verification

26 offline LuaJIT checks cover menu scripts, map selection, map names with spaces and fixed-rooftop behavior. Live startup verified on Construct Rainy and Construct but drawn in paint. The latter saved exactly the same camera and pelvis coordinates as the authored Rainy scene. Original Construct and Twilight roof positions were checked in installed BSP geometry. Unsupported maps are not claimed as tested.