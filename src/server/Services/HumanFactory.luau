-- Fish a Human! P2 · fiches des humains (F05) : traits tires a l'apparition, fiche creee a la capture.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Catalog = require(shared:WaitForChild("Catalog"))
local Config = require(shared:WaitForChild("Config"))

local HumanFactory = {}
local rng = Random.new()

local function weighted(list)
	local total = 0
	for _, e in ipairs(list) do total += e.Weight end
	local roll = rng:NextNumber() * total
	for _, e in ipairs(list) do
		roll -= e.Weight
		if roll <= 0 then return e end
	end
	return list[#list]
end

-- Traits visibles avant le lancer (silhouette, etoiles, mutation)
function HumanFactory.rollTraits(job)
	return {
		Job = job,
		Rarity = weighted(Catalog.Rarities).Id,
		Mutation = weighted(Catalog.Mutations).Id,
		Personality = weighted(Catalog.Personalities).Id,
		Aptitude = weighted(Catalog.Aptitudes).Id,
		Size = Catalog.Sizes[rng:NextInteger(1, #Catalog.Sizes)],
	}
end

-- Fiche serialisable (DataStore) : uniquement des chaines et des nombres
function HumanFactory.makeFiche(traits)
	return {
		Id = HttpService:GenerateGUID(false),
		Job = traits.Job,
		Rarity = traits.Rarity,
		Mutation = traits.Mutation,
		Personality = traits.Personality,
		Aptitude = traits.Aptitude,
		Size = traits.Size,
		Origin = "Plage",
		CaughtAt = os.time(),
	}
end

function HumanFactory.multiplier(f)
	local r = Catalog.find(Catalog.Rarities, f.Rarity)
	local m = Catalog.find(Catalog.Mutations, f.Mutation)
	local a = Catalog.find(Catalog.Aptitudes, f.Aptitude)
	return (r and r.Mult or 1) * (m and m.Mult or 1) * (a and a.Mult or 1)
end

function HumanFactory.title(f)
	local r = Catalog.find(Catalog.Rarities, f.Rarity)
	local m = Catalog.find(Catalog.Mutations, f.Mutation)
	local s = Config.Jobs[f.Job].Label .. " " .. string.rep("★", r and r.Stars or 1)
	if m and m.Id ~= "None" then s ..= " · " .. m.Label end
	return s
end

function HumanFactory.dexKey(f)
	return f.Job .. "|" .. (f.Mutation or "None")
end

-- Validation d'une fiche chargee (donnees corrompues ou anciennes)
function HumanFactory.valid(f)
	return type(f) == "table" and type(f.Id) == "string" and Config.Jobs[f.Job] ~= nil
		and Catalog.find(Catalog.Rarities, f.Rarity) ~= nil and Catalog.find(Catalog.Mutations, f.Mutation) ~= nil
end

return HumanFactory
