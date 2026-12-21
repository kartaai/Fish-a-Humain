local shared=game.ReplicatedStorage.FishAHuman
local R=require(shared.RarityCatalog)
local Service={}
local serial={}
-- Stable initial population across fresh servers in a time window. Rejoining a live
-- server cannot advance a spawn slot. Only population replacement advances it.
function Service.random(region,species)
	local key=region.."/"..species
	serial[key]=(serial[key] or 0)+1
	local seed=math.floor(os.time()/R.Epoch)
	for i=1,#key do seed=(seed*131+key:byte(i))%2147483647 end
	return Random.new((seed+serial[key]*10007)%2147483647)
end
function Service.boost(rank,luck)
	return math.min(R.MaxWeightBoost,1+math.clamp(luck,0,R.MaxLuck)*(rank-1)*.65)
end
function Service.draw(rows,random,bonus)
	local sum=0
	for i,r in ipairs(rows) do sum+=r.Weight*Service.boost(i,bonus or 0) end
	local roll=random:NextNumber()*sum
	for i,r in ipairs(rows) do
		roll-=r.Weight*Service.boost(i,bonus or 0)
		if roll<0 then return r.Id end
	end
	return rows[1].Id
end
return Service
