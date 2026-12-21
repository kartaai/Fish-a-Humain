-- Premiere arrivee dans un biome : bandeau de cinema, diorama et titre animes, sans bloquer la nage.
local T=require(script.Parent.UITheme)
local C=require(script.Parent.UIComponents)
local P=require(script.Parent.Preferences)
local X=require(script.Parent.Explorer)
local Sfx=require(script.Parent.Sfx)
local B=require(game.ReplicatedStorage.FishAHuman.Biomes)
local tween=game:GetService("TweenService")
local current
return function(layer,id,onOpen)
	local r=B.Regions[id]
	if not r then return end
	if current then current:Destroy() end
	Sfx.play("arrival",id)
	local quick=P.reduced
	local box=C.new("Frame",{Name="Arrival",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.4),Size=UDim2.fromOffset(quick and 640 or 60,190),BackgroundColor3=Color3.new(1,1,1),ClipsDescendants=true,ZIndex=20},layer)
	current=box
	C.corner(box,26) local edge=C.stroke(box,r.Color:Lerp(T.Turq,.35),3)
	C.new("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,r.Color:Lerp(T.Navy,.25)),ColorSequenceKeypoint.new(.55,T.Navy),ColorSequenceKeypoint.new(1,T.Tab)}),Rotation=12},box)
	X.diorama(box,id,UDim2.fromOffset(290,184),UDim2.fromOffset(6,3),{spin=quick and 0 or .25})
	local function text(t,y,size,color,h)
		return C.text(box,{Text=t,TextSize=size,TextColor3=color,Position=UDim2.fromOffset(304,y),Size=UDim2.fromOffset(322,h or 24),FontFace=T.FontHeavy,TextTransparency=quick and 0 or 1})
	end
	local a=text("NOUVEAU BIOME DÉCOUVERT",22,15,T.Yellow)
	local b=text(r.Label,44,32,T.White,42)
	local c=text(r.Text,92,14,T.Muted,40)
	local _,hit=C.button(box,{text="Voir la fiche",style="yellow",textSize=16,size=UDim2.fromOffset(150,38),pos=UDim2.fromOffset(304,138),onClick=function() box:Destroy() onOpen(id) end})
	hit.ZIndex=22
	if not quick then
		tween:Create(box,TweenInfo.new(.55,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(640,190)}):Play()
		for i,l in ipairs({a,b,c}) do
			l.Position+=UDim2.fromOffset(34,0)
			tween:Create(l,TweenInfo.new(.5,Enum.EasingStyle.Quint,Enum.EasingDirection.Out,0,false,.28+i*.13),{Position=l.Position-UDim2.fromOffset(34,0),TextTransparency=0}):Play()
		end
		tween:Create(edge,TweenInfo.new(.7,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,5,true),{Thickness=6}):Play()
		if P.particles then
			for i=1,14 do
				local s=C.text(box,{Text=i%2==0 and "•" or "✦",TextSize=12+i%4*4,TextColor3=i%3==0 and T.Yellow or T.Turq,Size=UDim2.fromOffset(20,20),Position=UDim2.new(0,300+i*23,1,4),ZIndex=21})
				tween:Create(s,TweenInfo.new(2.2+i%5*.4,Enum.EasingStyle.Sine,Enum.EasingDirection.Out,0,false,i*.07),{Position=UDim2.new(0,300+i*23+(i%2*20-10),0,-24),TextTransparency=1}):Play()
			end
		end
	end
	task.delay(6.2,function()
		if not box.Parent then return end
		local t=tween:Create(box,TweenInfo.new(.35,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.fromScale(.5,-.3)}) t:Play()
		t.Completed:Wait() box:Destroy()
	end)
end
