if not game.SinglePlayer() then return end
local function read(n) return file.Read("mb3_"..n..".txt","DATA") end
local function write(n,v) file.Write("mb3_"..n..".txt",v) end
local function config(n) return util.JSONToTable(file.Read("cfg/"..n,"MOD") or include("mb3/defaults.lua")[n] or "") end
local function value(n) local v=GetConVar(n) return v and v:GetString() or "" end
local function chosen()
 local name=value("cl_playermodel")
 return player_manager.AllValidModels()[name] or (name:lower():match("^models/[%w _%./%-]+%.mdl$") and name)
end
concommand.Add("mb3_camera",function() print(EyePos(),EyeAngles(),LocalPlayer():GetFOV()) end)
concommand.Add("mb3_export",function()
 local e=LocalPlayer():GetEyeTrace().Entity
 if not IsValid(e) or e:GetClass()~="prop_ragdoll" then print("Aim at ragdoll") return end
 local R=include("mb3/rig.lua")
 local nodes,keys=R.sample(e,{})
 if not keys.Pelvis then print("No ValveBiped pelvis") return end
 local pose={bones={},model=e:GetModel(),pelvis=R.pack(keys.Pelvis.base)}
 for _,b in pairs(nodes) do
  local row=R.pack(b.base)
  local p=nodes[b.parent]
  row.parent=p and p.name or false
  row.relative=R.pack(b.rel)
  if not p then pose.root=R.pack(b.base) end
  pose.bones[b.name]=row
 end
 file.Write("mb3_export.json",util.TableToJSON(pose,true))
 print("data/mb3_export.json",pose.model,keys.Pelvis.base:GetTranslation())
end)
local token=read("request") or ""
local map,time=token:match("^(%S+) (%d+)")
if map~=game.GetMap() or math.abs(os.time()-tonumber(time))>90 or read("disabled") then return end
write("owner",token)
local R=include("mb3/rig.lua")
local c,actor,ref,cam,ang,channel
local props,objects,events={},{},{}
local started,ready,drawn,dead=false,false,false,false
local function bind(event,fn)
 events[event]=true
 hook.Add(event,"MB3_Scene",fn)
end
local function remove(e)
 if IsValid(e) then e:Remove() end
 if e then objects[e]=nil end
end
local function finish(err)
 if dead then return end
 dead=true
 for k in pairs(events) do hook.Remove(k,"MB3_Scene") end
 for e in pairs(objects) do remove(e) end
 if IsValid(channel) then channel:Stop() end
 if err then write("report",tostring(err)) write("error",token) else write("ended",token) end
end
bind("ShutDown",function() finish() end)
local function model(path,pos)
 assert(path and file.Exists(path,"GAME") and path:lower():match("^models/.+%.mdl$"),"missing MDL "..tostring(path))
 local e=ClientsideModel(path,RENDERGROUP_OPAQUE)
 assert(IsValid(e),"cannot create "..path)
 objects[e]=true
 e:SetNoDraw(true)
 assert(e:GetModel():lower()==path:lower() and e:GetBoneCount()>0,"invalid "..path)
 e:SetPos(pos)
 e:SetAngles(Angle())
 e:SetIK(false)
 local seq=e:LookupSequence("idle_all_01")
 e:ResetSequence(seq>=0 and seq or 0)
 e:SetCycle(0)
 e:SetPlaybackRate(0)
 return e
end
local fallback="models/player/kleiner.mdl"
local function refresh()
 local report={path=chosen() or value("cl_playermodel")}
 local candidate
 local function build(path,primary)
  candidate=model(path,Vector(unpack(c.pelvis)))
  local e=candidate
  local profile=c.profiles[path:lower()]
  if primary then
   report.profile=profile and path or "default"
   e:SetSkin(math.Clamp(tonumber(value("cl_playerskin")) or 0,0,math.max(0,e:SkinCount()-1)))
   for i,x in ipairs(string.Explode(" ",value("cl_playerbodygroups"))) do
    if i<=e:GetNumBodyGroups() then e:SetBodygroup(i-1,math.Clamp(tonumber(x) or 0,0,math.max(0,e:GetBodygroupCount(i-1)-1))) end
   end
   local color=Vector(value("cl_playercolor"))
   e.GetPlayerColor=function() return color end
  end
  R.solve(e,ref,c,profile or {},primary and report or {})
  for _,mat in ipairs(e:GetMaterials()) do
   if Material(mat):IsError() then
    -- A missing optional skin can be listed even when unused. Inspect only
    -- the active skin and bodygroups, once and only on a material error.
    local mask,unit=0,1
    for i=0,e:GetNumBodyGroups()-1 do
     mask=mask+e:GetBodygroup(i)*unit
     unit=unit*math.max(e:GetBodygroupCount(i),1)
    end
    local meshes=util.GetModelMeshes(path,0,mask,e:GetSkin())
    assert(meshes and #meshes>0,"material "..mat)
    for _,mesh in ipairs(meshes) do
     assert(mesh.material and not Material(mesh.material):IsError(),"active material "..tostring(mesh.material))
    end
    if primary then report.checkedMeshes=#meshes end
    break
   end
  end
 end
 local ok,err=pcall(build,chosen(),true)
 if not ok then
  report.fallback=tostring(err)
  remove(candidate)
  local savedCount=report.count
  build(fallback,false)
  report.count=savedCount
 end
 remove(actor)
 actor=candidate
 report.actual=actor:GetModel()
 write("report",util.TableToJSON(report,true))
end
local function protect(fn)
 local ok,err=pcall(fn)
 if not ok then finish(err) end
end
local last,check="",0
local function signature()
 return table.concat({value("cl_playermodel"),value("cl_playerskin"),value("cl_playerbodygroups"),value("cl_playercolor")},"|")
end
local function init()
 c=assert(config("mb3_scene.json"),"config")
 assert(c.map==map and c.fov>10 and c.fov<160,"camera")
 cam,ang=Vector(unpack(c.camera)),Angle(unpack(c.angles))
 local pose=assert(config(c.pose),"pose")
 local base=model(fallback,cam)
 local source=base
 if pose.model~=fallback and file.Exists(pose.model,"GAME") then source=model(pose.model,cam) end
 ref=R.reference(source,pose)
 if source~=base then remove(source) end
 remove(base)
 for _,p in ipairs(c.props) do
  local e=model(p.model,Vector(unpack(p.pos)))
  e:SetAngles(Angle(unpack(p.ang)))
  table.insert(props,e)
 end
 last=signature()
 refresh()
 started=true
end
bind("InitPostEntity",function() protect(init) end)
bind("CalcView",function()
 if started then
  local f=c.fov
  return {origin=cam,angles=ang,fov=f,drawviewer=false}
 end
end)
for _,h in ipairs({"HUDShouldDraw","PreDrawViewModel","PreDrawPlayerHands","PreDrawPlayer","HUDDrawTargetID"}) do
 local hide=h~="HUDShouldDraw" and h~="HUDDrawTargetID"
 bind(h,function() return hide end)
end
bind("PostDrawOpaqueRenderables",function(depth,sky)
 if depth or sky or not started or EyePos():DistToSqr(cam)>1 then return end
 protect(function()
  for _,e in ipairs(props) do e:DrawModel() end
  actor:DrawModel()
  drawn=true
 end)
end)
local gain,nextPanel=0,0
local function hideClientPanels()
 local root=vgui.GetWorldPanel()
 if not IsValid(root) then return end
 for _,p in ipairs(root:GetChildren()) do
  if p:IsVisible() and (p:GetName()=="NoticePanel" or p:GetName()=="DFrame" or (p:IsPopup() and p.GetTitle)) then
   p:SetVisible(false)
  end
 end
end
bind("PostRender",function()
 if not started then return end
 if SysTime()>nextPanel then
  nextPanel=SysTime()+0.25
  hideClientPanels()
 end
 if drawn and not ready then
  ready=true
  write("ready",token)
  if c.music and c.music~="" then
   sound.PlayFile("sound/"..c.music,"noplay noblock",function(ch)
    if not IsValid(ch) then return end
    if dead then ch:Stop() return end
    channel=ch
    ch:SetVolume(0) ch:EnableLooping(true) ch:Play()
   end)
  end
 end
 if IsValid(channel) then
  gain=math.Approach(gain,gui.IsGameUIVisible() and 1 or 0,RealFrameTime())
  channel:SetVolume(gain*math.Clamp(c.volume or .25,0,1)*(tonumber(value("snd_musicvolume")) or 1))
 end
 if SysTime()>check then
  check=SysTime()+1
  if read("disabled") then finish() return end
  if signature()~=last then last=signature() protect(refresh) end
 end
end)
concommand.Add("mb3_refresh",function() if started and not dead then protect(refresh) end end)
concommand.Add("mb3_check",function() print(read("report")) end)




