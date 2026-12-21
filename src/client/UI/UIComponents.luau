-- Fish a Human! · UIComponents : briques reutilisables (texte, icone, bouton, fenetre, onglets, ligne, carte, pastille).
local T = require(script.Parent.UITheme)
local I = require(script.Parent.UIIcons)
local A = require(script.Parent.UIAnimations)

local C = {}

function C.new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local new = C.new

function C.corner(o, r)
	return new("UICorner", { CornerRadius = (r == nil or r >= 999) and UDim.new(1, 0) or UDim.new(0, r) }, o)
end

function C.stroke(o, color, thickness, transparency)
	return new("UIStroke", {
		Color = color, Thickness = thickness or 2, Transparency = transparency or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, o)
end

-- Texte qui retrecit pour toujours tenir dans son cadre (jamais de debordement)
function C.text(parent, props)
	local size = props.TextSize or 16
	local l = new("TextLabel", {
		BackgroundTransparency = 1, FontFace = T.Font, TextColor3 = T.White, TextScaled = true, RichText = true,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
	})
	for k, v in pairs(props) do
		if k ~= "TextSize" then l[k] = v end
	end
	new("UITextSizeConstraint", { MaxTextSize = size, MinTextSize = math.min(8, size) }, l)
	l.Parent = parent
	return l
end

function C.icon(parent, name, props)
	local img = new("ImageLabel", { BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Name = "Icon" })
	I.apply(img, name)
	for k, v in pairs(props or {}) do img[k] = v end
	img.Parent = parent
	return img
end

C.Styles = {
	yellow = { bg = T.Yellow, lip = Color3.fromRGB(196, 138, 30), fg = T.TextDark },
	turq = { bg = T.Turq, lip = Color3.fromRGB(28, 160, 152), fg = T.TextDark },
	red = { bg = T.Red, lip = Color3.fromRGB(150, 44, 40), fg = T.White },
	orange = { bg = T.Orange, lip = Color3.fromRGB(200, 108, 18), fg = T.TextDark },
	navy = { bg = T.Navy, lip = Color3.fromRGB(2, 16, 28), fg = T.White },
	card = { bg = T.Card, lip = Color3.fromRGB(5, 30, 48), fg = T.White },
	grey = { bg = Color3.fromRGB(62, 92, 114), lip = Color3.fromRGB(34, 54, 70), fg = Color3.fromRGB(196, 210, 220) },
}

function C.setStyle(holder, style)
	local st = C.Styles[style] or C.Styles.turq
	holder.Lip.BackgroundColor3 = st.lip
	holder.Hit.BackgroundColor3 = st.bg
	local label = holder.Hit:FindFirstChild("Label")
	if label then label.TextColor3 = st.fg end
end

-- Bouton avec levre inferieure (ombre legere), survol et appui animes
-- o = { text, style, size, pos, anchor, textSize, radius, order, name, onClick }
function C.button(parent, o)
	local st = C.Styles[o.style or "turq"]
	local holder = new("Frame", {
		Name = o.name or "Button", BackgroundTransparency = 1, Size = o.size or UDim2.fromOffset(140, 40),
		Position = o.pos or UDim2.new(), AnchorPoint = o.anchor or Vector2.zero, LayoutOrder = o.order or 0,
	}, parent)
	local radius = o.radius or T.R.Button
	local lip = new("Frame", { Name = "Lip", Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 3), BackgroundColor3 = st.lip, BorderSizePixel = 0 }, holder)
	C.corner(lip, radius)
	local hit = new("TextButton", {
		Name = "Hit", Size = UDim2.fromScale(1, 1), BackgroundColor3 = st.bg, AutoButtonColor = false, Text = "", BorderSizePixel = 0, Selectable = true,
	}, holder)
	C.corner(hit, radius)
	local label
	if o.text then
		label = C.text(hit, {
			Name = "Label", Text = o.text, TextSize = o.textSize or 16, TextColor3 = st.fg, FontFace = T.FontHeavy,
			Size = UDim2.new(1, -12, 1, -6), Position = UDim2.fromOffset(6, 3), TextXAlignment = Enum.TextXAlignment.Center,
		})
	end
	A.button(holder, hit)
	if o.onClick then hit.Activated:Connect(o.onClick) end
	return holder, hit, label
end

-- Pastille rouge (recompense disponible)
function C.dot(parent)
	local d = new("Frame", {
		Name = "Dot", Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -6, 0, 6),
		BackgroundColor3 = T.Red, Visible = false, ZIndex = 5,
	}, parent)
	C.corner(d)
	C.stroke(d, T.White, 2)
	return d
end

-- Fenetre standard des maquettes : retour, icone, titre, information a droite, fermeture rouge, separateur
-- o = { name, title, icon, size (Vector2), onBack, onClose }
function C.window(parent, o)
	local box = new("Frame", {
		Name = o.name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(o.size.X, o.size.Y), BackgroundTransparency = 1, Visible = false,
	}, parent)
	local shadow = new("Frame", { Name = "Shadow", Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 7), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55 }, box)
	C.corner(shadow, T.R.Panel)
	local panel = new("Frame", { Name = "Panel", Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Navy, Active = true }, box)
	C.corner(panel, T.R.Panel)
	C.stroke(panel, T.Turq, 2.5, 0.25)
	local x = 22
	local back
	if o.onBack then
		back = C.button(panel, { name = "Back", text = "‹", textSize = 28, style = "navy", size = UDim2.fromOffset(42, 42), pos = UDim2.fromOffset(22, 16), onClick = o.onBack })
		C.stroke(back.Hit, T.CardStroke, 2)
		x = 76
	end
	local icon = C.icon(panel, o.icon or "Poisson", { Size = UDim2.fromOffset(48, 48), Position = UDim2.fromOffset(x, 13) })
	local title = C.text(panel, {
		Name = "Title", Text = o.title or "", TextSize = 30, FontFace = T.FontHeavy, Size = UDim2.new(0.5, -x, 0, 40), Position = UDim2.fromOffset(x + 58, 17),
	})
	local info = C.text(panel, {
		Name = "Info", Text = "", TextSize = 17, Size = UDim2.new(0.42, 0, 0, 28), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -78, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = T.Muted,
	})
	local close = C.button(panel, {
		name = "Close", text = "X", textSize = 24, style = "red", size = UDim2.fromOffset(42, 42), anchor = Vector2.new(1, 0), pos = UDim2.new(1, -22, 0, 16), onClick = o.onClose,
	})
	new("Frame", { Name = "Rule", Size = UDim2.new(1, -44, 0, 2), Position = UDim2.fromOffset(22, 74), BackgroundColor3 = T.CardStroke, BorderSizePixel = 0 }, panel)
	local body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(22, 88), Size = UDim2.new(1, -44, 1, -106) }, panel)
	return { box = box, panel = panel, body = body, title = title, info = info, icon = icon, back = back, close = close }
end

-- Onglets en pastilles : actif turquoise (texte sombre), les autres bleu nuit
function C.tabs(row, tabs, active, onSelect)
	for _, c in ipairs(row:GetChildren()) do
		if not c:IsA("UIListLayout") then c:Destroy() end
	end
	if not row:FindFirstChildOfClass("UIListLayout") then
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	end
	local n = #tabs
	local first
	for i, tab in ipairs(tabs) do
		local on = tab.key == active
		local holder, hit = C.button(row, {
			name = "Tab_" .. tab.key, text = tab.label, textSize = 15, style = on and "turq" or "navy", radius = 10, order = i,
			size = UDim2.new(1 / n, -10 * (n - 1) / n, 1, -3), onClick = function() onSelect(tab.key) end,
		})
		holder.Lip.Visible = false
		if not on then hit.BackgroundColor3 = T.Tab end
		first = first or hit
	end
	return first
end

-- Numerotation des elements d'une liste
local function nextOrder(list)
	local n = (list:GetAttribute("N") or 0) + 1
	list:SetAttribute("N", n)
	return n
end
C.nextOrder = nextOrder

-- Ligne de liste : icone, titre, sous-titre gris, boutons d'action a droite
-- o = { icon, title, sub, height, actions = { { text, style, fn, lock } }, actionWidth }
function C.row(list, o)
	local h = o.height or 66
	local f = new("Frame", { Name = "Row", Size = UDim2.new(1, -8, 0, h), BackgroundColor3 = T.Card, LayoutOrder = nextOrder(list) }, list)
	C.corner(f, T.R.Card)
	C.stroke(f, T.CardStroke, 1.5, 0.2)
	local left = 14
	if o.icon then
		C.icon(f, o.icon, { Size = UDim2.fromOffset(46, 46), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0) })
		left = 70
	end
	local actions = o.actions or {}
	local aw = o.actionWidth or 156
	local used = #actions * (aw + 8) + 12
	C.text(f, { Name = "Title", Text = o.title or "", TextSize = 18, FontFace = T.FontHeavy, Position = UDim2.fromOffset(left, 9), Size = UDim2.new(1, -(left + used), 0, 24) })
	if o.sub then
		C.text(f, { Name = "Sub", Text = o.sub, TextSize = 13, TextColor3 = T.Muted, Position = UDim2.fromOffset(left, 34), Size = UDim2.new(1, -(left + used), 0, h - 40) })
	end
	for i, a in ipairs(actions) do
		local k = #actions - i -- le dernier bouton est le plus a droite
		local _, hit = C.button(f, {
			text = a.text, style = a.style, textSize = 16, size = UDim2.fromOffset(aw, 38), anchor = Vector2.new(1, 0.5),
			pos = UDim2.new(1, -12 - k * (aw + 8), 0.5, -2), onClick = a.fn,
		})
		if a.lock then
			hit.Label.Position, hit.Label.Size = UDim2.fromOffset(30, 3), UDim2.new(1, -36, 1, -6)
			C.icon(hit, "Cadenas", { Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0) })
		end
		if not a.fn then hit.Selectable = false end
	end
	return f
end

-- Texte d'information sur toute la largeur
function C.note(list, text, height, color)
	return C.text(list, {
		Name = "Note", Text = text, TextSize = 15, TextColor3 = color or T.Muted, Size = UDim2.new(1, -8, 0, height or 28), LayoutOrder = nextOrder(list),
	})
end

-- Grille de cartes (HumanDex) a l'interieur d'une liste
function C.grid(list, columns, cellHeight)
	local g = new("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(list) }, list)
	new("UIGridLayout", {
		CellSize = UDim2.new(1 / columns, -10, 0, cellHeight), CellPadding = UDim2.fromOffset(12, 12), SortOrder = Enum.SortOrder.LayoutOrder,
	}, g)
	return g
end

-- Carte cliquable : icone a gauche, titre, sous-titre
function C.card(parent, o)
	local holder, hit = C.button(parent, { style = "card", radius = T.R.Card, order = o.order, onClick = o.onClick, name = o.name })
	local stroke = C.stroke(hit, o.strokeColor or T.CardStroke, o.strokeColor and 2.5 or 1.5)
	hit.MouseEnter:Connect(function() if not o.strokeColor then stroke.Color = T.Turq end end)
	hit.MouseLeave:Connect(function() if not o.strokeColor then stroke.Color = T.CardStroke end end)
	hit.SelectionGained:Connect(function() if not o.strokeColor then stroke.Color = T.Turq end end)
	hit.SelectionLost:Connect(function() if not o.strokeColor then stroke.Color = T.CardStroke end end)
	local iconSize = o.iconSize or 62
	C.icon(hit, o.icon, { Size = UDim2.fromOffset(iconSize, iconSize), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), ImageTransparency = o.dim and 0.35 or 0 })
	local x = iconSize + 24
	C.text(hit, { Name = "Title", Text = o.title or "", TextSize = 17, FontFace = T.FontHeavy, Position = UDim2.new(0, x, 0.5, -30), Size = UDim2.new(1, -x - 8, 0, 22) })
	if o.sub then
		C.text(hit, { Name = "Sub", Text = o.sub, TextSize = 13, TextColor3 = o.subColor or T.Muted, Position = UDim2.new(0, x, 0.5, -5), Size = UDim2.new(1, -x - 8, 0, 18) })
	end
	if o.status then
		C.text(hit, { Name = "Status", Text = o.status, TextSize = 14, FontFace = T.FontHeavy, TextColor3 = o.statusColor or T.Turq, Position = UDim2.new(0, x + (o.statusIcon and 22 or 0), 0.5, 15), Size = UDim2.new(1, -x - 30, 0, 18) })
		if o.statusIcon then
			C.icon(hit, o.statusIcon, { Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, x, 0.5, 15) })
		end
	end
	return holder, hit, stroke
end

return C
