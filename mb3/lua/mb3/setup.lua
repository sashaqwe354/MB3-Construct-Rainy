return [===[

-- MB3 BEGIN
do
local function MB3StartMenu()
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
local function start()
 local c=util.JSONToTable(file.Read("cfg/mb3_scene.json","MOD") or '{"map":"gm_construct_rainy"}')
 if not c or not c.map:match("^[%w_%-]+$") then return fail("config") end
 if not file.Exists("lua/mb3/rig.lua","GAME") or not file.Exists("maps/"..c.map..".bsp","GAME") then
  if SysTime()>mountLimit then fail("GMA/BSP") end
  return
 end
 token=c.map.." "..os.time().." "..SysTime()
 write("request",token)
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
  if not IsInGame() and not IsInLoading() then phase="idle" end
 elseif phase=="live" then
  if IsInLoading() or not IsInGame() or read("ended")==token then
   restore("away")
  elseif read("error")==token then fail("client") end
 elseif SysTime()>deadline then fail("timeout")
 elseif phase=="launch" then
  phase="wait"
  RunConsoleCommand("map_background",token:match("^%S+"))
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
 elseif not IsInGame() and not IsInLoading() then restore("idle") end
end)




end
pcall(MB3StartMenu)
end
-- MB3 END
]===]
