if not game.SinglePlayer() then return end
local repo="https://github.com/sashaqwe354/MB3-Construct-Rainy"
local flag="mb3_disabled.txt"
local function installed()
 local text=file.Read("lua/menu/menu.lua","MOD") or ""
 return text:find("local function MB3StartMenu()",1,true) or
  (text:find('include("mb3.lua")',1,true) and file.Exists("lua/menu/mb3.lua","MOD"))
end
local dialog
local function setup()
 if IsValid(dialog) then dialog:MakePopup() return end
 local f=vgui.Create("DFrame")
 dialog=f
 f:SetTitle("MB3  /  Construct Rainy")
 f:SetSize(math.min(540,ScrW()-30),310)
 f:Center()
 f:MakePopup()
 f:SetDeleteOnClose(true)
 local info=vgui.Create("DLabel",f)
 info:SetPos(22,42)
 info:SetSize(f:GetWide()-44,195)
 info:SetWrap(true)
 info:SetContentAlignment(7)
 info:SetText("Want your player model on the main menu? Choose one option.\n\nAutomatic setup (Windows)\nDownload the optional installer from GitHub. You run it once. It backs up and edits the menu file for you.\n\nManual setup\nCopy the included code and paste it into the menu file yourself. No additional download is needed.")
 local w=math.floor((f:GetWide()-56)/2)
 local auto=vgui.Create("DButton",f)
 auto:SetPos(22,248)
 auto:SetSize(w,38)
 auto:SetText("Automatic setup (recommended)")
 auto.DoClick=function()
  info:SetText("1. Allow Steam to open GitHub. Save Loader.zip.\n2. Close Garry's Mod.\n3. Right-click Loader.zip and choose Extract All.\n4. Open the extracted folder. Right-click Setup.ps1 and choose Run with PowerShell. On Windows 11, click Show more options first.\n5. Start Garry's Mod again.\n\nIf your Steam library is on another drive, see README.md for the custom path or use Manual setup.")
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
 if engine.ActiveGamemode()~="sandbox" or installed() or file.Exists(flag,"DATA") or file.Exists("mb3_seen.txt","DATA") then return end
 if file.Exists("mb3_request.txt","DATA") then return end
 setup()
 file.Write("mb3_seen.txt","1")
end)
hook.Add("PopulateToolMenu","MB3_Control",function()
 spawnmenu.AddToolMenuOption("Utilities","User","MB3Settings","MB3","","",function(panel)
  panel:ClearControls()
  panel:Help("MB3 / Construct Rainy")
  local status=panel:Help("Checking setup...")
  local toggle=panel:Button("Enable background")
  local function update()
   local disabled=file.Exists(flag,"DATA")
   toggle:SetText(disabled and "Enable background" or "Disable background")
   status:SetText(installed() and (disabled and "Startup disabled" or "Startup enabled") or "Menu integration not detected")
  end
  toggle.DoClick=function()
   if file.Exists(flag,"DATA") then file.Delete(flag) else file.Write(flag,"1") end
   update()
  end
  update()
  panel:Help("Changes apply on the next launch. If the scene already works, skip setup.")
  if not installed() then panel:Button("Open setup").DoClick=setup end
  panel:Help("To uninstall, remove the block from -- MB3 BEGIN through -- MB3 END, then unsubscribe.")
  panel:Button("View project on GitHub").DoClick=function() gui.OpenURL(repo) end
  if not file.Exists("maps/gm_construct_rainy.bsp","GAME") then
   panel:Button("Get gm_construct_rainy").DoClick=function() gui.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/?id=3367068498") end
  end
 end)
end)


