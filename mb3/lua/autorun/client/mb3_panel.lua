if not game.SinglePlayer() then return end
local repo="https://github.com/sashaqwe354/MB3-Construct-Rainy"
local flag="mb3_disabled.txt"
local function installed()
 local menu=file.Read("lua/menu/menu.lua","MOD") or ""
 local boot=file.Read("lua/menu/mb3.lua","MOD") or ""
 return menu:find("MB3D_RANDOM_V3",1,true)~=nil or
  (menu:find('include("mb3.lua")',1,true)~=nil and boot:find("MB3D_RANDOM_V3",1,true)~=nil)
end
local dialog
local function setup()
 if IsValid(dialog) then dialog:MakePopup() return end
 local f=vgui.Create("DFrame")
 dialog=f
 f:SetTitle("MB3D / Random Construct")
 f:SetSize(math.min(540,ScrW()-30),310)
 f:Center()
 f:MakePopup()
 f:SetDeleteOnClose(true)
 local info=vgui.Create("DLabel",f)
 info:SetPos(22,42)
 info:SetSize(f:GetWide()-44,195)
 info:SetWrap(true)
 info:SetContentAlignment(7)
 info:SetText("Choose your startup setup. The game menu requires a one-time loader because Workshop Lua cannot replace the menu entry point.\n\nDownload ZIP: extract the garrysmod folder into the game root. No EXE or PowerShell.\n\nManual code: use if you already have a modified menu.lua.")
 local w=math.floor((f:GetWide()-56)/2)
 local auto=vgui.Create("DButton",f)
 auto:SetPos(22,248)
 auto:SetSize(w,38)
 auto:SetText("Download loader ZIP")
 auto.DoClick=function()
  info:SetText("1. Save Loader.zip.\n2. Close Garry's Mod.\n3. Extract the garrysmod folder into the Garry's Mod game root (Steam > Manage > Browse local files).\n4. Accept replacing the menu file. Start the game.\n\nThis replaces the stock menu entry point; if you use another custom menu, use Manual setup instead.")
  auto:SetText("Download again")
  gui.OpenURL(repo.."/raw/refs/heads/main/Loader.zip")
 end
 local manual=vgui.Create("DButton",f)
 manual:SetPos(34+w,248)
 manual:SetSize(w,38)
 manual:SetText("Manual setup")
 manual.DoClick=function()
  local block=include("mb3/setup.lua")
  if not isstring(block) then info:SetText("Menu code unavailable. Check that the addon is mounted.") return end
  SetClipboardText(block)
  info:SetText("Menu code copied to the clipboard.\n\n1. Close the game and back up garrysmod/lua/menu/menu.lua.\n2. Open that file in a text editor. Review and paste the block once at the end, save and restart Garry's Mod.\n\nTo remove it, delete the block from -- MB3 BEGIN through -- MB3 END.")
  manual:SetText("Copy again")
  auto:SetText("Close")
  auto.DoClick=function() f:Close() end
 end
end
hook.Add("InitPostEntity","MB3_FirstSetup",function()
 if engine.ActiveGamemode()~="sandbox" or installed() or file.Exists(flag,"DATA") or file.Exists("mb3_seen_v3.txt","DATA") then return end
 if file.Exists("mb3_request.txt","DATA") then return end
 setup()
 file.Write("mb3_seen_v3.txt","1")
end)
hook.Add("PopulateToolMenu","MB3_Control",function()
 spawnmenu.AddToolMenuOption("Utilities","User","MB3Settings","MB3","","",function(panel)
  panel:ClearControls()
  panel:Help("MB3D / Random Construct")
  local status=panel:Help("Checking setup...")
  local toggle=panel:Button("Enable background")
  local function update()
   local disabled=file.Exists(flag,"DATA")
   toggle:SetEnabled(installed())
   toggle:SetText(disabled and "Enable background" or "Disable background")
   status:SetText(installed() and (disabled and "Startup disabled" or "Startup enabled") or "Random Construct loader not detected")
  end
  toggle.DoClick=function()
   if file.Exists(flag,"DATA") then file.Delete(flag) else file.Write(flag,"1") end
   update()
  end
  update()
  panel:Help("Randomly selects mounted Construct versions, keeping the same rooftop pose and camera. If only one remaster is available, stock Construct alternates with it. Changes apply on the next launch.")
  if not installed() then panel:Button("Open setup").DoClick=setup end
  panel:Help("Disable the background here before removing MB3. If you want the original menu file back, use Steam Verify integrity of game files.")
  panel:Button("View project on GitHub").DoClick=function() gui.OpenURL(repo) end
  if not file.Exists("maps/gm_construct_rainy.bsp","GAME") then
   panel:Button("Get gm_construct_rainy").DoClick=function() gui.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/?id=3367068498") end
  end
 end)
end)


