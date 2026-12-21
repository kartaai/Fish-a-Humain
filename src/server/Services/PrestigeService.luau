-- Only whitelisted fields leave the server for someone else's collection.
local shared=game.ReplicatedStorage.FishAHuman
local R=require(shared.RarityCatalog)
local M=require(shared.MutationCatalog)
local Config=require(shared.Config)
local S={}
function S.key(f)
	if not M.ById[f.Mutation] then return nil end
	return f.Job.."|"..f.Rarity.."|"..f.Mutation
end
function S.preview(f)
	return {Region=f.Region or "Start",Job=f.Job,FirstName=f.FirstName,SkinId=f.SkinId,Mutation=f.Mutation,Rarity=f.Rarity}
end
-- 24 variantes : region x metier. Found retient chaque couple rarete|mutation deja capture dans ce biome.
function S.variant(p,f,mult)
	p.Variants=p.Variants or {}
	local region=f.Region or "Start"
	local k=region.."|"..f.Job
	local v=p.Variants[k]
	if not v then v={Count=0,Date=f.CaughtAt,Found={}} p.Variants[k]=v end
	v.Count+=1
	if not v.Best or (mult or 0)>v.Best.Mult then v.Best=S.preview(f) v.Best.Region,v.Best.Mult=region,mult or 0 end
	if M.ById[f.Mutation] then
		local pair=f.Rarity.."|"..f.Mutation
		v.Found[pair]=(v.Found[pair] or 0)+1
	end
end
function S.record(p,f,mult)
	S.variant(p,f,mult)
	local k=S.key(f)
	local record=p.Records[f.Job]
	if not record or mult>record.Mult then
		local item=S.preview(f)
		item.Mult=mult
		p.Records[f.Job]=item
	end
	if not k then return false end
	local entry=p.Collection[k]
	if entry then entry.Count+=1 return false end
	entry=S.preview(f)
	entry.Count,entry.Date=1,f.CaughtAt
	p.Collection[k]=entry
	return true
end
function S.stats(p)
	local points,found=0,0
	for _,f in pairs(p.Collection) do
		local r=R.ById[f.Rarity]
		if r then
			found+=1
			points+=math.round(10*r.Mult*M.ById[f.Mutation].Mult)
		end
	end
	return {score=points,found=found,public=p.Public==true,announce=p.Announce~=false,records=p.Records}
end
function S.display(p)
	local list={}
	for _,id in ipairs(p.Showcase) do
		local f=p.Humans[id]
		if f and f.Favorite then table.insert(list,S.preview(f)) end
	end
	return list
end
function S.ranking(sessions,viewer)
	local list={}
	for player,s in pairs(sessions) do
		if s.profile and not s.gone and (player==viewer or s.profile.Public) then
			local stats=S.stats(s.profile)
			table.insert(list,{uid=player.UserId,name=player.DisplayName,score=stats.score,found=stats.found,public=stats.public})
		end
	end
	table.sort(list,function(a,b) return a.score>b.score or (a.score==b.score and a.uid<b.uid) end)
	return list
end
function S.announce(sessions,player,f,remote)
	local r=R.ById[f.Rarity]
	local owner=sessions[player].profile
	if r.Stars<6 or not owner.Public or owner.Announce==false then return end
	local m=M.ById[f.Mutation]
	local message=("%s%s • %s %s • %s"):format(r.Stars==8 and "SECRET DES ABYSSES  ✦  " or "",player.DisplayName,Config.Jobs[f.Job].Label,string.upper(r.Label),m and m.Label or f.Mutation)
	for other,s in pairs(sessions) do
		if other~=player and s.profile and s.profile.Announce~=false then remote:FireClient(other,message) end
	end
end
return S
