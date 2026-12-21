local shared=game.ReplicatedStorage.FishAHuman
local cfg=require(shared.Config)
local catalog=require(shared.Catalog)
local R=require(shared.RarityCatalog)
local M=require(shared.MutationCatalog)
local T=require(script.Parent.UITheme)
local I=require(script.Parent.UIIcons)
local C=require(script.Parent.UIComponents)
local portrait=require(script.Parent.HumanViewport)
local me=game.Players.LocalPlayer
local Explorer=require(script.Parent.Explorer)
local Atlas=require(shared.Atlas)
local Biomes=require(shared.Biomes)
local page,job,rank,mutation,biome=1,0,0,0,0
local view,selected,album,held
local D={}
function D.request(ui,uid)
	album=nil selected=nil page=1
	ui.req("album",uid)
end
function D.receive(data)
	if data.phase=="private" then
		if album and album.uid==data.uid then album=nil selected=nil end
		if album then for i,v in ipairs(album.board) do if v.uid==data.uid then table.remove(album.board,i) break end end end
	else album=data end
end
local function name(f)
	return (f.FirstName or "Inconnu").." • "..cfg.Jobs[f.Job].Label
end
local function label(f)
	local m=catalog.find(catalog.Mutations,f.Mutation)
	return R.ById[f.Rarity].Label.." • "..(m and m.Label or f.Mutation)
end
local function show(ui,f,detail,owned)
	local r=R.ById[f.Rarity]
	local frame=ui.panel(158)
	frame.BackgroundColor3=T.Card frame.BackgroundTransparency=0
	C.corner(frame,16) C.stroke(frame,r.Accent,2)
	portrait(frame,f,UDim2.fromOffset(152,154),UDim2.fromOffset(2,2))
	for i,str in ipairs({name(f),label(f),detail}) do
		C.text(frame,{Text=str,Position=UDim2.fromOffset(159,12+32*(i-1)),Size=UDim2.new(1,-172,0,27),TextSize=i==1 and 23 or 16,TextColor3=i==2 and r.Accent or T.White})
	end
	local function action(mode) ui.req("collect",{mode=mode,id=f.Id}) end
	local buttons=owned and {{f.Favorite and "Retirer favori" or "Favori","favorite"},{f.Locked and "Déverrouiller" or "Verrouiller","lock"},{f.Exposed and "Retirer vitrine" or "Exposer","display"}} or {{"Retour"}}
	for i,b in ipairs(buttons) do
		C.button(frame,{style=i==1 and "yellow" or "turq",text=b[1],textSize=14,size=UDim2.fromOffset(126,36),pos=UDim2.fromOffset(158+(i-1)*134,109),
			onClick=function() if b[2] then action(b[2]) else selected=nil ui.redraw() end end})
	end
end
function D.render(tab,p,ui)
	if tab=="Vitrine" then
		local item
		for _,v in ipairs(p.humans) do if v.Id==held then item=v end end
		item=item or p.humans[1]
		if not item then ui.note("Pêche un humain pour créer ta première vitrine.") return end
		show(ui,item,("×%.2f  •  %s  •  %d/3 exposés"):format(item.Mult,item.Slot and "Maison "..item.Slot or "Réserve",#p.display),true)
		local grid=ui.grid(3,86)
		for _,f in ipairs(p.humans) do
			ui.card(grid,{icon=I.forJob(f.Job),title=f.FirstName,sub=label(f),strokeColor=R.ById[f.Rarity].Accent,
				status=(f.Favorite and "Favori " or "")..(f.Exposed and "• Vitrine " or "")..(f.Locked and "• Protégé" or ""),onClick=function() held=f.Id ui.top() end})
		end
		return
	end
	if tab=="Prestige" then
		ui.row({icon="HumanDex",title=("Mon prestige   •   %d points"):format(p.prestige.score),sub="La collection et la vitrine sont privées par défaut.",actionWidth=116,
			actions={{text=p.prestige.public and "Publique" or "Privée",style="turq",fn=function() ui.req("collect",{mode="public"}) end},
			{text=p.prestige.announce and "Annonces ✓" or "Annonces ×",fn=function() ui.req("collect",{mode="announce"}) end}}})
		ui.row({title="Classement du serveur",sub="Collections partagées et score personnel",actions={{text="Actualiser",fn=function() D.request(ui) end}}})
		for i,v in ipairs(album and album.board or {}) do
			ui.row({title=("#%d   %s"):format(i,v.name),sub=("%d points    •    %d / 384"):format(v.score,v.found),
				actions={{text="Consulter",style="turq",fn=function() D.request(ui,v.uid) ui.openScreen("HumanDex","Album") end}}})
		end
		return
	end
	if not album then
		ui.row({title="Collection",sub="En attente du serveur",actions={{text="Charger",fn=function() D.request(ui) end}}})
		return
	end
	if tab=="Variantes" then return Explorer.variants(album,ui) end
	if selected then show(ui,selected,selected.Mult and ("Record   ×%.2f"):format(selected.Mult) or
		(("%s  •  %d capture(s)"):format(selected.Date and os.date("!%d/%m/%Y",selected.Date) or "Date inconnue",selected.Count)),false) return end
	if album.uid~=me.UserId then
		ui.row({title=album.name,sub=("%d points   •   %.2f %%"):format(album.stats.score,100*album.stats.found/384),actions={{text="Mon album",fn=function() D.request(ui) end}}})
	end
	if tab=="Records" then
		for _,j in ipairs(cfg.JobOrder) do
			local f=album.stats.records[j]
			ui.row({icon=I.forJob(j),title=cfg.Jobs[j].Label,sub=f and ("%s   ×%.2f"):format(label(f),f.Mult) or "À découvrir",
				actions=f and {{text="Voir en 3D",fn=function() selected=f ui.top() end}} or {}})
		end
		return
	end
	local options={biome>0 and Biomes.Regions[Atlas.order[biome]].Short or "Biome",job>0 and cfg.Jobs[cfg.JobOrder[job]].Label or "Métier",rank>0 and R.List[rank].Label or "Rareté",mutation>0 and M.List[mutation].Label or "Mutation","Réinitialiser"}
	ui.chips({1,2,3,4,5},function(i) return options[i] end,function(i) return ({biome,job,rank,mutation,0})[i]>0 end,function(i)
		if i==1 then biome=(biome+1)%5 elseif i==2 then job=(job+1)%7 elseif i==3 then rank=(rank+1)%9 elseif i==4 then mutation=(mutation+1)%9 else biome,job,rank,mutation=0,0,0,0 end
		page=1 ui.top()
	end)
	local rows={}
	for k,j in ipairs(cfg.JobOrder) do
		if job~=0 and k~=job then continue end
		for i,r in ipairs(R.List) do
			if rank~=0 and rank~=i then continue end
			for n,m in ipairs(M.List) do
				if mutation==0 or mutation==n then
					local f=biome==0 and album.entries[j.."|"..r.Id.."|"..m.Id]
					if biome>0 then
						local id=Atlas.order[biome]
						local v=(album.variants or {})[id.."|"..j]
						local n2=v and v.Found[r.Id.."|"..m.Id]
						f=n2 and {Job=j,Region=id,Rarity=r.Id,Mutation=m.Id,SkinId=v.Best and v.Best.SkinId,FirstName=v.Best and v.Best.FirstName,Count=n2,Date=v.Date} or nil
					end
					f=f or nil
					table.insert(rows,{j,r,m,f})
				end
			end
		end
	end
	table.sort(rows,function(a,b)
		if (a[4]~=nil)~=(b[4]~=nil) then return a[4]~=nil end
		if a[1]~=b[1] then return a[1]<b[1] end
		if a[2]~=b[2] then return a[2].Stars<b[2].Stars end
		return a[3].Id<b[3].Id
	end)
	local pages=math.ceil(#rows/12)
	page=math.clamp(page,1,pages)
	ui.chips({"Précédent",page.." / "..pages,"Suivant"},function(k) return k end,function() return false end,function(k)
		if k=="Précédent" then page=(page-2)%pages+1 elseif k=="Suivant" then page=page%pages+1 end ui.top()
	end)
	local grid=ui.grid(3,90)
	for i=(page-1)*12+1,math.min(page*12,#rows) do
		local j,r,m,f=table.unpack(rows[i])
		ui.card(grid,{icon=I.forJob(j),silhouette=not f,title=cfg.Jobs[j].Label,sub=r.Label.." • "..m.Label,
			status=f and ((f.Legacy and "≥ " or "")..f.Count.." capture(s)") or "Inconnu",strokeColor=f and r.Accent or nil,dim=not f,
			onClick=f and function() selected=f ui.top() end or nil})
	end
end
return D
