local kit=game.ReplicatedStorage:WaitForChild("LagoonKit")
return function(parent,key,cf,scale,shadow)
	local template=kit:FindFirstChild(key) or kit:WaitForChild(key,20)
	assert(template,"Maillage absent "..key)
	local p=template:Clone()
	local size=scale or 1
	p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=false,false,false,shadow==true
	p.Size*=size
	p.PivotOffset=CFrame.new(-template:GetAttribute("Center")*size)
	p:PivotTo(cf)
	p.Parent=parent
	return p
end
