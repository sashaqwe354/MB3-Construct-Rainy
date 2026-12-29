return [===[
-- MB3 BEGIN
do
local function MB3StartMenu()
-- MB3D_RANDOM_V3
-- Menu realm only. One request per transition back to idle.
if MB3Boot then return end
MB3Boot=true
local phase,deadline,token,cover,paint,reason="idle",0
local function read(n) return file.Read("mb3_"..n..".txt","DATA") end
local function write(n,v) file.Write("mb3_"..n..".txt",v) end
local function restore(nextState)
 if IsValid(cover) then cover:Remove() end
 if paint and IsValid(pnlMainMenu) then
  pnlMainMenu:Call("if(window.mb3Reset) window.mb3Reset()")
  pnlMainMenu.Paint=paint
  pnlMainMenu.IsInGame=nil
 end
 paint=nil
 phase=nextState
 file.Delete("mb3_request.txt")
end
local function fail(msg)
 local owned=(phase=="live" or phase=="wait") and token and read("owner")==token and read("ended")~=token
 reason=tostring(msg)
 restore("off")
 if owned and IsInGame() and not IsInLoading() then RunConsoleCommand("disconnect") end
end
local mountLimit=SysTime()+90
local catalogDeadline=SysTime()+15
local function chooseMap(allowStock)
 local maps,seen={},{}
 local stock=false
 local function consider(name,searchPath)
  if type(name)~="string" then return end
  local m=name:lower():match("^(gm_construct[%w_ %-]*)%.bsp$") or name:lower():match("^(gm_construct[%w_ %-]*)$")
  if not m or #m>96 or seen[m] then return end
  local path="maps/"..m..".bsp"
  if not file.Exists(path,"GAME") and not (searchPath and file.Exists(path,searchPath)) then return end
  seen[m]=true
  if m=="gm_construct" then stock=true else maps[#maps+1]=m end
 end
 for _,name in ipairs(file.Find("maps/*.bsp","GAME") or {}) do consider(name) end
 -- Stock menu itself enumerates addon-specific paths as well as GAME.
 if engine and type(engine.GetAddons)=="function" then
  local ok,addons=pcall(engine.GetAddons)
  for _,addon in ipairs(ok and addons or {}) do
   if addon.mounted~=false and addon.downloaded~=false and type(addon.title)=="string" then
    local ok2,files=pcall(file.Find,"maps/*.bsp",addon.title)
    for _,name in ipairs(ok2 and files or {}) do consider(name,addon.title) end
   end
  end
 end
 if type(GetMapList)=="function" then
  local ok,categories=pcall(GetMapList)
  if ok and type(categories)=="table" then
   for _,category in pairs(categories) do
    if type(category)=="table" then for _,name in ipairs(category) do consider(name) end end
   end
  end
 end
 -- Explicitly include the authored map if the file enumeration is delayed.
 consider("gm_construct_rainy")
 if #maps==0 then
  if allowStock and (stock or file.Exists("maps/gm_construct.bsp","GAME")) then
   write("catalog","gm_construct")
   return "gm_construct"
  end
  return
 end
 table.sort(maps)
 write("catalog",table.concat(maps,"\n"))
 local last=read("lastmap")
 if #maps==1 and last==maps[1] and (stock or file.Exists("maps/gm_construct.bsp","GAME")) then
  return "gm_construct"
 end
 if #maps>1 then
  for i,m in ipairs(maps) do if m==last then table.remove(maps,i); break end end
 end
 return maps[math.random(#maps)]
end
local function start()
 if not file.Exists("lua/mb3/rig.lua","GAME") then
  if SysTime()>mountLimit then fail("MB3 addon not mounted") end
  return
 end
 local map=chooseMap(SysTime()>=catalogDeadline)
 if not map then
  if SysTime()>mountLimit then fail("no mounted gm_construct map") end
  return
 end
 token=map.."|"..os.time().."|"..SysTime()
 write("request",token)
 write("lastmap",map)
 assert(read("request")==token,"DATA")
 phase="cover"
 deadline=SysTime()+90
 cover=vgui.Create("DPanel",pnlMainMenu)
 cover:SetZPos(32000)
 cover:Dock(FILL)
 cover.Paint=function(_,w,h)
  surface.SetDrawColor(12,16,23,255)
  surface.DrawRect(0,0,w,h)
  if phase=="cover" then phase="launch" end
 end
end
local function step()
 if phase=="off" then return end
 if phase=="idle" and read("disabled") then return fail("disabled") end
 if phase=="idle" then
  if IsInGame() or IsInLoading() then phase="away" return end
  if IsValid(pnlMainMenu) and pnlMainMenu.menuLoaded then start() end
 elseif phase=="away" then
  if not IsInGame() and not IsInLoading() then phase="idle"; mountLimit=SysTime()+90; catalogDeadline=SysTime()+15 end
 elseif phase=="live" then
  if IsInLoading() or not IsInGame() or read("ended")==token then
   restore("away")
  elseif read("error")==token then fail("client") end
 elseif SysTime()>deadline then fail("timeout")
 elseif phase=="launch" then
  phase="wait"
  RunConsoleCommand("map_background",token:match("^([^|]+)|"))
 elseif phase=="wait" then
  if read("error")==token then return fail("client") end
  if IsInGame() and read("ready")==token then
   phase="live"
   file.Delete("mb3_request.txt")
   paint=pnlMainMenu.Paint
   pnlMainMenu:Call([[
SetInGame(false);
(function(){
 if(window.mb3Reset) window.mb3Reset();
 var sel='div.page[ng-controller="ControllerMain"] > div.options > ul > li';
 function center(){
  var rows=document.querySelectorAll(sel), boxes=[];
  Array.prototype.forEach.call(rows,function(r){
   r.style.transform="";
   var a=r.querySelector("a");
   if(a && a.offsetWidth) boxes.push(a.getBoundingClientRect());
  });
  if(!boxes.length) return;
  var logo=rows[0].querySelector("img"), mark=logo && logo.offsetWidth ? logo.getBoundingClientRect() : null;
  var lo=Math.min.apply(null,boxes.map(function(b){return b.left})),
      hi=Math.max.apply(null,boxes.map(function(b){return b.right})),
      dx=Math.round((innerWidth-hi-lo)/2),
      dy=Math.round((innerHeight-(mark ? mark.top : boxes[0].top)-boxes[boxes.length-1].bottom)/2);
  Array.prototype.forEach.call(rows,function(r){r.style.transform="translate("+dx+"px,"+dy+"px)"});
  if(mark) rows[0].style.transform="translate("+Math.round((innerWidth-mark.left-mark.right)/2)+"px,"+dy+"px)";
 }
 var watcher=new MutationObserver(center);
 watcher.observe(document.body,{childList:true,subtree:true,attributes:true,attributeFilter:["class"]});
 addEventListener("resize",center);
 document.addEventListener("load",center,true);
 center();
 window.mb3Reset=function(){
  watcher.disconnect();document.removeEventListener("load",center,true);removeEventListener("resize",center);
  Array.prototype.forEach.call(document.querySelectorAll(sel),function(r){r.style.transform=""});
  delete window.mb3Reset;
 };
})();
]])
   pnlMainMenu.Paint=function() end
   cover:AlphaTo(0,.45,0,function(_,p) if IsValid(p) then p:Remove() end end)
  end
 end
end
timer.Create("MB3_Boot",.2,0,function()
 local ok,e=pcall(step)
 if not ok then fail(e) end
end)
concommand.Add("mb3_status",function() print("MB3",phase,reason,read("report")) end)
concommand.Add("mb3_disable",function() write("disabled","1") fail("disabled") end)
concommand.Add("mb3_reload",function()
 if phase=="live" and not IsInLoading() and read("ended")~=token then
  restore("away")
  RunConsoleCommand("disconnect")
 elseif not IsInGame() and not IsInLoading() then mountLimit=SysTime()+90; catalogDeadline=SysTime()+15; restore("idle") end
end)




end
pcall(MB3StartMenu)
end
-- MB3 END
]===]
