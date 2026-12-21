local L=game.Lighting
local hues={Ice="B8EFFB",Start="C2F6FF",Jungle="9BFFE7",Metropolis="C6CAFF"}
local glow={TidePlant4=true,TidePlant8=true,Prisms=true,Atoll4=true,Meadow3=true,BloomGrove=true,GlowCaps=true,SpiralGarden=true}
local lamp={BloomGrove="9B8BFF",GlowCaps="5BFFDC",Meadow3="6FE8FF",SpiralGarden="7BC4FF",Geode0="8FE9FF",Geode1="B89BFF",Geode2="7CFFD9",RuneCircle="5BFFDC",CavernPass="8FD8FF",Prisms="8FE9FF"}
return function(O)
 local cc=L:WaitForChild("FAH_Color")
 local atm=L:WaitForChild("FAH_Atmosphere")
 local bloom=L:WaitForChild("FAH_Bloom")
 local white=Color3.new(1,1,1)
 local pool={} -- quelques lumieres seulement, deplacees vers les plantes les plus proches
 for i=1,8 do
  local at=Instance.new("Attachment") at.Name="Lueur" at.Parent=workspace.Terrain
  local l=Instance.new("PointLight") l.Range=26 l.Brightness=0 l.Shadows=false l.Parent=at
  pool[i]={at=at,l=l}
 end
 while task.wait(.18) do
  local p=workspace.CurrentCamera.CFrame.Position
  local hour=workspace:GetAttribute("FAHHour") or (workspace:GetServerTimeNow()/50+9)%24
  local day=math.clamp(.56-.68*math.cos(hour*math.pi/12),0,1)
  O.light=day O.hour=hour
  local id=O.A.zone(p)
  local depth=math.clamp((8-p.Y)/155,0,1)
  if game.Players.LocalPlayer:GetAttribute("FAHObserve") then depth*=.34 end
  O.depth=depth
  local color=Color3.fromHex(hues[id])
  local night=1-day
  L.ClockTime=hour L.Brightness=1.3+day*.62
  L.Ambient=Color3.fromRGB(88,128,172):Lerp(color,.12+.1*day)
  L.OutdoorAmbient=Color3.fromRGB(104,136,186):Lerp(color,.2+.18*day)
  bloom.Threshold=1.5-.5*night
  L.ExposureCompensation+=((night*.62+depth*.12-.2)-L.ExposureCompensation)*.12
  cc.TintColor=cc.TintColor:Lerp(white:Lerp(color,.17+.4*depth),.13)
  cc.Brightness=.012-.02*depth
  atm.Density=.27+.12*depth
  workspace.Terrain.WaterColor=workspace.Terrain.WaterColor:Lerp(Color3.fromRGB(24,118,168):Lerp(color,.16),.06)
  workspace.Terrain.WaterTransparency=.88-.1*depth
  local lit=O.P.lights and not O.P.reduced
  local near={}
  for obj,b in pairs(O.beds) do
   local d=(obj.Position-p).Magnitude
   if d<140 then
    local mat=glow[b.k] and day<.5 and lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
    if obj.Material~=mat then obj.Material=mat end
    if b.kind=="rock" or b.kind=="reef" or b.k=="Grotto" then
     -- reflets ondulants de la surface sur la roche et le corail, plus forts pres de la surface et de jour
     local v=O.P.motion and not O.P.reduced and (.05+.06*day)*math.sin(os.clock()*1.57+obj.Position.X*.2)*math.sin(os.clock()*.83+obj.Position.Z*.17) or 0
     obj.Color=(b.tint or white):Lerp(color,math.clamp(.2+v*3,0,1))
    end
    if lamp[b.k] then table.insert(near,{d,obj,lamp[b.k]}) end
   end
  end
  if night>.35 then
   for obj,v in pairs(O.lamps or {}) do
    local d=(obj.Position-p).Magnitude
    if d<150 then table.insert(near,{d*.8,obj,v[1],v[2]}) end
   end
  end
  table.sort(near,function(a,b) return a[1]<b[1] end)
  local max=lit and O.P.effective*2 or 0
  for i,v in ipairs(pool) do
   local n=near[i]
   if n and i<=max then
    v.at.WorldPosition=n[2].Position+Vector3.yAxis*(n[4] and n[4]*.4 or 4)
    v.l.Color=Color3.fromHex(n[3])
    v.l.Brightness+=((.35+1.5*night)-v.l.Brightness)*.3
   else v.l.Brightness*=.6 end
   v.l.Enabled=v.l.Brightness>.05
  end
 end
end
