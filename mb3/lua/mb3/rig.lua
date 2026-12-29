local R={}
local names,alias={},{}
local function add(k,a)
 names[#names+1]=k
 alias[("ValveBiped.Bip01_"..k):lower()]=k
 if a then alias[a:lower()]=k end
end
add("Root","root")
add("Pelvis","hips")
add("Spine","spine")
add("Spine1")
add("Spine2","chest")
add("Spine4","upperchest")
add("Neck1","neck")
add("Head1","head")
for _,side in ipairs({"L","R"}) do
 for _,part in ipairs({"Clavicle","UpperArm","Forearm","Hand","Thigh","Calf","Foot","Toe0"}) do
  add(side.."_"..part,part.."_"..side)
 end
end
function R.matrix(p,a)
 local m=Matrix()
 m:SetTranslation(Vector(unpack(p)))
 m:SetAngles(Angle(unpack(a)))
 return m
end
function R.pack(m)
 local p,a=m:GetTranslation(),m:GetAngles()
 return {pos={p.x,p.y,p.z},ang={a.p,a.y,a.r}}
end
local function rot(m)
 local q=Matrix()
 q:SetAngles(m:GetAngles())
 return q
end
function R.sample(e,profile,report)
 e:SetupBones()
 local nodes,keys={},{}
 local extra,found,missing={},{},{}
 for i=0,e:GetBoneCount()-1 do
  local n,m=e:GetBoneName(i),e:GetBoneMatrix(i)
  if m and n and n~="__INVALIDBONE__" then
   -- Resolve the whole skeleton before classifying auxiliary bones.
   local explicit=(profile.aliases or {})[n]
   local k=explicit or alias[n:lower()]
   if (profile.exclude or {})[n] then k=nil end
   local rank=explicit and 3 or (n:lower():find("^valvebiped%.bip01_") and 2 or 1)
   local b={name=n,base=m,parent=e:GetBoneParent(i),id=i,rank=rank}
   nodes[i]=b
   if k then
    local prev=keys[k]
    if not prev or rank>prev.rank then
     keys[k]=b
     b.role=k
     b.ambiguous=false
    elseif rank==prev.rank then
     prev.ambiguous=true
    end
   end
  end
 end
 for i=0,e:GetBoneCount()-1 do
  local b=nodes[i]
  if b then
   if b.role and keys[b.role]==b then
    assert(not b.ambiguous,"ambiguous "..b.role)
    b.key=b.role
    table.insert(found,b.key)
   else
    table.insert(extra,b.name)
   end
  end
 end
 for _,k in ipairs(names) do if not keys[k] then table.insert(missing,k) end end
 if report then
  report.count=e:GetBoneCount()
  report.found=found
  report.missing=missing
  report.extra=extra
 end
 for _,b in pairs(nodes) do
  local p=nodes[b.parent]
  b.rel=p and p.base:GetInverse()*b.base or b.base
 end
 return nodes,keys
end
function R.reference(e,pose)
 local nodes,keys=R.sample(e,{})
 local out={}
 local function visit(b)
  if b.goal then return b.goal end
  local row=pose.bones[b.name]
  local p=nodes[b.parent]
  local parent=p and visit(p) or Matrix()
  b.goal=row and R.matrix(row.pos,row.ang) or parent*b.rel
  if b.key and row then
   out[b.key]={delta=rot(b.goal)*rot(b.base):GetInverse(),base=b.base,goal=b.goal}
  end
  return b.goal
 end
 for _,b in pairs(nodes) do visit(b) end
 assert(out.Pelvis and out.Head1 and out.Spine2,"incomplete pose")
 return out
end
function R.solve(e,ref,c,profile,report)
 local nodes,keys=R.sample(e,profile,report)
 for _,k in ipairs({"Pelvis","Head1","L_Thigh","R_Thigh","L_Calf","R_Calf","L_UpperArm","R_UpperArm","L_Forearm","R_Forearm"}) do
  assert(keys[k] and ref[k],"missing "..k)
 end
 assert(keys.Spine2 or keys.Spine,"torso")
 local yaw=R.matrix({0,0,0},{0,c.yaw,0})
 local goals={}
 local function visit(b)
  if goals[b.id] then return goals[b.id] end
  local p=nodes[b.parent]
  local m=(p and visit(p) or yaw)*b.rel
  local src=ref[b.key]
  if src then
   local d=src.delta
   if b.key~="Pelvis" then
    local a=p
    while a and not ref[a.key] do a=nodes[a.parent] end
    if a then
     local from=rot(ref[a.key].base):GetInverse()*rot(src.base)
     local to=rot(ref[a.key].goal):GetInverse()*rot(src.goal)
     local own=rot(a.base):GetInverse()*rot(b.base)
     local target=rot(visit(a))*own*from:GetInverse()*to
     d=yaw:GetInverse()*target*rot(b.base):GetInverse()
    end
   end
   m:SetAngles((yaw*d*rot(b.base)):GetAngles())
  end
  local correction=(profile.angles or {})[b.key]
  if correction then m=m*R.matrix({0,0,0},correction) end
  goals[b.id]=m
  return m
 end
 for _,b in pairs(nodes) do visit(b) end
 local anchor=Vector(unpack(c.pelvis))
 for _,offset in ipairs({profile.root or {},profile.pelvis or {}}) do
  if #offset==3 then anchor=anchor+yaw*Vector(unpack(offset)) end
 end
 -- Correct only the direction of a segment, preserving its original
 -- twist and every child offset. The chain is solved once at spawn.
 local function turnBranch(root,axis,deg)
  local h=goals[root.id]:GetTranslation()
  local a=Angle()
  a:RotateAroundAxis(axis:GetNormalized(),deg)
  local turn=Matrix()
  turn:SetAngles(a)
  turn:SetTranslation(h-turn*h)
  for i,b in pairs(nodes) do
   local q=b
   while q and q~=root do q=nodes[q.parent] end
   if q then goals[i]=turn*goals[i] end
  end
 end
 local function guide(side,part,tip)
  local k,j=side..part,side..tip
  local bone,child=keys[k],keys[j]
  if not bone or not child or not ref[k] or not ref[j] or (profile.angles or {})[k] then return end
  local p=child
  while p and p~=bone do p=nodes[p.parent] end
  if not p then return end
  local v=(goals[child.id]:GetTranslation()-goals[bone.id]:GetTranslation()):GetNormalized()
  local aim=(yaw*(ref[j].goal:GetTranslation()-ref[k].goal:GetTranslation())):GetNormalized()
  local axis=v:Cross(aim)
  local angle=math.deg(math.acos(math.Clamp(v:Dot(aim),-1,1)))
  if angle>2 and axis:LengthSqr()>0.00001 then
   assert(angle<100,"arm axis "..k)
   turnBranch(bone,axis,angle)
   if report then report[k.."_adjust"]=angle end
  end
 end
 if not profile.noArmGuide then
  for _,side in ipairs({"L_","R_"}) do
   guide(side,"UpperArm","Forearm")
   guide(side,"Forearm","Hand")
  end
 end
 -- Use the seated reference's ankle level as a lower bound. Rotate
 -- the complete leg about its hip so segment lengths cannot change.
 for _,side in ipairs({"L_","R_"}) do
  local hip,foot=keys[side.."Thigh"],keys[side.."Foot"]
  if foot and ref[foot.key] and not profile.noFloor then
   local h=goals[hip.id]:GetTranslation()
   local f=goals[foot.id]:GetTranslation()
   local v=f-h
   local err=(ref[foot.key].goal:GetTranslation()-ref.Pelvis.goal:GetTranslation()).z
     -(f-goals[keys.Pelvis.id]:GetTranslation()).z
   local axis=v:Cross(Vector(0,0,1))
   local ancestor=foot
   while ancestor and ancestor~=hip do ancestor=nodes[ancestor.parent] end
   if ancestor and err>0.6 and axis:Length()>5 then
    local deg=math.min(12,math.deg(math.asin(math.Clamp((v.z+err)/v:Length(),-1,1))-math.asin(math.Clamp(v.z/v:Length(),-1,1))))
    turnBranch(hip,axis,deg)
    if report then report[side.."lift"]=deg end
   end
  end
 end
 local shift=anchor-goals[keys.Pelvis.id]:GetTranslation()
 for i,m in pairs(goals) do
  m:SetTranslation(m:GetTranslation()+shift)
  local b=nodes[i]
  if b.key and ref[b.key] then
   local expected=yaw*(ref[b.key].goal:GetTranslation()-ref.Pelvis.goal:GetTranslation())
   assert(m:GetTranslation():Distance(anchor+expected)<(profile.tolerance or 19),"offset "..b.key)
  end
 end
 e:AddCallback("BuildBonePositions",function(ent)
  for i,m in pairs(goals) do ent:SetBoneMatrix(i,m) end
 end)
 e:InvalidateBoneCache()
 e:SetupBones()
end
return R
