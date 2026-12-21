-- Fish a Human! · UIIcons : atlas des icones (sources/ui/Atlas.png, 1024 x 1024, cases de 200 px, 5 par ligne).
-- L'image source fournie (1280 x 1280, cases de 256) a ete detouree et recadree a 1024 px, la taille maximale
-- conservee par Roblox : les coordonnees ci-dessous sont donc exactes apres importation.
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("FishAHuman"):WaitForChild("Config"))

local I = {}
I.Image = "rbxassetid://117253174416845" -- Atlas2 importe dans Studio (Gestionnaire de contenus)
I.Cell = 200

local ORDER = {
	"Exploration", "Civilisation", "Peche", "Ville", "Boutique",
	"HumanDex", "MaVille", "Plage", "Carte", "Observer",
	"Pizza", "Poele", "Plans", "Marteau", "Lunettes",
	"Fiole", "Coquillage", "Sprint", "Cadenas", "Poisson",
	"Menu",
}
I.Rects = {}
for i, name in ipairs(ORDER) do
	local col, row = (i - 1) % 5, (i - 1) // 5
	I.Rects[name] = Vector2.new(col * I.Cell, row * I.Cell)
end

-- Appat de base -> icone
I.Bait = { Pizza = "Pizza", Pan = "Poele", Plans = "Plans", Hammer = "Marteau", Glasses = "Lunettes", Flask = "Fiole" }

function I.forJob(job)
	local def = Config.Jobs[job]
	return def and I.Bait[def.Bait] or "Poisson"
end

function I.apply(img, name)
	local offset = I.Rects[name] or I.Rects.Poisson
	img.Image = I.Image
	img.ImageRectOffset = offset
	img.ImageRectSize = Vector2.new(I.Cell, I.Cell)
end

return I
