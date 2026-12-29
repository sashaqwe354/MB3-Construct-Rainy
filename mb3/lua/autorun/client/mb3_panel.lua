if not game.SinglePlayer() then return end
local repo = "https://github.com/sashaqwe354/MB3-Construct-Rainy" -- Set only after the owner has published the repository.
local flag = "mb3_disabled.txt"
local function present(path)
 return file.Exists(path,"MOD")
end
local function installed()
 return present("lua/menu/mb3.lua") and present("cfg/mb3_scene.json")
  and present("cfg/mb3_pose.json")
  and (file.Read("lua/menu/menu.lua","MOD") or ""):find('include("mb3.lua")',1,true) ~= nil
end
local function link(panel,label,url)
 local btn=panel:Button(label)
 btn.DoClick=function() gui.OpenURL(url) end
 return btn
end
hook.Add("PopulateToolMenu","MB3_Control",function()
 spawnmenu.AddToolMenuOption("Utilities","User","MB3Settings","MB3","","",function(panel)
  panel:ClearControls()
  panel:Help("MB3  /  Construct Rainy")
  local status=panel:Help("Проверка установки…")
  local toggle=panel:Button("Включить фон")
  local function update()
   local ok=installed()
   local disabled=file.Exists(flag,"DATA")
   toggle:SetEnabled(ok)
   toggle:SetText(disabled and "Включить фон" or "Отключить фон")
   status:SetText(ok and (disabled and "Автозапуск выключен" or "Автозапуск включён") or "Компонент меню не найден")
   status:SizeToContentsY()
  end
  toggle.DoClick=function()
   if not installed() then update() return end
   if file.Exists(flag,"DATA") then file.Delete(flag) else file.Write(flag,"1") end
   update()
  end
  update()
  panel:Help("Изменения вступят в силу при следующем запуске Garry’s Mod.")
  if not installed() then
   panel:Help("Для первого запуска закройте игру и один раз запустите Setup.ps1 из папки Loader. Установщик сохраняет копию menu.lua и добавляет вызов MB3.")
  end
  if repo:match("^https://github%.com/[%w%-]+/[%w%._%-]+$") then
   link(panel,"Инструкция и код на GitHub",repo)
  else
   panel:Help("Страница GitHub ещё не опубликована.")
  end
  if not file.Exists("maps/gm_construct_rainy.bsp","GAME") then
   link(panel,"Карта Construct Rainy в Steam","https://steamcommunity.com/sharedfiles/filedetails/?id=3367068498")
  end
 end)
end)
