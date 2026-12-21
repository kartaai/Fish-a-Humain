-- Fish a Human! · poisson du joueur : clone du modele riggé PoissonBloc (Assets) soude au HumanoidRootPart.
-- L'orientation est deduite des os (Body, TailFin, DorsalFin) : le code ne depend pas des axes choisis a l'import.
-- Au depart, avant (bouche) vers +X du HumanoidRootPart comme le provisoire ; ensuite le client le tourne vers sa nage.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")

local FishModel = {}

FishModel.BodyWidth = 3.2 -- largeur du corps attendue (studs), sert a corriger l'echelle d'import

local function template()
	local assets = shared:FindFirstChild("Assets")
	local m = assets and assets:FindFirstChild("PoissonBloc")
	return (m and m:IsA("Model")) and m or nil
end
FishModel.template = template

local function find(model, name, class)
	for _, d in ipairs(model:GetDescendants()) do
		if d.Name == name and d:IsA(class) then return d end
	end
end

-- Repere du modele : position = centre du corps, LookVector = avant, UpVector = dos
local function modelFrame(model)
	local body, tail, dorsal = find(model, "Body", "Bone"), find(model, "TailFin", "Bone"), find(model, "DorsalFin", "Bone")
	local corps = find(model, "PB_Corps", "BasePart")
	if not (body and tail and dorsal and corps) then return nil end
	local forward = (body.WorldPosition - tail.WorldPosition).Unit
	local up = dorsal.WorldPosition - body.WorldPosition
	up = (up - forward * up:Dot(forward)).Unit
	return CFrame.lookAt(corps.Position, corps.Position + forward, up), corps
end

-- Clone, met a l'echelle, oriente, soude a la racine et place LineAnchor a la bouche. Renvoie le modele ou nil.
function FishModel.attach(root, char)
	local src = template()
	if not src then return nil end
	local fish = src:Clone()
	fish.Name = "FishModel"
	local frame, corps = modelFrame(fish)
	if not frame then
		warn("[FAH] PoissonBloc : os Body/TailFin/DorsalFin ou piece PB_Corps introuvables, poisson provisoire utilise.")
		fish:Destroy()
		return nil
	end
	-- Echelle : le corps doit faire environ 3,2 studs de large
	local size = math.max(corps.Size.X, corps.Size.Y, corps.Size.Z)
	if size > 0 and math.abs(size / FishModel.BodyWidth - 1) > 0.15 then
		fish:ScaleTo(fish:GetScale() * FishModel.BodyWidth / size)
		frame = modelFrame(fish)
	end
	-- Cap de depart : avant du modele vers +X de la racine (comme le provisoire), a plat, centre du corps sur la racine
	local rc = root.CFrame
	local flat = Vector3.new(rc.RightVector.X, 0, rc.RightVector.Z)
	flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(1, 0, 0)
	local heading = CFrame.lookAt(rc.Position, rc.Position + flat)
	fish:PivotTo(heading * frame:Inverse() * fish:GetPivot())
	frame = modelFrame(fish)
	-- Le modele forme un seul bloc autour de sa piece racine ; seule cette piece est jointe au HumanoidRootPart.
	-- En nage, Roblox couche et fait tourner le HumanoidRootPart : le client recalcule FishWeld.C0 chaque image
	-- (FishAnim) pour garder le poisson a plat, tourne vers sa direction de nage. Sans client, il reste soude tel quel.
	local fishRoot = fish.PrimaryPart or find(fish, "RootPart", "BasePart") or corps
	for _, d in ipairs(fish:GetDescendants()) do
		if d:IsA("JointInstance") or (d:IsA("Folder") and d.Name == "InitialPoses") then d:Destroy() end
	end
	-- Un AnimationController propre au poisson : sans lui, l'Animator du Humanoid prend la main sur ces os
	-- et remet leur Transform a zero chaque image (constate en Play le 20/12/2026).
	if not fish:FindFirstChildOfClass("AnimationController") then Instance.new("AnimationController").Parent = fish end
	local ac = fish:FindFirstChildOfClass("AnimationController")
	if not ac:FindFirstChildOfClass("Animator") then Instance.new("Animator").Parent = ac end
	for _, p in ipairs(fish:GetDescendants()) do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
			if p ~= fishRoot then
				local w = Instance.new("WeldConstraint")
				w.Part0, w.Part1, w.Parent = fishRoot, p, p
			end
		end
	end
	fish:SetAttribute("FishRig", true)
	-- Repere du corps (centre, avant = -Z, dos = +Y) exprime depuis la piece racine : sert au client pour orienter le poisson
	fish:SetAttribute("BodyToRoot", frame:Inverse() * fishRoot.CFrame)
	local weld = Instance.new("Weld")
	weld.Name = "FishWeld"
	weld.Part0, weld.Part1 = root, fishRoot
	weld.C0, weld.C1 = rc:Inverse() * fishRoot.CFrame, CFrame.identity
	weld.Parent = fishRoot
	fish.Parent = char
	-- Depart de la ligne : la bouche (piece PB_Bouche), un peu devant ; le client la deplace avec le poisson
	local mouth = find(fish, "PB_Bouche", "BasePart")
	local mouthPos = mouth and mouth.Position or (root.Position + flat * 1.05)
	fish:SetAttribute("MouthInBody", frame:PointToObjectSpace(mouthPos + flat * 0.1))
	local att = Instance.new("Attachment")
	att.Name = "LineAnchor"
	att.Position = rc:PointToObjectSpace(mouthPos + flat * 0.1)
	att.Parent = root
	FishModel.attachRod(fish, fishRoot, frame)
	return fish
end

-- P5.4 · canne a peche Maisons V3 (fiche produit) : tenue sur le flanc droit, scion vers l'avant et le haut.
-- Articulations (comme le squelette Blender) : RodRoot (poisson -> poignee), RodMid et RodTip (segments flexibles),
-- RodCrank (manivelle) ; le client (FishAnim) anime leurs C0 : lancer, tension, remontee, repos.
local ModelKit = require(shared:WaitForChild("ModelKit"))
FishModel.RodMount = CFrame.new(1.35, -0.35, 0.1) * CFrame.Angles(math.rad(-35), 0, 0)

function FishModel.attachRod(fish, fishRoot, frame)
	local rod = ModelKit.build(ModelKit.Rod, "Canne")
	for _, d in ipairs(rod.Details:GetChildren()) do d.Parent = rod end
	rod.Details:Destroy()
	local rf = frame * FishModel.RodMount
	rod:PivotTo(rf)
	local function part(n) return rod:FindFirstChild(n) end
	local handle, mid, tip, crank = part("RodHandle"), part("Mid"), part("Tip"), part("Crank")
	local function joint(name, p0, p1, at)
		local j = CFrame.new(at) * rf.Rotation
		local w = Instance.new("Weld")
		w.Name, w.Part0, w.Part1 = name, p0, p1
		w.C0, w.C1 = p0.CFrame:Inverse() * j, p1.CFrame:Inverse() * j
		w.Parent = p1
	end
	local function bottom(p) return (p.CFrame * CFrame.new(-p.Size.X / 2, 0, 0)).Position end
	for _, p in ipairs(rod:GetChildren()) do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
			p.Transparency = 1 -- cachee sous l'eau : le client la fait apparaitre en surface (FishAnim)
			local owner = p.Name:match("^Mid_") and mid or p.Name:match("^Tip_") and tip or p.Name:match("^Crank_") and crank
				or (p ~= handle and p ~= mid and p ~= tip and p ~= crank and handle)
			if owner then
				local w = Instance.new("WeldConstraint")
				w.Part0, w.Part1, w.Parent = owner, p, p
			end
		end
	end
	joint("RodRoot", fishRoot, handle, handle.Position)
	joint("RodMid", handle, mid, bottom(mid))
	joint("RodTip", mid, tip, bottom(tip))
	joint("RodCrank", handle, crank, crank.Position)
	local a = Instance.new("Attachment")
	a.Name, a.Position, a.Parent = "RodLine", Vector3.new(tip.Size.X / 2, 0, 0), tip
	rod.Parent = fish
	return rod
end

return FishModel
