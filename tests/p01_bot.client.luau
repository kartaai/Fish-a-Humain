-- Fish a Human! · bot de test client (Studio, execute_luau dans le DataModel Client pendant un Play).
-- N'est pas mappe par Rojo : sert uniquement aux tests manuels via MCP.
-- _G.FAHCatch(job, bait) -> "OK" | "FAIL <message>" | "TIMEOUT" | "NO NPC"
-- _G.FORCE = "hold" | "slack" | nil : force la tension (casse, fuite, expiration).
-- _G.FAHP = dernier instantane "profile" recu du serveur.
local R = game.ReplicatedStorage:WaitForChild("FAHRemotes")
local RS = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.FishAHuman.Config)
local log = {}
_G.FAHLOG = log
R.Msg.OnClientEvent:Connect(function(t) table.insert(log, string.format("%.1f MSG %s", os.clock(), t)) end)
R.State.OnClientEvent:Connect(function(s)
	if s.phase == "tension" then
		if not _G.FORCE then
			-- P3 : vise le centre de la zone de la canne, relache pendant les accelerations annoncees
			local center = (s.zoneMin + s.zoneMax) / 2
			if s.surgeWarn or s.surge then R.Hold:FireServer(s.tension < s.zoneMin - 0.02)
			else R.Hold:FireServer(s.tension < center) end
		end
	elseif s.phase == "profile" then
		_G.FAHP = s
	elseif s.phase ~= "coins" then
		table.insert(log, "STATE " .. s.phase)
	end
end)
RS.Heartbeat:Connect(function()
	if _G.FORCE then R.Hold:FireServer(_G.FORCE == "hold") end
end)
_G.FAHCatch = function(job, bait)
	R.Bait:FireServer(bait or Config.Jobs[job].Bait)
	task.wait(0.3)
	local label = Config.Jobs[job].Label
	for _ = 1, 40 do
		for _, m in ipairs(workspace.FAH_World:GetChildren()) do
			local root = m.Name == label and m:FindFirstChild("HumanoidRootPart")
			if root and root.Position.X > 4 and root.Position.X < 76 then
				local n = #log
				R.Cast:FireServer(Vector3.new(root.Position.X, 10, root.Position.Z))
				task.wait(0.5)
				for i = n + 1, #log do
					if log[i]:find("lancé") then
						local t = os.clock()
						while os.clock() - t < 70 do
							task.wait(0.5)
							for j = n + 1, #log do
								if log[j]:find("Capture") then return "OK " .. log[j] end
								for _, k in ipairs({ "perdu", "cassé", "échappé", "Trop long", "ramenée" }) do
									if log[j]:find(k) then return "FAIL " .. log[j] end
								end
							end
						end
						return "TIMEOUT"
					elseif log[i]:find("verrouill") or log[i]:find("Personne") then
						return "REFUS " .. log[i]
					end
				end
			end
		end
		task.wait(1)
	end
	return "NO NPC"
end
return "bot pret"
