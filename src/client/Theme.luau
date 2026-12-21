-- « Le large » : theme original de Fish a Human, en fa majeur, ecrit note a note et joue en direct.
-- Une seule melodie pour tout l'ocean ; chaque biome change l'instrument, le tempo et l'accompagnement.
local M={}
local _=false
-- 8 mesures de 8 croches (numeros MIDI). La cellule do-fa-la-sol est la signature du jeu.
local melody={
 72,_,77,_,81,_,79,77, 79,_,_,74,_,_,72,_, 70,_,74,_,77,_,76,74, 72,_,_,_,_,_,_,_,
 72,_,77,_,81,_,84,81, 79,_,_,82,_,_,81,_, 77,_,74,_,72,_,76,_, 77,_,_,_,_,_,_,_,
}
local chords={{53,60,65,69},{55,62,67,70},{58,62,65,70},{48,60,64,67},{53,60,65,69},{55,62,67,70},{50,57,62,65},{53,60,65,72}}
M.hook={72,77,81,84}
local styles={
 Start={bpm=104,lead="mallet",shift=0,arp={1,0,3,0,2,0,3,4},arpv=.4,bass={1,0,0,1,0,0,1,0},pad=.25,drums={shake={1,0,1,0,1,0,1,1},snapf={0,0,1,0,0,0,1,0},wood={1,0,0,0,0,1,0,0}}},
 Ice={bpm=70,lead="musicbox",shift=12,arp={0,0,3,0,0,0,4,0},arpv=.34,arpshift=12,bass={1,0,0,0,0,0,0,0},pad=1,drums={}},
 Jungle={bpm=92,lead="flute",shift=0,arp={1,0,0,3,0,2,0,4},arpv=.34,bass={1,0,0,0,1,0,1,0},pad=.4,drums={jug={1,0,0,1,0,0,1,0},wood={0,0,1,0,0,1,0,1},shake={0,1,0,1,0,1,0,1}}},
 Metropolis={bpm=112,lead="bell",shift=0,arp={1,3,2,3,4,3,2,3},arpv=.3,bass={1,0,1,1,0,1,1,0},pad=.7,drums={kick={1,0,0,0,1,0,0,0},snapf={0,0,1,0,0,0,1,0},shake={1,1,1,1,1,1,1,1}}},
}
local function hz(n) return 440*2^((n-69)/12) end
function M.start(S)
 local bank=S.bank
 local step,clock,style=0,0,"Start"
 local rest=0
 local function note(inst,midi,vol)
  local v=S.play(inst,{pitch=hz(midi)/bank[inst][4].hz,vol=vol,exact=true})
  return v
 end
 M.note=note
 function M.step(dt,zone,night,fight,tension,deep)
  if S.off("theme") then return end
  clock-=dt
  if clock>0 then return end
  local def=styles[style]
  local i=step%64
  local bar,beat=math.floor(i/8)+1,i%8+1
  if beat==1 and styles[zone] and zone~=style then
   -- changement de biome : une mesure de respiration tenue par la nappe commune, puis le nouvel instrument entre
   style,def,rest=zone,styles[zone],1
  end
  local bpm=def.bpm*(fight and 1.16+.2*tension or 1)*(night and not fight and .92 or 1)
  clock=30/bpm*(clock>-.1 and 1 or 1)+math.max(clock,-.05)
  local cycle=math.floor(step/64)%4
  local sing=rest==0 and not fight and (cycle<2 or cycle==3 and bar>4) -- le theme respire : un cycle sur trois sans melodie
  local chord=chords[bar]
  if sing then
   local n=melody[i+1]
   if n then note(def.lead,n+def.shift-(night and def.lead~="flute" and 0 or 0),(night and .72 or 1)*(beat==1 and 1.1 or .9)) end
  end
  if fight then
   -- combat : ostinato serre sur la signature, qui monte avec la tension reelle
   local k=({1,2,3,2,4,3,2,3})[beat]
   note("mallet",M.hook[k]-12+(tension>.72 and 12 or 0),.34+.4*tension)
   if beat%2==1 then S.play("wood",{vol=.6+.7*tension,exact=true}) end
   if beat==1 or beat==5 then S.play("kick",{vol=.8+.6*tension,exact=true}) end
   if beat==1 then note("mallet",chord[1]-12,.9) end
  else
   local a=def.arp[beat]
   if a>0 and not (night and beat%4==0) then note(style=="Ice" and "musicbox" or style=="Metropolis" and "bell" or "mallet",chord[a]+(def.arpshift or 0),def.arpv*(rest>0 and .5 or 1)) end
   if def.bass[beat]==1 then note("mallet",math.max(48,chord[1]-(style=="Metropolis" and 0 or 0)),.62) end
   if rest==0 and not deep then for inst,p in pairs(def.drums) do if p[beat]==1 then S.play(inst,{vol=(beat==1 and 1 or .75)*(night and .55 or 1),pitch=inst=="kick" and .8 or 1,exact=true}) end end end
  end
  if beat==8 and rest>0 then rest-=1 end
  S.padLevel=(fight and .2 or def.pad+(rest>0 and .5 or 0))
  step+=1
 end
end
return M
