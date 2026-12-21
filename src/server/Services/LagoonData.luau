local data={}
for i=0,2 do
	for k,v in pairs(require(script.Parent:WaitForChild("LagoonData"..i))) do data[k]=v end
end
for i=0,1 do
	for k,v in pairs(require(script.Parent:WaitForChild("HumanData"..i))) do data[k]=v end
end
for _,module in ipairs(script.Parent:GetChildren()) do
	if module:IsA("ModuleScript") and module.Name:match("^Ocean[A-Z]") then
		for k,v in pairs(require(module)) do assert(not data[k],k) data[k]=v end
	end
end
return data
