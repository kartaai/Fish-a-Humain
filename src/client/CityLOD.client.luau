-- Fish a Human! P5.4 · niveau de detail des maisons : au-dela de FAR studs, les accessoires (Details) sont retires
-- localement ; un seul script pour toutes les maisons, verification 2 fois par seconde.
local CollectionService = game:GetService("CollectionService")

local FAR = 160
local hidden = {} -- maison -> modele Details detache

while true do
	task.wait(0.5)
	local cam = workspace.CurrentCamera
	if cam then
		local eye = cam.CFrame.Position
		for _, house in ipairs(CollectionService:GetTagged("FAHHouse")) do
			local far = (house:GetPivot().Position - eye).Magnitude > FAR
			local d = hidden[house]
			if far and not d then
				d = house:FindFirstChild("Details")
				if d then
					hidden[house] = d
					d.Parent = nil
				end
			elseif not far and d then
				d.Parent = house
				hidden[house] = nil
			end
		end
		for house in pairs(hidden) do
			if not house.Parent then hidden[house] = nil end
		end
	end
end
