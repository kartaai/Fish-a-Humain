-- Lots P4 (indices inchangés). Les voies et les terrasses utilisent les mêmes rayons que Blender.
local layout = {
	Slots = {}, Yaws = {}, House = {9,9,9,9,9}, Buildings = {}, CivSpots = {}, DecorSpots = {},
	Gate = { Door={102.5,8.4,0}, Inside={70,3,0}, Outside={120,8.4,0} },
}
local function polar(r,a) return {r*math.cos(a),0,r*math.sin(a)} end
local n = 0
for d,count in ipairs({4,6,6,6,8}) do
	local slots, yaws = {}, {}
	for j=1,count do
		n+=1
		local radius, countRing, index = 16,4,n-1
		if n>16 then radius,countRing,index = 47,14,n-17
		elseif n>4 then radius,countRing,index = 31,12,n-5 end
		-- Split each half-ring at the boulevards.
		local a = (index+.5)*math.pi*2/countRing
		if countRing==14 then
			local q = math.floor(index/7)
			local k = index%7
			a = q*math.pi + (k<4 and (k+.5)*math.pi/8 or math.pi/2+(k-3.5)*math.pi/6)
		end
		slots[j],yaws[j]=polar(radius,a),-math.pi/2-a
	end
	layout.Slots[d],layout.Yaws[d]=slots,yaws
end
for i,name in ipairs({"Restaurant","Chantier","Labo","Farm","Workshop","PowerPlant","ResearchCenter","BaitFactory","AdvancedFactory"}) do
	local p=polar(65,(i-.5)*math.pi*2/9)
	if i<=3 then layout.Buildings[name]=p else table.insert(layout.CivSpots,p) end
end
for i=1,10 do layout.DecorSpots[i]=polar(36,(i-.25)*math.pi/5) end
return {
	Radius=86, Layout=layout,
	Hills={{62,-6,42,10},{-22,-5,72,9},{-74,-6,0,10},{-22,-5,-73,9},{60,-5,-44,8}},
	Parts={
		{ Collide = true, Color = {52,60,72}, Group = "Socle", Light = nil, Material = "DiamondPlate", Name = "SocleBase", Pos = {0,-3,0}, Rot = {{0,1,0},{-1,0,0},{0,0,1}}, Shape = "Cylinder", Size = {6,186,186}, Transparency = 0 },
		{ Collide = true, Color = {92,104,118}, Group = "Socle", Light = nil, Material = "Metal", Name = "SocleTop", Pos = {0,-0.3,0}, Rot = {{0,1,0},{-1,0,0},{0,0,1}}, Shape = "Cylinder", Size = {0.6,175,175}, Transparency = 0 },
		{ Collide = true, Color = {205,240,255}, Group = "Dome", Light = nil, Material = "SmoothPlastic", Name = "Dome", Pos = {0,0,0}, Rot = {{1,0,0},{0,1,0},{0,0,1}}, Shape = "Ball", Size = {172,172,172}, Transparency = 0.94 },
		{ Collide = true, Color = {112,196,92}, Group = "Ground", Light = nil, Material = "Grass", Name = "Ground", Pos = {0,0.1,0}, Rot = {{0,1,0},{-1,0,0},{0,0,1}}, Shape = "Cylinder", Size = {0.6,171.4,171.4}, Transparency = 0 },
		{ Collide = true, Color = {92,104,118}, Group = "Gate", Light = nil, Material = "Metal", Name = "GatePlinth", Pos = {94.9,-1.3,0}, Rot = {{1,0,0},{0,1,0},{0,0,1}}, Shape = "Block", Size = {18.2,3.5,30.562}, Transparency = 0 },
	},
}
