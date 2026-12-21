-- Local indexed Blender meshes. No HTTP, asset uploads or physics for decorations.
local Asset = game:GetService("AssetService")
local Encoding = game:GetService("EncodingService")
local data = require(script.Parent.LagoonData)

local function bake(key)
	local b = Encoding:DecompressBuffer(Encoding:Base64Decode(buffer.fromstring(data[key])), Enum.CompressionAlgorithm.Zstd)
	local m = assert(Asset:CreateEditableMesh(), "mesh memory budget")
	local palette,vertices,normals = {},{},{}
	local count = buffer.readu16(b,0)
	local offset = 3
	for i=0,buffer.readu8(b,2)-1 do
		palette[i]=m:AddColor(Color3.fromRGB(buffer.readu8(b,offset),buffer.readu8(b,offset+1),buffer.readu8(b,offset+2)),1)
		offset+=3
	end
	for i=0,count-1 do
		vertices[i]=m:AddVertex(Vector3.new(buffer.readi16(b,offset),buffer.readi16(b,offset+2),buffer.readi16(b,offset+4))/256)
		offset+=6
	end
	for j=offset,buffer.len(b)-7,7 do
		local a,b1,c=vertices[buffer.readu16(b,j)],vertices[buffer.readu16(b,j+2)],vertices[buffer.readu16(b,j+4)]
		local col=palette[buffer.readu8(b,j+6)]
		local v=m:GetPosition(a)
		local cross=(m:GetPosition(b1)-v):Cross(m:GetPosition(c)-v)
		if cross.Magnitude<1e-8 then continue end
		local face=m:AddTriangle(a,b1,c)
		local dir=cross.Unit
		local normal=normals[dir]
		if not normal then normal=m:AddNormal(dir) normals[dir]=normal end
		m:SetFaceNormals(face,{normal,normal,normal})
		m:SetFaceColors(face,{col,col,col})
	end
	m:RemoveUnused()
	local center=m:GetCenter()
	-- Recenter vertices before freezing to keep bounding boxes and selection aligned.
	for _,id in pairs(vertices) do m:SetPosition(id,m:GetPosition(id)-center) end
	local status,content=Asset:CreateDataModelContentAsync(Content.fromObject(m))
	m:Destroy()
	assert(status==Enum.CreateContentResult.Success,tostring(status))
	local part=Asset:CreateMeshPartAsync(content,{CollisionFidelity=Enum.CollisionFidelity.Box})
	part.Color=Color3.new(1,1,1)
	part.Material=Enum.Material.SmoothPlastic
	part:SetAttribute("Center",center)
	part.Name=key
	part.Anchored=true
	return part
end

return function()
	local kit=Instance.new("Folder")
	kit.Name="LagoonKit"
	kit.Parent=game.ReplicatedStorage
	local priority={"Kelp","Reef1","Reef2","Reef3","Reef4","Rim","Gate","Beacons","Road1","Fountain1","Bench","Lamp1","Tree0","Tree1","Tree2","Hedge","Well","Crate"}
	local queued={}
	for _,key in ipairs(priority) do queued[key]=true end
	for key in pairs(data) do if not queued[key] then table.insert(priority,key) end end
	local index=0
	for worker=1,3 do
		task.spawn(function()
			while index<#priority do
				index+=1
				local key=priority[index]
				local ok,part=pcall(bake,key)
				if ok then part.Parent=kit else warn("[Lagon] "..key.." "..tostring(part)) end
				task.wait()
			end
		end)
	end
end
