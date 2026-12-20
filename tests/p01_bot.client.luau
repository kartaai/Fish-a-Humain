-- Fish a Human! P01 · bot de test client (Studio, execute_luau dans le DataModel Client pendant un Play).
-- N'est pas mappe par Rojo : sert uniquement aux tests manuels via MCP.
-- _G.FAHCatch(job, bait) -> "OK" | "FAIL <message>" | "TIMEOUT" | "NO NPC"
-- _G.FORCE = "hold" | "slack" | nil : force la tension (casse, fuite, expiration).
local R = game.ReplicatedStorage:WaitForChild("FAHRemotes")
local RS = game:GetService("RunService")
local log = {}
_G.FAHLOG = log
R.Msg.OnClientEvent:Connect(function(t) table.insert(log, string.format("%.1f MSG %s", os.clock(), t)) end)
R.State.OnClientEvent:Connect(function(s)
	if s.phase == "tension" then
		if not _G.FORCE then R.Hold:FireServer(s.tension < 0.55) end
	elseif s.phase == "hud" then
		table.insert(log, string.format("HUD used=%s stash=%s dome=%s", tostring(s.used), tostring(s.stash), tostring(s.hasDome)))
	else
		table.insert(log, "STATE " .. s.phase)
	end
end)
RS.Heartbeat:Connect(function()
	if _G.FORCE then R.Hold:FireServer(_G.FORCE == "hold") end
end)
_G.FAHCatch = function(job, bait)
	R.Bait:FireServer(bait)
	task.wait(0.3)
	local label = job == "Farmer" and "Agriculteur" or "Cuisinier"
	for _ = 1, 40 do
		for _, m in ipairs(workspace.FAH_World:GetChildren()) do
			local root = m.Name == label and m:FindFirstChild("HumanoidRootPart")
			if root and root.Position.X > 4 and root.Position.X < 76 then
				local n = #log
				R.Cast:FireServer(Vector3.new(root.Position.X, 10, root.Position.Z))
				task.wait(0.5)
				for i = n + 1, #log do
					if log[i]:find("Appat lance") then
						local t = os.clock()
						while os.clock() - t < 70 do
							task.wait(0.5)
							for j = n + 1, #log do
								if log[j]:find("Capture") then return "OK" end
								for _, k in ipairs({ "perdu", "casse", "echappe", "Trop long", "ramenee" }) do
									if log[j]:find(k) then return "FAIL " .. log[j] end
								end
							end
						end
						return "TIMEOUT"
					end
				end
			end
		end
		task.wait(1)
	end
	return "NO NPC"
end
return "bot pret"
