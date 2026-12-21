-- Observation : regarder un animal ou un lieu d'assez pres l'inscrit au carnet (le serveur verifie la position).
return function(O)
	local A=O.A
	local remotes=game.ReplicatedStorage:WaitForChild("FAHRemotes")
	local player=game.Players.LocalPlayer
	local seen,wait={},{}
	remotes:WaitForChild("State").OnClientEvent:Connect(function(s)
		if s.phase=="sight" then seen[s.kind..s.id]=true
		elseif s.phase=="profile" and s.explore or s.explore then
			local e=s.explore
			for k in pairs(e.Animals or {}) do seen["animal"..k]=true end
			for i,v in ipairs(A.sites) do if (e.Places or {})[v.name] then seen["place"..i]=true end end
		end
	end)
	while task.wait(.45) do
		local cam=workspace.CurrentCamera
		local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root then continue end
		local best,score
		local function test(kind,id,pos,reach)
			local key=kind..id
			if seen[key] or (wait[key] or 0)>os.clock() then return end
			local d=(pos-root.Position).Magnitude
			if d>reach or cam.CFrame.LookVector:Dot((pos-cam.CFrame.Position).Unit)<.62 then return end
			if not score or d<score then best,score={kind=kind,id=id},d end
		end
		for a in pairs(O.swim) do if a.cf then test("animal",a.k+1,a.cf.Position,a.k==12 and 190 or a.k>=10 and 64 or 42) end end
		for _,b in ipairs(O.birds or {}) do if b.o and b.cf then test("animal",({Gull=20,Penguin=21,Toucan=22,Parrot=23,Butterfly=24,SkyDrone=25})[b.kind],b.cf.Position,78) end end
		for i,s in ipairs(A.sites) do test("place",i,s.p+Vector3.new(0,8,0),(s.r or 18)*s.s+26) end
		if best then
			wait[best.kind..best.id]=os.clock()+4
			remotes.Request:FireServer("sight",best)
			task.wait(.8)
		end
	end
end
