def town(id,base,accent,rim):
 for idx,job in enumerate(['Farmer','Cook','Architect','Worker','Optician','Scientist']):
  col=[lime,coral,gold,'ff9124',purple,aqua][idx]
  # high collar, clasp, strap, insulated belt, back pack
  box(0,.46,.63,1.05,.5,1.17,base,.12)
  box(0,.72,.69,.79,.07,.45,accent)
  for s in [-1,1]:
   box(s*.423,-.4,.74,.15,.13,1.1,base,.043,(0,s*.14,0))
   box(s*.416,-.48,.96,.13,.06,.22,col)
  box(0,0,.24,1.34,.944,.15,base,.06)
  box(0,-.52,.23,.33,.09,.19,accent,.027)
  if id=='Ice':
   box(0,0,1.29,1.57,1.12,.24,white,.24)
   box(-.24,-.56,.96,.28,.13,.71,col,.05)
   for i in [-1,1]:box(i*.58,0,1.82,.22,.52,.52,base,.08)
   if idx==4:box(0,-.595,1.92,1.08,.16,.19,glass,.05)
  elif id=='Jungle':
   box(0,-.55,.78,.197,.09,1.52,oak,.03,(0,.715,0))
   tube(-.21,-.648,.56,.14,.08,gold,9,rot=(1.571,0,0))
   for j in range(3):rod((-.5,.36,.95),(-.8+j*.32,.4,1.91-j*.15),.137,[lime,leaf,jade][j],.01)
  else:
   box(0,0,1.25,1.42,.97,.15,navy,.14)
   for i in [-1,1]:
    box(i*.68,-.08,1.16,.27,.87,.28,base,.09)
    box(i*.68,-.53,1.16,.23,.05,.083,accent)
   box(.15,-.5,.75,.39,.19,.4,navy,.056)
   box(.15,-.61,.75,.26,.06,.25,accent,.05,(0,.7,0))
  finish(id+job)
  # tools attach at wrist
  ring(0,0,.15,.31,.095,.2,base,8)
  ring(0,0,.18,.334,.036,.07,accent,8)
  if idx==0:rod((.2,0,0),(.49,0,.86),.089,accent,.026);ball(.4,0,.6,.22,.11,.08,col)
  elif idx==1:rod((.08,.1,0),(.26,.08,.56),.052,rim);ball(.29,.09,.69,.119,.06,.18,accent)
  elif idx==2:box(.35,0,.22,.13,.12,1,accent);box(.5,0,.71,.42,.12,.15,base)
  elif idx==3:rod((.3,.16,0),(.31,.18,.59),.089,rim);ring(.32,.16,.62,.18,.06,.12,accent,6,(1.57,0,0))
  elif idx==4:ring(.35,.07,.4,.21,.057,.12,accent,10,(1.57,0,0))
  else:tube(.335,0,.24,.13,.61,accent,7);tube(.335,0,.59,.133,.09,rim,7)
  finish(id+'Tool'+job)
 # three facade adaptors retain job sign
 for age in [1,2,3]:
  z=4.26 if age==1 else 4.68
  for s in [-1,1]:
   box(3.21*s,-3.04,2.4,.34,.44,4.7,base,.07)
   for j in range(age):box(3.21*s,-3.32,1.9+j*.63,.41,.13,.31,accent,.03)
  box(0,-3.4,z,7.35,1.32,.42,rim,.14)
  for j in range(-4,5):
   if id=='Ice':tube(j*.78,-3.94,z-.37,.018,.5+(j%3)*.26,glass,5,.21)
   elif id=='Jungle':rod((j*.77,-3.9,z),(j*.76+.22,-4,z-.29-j%3*.45),.23,leaf,.08)
   else:box(j*.77,-4.12,z,.54,.08,.22,accent,.04)
  finish(id+'Trim'+str(age))
def cabin(id,walls,roofing,trim):
 box(0,0,5,14,12,10,walls,.36)
 for z in [1,9.7]:box(0,0,z,15,12.7,.58,trim,.18)
 for x in (-4.65,4.65):
  box(x,-6.12,5,3.8,.34,4,navy,.12)
  for i in (-1,1):
   for j in (-1,1):box(x+i*.79,-6.33,5+j*.84,1.36,.1,1.45,gold)
 box(0,-6.22,3,3.8,.48,6,wood,.14)
 box(0,-6.51,4.29,2.42,.19,2,glass,.2)
 for j in range(3):box(0,-7.2-j,.97-j*.33,5.6,1.4,.44,trim)
 for i in (-1,1):
  box(i*4,0,12,9.55,15,.9,roofing,.08,(0,i*.53,0))
  box(i*4,0,12.48,9.75,15.2,.36,trim,.11,(0,i*.53,0))
  box(i*6.66,-6.19,5,.68,.68,10,trim)
 box(4,2,13,2.16,2.15,6,wood)
 box(4,2,16,2.56,2.55,.75,trim)
 finish(id)

