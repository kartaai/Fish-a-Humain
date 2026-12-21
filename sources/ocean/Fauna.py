from pathlib import Path
exec((Path(__file__).parent/'lib.py').read_text(encoding='utf-8-sig'))
def eyes(x,y,z,r):
 for i in [-1,1]:
  ball(i*x,y,z,r*.8,r,r,cream,6)
  ball(i*(x+r*.48),y+r*.22,z,r*.51,r*.73,r*.71,deep,6)
  ball(i*(x+r*.83),y+r*.44,z+r*.32,r*.2,r*.18,r*.21,white,4)
for k,c in enumerate([pink,aqua,'9ec8de','ff751e',jade,navy,purple,gold,red,pink,slate,'508ab5','254773','a0b6c6']):
 name='Swimmer'+str(k)
 if k in [0,1,2,3,10,11,12,13]:
  h=[.88,1.22,.42,.87,0,0,0,0,0,0,.89,.78,1.16,.85][k]
  w=.47 if k<4 else h
  def section(y,q):return [(w*q*cos(-tau*j/8),y,h*q*sin(-tau*j/8)) for j in range(8)]
  seq=[(-2,.17),(-1.28,.6),(-1.06,.75),(-.39,.98),(.48,1),(.84,.9),(1.43,.65),(1.69,.2)]
  for i in range(len(seq)-1):
   col=c
   if k==3 and i in [1,3,5]:col=white
   if k==1 and i in [2,4]:col=navy
   solid((0,0,0),[section(*v) for v in seq[i:i+2]],col)
  eyes(w*.76,1.11,h*.16,.18 if k!=12 else .12)
  if k>=10:
   ball(0,.27,-h*.42,w*.83,1.4,h*.58,foam if k==12 else white)
   if k in [10,11]:rod((0,.15,h*.73),(0,-.52,h*2),.48,c,.03,4)
   if k==11:ball(0,1.62,-.13,.37,.75,.19,c)
   if k==10:
    for s in [-1,1]:
     for j in range(3):box(s*.88,.04+j*.18,.02,.056,.057,.52,navy)
   if k==13:
    ball(0,1.21,.2,.91,.93,.87,c);ball(0,1.95,.05,.6,.35,.41,cream);ball(0,2.25,.25,.24,.14,.12,navy);eyes(.64,1.68,.46,.17)
   for s in [-1,1]:rod((s*w*.49,.3,-.25),(s*2.15,-.86,-.56),.42,c,.04,4)
  else:
   rod((0,.3,h*.75),(0,-.88,h*1.41),.32,gold,.04)
   for s in [-1,1]:rod((s*w*.7,.34,-.22),(s*w*2.1,-.4,-.14),.21,gold,.02)
  finish(name)
  for s in [-1,1]:
   rod((0,0,0),(1.56*s,-1,0) if k>=11 else (0,-1.16,s*(1.12 if k!=2 else .67)),.37 if k!=2 else .17,c if k>=10 else gold,.07,4)
  finish('Fluke'+str(k))
 elif k==4:
  ball(0,0,0,1.32,1.65,.73,'138979');ball(0,0,.42,1.09,1.33,.49,wood)
  for j in range(6):tube(.7*cos(j*pi/3),.87*sin(j*pi/3),.73,.41,.13,oak,6)
  ball(0,1.73,.05,.59,.65,.49,lime);eyes(.42,2,.19,.16)
  for s in [-1,1]:rod((s*.48,-.97,0),(s*1.33,-1.88,-.25),.42,lime,.11)
  finish(name)
 elif k==5:
  ball(0,0,0,1.2,1.8,.51,c);rod((0,-1,0),(0,-5,-.4),.26,c,.04)
  for s in [-1,1]:rod((s*.66,1,0),(s*.91,2.4,.22),.34,c,.09)
  eyes(.72,1.31,.1,.15);finish(name)
 elif k in [6,9]:
  ball(0,0,.57,1.21,1.15,1.25,c);eyes(.56,.94,.33,.23);ring(0,0,0,1.28,.3,.25,mint if k==6 else coral,12);finish(name)
  for j in range(8):
   a=tau*j/8
   end=(2.18*cos(a),2.18*sin(a),-.77) if k==9 else (.9*cos(a+.53),.9*sin(a+.53),-2.56-j%2)
   p=(1.34*cos(a),1.34*sin(a),-1.11)
   rod((.77*cos(a),.77*sin(a),0),p,.26 if k==9 else .12,c);rod(p,end,.21 if k==9 else .11,mint if k==6 else c,.04)
  finish('Arms'+str(k))
 elif k==7:
  ball(0,0,0,.48,.56,.91,gold);ball(0,.23,1,.43,.63,.53,coral);eyes(.32,.44,1.11,.16)
  rod((0,.28,.81),(0,1.16,.86),.25,gold,.13);ring(0,.45,-1,.54,.22,.33,gold,9,(0,1.57,0))
  for j in range(5):tube(0,-.43,.13+j*.31,.19,.58,pink,5,0,(.72,0,0))
  finish(name)
 elif k==8:
  ball(0,0,0,1.13,.82,.59,c);eyes(.52,.56,.56,.21)
  for s in [-1,1]:
   for i in range(3):
    p=(s*1.45,i*.5-.55,.1)
    rod((0,0,0),p,.14,c);rod(p,(s*1.8,i*.58-.6,-.68),.15,coral,.04)
  finish(name)
for k in (4,5,8):
 for s,suffix in [(-1,'L'),(1,'R')]:
  if k==5:
   solid((0,0,0),[[(0,-1,z),(s*4.7,-1.32,z),(s*2,1,z),(0,1.55,z)][::s] for z in (-.11,.11)],navy)
   rod((0,1.45,.09),(s*4.7,-1.31,0),.21,glass,.05)
  elif k==4:rod((0,0,0),(s*1.68,-1.21,0),.5,lime,.14,6)
  else:
   rod((0,0,0),(s*.71,.81,0),.18,red);ball(s*.65,.89,0,.46,.52,.33,coral)
   for i in [-1,1]:rod((s*.66+i*.25,1,0),(s*.66+i*.19,1.7,.1),.23,red,.04)
  finish('Fin'+str(k)+suffix)
save()
