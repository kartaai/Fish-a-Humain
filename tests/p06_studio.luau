-- Run on the Studio server during Play. Uses synthetic profiles only.
local function migration()
	local sv=game.ServerScriptService.FishAHuman.Services
	local store=require(sv.ProfileStore)
	local factory=require(sv.HumanFactory)
	local civ=require(sv.Civilization)
	local city=require(sv.City)
	local p=store.newProfile()
	p.Version=4 p.Dex={["Cook|Golden"]=4,["Scientist|Frost"]=3,["Worker|None"]=2}
	p.Civ=civ.newCiv(os.time()) p.Civ.Res.Food=314 p.Civ.Age=2 p.Civ.Levels.Restaurant=3
	p.Captures=40 p.Coins=349 p.Districts=5
	for i,k in ipairs({"Common","Rare","Epic","Legendary"}) do
	 local f=factory.makeFiche(factory.rollTraits("Cook"))
	 f.Rarity=k f.Mutation=i==4 and "Golden" or "None" f.FirstName=nil f.SkinId=nil
	 p.Humans[f.Id]=f p.Slots[tostring(i)]=f.Id
	end
	local migrated=store.migrate(p)
	local json=game.HttpService:JSONEncode(migrated)
	local reloaded=store.migrate(game.HttpService:JSONDecode(json))
	for id,f in pairs(migrated.Humans) do local g=reloaded.Humans[id] assert(g.Id==id and f.SkinId==g.SkinId and g.FirstName==f.FirstName and g.Rarity==f.Rarity and g.Mutation==f.Mutation) end
	assert(reloaded.Dex["Cook|Golden"]==5 and reloaded.Dex["Scientist|Frost"]==4 and reloaded.Dex["Worker|None"]==3)
	assert(reloaded.Collection["Cook|Legendary|Golden"].Count==1)
	assert(reloaded.Civ.Age==2 and reloaded.Civ.Res.Food==314 and reloaded.Coins==349 and reloaded.Civ.Levels.Restaurant==3)
	return {version=reloaded.Version,humans=city.counts(reloaded),rate=city.ratePerSecond(reloaded),slots=city.slotCount(reloaded)}
end

local function collection()
	local sv=game.ServerScriptService.FishAHuman.Services
	local store=require(sv.ProfileStore)
	local prestige=require(sv.PrestigeService)
	local factory=require(sv.HumanFactory)
	local prod=require(sv.Production)
	local config=require(game.ReplicatedStorage.FishAHuman.Config)
	local rc=require(game.ReplicatedStorage.FishAHuman.RarityCatalog)
	local mc=require(game.ReplicatedStorage.FishAHuman.MutationCatalog)
	local p,q=store.newProfile(),store.newProfile()
	local x,y={UserId=51,DisplayName="A"},{UserId=52,DisplayName="B"}
	local live={[x]={profile=p},[y]={profile=q}}
	local f=factory.makeFiche(factory.rollTraits("Cook"))
	local base
	for _,job in ipairs(config.JobOrder) do
	for _,r in ipairs(rc.List) do
	for _,m in ipairs(mc.List) do
	 f.Job,f.Mutation,f.Rarity=job,m.Id,r.Id
	 local mult=prod.individual(p,f,1,1)
	 base=base or mult
	 assert(math.abs(mult/base-r.Mult*m.Mult)<.00001)
	 assert(prestige.record(p,f,mult))
	end end end
	assert(prestige.stats(p).found==384)
	assert(#prestige.ranking(live,y)==1)
	local count=0 local channel={FireClient=function(_,other) assert(other==y) count+=1 end}
	prestige.announce(live,x,f,channel) assert(count==0)
	p.Public=true
	assert(#prestige.ranking(live,y)==2)
	prestige.announce(live,x,f,channel) assert(count==1)
	q.Announce=false
	prestige.announce(live,x,f,channel) assert(count==1)
	return {checks="OK",found=prestige.stats(p).found,bytes=#game.HttpService:JSONEncode(p)}
end
return {migration=migration(),collection=collection()}
