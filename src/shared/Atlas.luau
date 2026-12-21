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
A.routes={
 {"Dérive",V(-170,-50,20),V(-40,-80,246),68,4},
 {"Rapide",V(-343,-56,121),V(-390,-54,-286),58,15},
 {"Remontée",V(-113,-155,11),V(-113,-14,11),42,11},
 {"Plongée",V(199,-16,216),V(199,-151,216),38,9},
 {"Vortex",V(285,-140,-246),V(285,-16,-246),76,10},
 {"Banquise",V(-55,-32,-97),V(118,-53,-464),60,14},
 {"Canopée",V(102,-55,157),V(295,-32,443),56,12},
 {"Néon",V(296,-55,422),V(412,-42,54),67,13},
 {"Courant boréal",V(413,-42,-26),V(178,-64,-463),60,12},
}
function A.flow(p)
 if p.Y>3 or p.Y< -164 then return Vector3.zero end
 local v=Vector3.zero
 for i,r in ipairs(A.routes) do
  local ab=r[3]-r[2]
  local off=p-r[2]
  local delta=off-ab*math.clamp(off:Dot(ab)/ab:Dot(ab),0,1)
  local d=delta.Magnitude
  if d<r[4] then
   local dir=i==5 and Vector3.new(-delta.Z,4,delta.X)/math.max(10,d) or ab.Unit
   v+=dir*r[5]*(1-(d/r[4])^2)
  end
 end
 return v*math.min(1,15/math.max(.1,v.Magnitude),(.02*(p.Y+164))^.5,(3-p.Y)/15)
end
A.Ice={"Serriste","Chef polaire","Bâtisseur de glace","Ouvrier du froid","Opticien des neiges","Glaciologue"}
A.site("Palais de givre","IceCave",6,-418,1.47,math.pi)
A.site("Veine boréale","Prisms",214,-393,1.8)
A.Jungle={"Cultivateur tropical","Chef des îles","Architecte explorateur","Ouvrier forestier","Opticien aventurier","Naturaliste"}
A.site("La cité des lianes","SunTemple",246,356,1.14,math.pi)
A.site("Faille orchidée","Grotto",365,364,1.26)
A.site("Palétuvier géant","Roots",107,585,1.54)
A.Metropolis={"Hydroponiste","Chef moléculaire","Architecte futuriste","Ouvrier robotique","Opticien cybernétique","Scientifique avancé"}
A.site("Métro englouti","SeaTube",342,2,1.35)
A.site("Réacteur des abysses","Dynamo",334,148,1.27)
A.site("Tours noyées","Spire1",596,187,1.12)
return A
