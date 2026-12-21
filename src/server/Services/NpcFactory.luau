-- Fish a Human! · squelette physique R6, apparence locale modulaire.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Catalog = require(shared:WaitForChild("Catalog"))
local HumanFactory = require(script.Parent:WaitForChild("HumanFactory"))
local Biomes = require(shared:WaitForChild("Biomes"))

local NpcFactory = {}

-- traits : table de HumanFactory.rollTraits ou fiche
function NpcFactory.build(traits)
	local def = Config.Jobs[traits.Job]
	local mutation = Catalog.find(Catalog.Mutations, traits.Mutation)
	local rarity = Catalog.find(Catalog.Rarities, traits.Rarity)
	local sp = Biomes.species(traits.Secret or traits.Spec or "")
	local bodyColor = (mutation and mutation.Color) or (sp and sp.Color) or def.Color
	local desc = Instance.new("HumanoidDescription")
	desc.HeadColor = Color3.fromRGB(245, 205, 160)
	for _, k in ipairs({ "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" }) do
		desc[k] = bodyColor
	end
	if mutation and mutation.Id == "Rainbow" then
		desc.LeftArmColor, desc.RightArmColor = Color3.fromRGB(90, 200, 255), Color3.fromRGB(120, 255, 120)
		desc.LeftLegColor, desc.RightLegColor = Color3.fromRGB(255, 230, 60), Color3.fromRGB(255, 120, 60)
	end
	local model = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6)
	model.Name = sp and sp.Label or def.Label
	local root, humanoid, head = model:WaitForChild("HumanoidRootPart"), model:WaitForChild("Humanoid"), model:WaitForChild("Head")
	humanoid.WalkSpeed = 8
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	-- Etats jamais utilises par un PNJ qui marche : moins de travail pour la machine a etats du Humanoid
	for _, state in ipairs({ Enum.HumanoidStateType.Climbing, Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll,
		Enum.HumanoidStateType.Seated, Enum.HumanoidStateType.Flying }) do
		humanoid:SetStateEnabled(state, false)
	end
	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") then p.CanTouch = false end -- aucun Touched dans le jeu
	end
	HumanFactory.identify(traits)
	model:SetAttribute("Look",game.HttpService:JSONEncode(traits))
	model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
	model:AddTag("FAHHuman")
	local tag = Instance.new("BillboardGui")
	tag.Name = "Tag"
	tag.Size, tag.StudsOffset, tag.AlwaysOnTop, tag.Adornee = UDim2.fromOffset(170, 26), Vector3.new(0, 3, 0), false, head
	tag.MaxDistance, tag.Enabled = 100, false
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency, label.TextScaled = UDim2.fromScale(1, 1), 1, true
	label.Text, label.Font = HumanFactory.title(traits), Enum.Font.FredokaOne
	label.TextColor3 = rarity and rarity.Color or Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.4
	label.Parent = tag
	tag.Parent = head
	if mutation and mutation.Scale then model:ScaleTo(mutation.Scale) end
	return { model = model, humanoid = humanoid, root = root, job = traits.Job, traits = traits, alive = true, reservedBy = nil }
end

return NpcFactory
