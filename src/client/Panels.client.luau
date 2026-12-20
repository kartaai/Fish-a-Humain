-- Fish a Human! P4 · panneaux provisoires : Civilisation (age, ressources, batiments, technologies, fabrication, habitants, evenements), Peche (niveau, cannes, appats speciaux, missions), Ville, Boutique, HumanDex.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Catalog = require(shared:WaitForChild("Catalog"))
local FC = require(shared:WaitForChild("FishingCatalog"))
local CC = require(shared:WaitForChild("CivCatalog"))
local remotes = ReplicatedStorage:WaitForChild("FAHRemotes")
local StateRemote, RequestRemote = remotes:WaitForChild("State"), remotes:WaitForChild("Request")
local player = Players.LocalPlayer

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local DARK, LIGHT, ACCENT = Color3.fromRGB(20, 50, 80), Color3.fromRGB(240, 245, 250), Color3.fromRGB(255, 200, 40)
local gui = make("ScreenGui", { Name = "FAHPanels", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 5 }, player:WaitForChild("PlayerGui"))

local tabs = { "CIVILISATION", "PÊCHE", "VILLE", "BOUTIQUE", "HUMANDEX" }
local current, profile
local tabButtons = {}
local panel = make("Frame", {
	Name = "Panel", Size = UDim2.new(0.62, 0, 0.62, 0), Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = DARK, BackgroundTransparency = 0.08, Visible = false,
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 14) }, panel)
make("UISizeConstraint", { MinSize = Vector2.new(330, 300) }, panel)
local title = make("TextLabel", { Size = UDim2.new(1, -60, 0, 36), Position = UDim2.fromOffset(14, 6), BackgroundTransparency = 1, TextColor3 = ACCENT, TextScaled = true, Font = Enum.Font.FredokaOne, TextXAlignment = Enum.TextXAlignment.Left }, panel)
local close = make("TextButton", { Size = UDim2.fromOffset(40, 36), Position = UDim2.new(1, -48, 0, 6), Text = "X", TextScaled = true, Font = Enum.Font.FredokaOne, BackgroundColor3 = Color3.fromRGB(200, 70, 70), TextColor3 = LIGHT }, panel)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, close)
local list = make("ScrollingFrame", {
	Name = "List", Size = UDim2.new(1, -20, 1, -54), Position = UDim2.fromOffset(10, 48), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 8, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, panel)
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)

local function clear()
	for _, c in ipairs(list:GetChildren()) do
		if not c:IsA("UIListLayout") then c:Destroy() end
	end
end
local order = 0
local function row(height)
	order += 1
	local f = make("Frame", { Size = UDim2.new(1, -10, 0, height or 44), BackgroundColor3 = Color3.fromRGB(40, 80, 115), LayoutOrder = order }, list)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, f)
	return f
end
local function text(parent, str, x, w, color, align)
	return make("TextLabel", {
		Size = UDim2.new(w, -8, 1, -6), Position = UDim2.new(x, 6, 0, 3), BackgroundTransparency = 1, Text = str, TextScaled = true, RichText = true,
		TextColor3 = color or LIGHT, Font = Enum.Font.FredokaOne, TextXAlignment = align or Enum.TextXAlignment.Left,
	}, parent)
end
local function button(parent, str, x, w, color, onClick)
	local b = make("TextButton", {
		Size = UDim2.new(w, -8, 1, -8), Position = UDim2.new(x, 4, 0, 4), Text = str, TextScaled = true, Font = Enum.Font.FredokaOne,
		BackgroundColor3 = color or ACCENT, TextColor3 = Color3.fromRGB(30, 30, 40),
	}, parent)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
	b.Activated:Connect(onClick)
	return b
end
local function header(str)
	local r = row(32)
	r.BackgroundTransparency = 1
	text(r, str, 0, 1, ACCENT)
end

local function rarityColor(id)
	local r = Catalog.find(Catalog.Rarities, id)
	return r and r.Color or LIGHT
end
local function hex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255))
end

local render = {}
local redraw -- declaree ici : les sous-onglets de la civilisation l'appellent
local GREY = Color3.fromRGB(150, 150, 160)
local function statLine(def)
	local parts = {}
	for _, k in ipairs(FC.StatOrder) do table.insert(parts, FC.StatLabels[k]:sub(1, 4) .. " " .. def[k]) end
	return table.concat(parts, " · ")
end
-- ===== CIVILISATION =====
local civSection = "Bâtiments"
local SECTIONS = { "Bâtiments", "Technologies", "Fabrication", "Habitants" }
local GREEN, RED = Color3.fromRGB(124, 255, 154), Color3.fromRGB(255, 120, 110)
local function mmss(sec)
	sec = math.max(0, math.floor(sec))
	return ("%d:%02d"):format(sec // 60, sec % 60)
end
local function jobLabel(job) return Config.Jobs[job] and Config.Jobs[job].Label or job end
render["CIVILISATION"] = function(p)
	local c = p.civ
	title.Text = ("Âge %d/%d · %s · %d habitants actifs"):format(c.Age, c.MaxAge, c.AgeLabel, c.Workers)
	-- Ressources
	local r = row(40)
	local parts = { ("<font color='#FFE08A'>%d 🐚</font>"):format(p.coins) }
	for _, res in ipairs(c.Resources) do
		table.insert(parts, ("%s %d <font color='#7CFF9A'>(+%s/min)</font>"):format(CC.Resources[res.Id].Short, res.Amount, tostring(res.PerMinute)))
	end
	text(r, table.concat(parts, "  ") .. ("\n<font color='#AAB8C8'>Stockage max %d par ressource</font>"):format(c.Storage), 0, 1)
	-- Evenements en cours
	for _, e in ipairs(c.Events) do
		r = row(36)
		r.BackgroundColor3 = e.Building and Color3.fromRGB(120, 50, 50) or Color3.fromRGB(50, 100, 70)
		text(r, ("<b>%s</b> · %s%s · %s"):format(e.Label, e.Text, e.Building and (" (" .. e.Building .. ")") or "", mmss(e.Left)), 0, e.Repair and 0.7 or 1)
		if e.Repair then button(r, "RÉPARER " .. e.Repair, 0.7, 0.3, ACCENT, function() RequestRemote:FireServer("civRepair") end) end
	end
	-- Age suivant
	local n = c.Next
	if n then
		r = row(52)
		local techs = {}
		for _, t in ipairs(n.Techs) do table.insert(techs, ("<font color='%s'>%s</font>"):format(t.Done and "#7CFF9A" or "#FF7A6E", t.Label)) end
		local cost = {}
		for _, k in ipairs({ "Coins", "Food", "Materials", "Energy", "Research" }) do
			if n.Cost[k] then table.insert(cost, n.Cost[k] .. " " .. CC.Resources[k].Short) end
		end
		local ok = n.CostOk and n.TechsOk and n.Workers >= n.WorkersNeed
		local wColor = n.Workers >= n.WorkersNeed and "#7CFF9A" or "#FF7A6E"
		text(r, ("<b>Âge %d : %s</b> · <font color='%s'>habitants %d/%d</font> · %s\n%s"):format(n.Age, n.Label, wColor, n.Workers, n.WorkersNeed, table.concat(techs, ", "), table.concat(cost, " · ")), 0, 0.72)
		button(r, "PASSER", 0.72, 0.28, ok and ACCENT or GREY, function() RequestRemote:FireServer("civAdvance") end)
	end
	-- Sous-onglets
	r = row(30)
	r.BackgroundTransparency = 1
	for i, name in ipairs(SECTIONS) do
		local b = button(r, name, (i - 1) / #SECTIONS, 1 / #SECTIONS, name == civSection and ACCENT or LIGHT, function()
			civSection = name
			redraw()
		end)
		b.Name = "Civ_" .. name
	end
	if civSection == "Bâtiments" then
		for _, b in ipairs(c.Buildings) do
			r = row(46)
			local state
			if b.Level == 0 then
				state = "non construit"
			elseif b.Broken then
				state = "<font color='#FF7A6E'>EN PANNE</font>"
			elseif b.Staffed then
				state = "<font color='#7CFF9A'>actif</font>"
			else
				local miss = {}
				for _, j in ipairs(b.Missing or {}) do table.insert(miss, jobLabel(j)) end
				state = "<font color='#FF7A6E'>manque " .. (#miss > 0 and table.concat(miss, " ou ") or "ses deux métiers") .. "</font>"
			end
			text(r, ("<b>%s</b> niv %d/%d · %s\n%s"):format(b.Label, b.Level, b.Max, state, b.Effect), 0, 0.66)
			if b.Locked then
				text(r, b.Age > c.Age and ("🔒 âge " .. b.Age) or "🔒 à ouvrir", 0.66, 0.34, GREY, Enum.TextXAlignment.Center)
			elseif b.Cost then
				button(r, (b.Level == 0 and "BÂTIR " or "AMÉLIORER ") .. b.Cost, 0.66, 0.34, b.CanPay and ACCENT or GREY, function() RequestRemote:FireServer("civBuild", b.Id) end)
			else
				text(r, "MAX", 0.66, 0.34, GREEN, Enum.TextXAlignment.Center)
			end
		end
	elseif civSection == "Technologies" then
		for _, t in ipairs(c.Techs) do
			r = row(44)
			text(r, ("<b>%s</b> · âge %d\n%s"):format(t.Label, t.Age, t.Effect), 0, 0.66, t.Done and GREEN or LIGHT)
			if t.Done then
				text(r, "DÉCOUVERTE", 0.66, 0.34, GREEN, Enum.TextXAlignment.Center)
			elseif t.Locked then
				text(r, "🔒 âge " .. t.Age, 0.66, 0.34, GREY, Enum.TextXAlignment.Center)
			else
				button(r, t.Cost, 0.66, 0.34, t.CanPay and ACCENT or GREY, function() RequestRemote:FireServer("civResearch", t.Id) end)
			end
		end
	elseif civSection == "Fabrication" then
		header(c.CraftSlots > 0 and ("Fabrications en cours (%d/%d)"):format(#c.Crafts, c.CraftSlots) or "Construis la Manufacture d'appâts (âge 2) pour fabriquer")
		local ready = false
		for _, j in ipairs(c.Crafts) do
			r = row(32)
			ready = ready or j.Left <= 0
			text(r, ("%d %s · %s"):format(j.Count, FC.Consumables[j.Item].Label, j.Left <= 0 and "<font color='#7CFF9A'>prêt</font>" or mmss(j.Left)), 0, 1)
		end
		if #c.Crafts > 0 then
			r = row(34)
			button(r, "RÉCUPÉRER LES APPÂTS PRÊTS", 0, 1, ready and ACCENT or GREY, function() RequestRemote:FireServer("civCollect") end)
		end
		header("Recettes (les appâts rejoignent l'inventaire de pêche)")
		for _, rc in ipairs(c.Recipes) do
			r = row(44)
			text(r, ("<b>%d %s</b> · %s · %s\n%s"):format(rc.Count, FC.Consumables[rc.Item].Label, rc.Cost, mmss(rc.Seconds), rc.Lock and ("<font color='#FF7A6E'>" .. rc.Lock .. "</font>") or FC.Consumables[rc.Item].Hint), 0, 0.7)
			button(r, "FABRIQUER", 0.7, 0.3, (not rc.Lock and rc.CanPay) and ACCENT or GREY, function() RequestRemote:FireServer("civCraft", rc.Id) end)
		end
	else
		header(("Pêche : +%d m de visée · +%.1f s de ligne · +%d %% de rareté"):format(c.Fishing.Notice, c.Fishing.LineTime, math.floor(c.Fishing.Luck * 100)))
		if #c.People == 0 then text(row(36), "Aucun habitant installé : installe tes prises dans l'onglet VILLE.", 0, 1, GREY) end
		for _, h in ipairs(c.People) do
			r = row(40)
			local stars = Catalog.find(Catalog.Rarities, h.Rarity)
			text(r, ("<b>%s</b> <font color='%s'>%s</font>%s · niv %d%s\nEfficacité ×%.2f · +%.1f %s/min · %s"):format(
				jobLabel(h.Job), hex(rarityColor(h.Rarity)), string.rep("★", stars and stars.Stars or 1), h.Mutation ~= "None" and (" · " .. h.Mutation) or "",
				h.Level, h.NextIn and (" (prochain dans " .. h.NextIn .. " min)") or " (max)",
				h.Eff, h.Contribution, CC.Resources[h.Resource].Short, CC.Work[h.Job].Spec), 0, 1)
		end
	end
end
render["PÊCHE"] = function(p)
	local f = p.fisher
	title.Text = ("Pêcheur niveau %d · %d/%d XP"):format(f.Level, f.XP, f.Next)
	local r = row(14)
	r.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	make("Frame", { Size = UDim2.fromScale(math.clamp(f.XP / math.max(1, f.Next), 0, 1), 1), BackgroundColor3 = ACCENT, BorderSizePixel = 0 }, r)
	header("Missions (" .. FC.MissionRerollPrice .. " 🐚 pour en changer une)")
	for _, m in ipairs(p.missions) do
		r = row(46)
		text(r, ("%s <font color='#FFE08A'>%d/%d</font>\n+%d 🐚 · +%d XP"):format(m.Text, m.Progress, m.Count, m.Coins, m.XP), 0, 0.72)
		button(r, "CHANGER", 0.72, 0.28, Color3.fromRGB(230, 230, 240), function() RequestRemote:FireServer("rerollMission", m.Id) end)
	end
	header("Cannes (équipée : " .. p.rod .. ")")
	for _, rod in ipairs(p.rods) do
		local def = FC.Rods[rod.Id]
		r = row(48)
		text(r, ("<b>%s</b>\n%s"):format(def.Label, statLine(def)), 0, 0.68)
		if rod.Equipped then
			text(r, "ÉQUIPÉE", 0.68, 0.32, Color3.fromRGB(124, 255, 154), Enum.TextXAlignment.Center)
		elseif rod.Owned then
			button(r, "ÉQUIPER", 0.68, 0.32, Color3.fromRGB(180, 230, 255), function() RequestRemote:FireServer("equipRod", rod.Id) end)
		elseif rod.Locked then
			text(r, "🔒 niveau " .. def.Level, 0.68, 0.32, GREY, Enum.TextXAlignment.Center)
		else
			button(r, def.Price .. " 🐚", 0.68, 0.32, p.coins >= def.Price and ACCENT or GREY, function() RequestRemote:FireServer("buyRod", rod.Id) end)
		end
	end
	header("Appâts spéciaux (consommés à la morsure)")
	for _, cs in ipairs(p.consumables) do
		local def = FC.Consumables[cs.Id]
		r = row(48)
		text(r, ("<b>%s</b> ×%d%s\n%s"):format(def.Label, cs.Count, p.special == cs.Id and " <font color='#7CFF9A'>(prêt)</font>" or "", def.Hint), 0, 0.56)
		if cs.Locked then
			text(r, "🔒 niveau " .. def.Level, 0.56, 0.44, GREY, Enum.TextXAlignment.Center)
		else
			button(r, "UTILISER", 0.56, 0.22, cs.Count > 0 and Color3.fromRGB(180, 230, 255) or GREY, function() RequestRemote:FireServer("equipSpecial", cs.Id) end)
			button(r, def.Price .. " 🐚", 0.78, 0.22, p.coins >= def.Price and ACCENT or GREY, function() RequestRemote:FireServer("buyConsumable", cs.Id) end)
		end
	end
	local s = p.stats
	header("Statistiques")
	local best = s.BestStars > 0 and string.rep("★", s.BestStars) or "-"
	text(row(70), ("Captures %d · parfaites %d (série record %d) · mutés %d\nMeilleure rareté %s · meilleur multiplicateur ×%.2f · prise la plus rapide %s\nCasses %d · fuites %d · refus %d"):format(
		s.Captures, s.Perfect, s.BestPerfectStreak, s.Mutations, best, s.BestMult, s.FastestCatch > 0 and (s.FastestCatch .. " s") or "-", s.Breaks, s.Escapes, s.Refusals), 0, 1)
end
function render.VILLE(p)
	title.Text = ("Ma ville · %d/%d places · %.1f coquillages/min"):format(p.installed, p.slots, p.rate)
	header("Bâtiments")
	for _, b in ipairs(p.buildings) do
		local r = row(48)
		local status
		if b.Active then
			status = ("<font color='#7CFF9A'>actif</font> · %d/min × %.2f · %s"):format(b.PerMinute, b.Mult, b.Effect)
		else
			local miss = {}
			for _, job in ipairs(b.Missing) do
				local jd = Config.Jobs[job]
				table.insert(miss, jd.Label .. " (appât " .. Config.Baits[jd.Bait].Label .. ")")
			end
			status = "<font color='#FF9A7C'>manque</font> " .. table.concat(miss, ", ")
		end
		text(r, b.Label .. " · " .. status, 0, 1)
	end
	local reserveCount = 0
	for _, h in ipairs(p.humans) do
		if not h.Slot then reserveCount += 1 end
	end
	header(("Habitants (%d installés, %d en réserve)"):format(p.installed, reserveCount))
	if reserveCount > 0 then
		local r = row(40)
		r.BackgroundTransparency = 1
		button(r, "TOUT INSTALLER", 0, 0.5, ACCENT, function() RequestRemote:FireServer("installAll") end)
	end
	for _, h in ipairs(p.humans) do
		local r = row(52)
		local pers = Catalog.find(Catalog.Personalities, h.Personality)
		local apt = Catalog.find(Catalog.Aptitudes, h.Aptitude)
		text(r, ("<font color='%s'>%s</font>\n%s · %s · %s · ×%.2f"):format(hex(rarityColor(h.Rarity)), h.Title, pers and pers.Label or "", apt and apt.Label or "", h.Size, h.Mult), 0, 0.62)
		if h.Slot then
			text(r, "Maison " .. h.Slot, 0.62, 0.16, Color3.fromRGB(180, 230, 255), Enum.TextXAlignment.Center)
			button(r, "RETIRER", 0.78, 0.22, Color3.fromRGB(230, 230, 240), function() RequestRemote:FireServer("remove", h.Id) end)
		else
			button(r, "INSTALLER", 0.62, 0.2, ACCENT, function() RequestRemote:FireServer("install", h.Id) end)
			button(r, "RELÂCHER", 0.82, 0.18, Color3.fromRGB(230, 160, 140), function() RequestRemote:FireServer("release", h.Id) end)
		end
	end
	if #p.humans == 0 then
		text(row(40), "Aucun habitant : pêche un humain sur la plage !", 0, 1)
	end
end

function render.BOUTIQUE(p)
	title.Text = ("Boutique · %d coquillages"):format(p.coins)
	local r
	header("Agrandissement")
	r = row(48)
	if p.nextDistrict then
		text(r, ("%s · +6 places (%d/%d actuellement)"):format(p.nextDistrict, p.installed, p.slots), 0, 0.65)
		button(r, p.districtPrice .. " 🐚", 0.65, 0.35, p.coins >= p.districtPrice and ACCENT or Color3.fromRGB(150, 150, 160), function() RequestRemote:FireServer("buyDistrict") end)
	else
		text(r, "Tous les quartiers sont construits (" .. p.slots .. " places).", 0, 1)
	end
	header(("Décoration (%d/%d emplacements)"):format(p.decor, p.decorMax))
	for _, id in ipairs(Catalog.DecorOrder) do
		local def = Catalog.Decorations[id]
		r = row(44)
		text(r, def.Label, 0, 0.65)
		button(r, def.Price .. " 🐚", 0.65, 0.35, p.coins >= def.Price and ACCENT or Color3.fromRGB(150, 150, 160), function() RequestRemote:FireServer("buyDecor", id) end)
	end
	text(row(30), "Sauvegarde : " .. (p.saveMode == "datastore" and "active" or p.saveMode == "memory" and "mémoire du serveur (place non publiée)" or "désactivée"), 0, 1, Color3.fromRGB(180, 200, 220))
end

function render.HUMANDEX(p)
	local total, found = 0, 0
	for _ in ipairs(Config.JobOrder) do
		for _ in ipairs(Catalog.Mutations) do total += 1 end
	end
	for _ in pairs(p.dex) do found += 1 end
	title.Text = ("HumanDex · %d/%d profils"):format(found, total)
	for _, job in ipairs(Config.JobOrder) do
		local jd = Config.Jobs[job]
		local bait = Config.Baits[jd.Bait]
		local r = row(58)
		local cells = {}
		for _, m in ipairs(Catalog.Mutations) do
			local stars = p.dex[job .. "|" .. m.Id]
			if stars then
				table.insert(cells, ("<font color='#FFE08A'>%s%s %s</font>"):format(m.Id == "None" and "Normal" or m.Label, "", string.rep("★", stars)))
			else
				table.insert(cells, "<font color='#8090A0'>???</font>")
			end
		end
		local known = p.dex[job .. "|None"] or p.dex[job .. "|Golden"] or p.dex[job .. "|Giant"] or p.dex[job .. "|Rainbow"]
		local name = known and jd.Label or "<font color='#8090A0'>Silhouette inconnue</font>"
		local locked = p.baits and p.baits[jd.Bait] == false
		local hint = ("Indice : appât %s%s"):format(bait.Label, locked and (" (débloqué par le " .. (Catalog.building(bait.Unlock) or {}).Label .. ")") or "")
		text(r, name .. " · " .. table.concat(cells, " · ") .. "\n" .. hint, 0, 1)
	end
end

function redraw()
	local keep = list.CanvasPosition
	clear()
	order = 0
	task.defer(function() list.CanvasPosition = keep end) -- le rafraichissement periodique garde la position de lecture
	if not current then
		panel.Visible = false
		return
	end
	panel.Visible = true
	if not profile then
		title.Text = "Chargement..."
		return
	end
	render[current](profile)
end

for i, name in ipairs(tabs) do
	local b = make("TextButton", {
		Name = name, Size = UDim2.fromOffset(118, 28), Position = UDim2.new(1, -132, 0, 70 + (i - 1) * 30), Text = name, TextScaled = true,
		Font = Enum.Font.FredokaOne, BackgroundColor3 = LIGHT, TextColor3 = DARK,
	}, gui)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	b.Activated:Connect(function()
		current = current ~= name and name or nil
		for n, tb in pairs(tabButtons) do tb.BackgroundColor3 = n == current and ACCENT or LIGHT end
		redraw()
	end)
	tabButtons[name] = b
end
close.Activated:Connect(function()
	current = nil
	for _, tb in pairs(tabButtons) do tb.BackgroundColor3 = LIGHT end
	redraw()
end)

StateRemote.OnClientEvent:Connect(function(s)
	if (s.phase == "approach" or s.phase == "tension") and current then
		-- un lancer commence : le panneau se ferme pour laisser voir la jauge
		current = nil
		for _, tb in pairs(tabButtons) do tb.BackgroundColor3 = LIGHT end
		redraw()
	elseif s.phase == "profile" then
		profile = s
		if current then redraw() end
	elseif s.phase == "coins" and profile then
		profile.coins, profile.rate = s.coins, s.rate
		if current == "BOUTIQUE" then title.Text = ("Boutique · %d coquillages"):format(s.coins) end
	end
end)
