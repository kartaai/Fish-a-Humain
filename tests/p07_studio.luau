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
return {count=count,version=p.Version,legacy=true}
