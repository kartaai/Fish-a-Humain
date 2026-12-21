local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos=math.sin,math.cos
local habitats={Start={0,1,2,3,4,7,8,11,6,9,10,17,17,18,15},Ice={2,13,6,2,13,11,16,16},Jungle={1,3,4,5,7,8,9,4,0,17,15,18},Metropolis={2,5,6,6,9,10,14,14,14}}
local size={.74,.81,.56,.64,1.58,1.88,.97,.8,.91,1.1,2.65,2.11,7,1.37,2.3,1.15,2.1,.98,1.05}
local school={[0]=2,[1]=2,[2]=4,[3]=2,[17]=3}
local tail={[14]=1.9,[15]=3.15,[16]=2.05,[17]=1.5,[18]=1.25}
local flat={[11]=true,[12]=true,[13]=true,[16]=true} -- nageoire caudale horizontale
return function(O)
 local A,P=O.A,O.P
 local pods={}
 local rng=Random.new(1747)
 local function pod(k,p,travel)
  table.insert(pods,{k=k,p=p,t=rng:NextNumber(0,6),travel=travel,flow=Vector3.zero})
 end
 for x=-815,723,83 do for z=-710,728,86 do
  local p=V(x+rng:NextInteger(-28,28),rng:NextInteger(-142,-17),z+rng:NextInteger(-33,33))
  local h=habitats[A.zone(p)]
  local k=h[rng:NextInteger(1,#h)]
  if A.safe(p,12) then
   if k==8 or k==9 then p=O.floor(p)+Vector3.yAxis*1.35
   elseif k==14 or k==15 then p=O.floor(p)+Vector3.yAxis*rng:NextInteger(9,21) end
   pod(k,p)
  end
 end end
 for i,k in ipairs({3,5,6,4,7,9,1,8}) do
  local p=V(-148+36*cos(i*2.7),-139+13*sin(i*1.7),22+36*sin(i*2.7))
  pod(k,(k==8 or k==9) and O.floor(p)+Vector3.yAxis*1.5 or p)
 end
 for i=1,5 do pod(i%2==0 and 12 or 2,V(-330,-42-i*10,-726+i*246),true) end
 local kit=game.ReplicatedStorage:WaitForChild("LagoonKit")
 local function spawn(a,q)
  local k=a.k
  local key="Swimmer"..k
  if not kit:FindFirstChild(key) then return end
  local count=school[k] and ((a.travel and 8 or school[k])*q+1) or 1
  local m=Instance.new("Folder",O.root) m.Name="Pod"..k
  a.model=m a.members={} a.q=q
  if k==8 or k==9 then O.make(m,k==9 and "Atoll1" or "Boulders",C(a.p-Vector3.yAxis*1.65),.74) end
  for i=1,count do
   local s=size[k+1]*(1+sin(i*4)*.11)
   local function part(key) return O.make(m,key,C(a.p),s) end
   local b={o=part(key),s=s,off=i==1 and Vector3.zero or V(3.6*sin(i*2),1.85*cos(i*4.4),i*1.41)}
   if k==4 or k==5 or k==8 then b.l=part("Fin"..k.."L") b.r=part("Fin"..k.."R")
   elseif k==6 or k==9 then b.arms=part("Arms"..k)
   elseif k~=7 then b.tail=part("Fluke"..k) end
   if k==0 or k==1 then b.o.Color=Color3.fromHSV(i*.23%1,.52,1) end
   a.members[i]=b
  end
  O.swim[a]=true
 end
 local function step(a,eye,t,dt)
  local k=a.k
  local freq=k==4 and .115 or k==5 and .16 or k==8 and .45 or k==11 and .47 or .246
  local u=t*freq+a.t
  local range=k==8 and 2 or (k==6 or k==7 or k==9) and 1 or 24
  local center=a.p
  if a.travel then
   local v=(t/(k==12 and 178 or 103)+a.t)%1
   center+=V(741*sin(v*6.283),0,58*cos(v*6.283))
  end
  local d=(center-eye).Magnitude
  local q=math.min(P.effective,game.UserInputService.TouchEnabled and 2 or 4)
  if d>(k==12 and 412 or 94+q*26) or (a.travel and not A.safe(center,24)) then
   if a.model then a.model:Destroy() a.model=nil O.swim[a]=nil end
   return
  end
  if not a.model and not a.pending then
   a.pending=true task.spawn(function() spawn(a,q) a.pending=false end)
  end
  if a.pending or not a.model then return end
  if q~=a.q then a.model:Destroy() a.model=nil O.swim[a]=nil return end
  local v=V(cos(u)*range,k==8 and 1.15 or k==9 and (1+2*sin(u*2)) or sin(u*1.65)*(k==6 and 7 or 3.2),sin(u)*range)
  local drift=O.flow and O.flow(center) or Vector3.zero
  local pos=center+v
  local push=pos-eye
  local avoid=push.Magnitude<15 and push.Magnitude>.01 and push.Unit*(15-push.Magnitude)*.73 or Vector3.zero
  a.flow=a.flow:Lerp(range>2 and drift*.62+avoid or Vector3.zero,math.min(1,dt*2))
  pos+=a.flow
  local dir=a.travel and V(cos((t/(k==12 and 178 or 103)+a.t)*6.283),0,-.08) or V(-sin(u),.1*cos(u*1.65),cos(u))
  local cf=CFrame.lookAt(pos,pos+dir)
  a.cf=cf
  for i,b in ipairs(a.members) do
   local wave=sin(t*(k==12 and 1.2 or k==5 and 2.2 or k==4 and 2.6 or 5.2)+i)
   local f=cf*C(b.off)*R(.044*wave,.104*wave,.055*sin(u))
   b.o:PivotTo(f)
   if k==12 then b.o.LocalTransparencyModifier=math.clamp((d-220)/60,0,1) b.tail.LocalTransparencyModifier=b.o.LocalTransparencyModifier end
   local s=b.s
   if b.tail then b.tail:PivotTo(f*C(0,0,(tail[k] or 1.94)*s)*(flat[k] and R(wave*.49,0,0) or R(0,wave*.56,0)))
   elseif b.l then
    for j=-1,1,2 do
     local hinge=f*C(.79*j*s,0,-.45*s)
     local fin=j<0 and b.l or b.r
     fin:PivotTo(hinge*R(0,k==5 and 0 or j*wave*.34,j*wave*.53))
    end
   elseif b.arms then
    b.arms:PivotTo(f*R(.12*wave,.28*wave,0))
    if k==6 then b.o.Material=O.light<.45 and Enum.Material.Neon or Enum.Material.SmoothPlastic end
   end
  end
 end
 local acc=0
 game.RunService.Heartbeat:Connect(function(dt)
  acc+=dt
  if acc<1/({10,17,24,30})[P.effective] then return end
  local t=workspace:GetServerTimeNow()%86400
  local eye=workspace.CurrentCamera.CFrame.Position
  for _,a in ipairs(pods) do step(a,eye,t,acc) end
  acc=0
 end)
end
