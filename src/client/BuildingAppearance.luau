-- All ornaments remain inside the original parcel.
local make=require(script.Parent.LagoonMesh)
local P=require(script.Parent.UI.Preferences)
local shared=game.ReplicatedStorage.FishAHuman
local cfg=require(shared.Config)
local R=require(shared.RarityCatalog)
local catalog=require(shared.Catalog)
local C,A=CFrame.new,CFrame.Angles
local B={}
function B.apply(m,body,an,cf,s,h,age,variant,near)
	local r=R.ById[h[5]] or R.List[1]
	local mutation=h[3]
	local md=catalog.find(catalog.Mutations,mutation)
	local n=r.Stars
	local name=cfg.Jobs[h[2]].Label
	m:SetAttribute("Info",(h[7] or name).."  •  "..name.."  •  "..r.Label.."  •  "..(md and md.Label or ""))
	body.Color=Color3.new(1,1,1):Lerp(r.Color,n==8 and .76 or n*.053)
	if not near then return r end
	local roof=age==1 and 6.4 or age==2 and (7.72+3.45*(variant%2)) or 12.51+variant*3.45
	local function ornament(key,x,y,z,size,color,kind,tilt)
		local base=cf*C(x*s,y*s,z*s)*(tilt or C())
		local part=make(m,key,base,size*s)
		part.Color=color
		if P.lights and not P.reduced and n>=3 and (key=="Halo" or key=="Star") then part.Material=Enum.Material.Neon end
		if kind then table.insert(an,{part,base,kind}) end
		return part
	end
	if h[8]=="Ice" or h[8]=="Jungle" or h[8]=="Metropolis" then
		ornament(h[8].."Trim"..age,0,0,0,1,Color3.new(1,1,1))
		if h[8]=="Metropolis" and n>=6 then
			for i=-1,1,2 do ornament("Halo",0,roof+2+i*.65,0,2.7+i*.36,r.Accent,"halo") end
		end
	end
	if n>=2 then
		local trim=ornament("Braid",0,2.18,1.61,3.49,r.Color)
		trim.Material=Enum.Material.Metal
	end
	if n>=3 then
		ornament("Star",0,4.87,3.58,1.65,r.Accent,n>=6 and "sign" or nil)
	end
	if n>=4 then
		for i=-1,1,2 do ornament("Shard",i*3.19,3.99,2.75,1.67,r.Accent) end
	end
	if n>=5 then
		ornament("Crown",0,roof+.24,0,2.6,r.Accent)
		if age==1 then
			for i=-1,1,2 do
				local panel=Instance.new("Part")
				panel.Anchored=true panel.CanCollide=false panel.CanQuery=false panel.CanTouch=false
				panel.Size=Vector3.new(4.79,.15,6.52)*s
				panel.Color=r.Color panel.Material=Enum.Material.SmoothPlastic
				panel.CFrame=cf*C(i*2.05*s,5.51*s,0)*A(0,0,-i*.49)
				panel.Parent=m
			end
		end
	end
	if n>=6 then
		ornament("Star",0,roof+2,0,1.98,r.Accent,"orbit")
		if P.particles and P.motion and not P.reduced then ornament("Puff",1.94,roof+1,-1.37,.68,r.Color,"smoke") end
	end
	if n>=7 then ornament("Halo",0,roof+.2,0,3.1,r.Accent,"halo") end
	if mutation=="Golden" then
		ornament("Mantle",0,.44,0,3.24,Color3.fromRGB(255,182,32)).Material=Enum.Material.Metal
	elseif mutation=="Giant" then
		ornament("Crown",0,roof+.36,0,3.4,md.Color)
	elseif mutation=="Crystal" or n==8 then
		for i=-1,1,2 do ornament("Shard",3.42*i,1.35,3.05,3,Color3.fromRGB(87,249,255),nil,A(0,0,-i*.23)) end
	end
	if mutation=="Ghost" then
		body.Transparency=.23
		if P.particles and P.motion and not P.reduced then ornament("Puff",0,1.34,3,1.45,md.Color,"smoke") end
	elseif mutation=="Rainbow" then
		ornament("Halo",0,roof,0,3.16,md.Color,"spectrum")
	elseif mutation=="Cosmic" or mutation=="Singularity" or n==8 then
		for j=1,2 do
			ornament(mutation=="Cosmic" and "Orb" or "Shard",0,roof+1.6,0,1.98,j==1 and r.Accent or md.Color,"orbit",A(0,math.pi*j,0))
		end
	end
	return r
end
return B
