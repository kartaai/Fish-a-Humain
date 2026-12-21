local cfg=require(script.Parent.Config)
local B=require(script.Parent.Biomes)
local V=Vector3.new
local A={order={"Start","Ice","Jungle","Metropolis"},sites={},animals={"Demoiselle","Papillon lagon","Sardine","Clown corail","Tortue verte","Raie manta","Méduse lune","Hippocampe","Crabe rouge","Poulpe","Requin gris","Dauphin","Baleine bleue","Phoque","Baudroie abyssale","Murène tachetée","Narval","Chirurgien bleu","Poisson-globe","Mouette rieuse","Manchot","Toucan","Perroquet ara","Papillon azur","Drone livreur"},routes={}}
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
 for _,s in ipairs(A.sites) do if (p-s.p).Magnitude<(s.r or 18)+m then return false end end
 for _,c in ipairs(cfg.Plots) do
  local x,z=p.X-c.X,p.Z-c.Z
  if x*x+z*z<(86+m)^2 or (x>76-m and x<226+m and math.abs(z)<24+m) then return false end
 end
 for _,r in pairs(B.Regions) do
  if math.abs(p.X-r.Center.X)<r.Size.X/2+m and math.abs(p.Z-r.Center.Z)<r.Size.Z/2+m then return false end
 end
 return true
end
function A.site(name,key,x,z,scale,rot,radius)
 local p=V(x,-168,z)
 table.insert(A.sites,{name=name,key=key,p=p,s=scale,yaw=rot or 0,r=radius,region=A.zone(p)})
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
-- P7 : lieux remarquables ajoutes (positions verifiees : hors terrariums, sas et iles)
for _,v in ipairs({
 {"Le Grand Galion","Galleon",-202,5,1.25,.5,45},
 {"Le Roi pêcheur","AnglerKing",-136,-114,1.25,2.6,30},
 {"L’Avenue engloutie","SunkenTemple",-418,299,1.2,.4,42},
 {"Cimetière des géants","WhaleBones",-420,-59,1.3,1.1,52},
 {"Magot du corsaire","TreasureHoard",-301,22,1.5,-.7,18},
 {"Cercle des murmures","RuneCircle",184,-279,1.3,0,26},
 {"Bathyscaphe oublié","Bathyscaphe",386,171,1.2,2.2,22},
 {"Passage luminescent","CavernPass",-56,-339,1.15,.5,42},
 {"Canyon des courants","CanyonPass",-452,-417,1.15,.9,46},
 {"Arche des amoureux","Arch0",-30,253,1.2,.3,34},
 {"Porte du large","Arch0",233,-61,1.25,1.4,34},
 {"Tunnel de cristal","CavernPass",-23,-517,1.1,1.5,42},
 {"Cœur de glace","Geode0",229,-472,2.4,0,20},
 {"Temple de la canopée","SunkenTemple",169,533,1.1,-1.5,42},
 {"Gorge des lianes","CanyonPass",436,473,1.1,.6,46},
 {"Balise ancestrale","RuneCircle",400,-109,1.35,.4,26},
 {"Le Dernier Convoi","Galleon",628,109,1.15,-1.2,45},
 {"Cellier d’amphores","Amphorae",55,268,1.4,0,18},
 {"Gardien du silence","AnglerKing",-560,430,1.35,-.8,30},
 {"Pont du corail","Arch1",-298,421,1.4,2,26},
}) do A.site(table.unpack(v)) end
-- Especes par region (numero = modele Swimmer ; l'index du carnet est numero + 1). Voyageurs : visibles partout.
A.habitats={Start={0,1,2,3,4,7,8,11,6,9,10,17,17,18,15},Ice={2,13,6,2,13,11,16,16},Jungle={1,3,4,5,7,8,9,4,0,17,15,18},Metropolis={2,5,6,6,9,10,14,14,14}}
A.roaming={[2]=true,[12]=true}
A.sky={Start={19,23},Ice={20,19},Jungle={21,22,23},Metropolis={24,19}}
function A.lives(index,p) -- l'espece numero index du carnet peut-elle etre vue depuis p ?
 local k=index-1
 local id,d=A.zone(p)
 if index>=19 then return A.sky[id]~=nil and table.find(A.sky[id],index)~=nil and d<330 end
 return A.roaming[k] or table.find(A.habitats[id],k)~=nil
end
return A
