-- Banque sonore. Tous les sons viennent du Creator Store de Roblox, createur verifie « ProSoundEffects »
-- (Pro Sound Effects, bibliotheque sous licence Roblox, utilisable dans un jeu publie). Chaque identifiant a ete charge et mesure.
-- { groupe, volume, { identifiants }, options : min/max = portee 3D, var = variation de tonalite, from/to = extrait en secondes }
return {
 -- ambiances en boucle
 under={"sea",.34,{9112889917}},abyss={"sea",.42,{9112795295}},rush={"sea",.3,{9119645862}},bubbles={"sea",.16,{9112752570}},
 surf={"air",.3,{9119677305}},gulls={"air",.13,{9118858002}},wind={"air",.3,{9113203785}},palms={"air",.2,{9114519062}},
 birds={"air",.28,{9114891619}},parrots={"air",.2,{9114892930}},crickets={"air",.22,{9112762289}},falls={"air",.5,{9120551672},{min=22,max=170}},rain={"air",.22,{9112854440}},
 city={"air",.34,{9112770701}},plaza={"air",.2,{9112820256}},diner={"air",.2,{9112875348},{min=14,max=95}},plant={"air",.14,{9112796599},{min=16,max=100}},grid={"air",.07,{9114245063}},field={"air",.09,{9114330786}},
 drip={"sea",.4,{9126190860}},
 -- evenements d'ambiance
 icecrack={"sea",.34,{9114858761,9114858583,9114858767},{min=40,max=320}},creak={"sea",.2,{9120431111},{min=40,max=260}},thunder={"air",.2,{9120018172,9120018216},{min=120,max=900}},
 horn={"air",.14,{9119077419},{min=90,max=700}},chirp={"air",.2,{9113844972,9113845102},{min=18,max=150}},monkey={"air",.16,{9119557011,9119557446},{min=20,max=160}},frog={"air",.13,{9113859538,9113858648},{min=14,max=110}},
 train={"air",.16,{9117151053},{min=30,max=260}},hover={"air",.2,{9114239952,9114239439,9114239231},{min=14,max=110}},door={"air",.17,{9114285303,9114285848,9114286090},{min=10,max=80}},blip={"sea",.2,{9120310416,9125409840,9125409791},{min=8,max=60}},
 -- faune
 whale={"fauna",.9,{9126210253,9126210261,9113907064},{min=70,max=520}},dolphin={"fauna",.42,{9114123851,9114124498,9114124861},{min=22,max=190}},hulk={"fauna",.5,{9120653868,9120653862,9120653666},{min=16,max=95}},
 shoal={"fauna",.16,{9120348027},{min=8,max=42}},crab={"fauna",.3,{9113957586},{min=5,max=36}},jelly={"fauna",.2,{9120310477,9120310416},{min=6,max=40}},seal={"fauna",.34,{9113859532,9113859538},{min=16,max=140}},
 gull={"fauna",.12,{9118858002},{min=20,max=160,from=3,to=5.6}},penguin={"fauna",.2,{9117351896},{min=9,max=80}},buzz={"fauna",.05,{9118327718},{min=8,max=60}},
 -- nage
 glide={"swim",.2,{9125777598}},stroke={"swim",.13,{9120348027}},boost={"swim",.34,{9113605416}},brake={"swim",.17,{9120653666}},turn={"swim",.14,{9113840100}},weeds={"swim",.2,{9114519223},{from=.4,to=2}},
 surface={"swim",.36,{9119675789}},plop={"swim",.3,{9125702803,9125702439,9125702687}},dive={"swim",.42,{9120585530,9117826196}},
 -- peche
 bait={"fishing",.3,{9120544548}},cast={"fishing",.42,{9113840530}},line={"fishing",.24,{9114452629}},reel={"fishing",.2,{9114454025}},land={"fishing",.4,{9120544295,9120544541}},notice={"fishing",.2,{9126073001}},
 bite={"fishing",.55,{9119055501}},nylon={"fishing",.3,{9120431111}},pulse={"fishing",.5,{9119882039,9119879867}},alarm={"fishing",.13,{9119453174}},surge={"fishing",.42,{9116329927}},tired={"fishing",.24,{9116418035}},relief={"fishing",.26,{9116394545}},
 snap={"fishing",.6,{9113832521}},flee={"fishing",.42,{9120585530}},haul={"fishing",.46,{9119675789}},other={"others",.3,{9120544548},{min=10,max=70}},otherwin={"others",.24,{9116395089},{min=12,max=85}},
 -- raretes et mutations
 swell={"reveal",.5,{9116420139}},suck={"reveal",.34,{9120747619}},sparkle={"reveal",.3,{9119447936}},gong={"reveal",.42,{9125585534}},boom={"reveal",.62,{9116329922}},angels={"reveal",.36,{9113123536,9113123734}},stinger={"reveal",.36,{9125641284}},
 cosmos={"reveal",.3,{9119440507}},ghost={"reveal",.42,{9113586144}},shimmer={"reveal",.3,{9116420454}},fall={"reveal",.26,{9116418035}},coins={"reveal",.3,{9125445531}},ring={"reveal",.36,{9125741828}},glow={"reveal",.3,{9116395089}},
 -- terrariums
 dig={"town",.24,{9114113160},{min=9,max=62}},fry={"town",.16,{9114542867},{min=8,max=52,from=2,to=5}},spoon={"town",.2,{9119515533},{min=8,max=52}},paper={"town",.17,{9117233449},{min=8,max=48}},keys={"town",.17,{9120300060,9120299595},{min=8,max=48}},
 hammer={"town",.24,{9114756156,9114756916},{min=10,max=70}},saw={"town",.14,{9114769979},{min=9,max=58}},glass={"town",.2,{9114597147,9114596533},{min=8,max=48}},servo={"town",.12,{9118327718,9118353795},{min=8,max=52}},
 flask={"town",.2,{9112752464},{min=8,max=50,from=1,to=3.4}},beeps={"town",.09,{9126128642},{min=8,max=50}},mill={"town",.13,{9112796599},{min=22,max=120}},core={"town",.13,{9114330786},{min=22,max=120}},hearth={"town",.09,{9114519062},{min=22,max=110}},
 -- interface
 tap={"interface",.2,{9120544541}},open={"interface",.2,{9113840096}},close={"interface",.16,{9113840771}},buy={"interface",.24,{9113728049}},coin={"interface",.22,{9125445376}},no={"interface",.26,{9117592482}},
 good={"interface",.26,{9116422179}},level={"interface",.32,{9116422213}},build={"interface",.3,{9114756916}},tech={"interface",.24,{9126128642}},
 -- instruments du theme (frequence mesuree dans le moteur, en Hz)
 mallet={"theme",.34,{9114132295},{hz=632}},musicbox={"theme",.5,{9117043866},{hz=991,from=.5,to=3.6}},flute={"theme",.5,{9125927357},{hz=588,from=1.62,to=3.1}},bell={"theme",.32,{9114058586},{hz=1486,from=.12,to=3}},
 pad={"theme",.12,{9114792002},{hz=600}},snapf={"theme",.12,{9114427571}},shake={"theme",.1,{9119034605}},jug={"theme",.13,{9117592482}},wood={"theme",.12,{9120799646}},kick={"theme",.26,{9119882039}},
}
