local cfg=require(script.Parent.Config)
local B=require(script.Parent.Biomes)
local V=Vector3.new
local A={order={"Start","Ice","Jungle","Metropolis"},sites={},animals={"Demoiselle","Papillon lagon","Sardine","Clown corail","Tortue verte","Raie manta","Méduse lune","Hippocampe","Crabe rouge","Poulpe","Requin gris","Dauphin","Baleine bleue","Phoque"},routes={}}
function A.zone(p)
 local id,d="Start",math.huge
 for _,k in ipairs(A.order) do
  local q=B.Regions[k].Center-p
  local r=Vector2.new(q.X,q.Z).Magnitude
  if r<d then id,d=k,r end
 end
 return id,d
end
function A.safe(p,m)
 for _,s in ipairs(A.sites) do if (p-s.p).Magnitude<18+m then return false end end
 for _,c in ipairs(cfg.Plots) do
  local x,z=p.X-c.X,p.Z-c.Z
  if x*x+z*z<(86+m)^2 or (x>76-m and x<226+m and math.abs(z)<24+m) then return false end
 end
 for _,r in pairs(B.Regions) do
  if math.abs(p.X-r.Center.X)<r.Size.X/2+m and math.abs(p.Z-r.Center.Z)<r.Size.Z/2+m then return false end
 end
 return true
end
function A.site(name,key,x,z,scale,rot)
 local p=V(x,-168,z)
 table.insert(A.sites,{name=name,key=key,p=p,s=scale,yaw=rot or 0,region=A.zone(p)})
end
A.site("Le Courlis","Wreck",-142,25,1.56,-.63)
A.site("Porte de nacre","StoneGate",-146,-63,1.31)
A.site("Tombe du colosse","Fossil",65,214,1.65)
A.site("Cave aux prismes","Grotto",-395,33,1.62)
A.site("Le veilleur","Sentinel",227,-135,1.5)
A.site("Trésor des marées","Coffer",-118,335,1.69)
A.site("L’ancre perdue","Mooring",249,248,2.1)
A.site("Colonnes d’azur","Vestige",-310,-408,1.4)
return A
