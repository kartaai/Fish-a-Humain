local L=game.Lighting
local hues={Ice="B8EFFB",Start="C2F6FF",Jungle="9BFFE7",Metropolis="C6CAFF"}
return function(O)
 local cc=L:WaitForChild("FAH_Color")
 local atm=L:WaitForChild("FAH_Atmosphere")
 local white=Color3.new(1,1,1)
 while task.wait(.18) do
  local p=workspace.CurrentCamera.CFrame.Position
  local hour=(workspace:GetServerTimeNow()/50+9)%24
  local day=math.clamp(.51-.62*math.cos(hour*math.pi/12),0,1)
  O.light=day
  local id=O.A.zone(p)
  local depth=math.clamp((8-p.Y)/155,0,1)
  if game.Players.LocalPlayer:GetAttribute("FAHObserve") then depth*=.34 end
  local color=Color3.fromHex(hues[id])
  L.ClockTime=hour L.Brightness=1.28+day*1.04
  L.Ambient=Color3.fromRGB(72,113,154):Lerp(color,.09+.1*day)
  L.OutdoorAmbient=Color3.fromRGB(85,116,164):Lerp(color,.18+.18*day)
  cc.TintColor=cc.TintColor:Lerp(white:Lerp(color,.21+.5*depth),.13)
  cc.Brightness=.032-.053*depth-.046*(1-day)
  atm.Density=.29+.13*depth
  workspace.Terrain.WaterColor=workspace.Terrain.WaterColor:Lerp(Color3.fromRGB(19,104,151):Lerp(color,.13),.06)
  workspace.Terrain.WaterTransparency=.85-.12*depth
  for obj,b in pairs(O.beds) do
   if (obj.Position-p).Magnitude<125 then
    local glow=b.k=="TidePlant4" or b.k=="Prisms" or b.k=="Atoll4" or b.k=="TidePlant8"
    obj.Material=glow and day<.47 and O.P.lights and not O.P.reduced and Enum.Material.Neon or Enum.Material.SmoothPlastic
    if b.kind=="rock" or b.kind=="reef" or b.k=="Grotto" then
     local v=O.P.motion and not O.P.reduced and .08*math.sin(os.clock()*1.57+obj.Position.X*.2) or 0
     obj.Color=white:Lerp(color,.32+v*3)
    end
   end
  end
 end
end
