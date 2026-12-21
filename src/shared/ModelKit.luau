-- Kit de la canne.
local HM = require(script.Parent:WaitForChild("HouseModels"))

local Kit = {}
local SHAPES = { C = Enum.PartType.Cylinder, S = Enum.PartType.Ball }
local rad = math.rad

-- Construit les pieces dans un Model ; les petits accessoires vont dans un sous-modele "Details" (masque au loin).
function Kit.build(parts, name)
	local model = Instance.new("Model")
	model.Name = name
	local details = Instance.new("Model")
	details.Name = "Details"
	details.Parent = model
	for _, q in ipairs(parts) do
		local p = q[1] == "W" and Instance.new("WedgePart") or Instance.new("Part")
		if SHAPES[q[1]] then p.Shape = SHAPES[q[1]] end
		p.Name = q[15]
		p.Size = Vector3.new(q[2], q[3], q[4])
		p.CFrame = CFrame.new(q[5], q[6], q[7]) * CFrame.Angles(rad(q[8]), rad(q[9]), rad(q[10]))
		p.Color = HM.Palette[q[11]]
		p.Material = Enum.Material[HM.Materials[q[12]]]
		p.Transparency = q[14]
		p.Anchored, p.CanCollide, p.CanTouch = true, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if q[13] == 1 then
			p.CanQuery, p.CastShadow = false, false
			p.Parent = details
		else
			p.Parent = model
		end
	end
	model.WorldPivot = CFrame.identity
	return model
end

Kit.Rod = HM.Rod
return Kit
