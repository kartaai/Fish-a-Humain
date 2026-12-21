local s=game.ServerScriptService.FishAHuman.Services
local E=require(s.Exploration)
local Store=require(s.ProfileStore)
local H=require(s.HumanFactory)
local rules=require(s.FishingRules)
local B=require(game.ReplicatedStorage.FishAHuman.Biomes)
local A=require(game.ReplicatedStorage.FishAHuman.Atlas)
local p=Store.newProfile() E.ensure(p)
p.Civ=require(s.Civilization).newCiv(os.time())
local count=0
for i,k in ipairs(A.order) do
 local def=B.Regions[k]
 assert(def.Level==({1,10,20,35})[i])
 if i>1 then assert(not E.canFish(p,k),"opened early") end
 p.Fisher.Level=def.Level p.Civ.Age=def.Age
 assert(E.canFish(p,k),k)
 local jobs={}
 for _,id in ipairs(def.Species) do
  local t=H.rollTraits(id,k)
  assert(t.Region==k)
  jobs[t.Job]=true
  local bait=rules.baitProfile("Pizza",def.Lure,{Farmer=true,Cook=true})
  local diff=rules.difficulty(t,({"Wood","CrystalRod","Liana","Ion"})[i],bait,k)
  assert(diff.Need>0)
  local f=H.makeFiche(t)
  count+=1 p.Humans[f.Id]=f p.Slots[tostring(count)]=f.Id
  E.onCapture(p,k,f,H.multiplier(f),true)
 end
 for _,j in ipairs(require(game.ReplicatedStorage.FishAHuman.Config).JobOrder) do assert(jobs[j],j) end
 p.Explore.Regions[k].Captures=12
end
local v=Store.newProfile() v.Version=5 v.Fisher.Level=8
v=Store.migrate(v) assert(E.canFish(v,"Jungle"))
-- 7.9 : carnet (position verifiee) et 24 variantes
local wreck=A.sites[1]
assert(not E.sight(p,"place",1,wreck.p+Vector3.new(600,0,0)),"trop loin")
assert(E.sight(p,"place",1,wreck.p) and not E.sight(p,"place",1,wreck.p),"une seule fois")
assert(E.sight(p,"animal",21,B.Regions.Ice.Center) and not E.sight(p,"animal",22,B.Regions.Ice.Center),"habitat")
assert(not E.sight(p,"animal",99,wreck.p) and not E.sight(p,"place",.5,wreck.p) and not E.sight(p,"x",1,wreck.p))
assert(#A.animals==25)
local W=Store.newProfile() W.Version=6 W.Variants=nil
for i,k in ipairs(A.order) do for _,id in ipairs(B.Regions[k].Species) do local f=H.makeFiche(H.rollTraits(id,k)) W.Humans[f.Id]=f end end
W=Store.migrate(W)
local n=0 for _ in pairs(W.Variants) do n+=1 end
assert(n==24 and W.Version==7,"variantes "..n)
return {variantes=n,count=count,version=p.Version,legacy=true}
