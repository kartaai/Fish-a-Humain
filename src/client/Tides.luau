local player=game.Players.LocalPlayer
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
return function(O)
 local P=O.P
 local mist=Instance.new("Part")
 mist.Name="Plancton" mist.Transparency=1 mist.Size=Vector3.one*42
 mist.CanCollide=false mist.CanTouch=false mist.CanQuery=false mist.Anchored=true mist.Parent=O.root
 local function spray(parent)
  local e=Instance.new("ParticleEmitter")
  e.Texture="rbxasset://textures/particles/sparkles_main.dds"
  e.LightEmission=.66 e.Size=NumberSequence.new(.2,.05)
  e.Transparency=NumberSequence.new(.39,1)
  e.Color=ColorSequence.new(Color3.fromRGB(122,232,255))
  e.Lifetime=NumberRange.new(1,3) e.Rate=0 e.Parent=parent
  return e
 end
 local dust=spray(mist)
 -- filets de bulles qui suivent les courants autour du joueur : 6 emetteurs reutilises, jamais un par courant
 local streams={}
 for i=1,6 do
  local at=Instance.new("Attachment") at.Name="Filet" at.Parent=workspace.Terrain
  local e=spray(at) e.Texture="rbxasset://textures/particles/sparkles_main.dds" e.SpreadAngle=Vector2.one*7 e.Lifetime=NumberRange.new(1.4,2.6)
  e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(.3,.62),NumberSequenceKeypoint.new(1,0)}) e.EmissionDirection=Enum.NormalId.Front
  streams[i]={at=at,e=e}
 end
 local turn=0
 local function ribbon(eye)
  turn=turn%#streams+1
  local v=streams[turn]
  local best,score
  for _=1,7 do
   local a=math.random()*6.283
   local p=eye+V(math.cos(a)*math.random(12,58),math.random(-22,20),math.sin(a)*math.random(12,58))
   local f=O.flow(p)
   if f.Magnitude>2.2 and (not score or f.Magnitude>score) then best,score={p,f},f.Magnitude end
  end
  v.e.Enabled=best~=nil and P.particles and P.bubbles and not P.reduced
  if best then
   v.at.WorldCFrame=CFrame.lookAt(best[1],best[1]+best[2],math.abs(best[2].Unit.Y)>.95 and Vector3.xAxis or Vector3.yAxis)
   v.e.Rate=math.min(16,3+score)*({.4,.7,1,1.2})[P.effective] v.e.Speed=NumberRange.new(score*1.3,score*2.1)
  end
 end
 local nextRibbon=0
 local acc,speed,under,flow=0,0,false,Vector3.zero
 local foam
 game.RunService.Heartbeat:Connect(function(dt)
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not root then return end
  local p=root.Position
  local v=root.AssemblyLinearVelocity
  flow=flow:Lerp(O.flow(p),1-math.exp(-dt*3))
  O.stream=flow
  if not root.Anchored and flow.Magnitude>.05 and v:Dot(flow.Unit)<flow.Magnitude then
   root:ApplyImpulse(flow*root.AssemblyMass*math.min(dt,.05)*2.65)
  end
  acc+=dt
  if acc<1/(8+P.effective*4) then return end
  local t=os.clock()
  local eye=workspace.CurrentCamera.CFrame.Position
  local current=O.flow(eye)
  mist.CFrame=C(eye)
  dust.Enabled=P.particles and eye.Y<6 and not P.reduced and P.bubbles
  dust.Rate=(4+current.Magnitude)*P.effective
  dust.Acceleration=current+V(0,1,0)
  dust.Speed=NumberRange.new(.7,1.1+current.Magnitude*.5)
  if not foam or foam.Parent~=root then
   foam=spray(root) foam.Lifetime=NumberRange.new(.3,.72)
   foam.Speed=NumberRange.new(6,14) foam.SpreadAngle=Vector2.one*56 foam.Acceleration=V(0,-29,0)
  end
  if P.particles and P.bubbles and not P.reduced then
   if under and p.Y>=6 and v.Y>2 then foam:Emit(math.min(28,math.floor(v.Magnitude))) 
   elseif speed-v.Magnitude>7 then foam:Emit(6) end
  end
  under=p.Y<6 speed=v.Magnitude
  O.grass=false
  if t>nextRibbon then nextRibbon=t+.32 ribbon(eye) end
  for obj,b in pairs(O.beds) do
   local dist=(obj.Position-eye).Magnitude
   if dist>65+P.effective*26 then continue end
   if b.kind=="bed" and P.motion and not P.reduced and dist<90 then
    local f=O.flow(b.cf.Position)
    if (b.cf.Position-p).Magnitude<16*b.s then O.grass=true end
    obj:PivotTo(b.cf*R(.011*math.sin(t*.9+b.y)+f.Z*.0011,.02*math.sin(t*.6+b.y),.012*math.cos(t*1.1+b.y)-f.X*.0011))
   elseif b.kind=="plant" and P.motion and not P.reduced then
    local offset=obj.Position-p
    local f=O.flow(obj.Position)
    local push=math.max(0,1-offset.Magnitude/15)
    if push>.4 then O.grass=true end
    b.bend=(b.bend or Vector3.zero):Lerp(f*.012+offset*.058*push,1-math.exp(-acc*6))
    obj:PivotTo(C(b.cf.Position)*R(b.bend.Z,0,-b.bend.X)*R(.04*math.sin(t+b.y),b.y,.047*math.cos(t*1.3+b.y)))
   end
  end
  acc=0
 end)
end
