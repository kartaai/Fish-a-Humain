-- Fish a Human! · cadrage de la camera (pur, testable hors jeu).
local CameraRig = {}

-- Retourne CFrame et champ de vision. fishPos : poisson ; domePos : cloche du joueur (ou nil) ; baitPos : appat (ou nil).
function CameraRig.compute(fishPos, domePos, aspect, baitPos)
	local portrait = aspect < 1
	local zc = fishPos.Z
	if domePos then zc += (domePos.Z - fishPos.Z) * (portrait and 0.5 or 0.35) end
	local maxOff = portrait and 14 or 26 -- le poisson reste toujours dans le cadre
	zc = fishPos.Z + math.clamp(zc - fishPos.Z, -maxOff, maxOff)
	if baitPos then zc += (baitPos.Z - zc) * 0.4 end
	zc = fishPos.Z + math.clamp(zc - fishPos.Z, -maxOff, maxOff)
	local back = portrait and 55 or 40
	local camX = math.min(-62, fishPos.X - back)
	local lookX = camX + 74
	if baitPos then lookX += math.clamp((baitPos.X - lookX) * 0.3, -12, 12) end
	return CFrame.lookAt(Vector3.new(camX, portrait and 56 or 34, zc), Vector3.new(lookX, 4, zc)), portrait and 105 or 70
end

-- Projection ecran normalisee (-1..1) ; nil si derriere la camera.
function CameraRig.project(cf, fov, aspect, point)
	local rel = cf:PointToObjectSpace(point)
	local depth = -rel.Z
	if depth <= 0.1 then return nil end
	local t = math.tan(math.rad(fov) / 2)
	return rel.X / (depth * t * aspect), rel.Y / (depth * t)
end

function CameraRig.visible(cf, fov, aspect, point, margin)
	local x, y = CameraRig.project(cf, fov, aspect, point)
	margin = margin or 0.92
	return x ~= nil and math.abs(x) <= margin and math.abs(y) <= margin
end

return CameraRig
