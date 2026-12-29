# MB3 | Windows setup

Already subscribed to MB3 and gm_construct_rainy? Follow these steps once.

1. Close Garry's Mod completely.
2. Right-click Loader.zip and choose Extract All. Open the extracted folder.
3. Right-click Setup.ps1 and choose Run with PowerShell. On Windows 11 you may need Show more options first.
4. Start Garry's Mod. Wait for the map to load.

If your menu already works, you are done. Do not also install the manual code.

## If Steam is on a different drive

In your Steam library, right-click Garry's Mod and choose Manage > Browse local files. Open the folder named garrysmod inside the game folder. Copy its full address.

In the extracted Loader folder, right-click an empty area and choose Open in Terminal. In PowerShell, run the following command using your own folder address between the quotes.

    .\Setup.ps1 -GameDir 'D:\SteamLibrary\steamapps\common\GarrysMod\garrysmod'

If Windows blocks scripts, use Manual setup in the MB3 panel instead. There is no need to change Windows security settings.

## What changes

The installer saves a backup next to garrysmod/lua/menu/menu.lua and adds a small MB3 startup block. It copies lua/menu/mb3.lua, cfg/mb3_scene.json and cfg/mb3_pose.json. No background application is installed. A game update may reset the menu file.

## Turn off or uninstall

In single-player Sandbox, hold Q and go to Utilities > User > MB3 > Disable background. Restart the game. If you cannot open the game, create garrysmod/data/mb3_disabled.txt containing 1.

To remove the automatic installation, close the game. Open PowerShell in this folder and run the following command with the same -GameDir argument if needed.

    .\Setup.ps1 -Uninstall

If you used Manual setup, remove the lines from -- MB3 BEGIN through -- MB3 END in garrysmod/lua/menu/menu.lua instead. Then unsubscribe from MB3.

[Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3865830292) · [Source code](https://github.com/sashaqwe354/MB3-Construct-Rainy)
