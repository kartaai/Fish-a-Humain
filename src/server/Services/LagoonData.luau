local data={}
for i=0,2 do
	for k,v in pairs(require(script.Parent:WaitForChild("LagoonData"..i))) do data[k]=v end
end
for i=0,1 do
	for k,v in pairs(require(script.Parent:WaitForChild("HumanData"..i))) do data[k]=v end
end
return data
