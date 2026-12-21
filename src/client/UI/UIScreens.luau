-- Fish a Human! · UIScreens : contenu des sous-menus (Pêche, Ville, Civilisation, Boutique, Exploration, HumanDex).
-- Chaque ecran : title, icon, tabs(p), info(p), render(tab, p, ui). Uniquement les donnees reelles du profil serveur ;
-- chaque bouton appelle la meme requete serveur que l'ancienne interface (aucune regle cote client).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Catalog = require(shared:WaitForChild("Catalog"))
local FC = require(shared:WaitForChild("FishingCatalog"))
local CC = require(shared:WaitForChild("CivCatalog"))
local Biomes = require(shared:WaitForChild("Biomes"))
local Explorer = require(script.Parent:WaitForChild("Explorer"))
local T = require(script.Parent.UITheme)
local I = require(script.Parent.UIIcons)
local Preferences = require(script.Parent.Preferences)

local H = T.Hex
local S = {}
local Album=require(script.Parent.Collection)

local function hex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255))
end
local function rarityColor(id)
	local r = Catalog.find(Catalog.Rarities, id)
	return r and r.Accent or T.White
end
local function jobLabel(job)
	return Config.Jobs[job] and Config.Jobs[job].Label or job
end
local function mmss(sec)
	sec = math.max(0, math.floor(sec))
	return ("%d:%02d"):format(sec // 60, sec % 60)
end
local function color(hexColor, text)
	return ("<font color='%s'>%s</font>"):format(hexColor, text)
end
local function tabsOf(list)
	local out = {}
	for _, t in ipairs(list) do
		table.insert(out, type(t) == "table" and t or { key = t, label = t })
	end
	return out
end
S.tabsOf = tabsOf

-- ===== Lignes partagees (Pêche et Boutique) =====
local ROD_TINT = {
	Wood = Color3.fromRGB(177, 123, 80), Reinforced = Color3.fromRGB(213, 171, 106),
	Pro = T.Turq, Carbon = Color3.fromRGB(131, 165, 189), Precision = T.Green,
	Abyss = Color3.fromRGB(155, 110, 231), Legend = T.Yellow,
}
local function rodRows(ui, p)
	for _, rod in ipairs(p.rods) do
		local def = FC.Rods[rod.Id]
		local action
		if rod.Equipped then
			action = { text = "Équipée", style = "turq" }
		elseif rod.Owned then
			action = { text = "Équiper", style = "yellow", fn = function() ui.req("equipRod", rod.Id) end }
		elseif rod.Locked then
			action = { text = "Niveau " .. def.Level, style = "grey", lock = true }
		else
			action = { text = "Acheter " .. def.Price, style = p.coins >= def.Price and "yellow" or "grey", fn = function() ui.req("buyRod", rod.Id) end }
		end
		local stats = {}
		for _, k in ipairs(FC.StatOrder) do table.insert(stats, FC.StatLabels[k] .. " " .. def[k]) end
		ui.row({
			icon = "Peche", previewTint = ROD_TINT[rod.Id], title = def.Label,
			sub = (rod.Owned and "Possédée • " or "") .. "Niveau " .. def.Level .. "\n" .. table.concat(stats, " · "),
			actions = { action },
		})
	end
end

local function consumableRows(ui, p)
	for _, cs in ipairs(p.consumables) do
		local def = FC.Consumables[cs.Id]
		local actions
		if cs.Locked then
			actions = { { text = "Niveau " .. def.Level, style = "grey", lock = true } }
		else
			local ready = p.special == cs.Id
			actions = {
				{ text = ready and "Prêt" or "Utiliser", style = (cs.Count > 0 and not ready) and "turq" or "grey", fn = not ready and function() ui.req("equipSpecial", cs.Id) end or nil },
				{ text = "Acheter " .. def.Price, style = p.coins >= def.Price and "yellow" or "grey", fn = function() ui.req("buyConsumable", cs.Id) end },
			}
		end
		ui.row({ icon = "Fiole", title = ("%s ×%d"):format(def.Label, cs.Count), sub = def.Hint, actions = actions, actionWidth = 130 })
	end
end

-- ===== PÊCHE =====
S.Peche = {
	title = "Pêche", icon = "Peche",
	tabs = function() return tabsOf({ "Missions", "Cannes", "Appâts spéciaux", "Statistiques" }) end,
	info = function(p)
		local f = p.fisher
		return ("Niv. %d • %d / %d XP"):format(f.Level, f.XP, f.Next)
	end,
	render = function(tab, p, ui)
		if tab == "Missions" then
			for _, m in ipairs(p.missions) do
				local bait = (m.Kind == "CatchJob" and Config.Jobs[m.Target] and Config.Jobs[m.Target].Bait) or (m.Kind == "UseBait" and m.Target) or nil
				local icon = bait and I.Bait[bait] or (m.Kind == "Perfect" and "Poisson") or "Peche"
				local actions = {}
				if bait then table.insert(actions, { text = "Voir l'appât", style = "yellow", fn = function() ui.openBait() end }) end
				table.insert(actions, {
					text = "Changer • " .. FC.MissionRerollPrice, style = p.coins >= FC.MissionRerollPrice and "turq" or "grey",
					fn = function() ui.req("rerollMission", m.Id) end,
				})
				ui.row({ icon = icon, title = m.Text, sub = ("%d / %d • %d coquillages et %d XP"):format(m.Progress, m.Count, m.Coins, m.XP),
					progress = m.Progress / math.max(m.Count, 1), actions = actions, actionWidth = 140 })
			end
			if #p.missions == 0 then ui.note("Aucune mission pour l'instant.") end
		elseif tab == "Cannes" then
			ui.note("Canne équipée : " .. p.rod)
			rodRows(ui, p)
		elseif tab == "Appâts spéciaux" then
			ui.note("Un appât spécial est consommé à la morsure ; il remplace l'appât de base tant qu'il est prêt.")
			consumableRows(ui, p)
		else
			local s = p.stats
			ui.row({ icon = "Poisson", title = ("Captures : %d"):format(s.Captures), sub = ("Parfaites %d • série record %d • mutés %d"):format(s.Perfect, s.BestPerfectStreak, s.Mutations) })
			ui.row({
				icon = "Coquillage", title = "Meilleure rareté : " .. (s.BestStars > 0 and string.rep("★", s.BestStars) or "-"),
				sub = ("Meilleur multiplicateur ×%.2f • prise la plus rapide %s"):format(s.BestMult, s.FastestCatch > 0 and (s.FastestCatch .. " s") or "-"),
			})
			ui.row({ icon = "Peche", title = "Incidents", sub = ("Casses %d • fuites %d • refus %d"):format(s.Breaks, s.Escapes, s.Refusals) })
		end
	end,
}

-- ===== VILLE =====
local BUILDING_ICON = { Restaurant = "Poele", Chantier = "Marteau", Labo = "Lunettes" }
local function humanSub(h)
	local pers = Catalog.find(Catalog.Personalities, h.Personality)
	local apt = Catalog.find(Catalog.Aptitudes, h.Aptitude)
	return ("%s • %s • %s • ×%.2f%s"):format(pers and pers.Label or "", apt and apt.Label or "", tostring(h.Size), h.Mult, h.Slot and (" • Maison " .. h.Slot) or "")
end
S.Ville = {
	title = "Ville", icon = "Ville",
	tabs = function(p)
		return { { key = "Habitants", label = ("Habitants %d/%d"):format(p.installed, p.slots) }, { key = "Reserve", label = "Réserve " .. p.reserve }, { key = "Batiments", label = "Bâtiments" } }
	end,
	info = function(p) return ("%.1f coquillages/min"):format(p.rate) end,
	render = function(tab, p, ui)
		if tab == "Habitants" then
			local n = 0
			for _, h in ipairs(p.humans) do
				if h.Slot then
					n += 1
					ui.row({ icon = I.forJob(h.Job), rarityColor = rarityColor(h.Rarity), title = color(hex(rarityColor(h.Rarity)), h.Title), sub = humanSub(h), actions = { { text = "Retirer", style = "turq", fn = function() ui.req("remove", h.Id) end } } })
				end
			end
			if n == 0 then ui.note("Aucun habitant installé : pêche un humain sur la plage !") end
		elseif tab == "Reserve" then
			if p.reserve > 0 then
				ui.row({ icon = "MaVille", title = "Réserve", sub = ("%d humain%s en attente • %d/%d places occupées"):format(p.reserve, p.reserve > 1 and "s" or "", p.installed, p.slots),
					actions = { { text = "Tout installer", style = "yellow", fn = function() ui.req("installAll") end } } })
			else
				ui.note("La réserve est vide.")
			end
			for _, h in ipairs(p.humans) do
				if not h.Slot then
					ui.row({ icon = I.forJob(h.Job), rarityColor = rarityColor(h.Rarity), title = color(hex(rarityColor(h.Rarity)), h.Title), sub = humanSub(h), actionWidth = 120, actions = {
						{ text = "Installer", style = "yellow", fn = function() ui.req("install", h.Id) end },
						{ text = (h.Locked or h.Favorite) and "Protégé" or "Relâcher", style = (h.Locked or h.Favorite) and "grey" or "red", fn = function() if h.Locked or h.Favorite then ui.openScreen("HumanDex","Vitrine") else ui.req("release", h.Id) end end },
					} })
				end
			end
		else
			for _, b in ipairs(p.buildings) do
				local status
				if b.Active then
					status = color(H.Green, "Actif") .. (" • %d/min × %.2f • %s"):format(b.PerMinute, b.Mult, b.Effect)
				else
					local miss = {}
					for _, job in ipairs(b.Missing) do
						local jd = Config.Jobs[job]
						table.insert(miss, jd.Label .. " (appât " .. Config.Baits[jd.Bait].Label .. ")")
					end
					status = color(H.Red, "Manque ") .. table.concat(miss, ", ")
				end
				ui.row({ icon = BUILDING_ICON[b.Id] or "Ville", title = b.Label, sub = status })
			end
		end
	end,
}

-- ===== CIVILISATION =====
S.Civilisation = {
	title = "Civilisation", icon = "Civilisation",
	tabs = function() return tabsOf({ "Bâtiments", "Technologies", "Fabrication", "Habitants" }) end,
	info = function(p) local c = p.civ return ("Âge %d/%d • %s"):format(c.Age, c.MaxAge, c.AgeLabel) end,
	render = function(tab, p, ui)
		local c = p.civ
		if tab == "Bâtiments" then
			local resourceIcons = { Food = "Pizza", Materials = "Marteau", Energy = "Fiole", Research = "Plans" }
			local resources = { { name = "Coquillages", icon = "Coquillage", value = p.coins, color = T.Yellow } }
			for _, res in ipairs(c.Resources) do
				table.insert(resources, { name = CC.Resources[res.Id].Short, icon = resourceIcons[res.Id] or "Civilisation",
					value = res.Amount, detail = "+" .. tostring(res.PerMinute) .. "/min" })
			end
			ui.stats(resources)
			ui.note(("Stockage max %d par ressource • %d habitants actifs"):format(c.Storage, c.Workers), 24, T.Muted)
			for _, e in ipairs(c.Events) do
				ui.row({ icon = "Marteau", title = e.Label, sub = ("%s%s • %s"):format(e.Text, e.Building and (" (" .. e.Building .. ")") or "", mmss(e.Left)),
					actions = e.Repair and { { text = "Réparer " .. e.Repair, style = "yellow", fn = function() ui.req("civRepair") end } } or nil })
			end
			local n = c.Next
			if n then
				local techs = {}
				for _, t in ipairs(n.Techs) do table.insert(techs, color(t.Done and H.Green or H.Red, t.Label)) end
				local cost = {}
				for _, k in ipairs({ "Coins", "Food", "Materials", "Energy", "Research" }) do
					if n.Cost[k] then table.insert(cost, n.Cost[k] .. " " .. CC.Resources[k].Short) end
				end
				local ok = n.CostOk and n.TechsOk and n.Workers >= n.WorkersNeed
				ui.row({
					icon = "Civilisation", title = ("Prochain âge : %s"):format(n.Label), height = 74, progress = n.Workers / math.max(n.WorkersNeed, 1),
					sub = color(n.Workers >= n.WorkersNeed and H.Green or H.Red, ("%d / %d habitants actifs"):format(n.Workers, n.WorkersNeed)) .. " • " .. table.concat(techs, ", ") .. "\n" .. table.concat(cost, " · "),
					actions = { { text = ok and "Passer l'âge" or "Voir les conditions", style = ok and "yellow" or "grey", fn = function() ui.req("civAdvance") end } },
				})
			end
			for _, b in ipairs(c.Buildings) do
				local state
				if b.Level == 0 then
					state = "non construit"
				elseif b.Broken then
					state = color(H.Red, "en panne")
				elseif b.Staffed then
					state = color(H.Green, "Actif")
				else
					local miss = {}
					for _, j in ipairs(b.Missing or {}) do table.insert(miss, jobLabel(j)) end
					state = color(H.Red, "manque " .. (#miss > 0 and table.concat(miss, " ou ") or "ses deux métiers"))
				end
				local action
				if b.Locked then
					action = { text = b.Age > c.Age and ("Âge " .. b.Age) or "À ouvrir", style = "grey", lock = true }
				elseif b.Cost then
					action = { text = (b.Level == 0 and "Bâtir " or "Améliorer ") .. b.Cost, style = b.CanPay and "turq" or "grey", fn = function() ui.req("civBuild", b.Id) end }
				else
					action = { text = "Niveau max", style = "grey" }
				end
				ui.row({ icon = "Civilisation", title = b.Label, sub = ("Niveau %d/%d • %s\n%s"):format(b.Level, b.Max, state, b.Effect), actions = { action }, actionWidth = 180 })
			end
		elseif tab == "Technologies" then
			for _, t in ipairs(c.Techs) do
				local action
				if t.Done then
					action = { text = "Découverte", style = "turq" }
				elseif t.Locked then
					action = { text = "Âge " .. t.Age, style = "grey", lock = true }
				else
					action = { text = t.Cost, style = t.CanPay and "yellow" or "grey", fn = function() ui.req("civResearch", t.Id) end }
				end
				ui.row({ icon = "Plans", title = t.Label, sub = ("Âge %d • %s"):format(t.Age, t.Effect), actions = { action }, actionWidth = 180 })
			end
		elseif tab == "Fabrication" then
			ui.note(c.CraftSlots > 0 and ("Fabrications en cours (%d/%d)"):format(#c.Crafts, c.CraftSlots) or "Construis la Manufacture d'appâts (âge 2) pour fabriquer.")
			local ready = false
			for _, j in ipairs(c.Crafts) do
				ready = ready or j.Left <= 0
				ui.row({ icon = "Fiole", title = ("%d %s"):format(j.Count, FC.Consumables[j.Item].Label), sub = j.Left <= 0 and color(H.Green, "Prêt") or ("Encore " .. mmss(j.Left)) })
			end
			if #c.Crafts > 0 then
				ui.row({ icon = "Coquillage", title = "Récupérer", sub = "Les appâts prêts rejoignent l'inventaire de pêche.",
					actions = { { text = "Récupérer", style = ready and "yellow" or "grey", fn = function() ui.req("civCollect") end } } })
			end
			ui.note("Recettes")
			for _, rc in ipairs(c.Recipes) do
				ui.row({
					icon = "Fiole", title = ("%d %s"):format(rc.Count, FC.Consumables[rc.Item].Label),
					sub = ("%s • %s\n%s"):format(rc.Cost, mmss(rc.Seconds), rc.Lock and color(H.Red, rc.Lock) or FC.Consumables[rc.Item].Hint),
					actions = { { text = "Fabriquer", style = (not rc.Lock and rc.CanPay) and "yellow" or "grey", fn = function() ui.req("civCraft", rc.Id) end } },
				})
			end
		else
			ui.note(("Bonus de pêche : +%d m de visée • +%.1f s de ligne • +%d %% de rareté"):format(c.Fishing.Notice, c.Fishing.LineTime, math.floor(c.Fishing.Luck * 100)))
			if #c.People == 0 then ui.note("Aucun habitant installé : installe tes prises dans Ville.") end
			for _, h in ipairs(c.People) do
				local stars = Catalog.find(Catalog.Rarities, h.Rarity)
				ui.row({
					icon = I.forJob(h.Job),
					title = (h.Name and (h.Name .. " (" .. jobLabel(h.Job) .. ")") or jobLabel(h.Job)) .. " " .. color(hex(rarityColor(h.Rarity)), string.rep("★", stars and stars.Stars or 1)),
					sub = ("Niveau %d%s%s\nEfficacité ×%.2f • +%.1f %s/min • %s"):format(h.Level, h.NextIn and (" (prochain dans " .. h.NextIn .. " min)") or " (max)",
						h.Mutation ~= "None" and (" • " .. (h.MutationLabel or h.Mutation)) or "", h.Eff, h.Contribution, CC.Resources[h.Resource].Short, h.SpecText or CC.Work[h.Job].Spec),
					height = 74,
				})
			end
		end
	end,
}

-- ===== BOUTIQUE =====
S.Boutique = {
	title = "Boutique", icon = "Boutique",
	tabs = function() return tabsOf({ "Cannes", "Quartiers", "Décorations", "Appâts spéciaux" }) end,
	info = function(p) return color(H.Yellow, p.coins .. " coquillages") end,
	render = function(tab, p, ui)
		if tab == "Cannes" then
			rodRows(ui, p)
		elseif tab == "Quartiers" then
			if p.nextDistrict then
				ui.row({ icon = "MaVille", title = p.nextDistrict, sub = ("+6 places • %d/%d places actuellement"):format(p.installed, p.slots),
					actions = { { text = "Acheter " .. p.districtPrice, style = p.coins >= p.districtPrice and "yellow" or "grey", fn = function() ui.req("buyDistrict") end } } })
			else
				ui.note(("Tous les quartiers sont construits (%d places)."):format(p.slots))
			end
			ui.note("Sauvegarde : " .. (p.saveMode == "datastore" and "active" or p.saveMode == "memory" and "mémoire du serveur (place non publiée)" or "désactivée"), 24, T.Muted)
		elseif tab == "Décorations" then
			ui.note(("Emplacements utilisés : %d / %d"):format(p.decor, p.decorMax))
			for _, id in ipairs(Catalog.DecorOrder) do
				local def = Catalog.Decorations[id]
				ui.row({ icon = "Plage", title = def.Label, sub = "Décoration de ta ville",
					actions = { { text = "Acheter " .. def.Price, style = p.coins >= def.Price and "yellow" or "grey", fn = function() ui.req("buyDecor", id) end } } })
			end
		else
			consumableRows(ui, p)
		end
	end,
}

-- ===== EXPLORATION =====
S.Exploration = {
	title = "Exploration", icon = "Exploration",
	tabs = function() return tabsOf({ "Biomes", "Fiches", "Carnet", "Carte", { key = "Voyages", label = "Voyages" }, "Succès" }) end,
	info = function(p)
		local ex = p.explore
		if not ex then return "" end
		return ("Explorateur niv. %d%s"):format(ex.Level, ex.Level < ex.Max and (" • " .. ex.XP .. "/" .. ex.Next .. " XP") or " (max)")
	end,
	render = function(tab, p, ui)
		local ex = p.explore
		if not ex then
			ui.note("Chargement…")
			return
		end
		if tab == "Fiches" then Explorer.sheet(p, ui)
		elseif tab == "Carnet" then Explorer.journal(p, ui)
		elseif tab == "Biomes" then
			for i, ri in ipairs(ex.Regions) do
				local r = Biomes.Regions[ri.Id]
				local status = not ri.Discovered and "Non découverte" or (ri.CanFish and "Accessible" or color(H.Red, "Pêche verrouillée"))
				local action
				if not ri.Discovered then
					action = { text = "Découvrir", style = "turq", fn = function() ui.setDestination(ri.Id) end }
				elseif ri.CanTravel then
					action = { text = "Rejoindre", style = "turq", fn = function() ui.travel(ri.Id) end }
				else
					action = { text = "Voir la carte", style = "yellow", fn = function() ui.openMap(ri.Id) end }
				end
				local sheet = Explorer.hasSheet(ri.Id) and { text = "Fiche", style = "card", fn = function() Explorer.region = ri.Id ui.openScreen("Exploration", "Fiches") end } or nil
				local objectives = {}
				if ri.Discovered then
					for _, o in ipairs(ri.Objectives) do
						table.insert(objectives, color(o.Done and H.Green or H.Muted, o.Text .. (o.Progress and (" " .. o.Progress) or "")))
					end
				end
				ui.row({
					icon = ri.Id == "Start" and "Plage" or "Carte", title = ri.Discovered and r.Label or "???", height = ri.Discovered and 74 or 66,
					sub = ("Biome %02d • %s • %d %% • %s"):format(i, status, ri.Completion, ri.Conditions) .. (#objectives > 0 and ("\n" .. table.concat(objectives, " · ")) or ""),
					actionWidth = 128, actions = sheet and { sheet, action } or { action },
				})
			end
		elseif tab == "Voyages" then
			local d = ui.distanceToCity()
			ui.row({ icon = "MaVille", title = "Ma ville", sub = d and ("Terrarium • %d m"):format(d) or "Aucune parcelle libre sur ce serveur",
				actions = d and { { text = "Rejoindre", style = "yellow", fn = function() ui.travel("city") end } } or nil })
			for _, ri in ipairs(ex.Regions) do
				if ri.Discovered then
					ui.row({ icon = ri.Id == "Start" and "Plage" or "Carte", title = Biomes.Regions[ri.Id].Label, sub = Biomes.Regions[ri.Id].Text,
						actions = { { text = ri.CanTravel and "Rejoindre" or "Verrouillé", style = ri.CanTravel and "turq" or "grey", lock = not ri.CanTravel, fn = ri.CanTravel and function() ui.travel(ri.Id) end or nil } } })
				end
			end
		else
			ui.note(("Nage : vitesse %d • sprint %d • endurance %d • distance nagée %d m"):format(ex.Swim.Speed, ex.Swim.SprintSpeed, ex.Swim.Stamina, ex.Distance))
			for _, a in ipairs(ex.Achievements) do
				local def = Biomes.Achievements[a.Id]
				ui.row({ icon = "Coquillage", title = def.Label, sub = def.Text, actions = a.Done and { { text = "Obtenu", style = "turq" } } or nil })
			end
		end
	end,
}

-- ===== HUMANDEX =====
local dexFilters = { Region = 0, Job = 0, Rarity = 0 }
local selectedSpecies
local SIZE_LABEL = { "Petit", "Moyen", "Grand" }
local function cycleOptions(kind)
	if kind == "Region" then return Biomes.Order end
	if kind == "Job" then return Config.JobOrder end
	local out = {}
	for _, x in ipairs(Catalog.Rarities) do table.insert(out, x.Id) end
	return out
end
local function filterLabel(kind)
	local v = cycleOptions(kind)[dexFilters[kind]]
	local names = { Region = "Région", Job = "Métier", Rarity = "Rareté" }
	if not v then return names[kind] .. " : toutes" end
	if kind == "Region" then return Biomes.Regions[v].Short end
	if kind == "Job" then return Config.Jobs[v].Label end
	local def = Catalog.find(Catalog.Rarities, v)
	return def and def.Label or v
end
local function bestBait(def, sp)
	if not def then return Config.Jobs[sp].Bait end
	local best
	for id, v in pairs(def.Baits or {}) do
		if v >= 1 then best = id end
	end
	return best or Config.Jobs[def.Job].Bait
end
S.HumanDex = {
	title = "HumanDex", icon = "HumanDex",
	tabs = function() return tabsOf({"Album","Variantes","Vitrine","Records","Prestige","Régions"}) end,
	info = function(p)
		local n=p.prestige.found
		return ("%d / 384   •   %.2f %%"):format(n,n/3.84)
	end,
	render = function(tab,p,ui)
		if tab~="Régions" then return Album.render(tab,p,ui) end
		local types={"None","Golden","Giant","Rainbow","Region"}
		local labels={"Normale","Dorée","Géante","Arc-en-ciel","Régionale"}
		ui.chips(types,function(v) return labels[table.find(types,v)] end,function(v) return v==(dexFilters.tab or "None") end,
			function(v) dexFilters.tab=v ui.redraw() end)
		tab=dexFilters.tab or "None"
		ui.chips({ "Region", "Job", "Rarity" }, filterLabel, function(kind) return dexFilters[kind] > 0 end, function(kind)
			dexFilters[kind] = (dexFilters[kind] + 1) % (#cycleOptions(kind) + 1)
			ui.redraw()
		end)
		local fRegion, fJob = cycleOptions("Region")[dexFilters.Region], cycleOptions("Job")[dexFilters.Job]
		local fRarity = cycleOptions("Rarity")[dexFilters.Rarity]
		local stats = p.dexStats or {}
		local ex = p.explore or {}
		-- Fiche du profil choisi
		if selectedSpecies then
			local sp = selectedSpecies
			local def = Biomes.species(sp)
			local st = stats[sp]
			local isSecret = Biomes.Secrets[sp] ~= nil
			local known = st and (st.Count or 0) > 0
			local lines
			if isSecret and not known then
				local hints = {}
				for i = 1, (ex.SecretHints and ex.SecretHints[sp] or 1) do table.insert(hints, def.Hints[i]) end
				lines = "Indices : " .. table.concat(hints, " · ")
			elseif not known then
				local bait = Config.Baits[bestBait(def, sp)]
				local locked = bait.Unlock and p.baits and p.baits[bestBait(def, sp)] == false
				lines = "Indice : appât " .. bait.Label .. (locked and (" (débloqué par " .. ((Catalog.building(bait.Unlock) or {}).Label or "?") .. ")") or "")
			else
				lines = ("Captures %d • meilleure prise %s • taille max %s • rareté max %s"):format(st.Count, (st.BestMult or 0) > 0 and ("×" .. string.format("%.2f", st.BestMult)) or "?",
					SIZE_LABEL[st.BestSize or 0] or "?", string.rep("★", st.BestStars or 0))
				if def then lines ..= "\n" .. (isSecret and (def.Ability .. " • " .. def.CivText) or (def.FightText .. " • " .. def.CivText)) end
			end
			ui.note(color(H.Turq, (known and (def and def.Label or jobLabel(sp)) or "Profil inconnu") .. " • " .. Biomes.Regions[Biomes.regionOfSpecies(sp)].Short) .. "\n" .. lines, 44, T.White)
		end
		local grid = ui.grid(3, 92)
		local shown = 0
		for _, sp in ipairs(Biomes.allSpecies(Config.JobOrder)) do
			local def = Biomes.species(sp)
			local regionId = Biomes.regionOfSpecies(sp)
			local baseJob = def and def.Job or sp
			local muts = Biomes.profileMutations(sp)
			local mut = tab
			if tab == "Region" then
				mut = nil
				for _, m in ipairs(muts) do
					if not table.find(Biomes.CommonMutations, m) then mut = m end
				end
			end
			local st = stats[sp]
			local ok = mut ~= nil and table.find(muts, mut) ~= nil and (not fRegion or regionId == fRegion) and (not fJob or baseJob == fJob)
				and (not fRarity or (st and st.Rarities and st.Rarities[fRarity]))
			if ok then
				shown += 1
				local isSecret = Biomes.Secrets[sp] ~= nil
				local stars = p.dex[sp .. "|" .. mut]
				local name = def and def.Label or Config.Jobs[sp].Label
				local bait = Config.Baits[bestBait(def, sp)]
				ui.card(grid, {
					icon = I.forJob(baseJob), silhouette = not stars, dim = not stars,
					title = stars and (name .. " " .. color(H.Yellow, string.rep("★", stars))) or "???",
					sub = isSecret and (stars and "Profil secret" or "Profil secret • indices") or bait.Label,
					subColor = stars and T.Turq or T.Muted,
					strokeColor = selectedSpecies == sp and T.Turq or (stars and Catalog.Rarities[stars] and Catalog.Rarities[stars].Color or nil),
					onClick = function()
						selectedSpecies = selectedSpecies ~= sp and sp or nil
						ui.redraw()
					end,
				})
			end
		end
		if shown == 0 then ui.note("Aucun profil ne correspond à ces filtres.") end
	end,
}

-- ===== INVENTAIRE : cases d'objets, rarites, equipement =====
S.Inventaire = {
	title = "Inventaire", icon = "Plans",
	tabs = function() return tabsOf({ "Appâts", "Cannes", "Spéciaux", "Humains" }) end,
	info = function(p) return ("%d habitants • %d réserve"):format(p.installed, p.reserve) end,
	render = function(tab, p, ui)
		if tab == "Appâts" then
			local grid = ui.grid(3, 104)
			for index, id in ipairs(Config.BaitOrder) do
				local equipped = not p.special and p.bait == id
				local locked = p.baits[id] == false
				ui.card(grid, { order = index, icon = I.Bait[id], title = Config.Baits[id].Label,
					sub = locked and "À débloquer" or "Disponible", status = equipped and "Équipé" or (locked and "Verrouillé" or "Sélectionner"),
					statusIcon = locked and "Cadenas" or nil, strokeColor = equipped and T.Yellow or nil, dim = locked,
					onClick = locked and ui.openBait or function() ui.equipBait(id) end })
			end
		elseif tab == "Cannes" then
			local grid = ui.grid(2, 102)
			for _, rod in ipairs(p.rods) do
				if rod.Owned then
					local def = FC.Rods[rod.Id]
					ui.card(grid, { icon = "Peche", title = def.Label, sub = "Niveau " .. def.Level,
						status = rod.Equipped and "Équipée" or "Équiper", strokeColor = rod.Equipped and T.Yellow or T.CardStroke,
						onClick = function() ui.req("equipRod", rod.Id) end })
				end
			end
		elseif tab == "Spéciaux" then
			consumableRows(ui, p)
		else
			local grid = ui.grid(3, 106)
			for _, human in ipairs(p.humans) do
				ui.card(grid, { icon = I.forJob(human.Job), title = human.Title, sub = human.Slot and "Maison " .. human.Slot or "Réserve",
					status = string.format("×%.2f", human.Mult), statusColor = rarityColor(human.Rarity), strokeColor = rarityColor(human.Rarity),
					onClick = function() ui.openScreen("Ville", human.Slot and "Habitants" or "Reserve") end })
			end
			if #p.humans == 0 then ui.note("Les humains capturés apparaîtront ici.") end
		end
	end,
}

S.Missions = {
	title = "Missions", icon = "Peche",
	tabs = function() return tabsOf({ "Pêche", "Exploration" }) end,
	info = function(p) return #p.missions .. " missions de pêche" end,
	render = function(tab, p, ui)
		if tab == "Pêche" then S.Peche.render("Missions", p, ui)
		else S.Exploration.render("Biomes", p, ui) end
	end,
}

S.Parametres = {
	title = "Paramètres", icon = "Gear",
	tabs = function() return tabsOf({ "Qualité", "Effets", "Audio" }) end,
	info = function() return ({"Performance","Équilibré","Élevé","Ultra","Adaptatif"})[Preferences.quality].."  •  "..(Preferences.quality==5 and "Ajustement automatique" or "Qualité graphique") end,
	render = function(tab, p, ui)
		if tab == "Audio" then
			for _, item in ipairs({ { "sound", "Volume général", "Tout le jeu" }, { "music", "Musique", "Thème et variations par biome" }, { "ambience", "Ambiance", "Eau, biomes et terrariums" }, { "fishing", "Pêche et nage", "Canne, combat, captures" },
				{ "interface", "Interface", "Menus et récompenses" }, { "fauna", "Faune marine", "Baleines, dauphins, oiseaux" }, { "others", "Autres joueurs", "Leurs lignes et leurs prises" } }) do
				local kind, name = item[1], item[2]
				local value = Preferences[kind]
				ui.row({ icon = "Poisson", title = name, sub = value <= 0.01 and "Coupé" or ("%d %%  •  %s"):format(math.round(value * 100), item[3]), height = 58,
					progress = value, actionWidth = 62, actions = {
						{ text = value <= 0.01 and "Oui" or "Non", style = value <= 0.01 and "yellow" or "card", fn = function() Preferences.setVolume(kind, value <= 0.01 and 0.8 or 0) ui.redraw() end },
						{ text = "−", style = "card", fn = function() Preferences.setVolume(kind, value - 0.1) ui.redraw() end },
						{ text = "+", style = "turq", fn = function() Preferences.setVolume(kind, value + 0.1) ui.redraw() end },
					} })
			end
			ui.row({ icon = "Observer", title = "Réduire les sons intenses", sub = "Impacts et révélations adoucis", height = 58, actionWidth = 105, actions = { { text = Preferences.soft and "Oui" or "Non", style = Preferences.soft and "turq" or "grey",
				fn = function() Preferences.set("soft", not Preferences.soft) ui.redraw() end } } })
		elseif tab=="Qualité" then
			for i,v in ipairs({
				{"Performance","Priorité à la fluidité • détails proches"},
				{"Équilibré","Végétation animée et lumière douce"},
				{"Élevé","Ombres, éclairages et vue étendue"},
				{"Ultra","Portée maximale et animation fine"},
				{"Adaptatif","Ajuste les effets selon la fluidité mesurée"},
			}) do
				local active=Preferences.quality==i
				ui.row({icon=({"Poisson","Carte","Ville","Civilisation","Observer"})[i],title=v[1],sub=v[2],height=53,actionWidth=112,
					actions={{text=active and "Actif" or "Choisir",style=active and "turq" or "card",
					fn=function() Preferences.set("quality",i) ui.redraw() end}}})
			end
		else
			ui.note("Qualité des effets",24,T.Turq)
			local labels={"Faible","Moyenne","Élevée","Ultra"}
			ui.chips({1,2,3,4},function(i) return labels[i] end,function(i) return Preferences.fx==i end,function(i)
				Preferences.set("fx",i) ui.redraw()
			end)
			for _,v in ipairs({{"reduced","Réduire les animations et flashs"},{"motion","Animations du décor"},{"particles","Particules"},{"bubbles","Bulles"},
				{"shadows","Ombres décoratives"},{"lights","Effets lumineux"},{"camera","Mouvements de caméra"},{"markers","Marqueurs facultatifs"}}) do
				local on=Preferences[v[1]]
				ui.row({icon="Observer",title=v[2],height=58,actionWidth=105,actions={{text=on and "Oui" or "Non",style=on and "turq" or "grey",
					fn=function() Preferences.set(v[1],not on) ui.redraw() end}}})
			end
		end
	end,
}

S.Order = { "Inventaire", "HumanDex", "Boutique", "Civilisation", "Missions", "Ville", "Exploration", "Peche", "Parametres" }
return S
