-- Fish a Human! P2 · fiches des humains (F05) : traits tires a l'apparition, fiche creee a la capture.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Catalog = require(shared:WaitForChild("Catalog"))
local Config = require(shared:WaitForChild("Config"))
local Biomes = require(shared:WaitForChild("Biomes"))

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

-- Traits visibles avant le lancer (silhouette, etoiles, mutation).
-- species : metier de base, specialisation ou secret (P5) ; regionId : poids de rarete et mutation exclusive.
function HumanFactory.rollTraits(species, regionId)
	regionId = regionId or Biomes.regionOfSpecies(species)
	local region = Biomes.Regions[regionId] or Biomes.Regions.Start
	local job, spec, secret = species, nil, nil
	if Biomes.Specs[species] then
		job, spec = Biomes.Specs[species].Job, species
	elseif Biomes.Secrets[species] then
		job, secret = Biomes.Secrets[species].Job, species
	end
	local rarities = {}
	for i, r in ipairs(Catalog.Rarities) do table.insert(rarities, { Id = r.Id, Weight = region.Rarity[i] or r.Weight }) end
	local mutations = {}
	for _, m in ipairs(Catalog.Mutations) do
		if not m.Region then
			table.insert(mutations, m)
		elseif m.Region == regionId then
			table.insert(mutations, { Id = m.Id, Weight = region.MutationWeight or 5 })
		end
	end
	local t = {
		Job = job, Spec = spec, Secret = secret, Region = regionId,
		Rarity = weighted(rarities).Id,
		Mutation = weighted(mutations).Id,
		Personality = weighted(Catalog.Personalities).Id,
		Aptitude = weighted(Catalog.Aptitudes).Id,
		Size = Catalog.Sizes[rng:NextInteger(1, #Catalog.Sizes)],
	}
	if secret then t.Rarity, t.Mutation, t.Personality, t.Size = "Legendary", "None", "Strong", "Grand" end
	return t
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
		Spec = traits.Spec, -- P5 (nil pour les metiers de base)
		Secret = traits.Secret,
		Region = traits.Region or "Start",
		Origin = (Biomes.Regions[traits.Region or "Start"] or Biomes.Regions.Start).Label,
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
	local def = Biomes.species(f.Secret or f.Spec or "")
	local s = (def and def.Label or Config.Jobs[f.Job].Label) .. " " .. string.rep("★", r and r.Stars or 1)
	if m and m.Id ~= "None" then s ..= " · " .. m.Label end
	return s
end

function HumanFactory.dexKey(f)
	-- compatible avec les anciens profils : metier de base -> "Farmer|None", specialisation -> "Glaciologist|Frost"
	return Biomes.speciesOf(f) .. "|" .. (f.Mutation or "None")
end

-- Validation d'une fiche chargee (donnees corrompues ou anciennes)
function HumanFactory.valid(f)
	return type(f) == "table" and type(f.Id) == "string" and Config.Jobs[f.Job] ~= nil
		and Catalog.find(Catalog.Rarities, f.Rarity) ~= nil and Catalog.find(Catalog.Mutations, f.Mutation) ~= nil
		and (f.Spec == nil or Biomes.Specs[f.Spec] ~= nil) and (f.Secret == nil or Biomes.Secrets[f.Secret] ~= nil)
end

return HumanFactory
