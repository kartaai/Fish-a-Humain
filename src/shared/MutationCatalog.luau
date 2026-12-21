local list={
	{"None","Normale",90000,1,"DDE5F3"},
	{"Golden","Dorée",5000,1.5,"FFC447"},
	{"Giant","Géante",2500,1.75,"F37B42",1.36},
	{"Crystal","Cristalline",1500,2,"6FE6FF"},
	{"Rainbow","Arc-en-ciel",750,2.5,"FF67B6"},
	{"Ghost","Fantomatique",200,3,"96FFDC"},
	{"Cosmic","Cosmique",45,4,"B296FF"},
	{"Singularity","Singularité",5,5,"64FAFF"},
}
local M={List={},ById={}}
for i,v in ipairs(list) do
	local m={Id=v[1],Label=v[2],Weight=v[3],Mult=v[4],Color=Color3.fromHex(v[5]),Scale=v[6]}
	M.List[i],M.ById[m.Id]=m,m
end
return M
