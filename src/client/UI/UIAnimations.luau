-- Fish a Human! · UIAnimations : animations TweenService courtes (0,12 a 0,25 s).
local TweenService = game:GetService("TweenService")

local A = {}

function A.tween(o, props, t, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function scaleOf(o)
	local s = o:FindFirstChildOfClass("UIScale")
	if not s then
		s = Instance.new("UIScale")
		s.Parent = o
	end
	return s
end
A.scaleOf = scaleOf

-- Survol : grossit ; appui : s'enfonce ; selection manette = survol
function A.button(holder, hit)
	local sc = scaleOf(holder)
	local hover, down = false, false
	local function update()
		A.tween(sc, { Scale = down and 0.93 or (hover and 1.05 or 1) }, down and 0.12 or 0.16)
	end
	hit.MouseEnter:Connect(function() hover = true update() end)
	hit.MouseLeave:Connect(function() hover, down = false, false update() end)
	hit.SelectionGained:Connect(function() hover = true update() end)
	hit.SelectionLost:Connect(function() hover = false update() end)
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			down = true
			update()
		end
	end)
	hit.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			down = false
			update()
		end
	end)
end

-- Fenetre : apparition avec leger rebond et assombrissement du fond
function A.open(box, dim)
	local sc = scaleOf(box)
	sc.Scale = 0.88
	box.Visible = true
	A.tween(sc, { Scale = 1 }, 0.22, Enum.EasingStyle.Back)
	if dim then
		if not dim.Visible then dim.BackgroundTransparency = 1 end
		dim.Visible = true
		A.tween(dim, { BackgroundTransparency = 0.55 }, 0.2)
	end
end

function A.close(box, dim)
	local sc = scaleOf(box)
	local tw = A.tween(sc, { Scale = 0.9 }, 0.12)
	tw.Completed:Connect(function()
		if sc.Scale <= 0.9 then box.Visible = false end
	end)
	if dim then
		local t2 = A.tween(dim, { BackgroundTransparency = 1 }, 0.16)
		t2.Completed:Connect(function()
			if dim.BackgroundTransparency >= 0.99 then dim.Visible = false end
		end)
	end
end

-- Petit rebond (gain, changement de valeur)
function A.pop(o, amount)
	local sc = scaleOf(o)
	sc.Scale = amount or 1.15
	A.tween(sc, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
end

-- Compteur anime (coquillages)
function A.count(label, from, to, format)
	local v = Instance.new("NumberValue")
	v.Value = from
	v:GetPropertyChangedSignal("Value"):Connect(function() label.Text = format(math.floor(v.Value + 0.5)) end)
	local tw = A.tween(v, { Value = to }, 0.25)
	tw.Completed:Connect(function()
		label.Text = format(to)
		v:Destroy()
	end)
end

-- Apparition / disparition en fondu d'un element texte
function A.fadeText(label, visible, t)
	A.tween(label, { TextTransparency = visible and 0 or 1, TextStrokeTransparency = visible and 0.4 or 1 }, t or 0.2)
end

return A
