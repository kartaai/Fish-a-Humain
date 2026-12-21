local shared=game.ReplicatedStorage.FishAHuman
local catalog=require(shared.Catalog)
local cc=require(shared.CivCatalog)
local Production={TeamCap=3.5}
function Production.traits(f)
	local r=catalog.find(catalog.Rarities,f.Rarity)
	local m=catalog.find(catalog.Mutations,f.Mutation)
	local a=catalog.find(catalog.Aptitudes,f.Aptitude)
	return (r and r.Mult or 1)*(m and m.Mult or 1)*(a and a.Mult or 1)
end
function Production.efficiency(profile,f)
	local bonus=0
	for key,owned in pairs(profile.Civ and profile.Civ.Techs or {}) do
		if owned and cc.Techs[key] then bonus+=cc.Techs[key].Efficiency or 0 end
	end
	return Production.traits(f)*(1+cc.WorkLevelBonus*(cc.workLevel(f.WorkSeconds)-1))*(1+bonus)
end
function Production.individual(profile,f,base,jobFactor)
	return base*(jobFactor or 1)*Production.efficiency(profile,f)
end
return Production
