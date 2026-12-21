-- Base weights out of 100000. Order is the permanent rank.
local rows={
	{"Common","Commun",55000,1,"E8EDF2",.5},
	{"Uncommon","Peu commun",25000,1.25,"55E86A",.7},
	{"Rare","Rare",12000,1.6,"269BFF",1},
	{"Epic","Épique",5000,2,"FF49BE",1.3},
	{"Legendary","Légendaire",2500,3,"FFAE21",1.8},
	{"Mythic","Mythique",450,5,"982BFF",2.5},
	{"Divine","Divin",45,8,"FF303D",3},
	{"Secret","Secret",5,15,"151327",4},
}
local R={List={},ById={},MaxLuck=.35,MaxWeightBoost=2.2,Epoch=1800}
for i,v in ipairs(rows) do
	local c=Color3.fromHex(v[5])
	local r={Id=v[1],Label=v[2],Weight=v[3],Mult=v[4],Color=c,Stars=i,Duration=v[6],
		Accent=i==8 and Color3.fromHex("47F9FF") or i==7 and Color3.fromHex("FFD156") or c}
	R.List[i],R.ById[r.Id]=r,r
end
return R
