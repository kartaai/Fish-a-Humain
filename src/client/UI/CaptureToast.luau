local T=require(script.Parent.UITheme)
local C=require(script.Parent.UIComponents)
local P=require(script.Parent.Preferences)
local portrait=require(script.Parent.HumanViewport)
local R=require(game.ReplicatedStorage.FishAHuman.RarityCatalog)
local tween=game:GetService("TweenService")
local M={}
local function chime(parent,n)
	for i,pitch in ipairs(n>=6 and {1,1.26,1.5,2} or {1,1.33}) do
		task.delay(.11*(i-1),function()
			if not parent.Parent then return end
			local sound=C.new("Sound",{Name="Perle",SoundId="rbxasset://sounds/electronicpingshort.wav",Volume=.19,PlaybackSpeed=(.67+n*.067)*pitch},parent)
			task.defer(function() if parent.Parent then sound:Play() end end)
		end)
	end
end
function M.create(parent)
	local card
	local function clear()
		if card then card:Destroy() card=nil end
	end
	return function(d)
		clear()
		if not d or not d.fiche then return end
		local f=d.fiche
		local rank=R.ById[f.Rarity] or R.List[1]
		local n,color=rank.Stars,rank.Accent
		local reveal=not P.reduced and n>=6 and rank.Duration*.53 or nil
		local box=C.new("Frame",{Name="CaptureCard",AnchorPoint=Vector2.one*.5,Position=UDim2.fromScale(.5,.52),
			Size=UDim2.fromOffset(586,316),BackgroundColor3=Color3.new(1,1,1)},parent)
		card=box
		C.corner(box,24) C.stroke(box,color,3)
		C.new("UIGradient",{Color=ColorSequence.new(T.Navy:Lerp(rank.Color,.36),Color3.fromRGB(7,22,47)),Rotation=25},box)
		local scale=C.new("UIScale",{Scale=P.reduced and 1 or .84},box)
		tween:Create(scale,TweenInfo.new(.3,Enum.EasingStyle.Back),{Scale=1}):Play()
		local function text(str,x,y,w,h,sz,tint)
			return C.text(box,{Text=str,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),TextSize=sz,TextColor3=tint or T.White,FontFace=T.FontHeavy})
		end
		local disc=C.new("Frame",{Size=UDim2.fromOffset(204,204),Position=UDim2.fromOffset(16,54),BackgroundColor3=color,BackgroundTransparency=.84},box)
		C.corner(disc,999) C.stroke(disc,color,2,.56)
		portrait(box,f,UDim2.fromOffset(228,279),UDim2.fromOffset(5,13),reveal)
		text(d.isNew and "NOUVELLE DÉCOUVERTE" or "CAPTURE  •  "..d.grade,239,18,330,21,15,T.Yellow)
		local title=text(reveal and "◆  ◆  ◆" or rank.Label,239,42,324,49,39,color:Lerp(T.White,.22))
		text(f.FirstName.."  •  "..d.job,239,94,334,30,23)
		text(d.mutation.."   /   "..f.Size.."   /   "..d.aptitude,239,130,332,24,17,T.Turq)
		text(("×%.2f    •    %.2f coquillages/min"):format(d.mult,d.production),239,162,326,23,17)
		text(("+%d coquillages     +%d XP"):format(d.coins,d.xp),239,193,338,30,21,T.Yellow)
		text(d.grade.."   •   "..d.destination,239,229,330,23,16)
		local skip,hit=C.button(box,{text=reveal and "Passer" or "Fermer",style="turq",textSize=16,size=UDim2.fromOffset(131,39),pos=UDim2.fromOffset(435,262),onClick=function()
			if reveal and title.Text~=rank.Label then
				title.Text=rank.Label
				box.Portrait:Destroy()
				portrait(box,f,UDim2.fromOffset(228,279),UDim2.fromOffset(5,13))
			else clear() end
		end})
		task.delay(reveal and reveal*.79 or 0,function()
			if card~=box then return end
			title.Text=rank.Label
			hit.Label.Text="Fermer"
			chime(box,n)
			if not P.particles or P.reduced then return end
			for i=1,math.min(8+n+(d.isNew and 5 or 0),6+(P.fx or 2)*4) do
				local a=i*2.4
				local star=text(i%2==0 and "✦" or "◆",102,145,24,24,18,i%3==0 and T.Yellow or color)
				tween:Create(star,TweenInfo.new(.8+.04*i,Enum.EasingStyle.Quad),{Position=UDim2.fromOffset(102+math.cos(a)*106,145+math.sin(a)*137),TextTransparency=1,Rotation=120}):Play()
			end
		end)
		task.delay((P.reduced and 0 or rank.Duration)+3.6,function() if card==box then clear() end end)
	end
end
return M
