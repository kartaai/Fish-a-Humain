local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local Markers = require(script.Parent.WorldMarkers)

local P = { fx=2,reduced=false, sound = 1, music = .7, ambience = .8, fishing = 1, interface = .8, fauna = .9, others = .6, soft = false, quality = 2, bubbles=true,camera=true, effective=2, motion=true, particles=true, lights=true, shadows=true, markers = true }
local player=game.Players.LocalPlayer
local originals = {}
local groups

local function ensureGroups()
	if groups then return end
	groups = {}
	for _, kind in ipairs({ "sound", "music" }) do
		local group = Instance.new("SoundGroup")
		group.Name = "FAH_" .. kind
		group.Volume = P[kind]
		group.Parent = SoundService
		groups[kind] = group
	end
	local function route(sound)
		if not sound:IsA("Sound") or sound.SoundGroup or sound.Name:sub(1,4)=="FAH_" then return end
		local name = string.lower(sound.Name)
		local music = sound:GetAttribute("Music") or name:find("music", 1, true) or name:find("musique", 1, true)
		sound.SoundGroup = groups[music and "music" or "sound"]
	end
	for _, sound in ipairs(game:GetDescendants()) do route(sound) end
	game.DescendantAdded:Connect(function(sound) if sound:IsA("Sound") then task.defer(route, sound) end end)
end

local keys={"fx","reduced","sound","music","ambience","fishing","interface","fauna","others","soft","quality","motion","particles","bubbles","shadows","lights","camera","markers"}
local pending,loaded=0,false
local effects=setmetatable({},{__mode="k"})
local function applyEffect(v)
	local e=effects[v]
	if v:IsA("ParticleEmitter") then
		local bubble=v.Parent and v.Parent.Name=="Vent"
		v.Enabled=e.on and (if bubble then P.bubbles else P.particles)
		v.Rate=e.rate*({.12,.52,.8,1})[P.effective]*(P.reduced and .15 or 1)
	elseif v:IsA("Light") or v:IsA("Beam") then
		v.Enabled=e.on and P.lights and P.effective>1 and not P.reduced
	end
end
local function track(v)
	if not (v:IsA("ParticleEmitter") or v:IsA("Light") or v:IsA("Beam")) then return end
	if not effects[v] then effects[v]={on=v.Enabled,rate=v:IsA("ParticleEmitter") and v.Rate or 0} end
	applyEffect(v)
end
task.spawn(function()
	local ambiance=workspace:WaitForChild("FAH_World"):WaitForChild("Ambiance",45)
	ambiance.DescendantAdded:Connect(function(v) task.defer(track,v) end)
	for _,v in ipairs(ambiance:GetDescendants()) do track(v) end
end)
local function apply()
	ensureGroups()
	groups.sound.Volume=P.sound
	groups.music.Volume=P.music
	Markers.setEnabled(P.markers)
	player:SetAttribute("LagoonQuality",P.effective)
	player:SetAttribute("LagoonMotion",P.motion)
	player:SetAttribute("LagoonBubbles",P.bubbles)
	player:SetAttribute("LagoonCamera",P.camera and not P.reduced)
	player:SetAttribute("LagoonReduced",P.reduced)
	for v in pairs(effects) do if v.Parent then applyEffect(v) end end
	for _,v in ipairs(Lighting:GetChildren()) do
		if v.Name:sub(1,4)=="FAH_" and (v:IsA("BloomEffect") or v:IsA("SunRaysEffect")) then
			if originals[v]==nil then originals[v]=v.Enabled end
			v.Enabled=originals[v] and P.lights and P.effective>1 and not P.reduced
			if v:IsA("BloomEffect") then v.Intensity=({0,.42,.55,.72})[P.effective] end
		end
	end
end
function P.load(t)
	if loaded then return end
	loaded=true
	-- premiere visite sur mobile : densite, portee et effets s'ajustent seuls a la fluidite mesuree
	if next(t)==nil and game:GetService("UserInputService").TouchEnabled then P.quality=5 end
	for _,k in ipairs(keys) do if type(t[k])==type(P[k]) then P[k]=t[k] end end
	P.effective=P.quality==5 and 2 or P.quality
	apply()
end
function P.set(k,v)
	P[k]=v
	if k=="quality" then P.effective=v==5 and 2 or v end
	apply()
	pending+=1
	local stamp=pending
	task.delay(.25,function()
		if stamp~=pending then return end
		local data={}
		for _,key in ipairs(keys) do data[key]=P[key] end
		game.ReplicatedStorage.FAHRemotes.Preferences:FireServer(data)
	end)
end
function P.setVolume(kind,value) P.set(kind,math.clamp(value,0,1)) end
local frames,elapsed,low,high=0,0,0,0
game.RunService.Heartbeat:Connect(function(dt)
	if P.quality~=5 then return end
	frames+=1 elapsed+=dt
	if elapsed<3 then return end
	local fps=frames/elapsed
	frames,elapsed=0,0
	low=fps<38 and low+1 or 0
	high=fps>56 and high+1 or 0
	if low>=3 or high>=6 then
		local level=math.clamp(P.effective+(low>=3 and -1 or 1),1,4)
		low,high=0,0
		if level~=P.effective then P.effective=level apply() end
	end
end)
return P
