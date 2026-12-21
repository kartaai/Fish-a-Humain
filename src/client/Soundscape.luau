local H=game:GetService("SoundService")
local P=require(script.Parent.UI.Preferences)
local S={loops={},groups={},voices={},clock=0,duck=0}
local clips={tone="volume_slider.ogg",air="action_falling.ogg",water="action_swim.mp3",wave="impact_water.mp3",hit="action_jump_land.mp3",bass="impact_explosion_03.mp3",tick="action_footsteps_plastic.mp3"}
local function sound(id,group,parent,loop)
 local s=Instance.new("Sound")
 s.SoundGroup=S.groups[group] s.SoundId="rbxasset://sounds/"..clips[id]
 s.Volume=0 s.Looped=loop s.RollOffMinDistance=9 s.RollOffMaxDistance=118
 s.Name="FAH_"..id s.Parent=parent or H
 return s
end
local function newGroup(k,parent)
 local g=Instance.new("SoundGroup")
 g.Name="Mix_"..k g.Parent=parent or H S.groups[k]=g
 return g
end
local function layer(name,id,pitch,group)
 local s=sound(id,group or "ambience",nil,true)
 s.PlaybackSpeed=pitch s:Play() S.loops[name]=s
end
function S.start(O)
 local master=newGroup("master")
 for _,k in ipairs({"ambience","fishing","interface","fauna","others","theme"}) do newGroup(k,master) end
 local eq=Instance.new("EqualizerSoundEffect",S.groups.ambience)
 layer("depth","water",.41) layer("tide","wave",.47) layer("wind","air",.54)
 local whale=sound("tone","fauna",nil,false)
 whale.RollOffMinDistance=65 whale.RollOffMaxDistance=450
 local call=0
 local last=0
 game.RunService.Heartbeat:Connect(function(dt)
  S.clock+=dt
  if S.clock-last<.05 then return end
  local t=S.clock
  local step=math.min(.3,t-last) last=t
  local eye=workspace.CurrentCamera.CFrame.Position
  local depth=math.clamp((8-eye.Y)/154,0,1)
  local zone,d=O.A.zone(eye)
  local stream=O.flow(eye).Magnitude
  local a=math.min(1,step*2.7)
  local function gain(k,goal)
   local s=S.loops[k] s.Volume+=(goal-s.Volume)*a
  end
  eq.HighGain=-27*depth eq.MidGain=-8*depth
  gain("depth",.041+.099*depth+.003*stream)
  gain("tide",math.max(0,1-depth*4)*.068)
  gain("wind",.028+stream*.008+(zone=="Ice" and .056 or 0))
  for k,g in pairs(S.groups) do
   local vol=k=="theme" and P.music or P[k] or 1
   if k=="master" then vol=P.sound end
   if (k=="ambience" or k=="theme") and S.duck>t then vol*=.25 end
   g.Volume+=(vol-g.Volume)*a
  end
  if t>call then
   for pod in pairs(O.swim) do
    if pod.k==12 and pod.members[1] then
     if not whale.Parent then whale=sound("tone","fauna",nil,false) end
     whale.RollOffMinDistance=58 whale.RollOffMaxDistance=440
     whale.Parent=pod.members[1].o whale.Volume=.27 whale.PlaybackSpeed=.28 whale:Play()
     call=t+math.random(14,32) break
    end
   end
  elseif whale.Parent and whale.IsPlaying then whale.PlaybackSpeed=.236+.058*math.cos(whale.TimePosition*7) end
  if S.update then S.update(O,t,step,eye,depth,zone,d,stream) end
 end)
end
return S
