-- Same authored rooftop composition on each Construct version.
-- These installed BSPs were checked: the roof surface is identical at z=2848.
local S={}
local known={
 ["gm_construct"]=true,
 ["gm_construct_rainy"]=true,
 ["gm_construct_twilight"]=true,
 ["gm_construct but drawn in paint"]=true
}
local function translateZ(v,delta) return {v[1],v[2],v[3]+delta} end
local function roof(pos,z,p)
 local tr=util.TraceLine({start=Vector(pos[1],pos[2],z+48),endpos=Vector(pos[1],pos[2],z-48),
  mask=MASK_SOLID_BRUSHONLY or MASK_SOLID,filter=p})
 if tr.Hit and not tr.HitSky and not tr.StartSolid and tr.HitNormal.z>.85 then return tr.HitPos.z end
end
function S.place(c,map,p)
 assert(type(map)=="string" and #map<=96 and map:match("^gm_construct[%w_ %-]*$"),"unsupported scene map")
 if c.map==map then return c end
 local result={}
 for k,v in pairs(c) do result[k]=v end
 result.map=map
 local delta=0
 if not known[map] then
  assert(IsValid(p),"missing local model")
  local expected=tonumber(c.roofZ) or 2848
  local surface=roof(c.pelvis,expected,p)
  assert(surface and math.abs(surface-expected)<=40,"same Construct rooftop not found")
  local cameraRoof=roof(c.camera,expected,p)
  assert(cameraRoof and math.abs(cameraRoof-surface)<=4,"same camera rooftop not found")
  for _,prop in ipairs(c.props or {}) do
   local propRoof=roof(prop.pos,expected,p)
   assert(propRoof and math.abs(propRoof-surface)<=4,"same prop rooftop not found")
  end
  delta=surface-expected
 end
 result.pelvis=translateZ(c.pelvis,delta)
 result.camera=translateZ(c.camera,delta)
 result.props={}
 for _,prop in ipairs(c.props or {}) do
  result.props[#result.props+1]={model=prop.model,pos=translateZ(prop.pos,delta),ang=prop.ang}
 end
 -- No horizontal movement, yaw change, or random scene selection.
 return result
end
return S