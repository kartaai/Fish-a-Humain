from pathlib import Path
exec((Path(__file__).parent/'lib2.py').read_text(encoding='utf-8-sig'))
# --- coasts: a sculpted shell around each island column (178 studs), authored around its middle
def coast(W,D,rows,colf,n=72,amp=1,lip=1.6,square=.32):
 def outline(off,k):
  o=[]
  for i in range(n):
   a=tau*i/n;c,s=cos(a),sin(a)
   p=(abs(c)**(square*2/1)*(1 if c>=0 else -1),abs(s)**(square*2/1)*(1 if s>=0 else -1))
   m=max(abs(p[0]),abs(p[1]));p=(p[0]/m,p[1]/m)
   j=off+amp*(1.6*sin(i*1.9+k*.7)+1.1*sin(i*4.3-k*1.3)+u(-.6,.6))*(0 if k<1 else 1)
   o.append((p[0]*(W+j),p[1]*(D+j)))
  return o
 grid=[]
 for k,(z,off) in enumerate(rows):grid.append([(x,y,z) for x,y in outline(off,k)])
 grid[0]=[(x*(W-lip)/W,y*(D-lip)/D,rows[0][0]) for x,y,_ in grid[0]]
 quads(grid[::-1],lambda i,j:colf(len(rows)-2-i,j),True,False,False)
 return grid
Z=[(89.25,0),(89.1,1.2),(86.5,2.4),(82,1.6),(74,3.2),(62,2.2),(48,4.4),(32,3),(14,5.4),(-6,4),(-28,6.6),(-52,5.2),(-74,8),(-90,10)]
g=coast(75,55,Z,lambda k,j:(white if k<3 else rng.choice(ICE) if k<7 else rng.choice(['7cc4ea','5aa9dc','8fd3f2','4791c9'])))
for k in range(74):
 p=g[2][rng.randrange(72)];q=rng.choice([85.5,81,75]);h=u(2,6);r=u(.4,.95)
 quads([[(p[0]+r*.9*cos(tau*i/5),p[1]+r*.9*sin(tau*i/5),q+1) for i in range(5)],[(p[0]+.05*cos(tau*i/5),p[1]+.05*sin(tau*i/5),q-h) for i in range(5)]][::-1],lambda i,j:rng.choice(['e9fbff',glass]))
for k in range(34):
 a=rng.randrange(72);q=rng.randrange(6,13);p=g[q][a];L=(p[0]*p[0]+p[1]*p[1])**.5
 crystal(p[0]-.6*p[0]/L,p[1]-.6*p[1]/L,p[2],u(5,13),u(1,2.2),rng.choice([aqua,'9fdcf7','8fb8ff']),'e9fbff',(p[0]/L*.7,p[1]/L*.7))
finish('IceCoast')
g=coast(75,55,Z,lambda k,j:('6cc24a' if k<2 else rng.choice(['8a5a3a','79492e','9c6b45']) if k<4 else rng.choice(['5b7a5a','6d8a5f','4c6b58','7a8a68']) if k<8 else rng.choice(ROCK+['4c6b58'])))
for k in range(46):
 a=rng.randrange(72);p=g[2][a];L=(p[0]*p[0]+p[1]*p[1])**.5;o=(p[0]/L,p[1]/L);h=u(10,46)
 sweep([(p[0]-o[0],p[1]-o[1],88),(p[0]+o[0]*2.4,p[1]+o[1]*2.4,84),(p[0]+o[0]*4.6+u(-2,2),p[1]+o[1]*4.6,84-h*.5),(p[0]+o[0]*4+u(-3,3),p[1]+o[1]*4,84-h)],u(.4,1.3),.2,rng.choice([wood,'6b4a2e',jade,'2f9e58']),5)
 if k%2:ball(p[0]+o[0]*2,p[1]+o[1]*2,87,u(2,3.6),u(2,3.6),1.7,rng.choice([lime,leaf,jade]),7)
for k in range(26):
 q=rng.randrange(5,12);p=g[q][rng.randrange(72)];L=(p[0]*p[0]+p[1]*p[1])**.5
 rockmass(p[0]+p[0]/L,p[1]+p[1]/L,p[2],u(3,5),u(3,5),2,['6d8a5f'],8,4,.2,rng.choice(MOSS),.2)
 if k%3==0:fan(p[0]+3*p[0]/L,p[1]+3*p[1]/L,p[2]+2,3.2,[pink,purple,'ff9124',aqua][k%4],cream,u(0,3))
finish('JungleCoast')
Zm=[(89.25,0),(89.2,1.8),(86.4,1.8),(86.2,.7),(80,.7),(79.6,2),(77,2),(76.6,.7),(52,.7),(51,2.6),(46,2.6),(45,.8),(10,.8),(8,3),(2,3),(0,1),(-48,1),(-50,4),(-60,4),(-90,6)]
g=coast(80,60,Zm,lambda k,j:('8b9bbd' if k==0 else aqua if k==2 else pink if k==6 else 'ffbb35' if k==10 and j%4 else (STEEL[j%3] if k in(3,7,11,15) else '46568b')),80,0,1.8,.12)
for s in range(20):
 for side in (-1,1):
  x=s*8-76
  if abs(x)<79:
   box(x,side*61.6,18,2.6,2.6,140,STEEL[s%3],.6)
   for z in (66,58,34,26,-10,-22):
    if s%2==0:box(x+4,side*60.9,z,4.6,.7,5.4,[glass,'ffe08a','68dcff'][(s+z)%3],.5)
for s in range(14):
 for side in (-1,1):
  y=s*8-52
  box(side*81.6,y,18,2.6,2.6,140,STEEL[s%3],.6)
  for z in (62,30,-14):
   if s%2:box(side*80.9,y+4,z,.7,4.6,6,[glass,mint][(s+z)%2],.5)
for s in (-1,1):
 sweep([(s*60,-66,60),(s*60,-68,20),(s*52,-67,-20),(s*52,-66,-88)],2.4,2.4,iron,8,'ff9124');sweep([(s*30,-65,78),(s*30,-67,30),(s*36,-66,-88)],1.3,1.3,'46568b',8,mint)
finish('MetroCoast')
# --- ground dressing, thinner than a step
for k in range(60):
 x,y=u(-70,70),u(-50,50)
 if k<26:ball(x,y if y>-10 else y+44,.05,u(4,9),u(3,6),u(.5,1.2),rng.choice([white,'dff4ff']),9)
for x in range(-66,68,6):box(x,-6.5+1.5*sin(x*.2),.16,5,5.4,.22,rng.choice(['bcdcec','a9cfe3','cfe8f3']),.9,(0,0,u(-.2,.2)))
for x in range(-60,62,20):
 for k in range(5):box(x+u(-1,1),-10-k*4,.14,3.2,2.8,.2,rng.choice(['bcdcec','a9cfe3']),.6,(0,0,u(-.4,.4)))
finish('IceGround')
for k in range(130):
 x,y=u(-71,71),u(-51,51)
 if k%3==0:ball(x,abs(y)*.9 if k%2 else y,.05,u(2,5),u(2,4),.32,rng.choice(['7fce52','5db548','a4d95a']),8)
 else:
  for q in range(3):blade(x+u(-1,1),y+u(-1,1),0,u(.9,2.4),.24,rng.choice([lime,leaf,jade]))
for x in range(-68,70,5):box(x,-9+2*sin(x*.11),.17,4.2,4.6,.24,rng.choice(['c79a63','b5854f','d8b07a']),.8,(0,0,u(-.3,.3)))
finish('JungleGround')
box(0,2,.1,158,116,.16,'39486e');
for y in (-14,11):
 box(0,y,.24,158,11,.16,'27324f')
 for x in range(-74,78,10):box(x,y,.35,5,.5,.06,'ffe08a')
 for s in (-1,1):box(0,y+s*5.9,.38,158,.4,.24,aqua if s>0 else pink)
for x in range(-72,74,8):
 for y in (-26,-37,-48):box(x,y,.24,7.2,9.4,.14,rng.choice(['55648f','4b5a86','60709c']),.4)
for x in (-60,-20,20,60):
 for k in range(6):box(x-3.5+k*1.4,-14,.36,.8,9.6,.06,white)
finish('MetroGround')
# --- job emblems shared by the three towns
def emblem(job):
 tube(0,.35,2,.24,4,iron,6);ring(0,0,6,3,.45,.9,gold,14,(1.57,0,0));tube(0,.25,6,2.7,.3,'fff1c5',14,rot=(1.57,0,0))
 if job=='Farmer':
  sweep([(0,-.3,3.9),(0,-.4,6),(0,-.3,7)],.15,1,'ff8a2b',7);[sweep([(0,-.3,7),(d,-.4,8.4)],.3,.08,leaf,4) for d in (-.8,0,.8)]
 elif job=='Cook':
  tube(0,-.5,5.6,1.6,1.5,'c03831',10,rot=(0,0,0));tube(0,-.5,6.5,1.75,.3,cream,10);[sweep([(x,-.6,7),(x+.3,-.6,7.6),(x-.1,-.6,8.2)],.16,.05,white,4) for x in (-.7,0,.7)];[box(s*2,-.5,5.9,.7,.4,.35,iron) for s in (-1,1)]
 elif job=='Architect':
  sweep([(0,-.5,8),(-1.4,-.5,4.2)],.2,.14,'2e7fd0',5);sweep([(0,-.5,8),(1.4,-.5,4.2)],.2,.14,'2e7fd0',5);ball(0,-.5,8,.4,.4,.4,gold,6);sweep([(-.8,-.5,5.8),(.8,-.5,5.8)],.13,.13,gold,4)
 elif job=='Worker':
  box(0,-.5,5.7,.42,.42,3.6,wood,.1);box(0,-.5,7.4,2.7,.95,1.1,iron,.2)
 elif job=='Optician':
  for s in (-1,1):ring(s*1.2,-.5,6,1.05,.26,.4,purple,12,(1.57,0,0));tube(s*1.2,-.45,6,.82,.16,glass,12,rot=(1.57,0,0))
  box(0,-.5,6.2,.6,.3,.25,purple)
 else:
  quads([[(q*cos(tau*i/9),q*sin(tau*i/9)*.6-.6,z) for i in range(9)] for q,z in [(1.3,4.4),(1.45,5),(.45,6.8),(.45,8),(.65,8.1)]],lambda i,j:aqua if i<1 else 'd9fbff');ball(.3,-1.2,5.6,.3,.2,.3,mint,6)
 finish('Emblem'+job)
for j in ['Farmer','Cook','Architect','Worker','Optician','Scientist']:emblem(j)
# --- polar shops
def win(x,y,z,w=2.4,h=2.6,c='ffe08a',f=white):
 box(x,y,z,w+.6,.3,h+.6,f,.1);box(x,y-.14,z,w,.2,h,c);box(x,y-.27,z,.2,.1,h,f);box(x,y-.27,z,w,.1,.2,f)
def snowhouse(w,d,h,wall,roofc,wall2):
 box(0,0,.5,w+1,d+1,1,'8fa8bd',.4)
 for k in range(int(h/1.1)):box(0,0,1.5+k*1.1,w-(k%2)*.25,d-(k%2)*.25,1.06,wall if k%2 else wall2,.3)
 for s in (-1,1):
  for k in range(3):box(s*w*.27,0,h+1.6+k*.45,w*.66,d+2.2-k*.5,.55,[roofc,white,'e4f6ff'][k],.5,(0,s*.58,0))
  for k in range(7):sweep([(s*(w*.5+.9),-d*.5+k*d/6,h+.2),(s*(w*.5+.9),-d*.5+k*d/6,h-1-1.2*(k%3)*.6)],.26,.04,glass,4)
 quads([[(-w/2,y,h+.4),(w/2,y,h+.4),(0,y,h+w*.34)] for y in (-d/2+.1,d/2-.1)],lambda i,j:wall)
 box(0,-d/2-.25,2.9,3,.4,4.6,wood,.15);box(0,-d/2-.5,3.6,1.6,.2,1.6,'ffe08a');box(0,-d/2-1.1,.6,4.4,2,.5,'cfe8f3',.2)
snowhouse(15,12,8,'b5563c','2c5f8d','c96a4a')
for s in (-1,1):win(s*4.8,-6.2,4.4)
box(0,-7,6.6,14,2.4,.4,red,.1,(.32,0,0));[box(-6+k*2.4,-7.02,6.75,1.2,2.4,.3,white,.05,(.32,0,0)) for k in range(6)]
tube(4.5,2.5,13,1,6,'8a99ac',8);tube(4.5,2.5,16.2,1.3,.7,white,8)
for k in range(3):tube(-4+k*4,-9.6,1.4,1.3,.3,oak,9);tube(-4+k*4,-9.6,.7,.2,1.3,wood,5)
finish('SnowDiner')
snowhouse(14,12,9,'3f7fb0','24507a','4f92c4');win(-4.6,-6.2,4.6,3.4,3.6,glass);win(4.6,-6.2,4.6,3.4,3.6,glass);win(0,-6.1,9.6,3,2.4,glass)
for k in range(4):crystal(-6+k*4,-8,.4,u(2,3.6),.6,aqua,'e9fbff')
finish('SnowStudio')
box(0,1,4.6,16,11,9,'6f7f92',.5)
for k in range(5):box(-6.4+k*3.2,1,9.6,2.7,12.4,.8,'55677d',.3)
box(0,1,10.4,16.8,12.6,.9,white,.7);box(-2,-4.7,3.6,8,.5,6.4,'33465c',.2);[box(-2,-5,1.4+k*1.5,7.4,.2,.25,'ff9124') for k in range(4)];win(5.4,-4.6,4.6,2.6,3)
sweep([(6,2,10),(6,2,18)],.6,.5,'ff9124',4);sweep([(6,4,17.6),(6,-7,17.6)],.45,.3,'ff9124',4);sweep([(6,-6.6,17.4),(6,-6.6,12.6)],.08,.08,iron,3);box(6,-6.6,11.7,1.6,1.6,1.6,glass,.2)
for k in range(5):tube(-7+k*1.5,-7,.9 if k<3 else 2.2,.65,4,oak,7,rot=(0,1.57,.2) if k<3 else (0,1.57,.2))
finish('SnowForge')
tube(0,0,3,7.4,6,'e8f3fb',14);tube(0,0,6.3,7.8,.8,purple,14)
quads([[(7.2*q*cos(tau*i/14),7.2*q*sin(tau*i/14),6.6+7*k) for i in range(14)] for k,q in [(0,1),(.35,.93),(.65,.74),(.88,.44),(.98,.14)]],lambda i,j:glass if (j%2 and i<3) else white)
for s in (-1,1):ring(s*2.1,-7.7,5,1.7,.4,.5,purple,14,(1.57,0,0));tube(s*2.1,-7.6,5,1.3,.3,aqua,14,rot=(1.57,0,0))
box(0,-7.7,1.7,2.8,.6,3.2,navy,.2);finish('SnowOptic')
for x,r in ((-4.6,4.6),(5,3.6)):
 tube(x,0,2,r,4,'dfeaf5',10);quads([[(x+r*q*cos(tau*i/10),r*q*sin(tau*i/10),4+r*.95*k) for i in range(10)] for k,q in [(0,1),(.4,.9),(.75,.62),(.97,.18)]],lambda i,j:white if (i+j)%2 else glass)
box(.2,0,2,5,3,3.6,'9db2c6',.4);box(-4.6,-4.7,1.8,2.2,.5,3.2,teal,.2)
sweep([(-4.6,0,8),(-4.6,0,15)],.3,.16,iron,5);quads([[(-4.6+q*cos(tau*i/9),-1.2-k*1.1+0*q,13+q*sin(tau*i/9)) for i in range(9)] for k,q in [(0,.4),(.6,1.6),(1.3,2.5),(1.4,2.4)]][::-1],lambda i,j:white)
for k in range(3):tube(9.6,-3+k*2.6,1.4,.8,2.8,['ff9124',aqua,mint][k],8)
sweep([(5,0,7),(5,0,12)],.2,.1,iron,4);ball(5,0,12,.6,.6,.6,red,6);finish('SnowDome')
quads([[(5.6*q*cos(tau*i/12),5.6*q*sin(tau*i/12),5.4*k) for i in range(12)] for k,q in [(0,1),(.22,.99),(.45,.9),(.68,.72),(.87,.46),(.98,.16)]],lambda i,j:white if (i+j)%2 else 'd3edf9')
tube(0,-5.6,1.7,2.3,3.6,'d3edf9',9,2.3,(1.57,0,0));tube(0,-7.5,1.6,1.6,.3,'24507a',9,1.6,(1.57,0,0));finish('Igloo')
for k in range(7):tube(0,0,2+k*3.6,4.4-k*.32,3.6,red if k%2 else white,10,4.4-(k+1)*.32)
tube(0,0,26.4,3.3,.7,navy,10);tube(0,0,29,1.9,4.4,'fff3b0',8);ring(0,0,27.2,3.2,.2,1.4,iron,12);tube(0,0,32.2,2.7,2.4,red,10,.2);ball(0,0,33.8,.4,.4,.5,gold,6)
rockmass(0,0,-3,8.6,8,4.6,['dff4ff',white,'bfeeff'],10,4,.12,None,.35);box(0,-4.4,2.4,2,.5,3.4,wood,.2);finish('PolarLight')
for z,r in ((1.6,2),(4.3,1.45),(6.4,1)):ball(0,0,z,r,r,r*.98,white,9)
sweep([(0,-.9,6.4),(0,-2.2,6.2)],.24,.03,'ff8a2b',6);[ball(s*.36,-.92,6.75,.15,.12,.17,navy,5) for s in (-1,1)];ring(0,0,5.5,1.15,.35,.5,red,10);[ball(0,-1.4+k*.12,3.7+k*.65,.17,.14,.17,navy,5) for k in range(3)];[sweep([(s*1.3,0,4.7),(s*2.9,-.3,5.8)],.13,.05,wood,4) for s in (-1,1)];tube(0,0,7.5,1.15,.2,navy,10);tube(0,0,8.2,.78,1.3,navy,10);finish('Snowman')
def boat(L,B,H,c1,c2,deck):
 rows=[]
 for y,w,z0,z1 in [(L*.5,.72,.5,H*.94),(L*.25,1,0,H*.86),(-.05*L,1,0,H*.86),(-.32*L,.72,.25,H),(-.5*L,.05,1.1,H*1.24)]:
  rows.append([(-B*w*.5,y,z1),(-B*w*.36,y,z0+H*.3),(-B*w*.1,y,z0),(B*w*.1,y,z0),(B*w*.36,y,z0+H*.3),(B*w*.5,y,z1)])
 quads(rows,lambda i,j:deck if j==0 else (c2 if j in (1,5) else c1))
boat(24,9,4.6,'c03831',white,'cfa06a');box(0,2.6,7.2,6,7,5.4,white,.7);box(0,2.6,10.2,6.8,7.8,.7,'c03831',.4);[box(k*1.8,-.95,7.9,1.4,.25,1.7,glass,.1) for k in (-1,0,1)];[box(s*3.05,3,7.9,.25,3,1.7,glass,.1) for s in (-1,1)]
tube(0,5,12.4,1.1,4,navy,8);tube(0,5,13.4,1.16,.9,'ff9124',8);sweep([(0,-3,4),(0,-3,14)],.26,.16,iron,5);sweep([(0,-3,13),(0,-10,8)],.1,.1,iron,3);[ring(s*4.6,-4,3.5,1,.35,.5,'ff9124',9,(0,1.57,0)) for s in (-1,1)];finish('Trawler')
boat(13,3.6,1.9,'8f4931','cf8040','b5854f');[box(0,y,1.3,3,.8,.25,oak) for y in (-2.4,1,4)];sweep([(2.4,-3,.6),(-1.2,2.4,2.8)],.13,.13,oak,4);ball(2.6,-3.3,.4,.6,.3,.6,oak,5);finish('Canoe')
# --- jungle landmarks
sweep([(0,0,-1),(.8,0,8),(-.4,.6,18),(1,0,30)],5,2.6,wood,9,'7a4a2c')
for k in range(7):a=tau*k/7;sweep([(4*cos(a),4*sin(a),4),(8*cos(a),8*sin(a),1.2),(12*cos(a),12*sin(a),-1)],1.5,.4,wood,5)
for k in range(9):a=k*2.4;q=3+k*.95;ball(q*cos(a),q*sin(a),30+3*sin(k*1.7),7.4,7.2,5.4,[jade,lime,leaf,'1e8248'][k%4],8)
for z,a in ((9,0),(18,2.2)):
 x,y=7*cos(a-1.57),7*sin(a-1.57);tube(x*.6,y*.6,z,7,.7,oak,9);tube(x,y,z+3,3.2,5.4,'d8a765',8);tube(x,y,z+7.2,4.7,3.6,'5db548',9,.4);tube(x,y,z+5.6,4.9,.5,lime,9);box(x,y-3.1,z+2.3,1.7,.6,3.5,'5b3522',.2);[box(x+s*2.2,y-2.4,z+3.3,1,.5,1.2,'ffe08a',.1) for s in (-1,1)]
 ring(x*.6,y*.6,z+1.8,7,.25,.25,wood,9)
for k in range(14):a=k*.62;box(5.6*cos(a),5.6*sin(a),1+k*.62,2.6,1,.3,oak,0,(0,0,a))
for k in range(8):a=k*.8;L=u(6,13);sweep([(8*cos(a),8*sin(a),28),(8.5*cos(a),8.5*sin(a),28-L)],.24,.1,jade,4)
finish('TreeHouse')
for k,(c,c2) in enumerate([(red,gold),(teal,cream),('ff9124',purple)]):
 z=k*4.4;tube(0,0,z+2.2,2.1,4.2,c,8,2);[ball(s*.85,-1.75,z+2.9,.62,.4,.68,cream,7) for s in (-1,1)];[ball(s*.85,-2.05,z+2.9,.28,.2,.34,navy,5) for s in (-1,1)]
 box(0,-1.9,z+1.2,2.2,.6,.8,navy,.15);[box(-.75+q*.5,-2.2,z+1.35,.32,.16,.42,white) for q in range(4)];tube(0,0,z+4.2,2.3,.4,c2,8)
 if k!=1:[sweep([(s*1.8,0,z+3),(s*4.6,.4,z+4.8)],1,.2,c2,4) for s in (-1,1)]
crystal(0,0,13.2,3,1,mint,'e0fff5');finish('Totem')
for s in (-1,1):
 for y in (-3,3):sweep([(s*5,y,0),(s*5,y,6.4)],.32,.26,wood,5)
quads([[(-6.6,-4.6,6),(6.6,-4.6,6),(6.6,4.6,6),(-6.6,4.6,6)],[(-4,-.4,9.4),(4,-.4,9.4),(4,.4,9.4),(-4,.4,9.4)]],lambda i,j:'d8a765' if j%2 else '5db548');box(0,-2.6,2,9.4,2.6,.5,oak,.1);box(0,-2.6,1,9,2.2,1.8,'b5854f')
for k in range(18):ball(-4+k%9,-3.2+k//9*1.1,2.7,.5,.5,.52,['ff8a2b',red,lime,gold,purple,pink][k%6],6)
[box(-4.4+k*2.2,2.8,1,1.8,1.8,1.9,oak,.1) for k in range(5)];finish('JungleMarket')
for k in range(11):
 a=k*tau/11+u(-.2,.2);L=u(5,8);h=u(3.6,6.4);q=[(0,0,.2),(L*.35*cos(a),L*.35*sin(a),h*.85),(L*.7*cos(a),L*.7*sin(a),h),(L*cos(a),L*sin(a),h*.52)];sweep(q,.16,.05,leaf,4)
 for i in range(1,9):
  t=i/8;p=Vector(q[0]).lerp(Vector(q[1]),min(1,t*3)) if t<.33 else Vector(q[1]).lerp(Vector(q[2]),(t-.33)/.34) if t<.67 else Vector(q[2]).lerp(Vector(q[3]),(t-.67)/.33)
  for s in (-1,1):b=a+s*1.15;w=1.5*sin(pi*t*.9)+.2;sweep([p,(p.x+w*cos(b),p.y+w*sin(b),p.z-.3)],.27,.03,[lime,leaf][i%2],3)
finish('GiantFern')
sweep([(0,0,0),(.3,.2,3),(0,0,7)],.42,.3,jade,6)
for k in range(8):a=tau*k/8;sweep([(0,0,7),(2*cos(a),2*sin(a),8.2),(4*cos(a),4*sin(a),7)],.4,1,[pink,'ff8fb0'][k%2],4)
ball(0,0,7.6,1.4,1.4,1.1,gold,9);[sweep([(0,0,1),(2.6*cos(a),2.6*sin(a),2.4),(4.6*cos(a),4.6*sin(a),.9)],.3,.9,leaf,4) for a in (0.4,2.4,4.6)];finish('GiantBloom')
sweep([(0,0,0),(0,0,5.6)],.24,.2,wood,5);tube(0,0,6,.5,1.1,oak,7,.72);quads([[(q*cos(tau*i/6),q*sin(tau*i/6),z) for i in range(6)] for q,z in [(.5,6.4),(.72,7.2),(.4,8.2),(.04,9.2)]],lambda i,j:['ff9124','ffd35c'][j%2]);finish('TikiTorch')
# --- metropolis
tube(0,0,1,9,2,'39486e',12)
for k in range(6):
 z=2+k*6.4;tube(0,0,z+2.8,6.6,5.6,'bfeaf2',12);tube(0,0,z+6,8.8,.9,white,12);ring(0,0,z+6.6,8.9,.5,.5,mint,12)
 for q in range(12):a=tau*q/12;ball(7.7*cos(a),7.7*sin(a),z+7,1.2,1.2,1.1,[leaf,lime,jade][(q+k)%3],6);(q%3==0 and ball(7.9*cos(a),7.9*sin(a),z+7.9,.5,.5,.5,[coral,gold,pink][k%3],5))
tube(0,0,41.4,5,2,'39486e',12,2);sweep([(0,0,42),(0,0,49)],.4,.12,white,5);ball(0,0,49,.7,.7,.7,mint,6);finish('HydroTower')
box(0,0,4.6,19,13,8.6,'2b3c63',2.4);box(0,-.4,9.4,20.6,14.6,1.2,pink,2.8);box(0,-.4,10.7,19,13,1.3,white,2.6);box(0,-6.65,4.6,14,.3,4.6,'ffe08a',.4);[box(-6+k*3,-6.85,4.6,.3,.3,4.8,'2b3c63') for k in range(5)]
sweep([(-6,-4,11),(-6,-4,19)],.4,.4,iron,5);tube(-6,-4.2,18,4.6,1.1,aqua,14,4.6,(1.57,0,0));tube(-6,-4.9,18,3.9,.4,navy,14,3.9,(1.57,0,0))
for s in (-1,1):sweep([(-6+s*1.6,-5.3,15.6),(-6+s*1.6,-5.3,20.4)],.3,.3,pink if s>0 else gold,5)
[box(-7.6,-5.3,19.6+0*k,.28+0*k,.3,1.8,gold) for k in range(1)];[tube(2+k*4,-9,1.6,1.5,.3,white,10) or tube(2+k*4,-9,.8,.25,1.5,iron,6) for k in range(2)];finish('NeonDiner')
tube(0,0,2.4,9.4,4.8,'dfe8f6',16);tube(0,0,5,9.8,.7,aqua,16);quads([[(9*q*cos(tau*i/16),9*q*sin(tau*i/16),5.3+8.4*k) for i in range(16)] for k,q in [(0,1),(.34,.94),(.64,.76),(.86,.5),(.98,.16)]],lambda i,j:glass if (i+j)%3 else 'eaf7ff')
for k in range(3):a=k*tau/3+.5;x,y=11.4*cos(a),11.4*sin(a);tube(x,y,4,2,8,'8b9bbd',9);tube(x,y,8.4,2.2,.8,[pink,mint,purple][k],9)
box(0,-9.4,2.2,3.6,.8,4,navy,.4);ring(0,0,15.4,5,.5,.5,purple,18,(.4,0,0));ring(0,0,15.4,4,.4,.4,mint,18,(-.5,.3,0));ball(0,0,15.4,1.3,1.3,1.3,'e6fbff',9);finish('LabDome')
box(0,1,5.4,21,14,10.4,'4b5a86',.8)
for k in range(4):quads([[(-10.5+k*5.25,-6,10.6),(-5.3+k*5.25,-6,10.6),(-5.3+k*5.25,8,10.6),(-10.5+k*5.25,8,10.6)],[(-10.4+k*5.25,-6,14.4),(-9.8+k*5.25,-6,14.4),(-9.8+k*5.25,8,14.4),(-10.4+k*5.25,8,14.4)]],lambda i,j:glass if j==2 else '39486e')
for s in (0,1):tube(6+s*4.4,5,15,1.6,17,'8b9bbd',9,1.3);ring(6+s*4.4,5,21,1.75,.5,1,'ff9124',9)
box(-4,-6.3,4,8.4,.5,7,'24345a',.3);[box(-4,-6.65,1.6+k*1.5,7.8,.2,.35,'ff9124') for k in range(4)];box(5.6,-6.3,5.4,6,.4,3,'ffe08a',.3);sweep([(10.8,-3,4),(13.4,-3,4),(13.4,-3,.4)],.9,.9,iron,7);finish('RoboFactory')
box(0,0,1.7,5,10,1.5,pink,1.2);box(0,.5,3,4.2,5.6,1.5,'9fe8ff',1.1);box(0,.5,3.85,3.6,4.2,.35,pink,.8);[tube(s*2.1,y,.8,1,.7,aqua,9) for s in (-1,1) for y in (-3.2,3.2)];[box(s*1.5,-5,1.8,1,.3,.4,'fff3b0',.1) for s in (-1,1)];box(0,5,1.8,3.8,.3,.4,red,.1);finish('HoverCar')
box(0,0,2.1,5.4,15,2.6,'ffbb35',1.3);box(0,0,3.9,5,14,1.6,'9fe8ff',1);box(0,0,4.9,4.6,13,.5,white,.9);[tube(s*2.2,y,.8,1.1,.7,mint,9) for s in (-1,1) for y in (-5,0,5)];[box(s*1.6,-7.5,2,1.1,.3,.5,'fff3b0',.1) for s in (-1,1)];finish('HoverBus')
sweep([(0,0,0),(0,0,8)],.5,.4,iron,6);box(0,-.1,13.6,16,.7,9,'16213f',.8);box(0,-.55,13.6,15,.2,8,'7b8cff',.6)
[box(-5.6+k*2.3,-.75,11.4+[1,2.4,1.6,3.2,2.6,4][k]*.5,1.4,.15,[1,2.4,1.6,3.2,2.6,4][k]*1.05,[aqua,mint,pink][k%3]) for k in range(6)];tube(4.6,-.75,15.6,1.5,.2,gold,12,rot=(1.57,0,0));finish('HoloBoard')
sweep([(0,0,0),(.3,0,3.4),(0,0,7)],.55,.35,'8b9bbd',6)
for k in range(9):a=k*2.4;q=.8+k*.33;crystal(q*cos(a),q*sin(a),6+1.4*sin(k),u(3.4,5.4),1.25,[mint,aqua,pink][k%3],'eafffb',(.35*cos(a),.35*sin(a)))
tube(0,0,.5,2.3,1,'39486e',8);finish('NeonTree')
sweep([(0,0,0),(0,0,7.4),(0,-1.6,8.6)],.26,.18,'8b9bbd',5);box(0,-2.2,8.6,.9,2,.35,aqua,.2);tube(0,0,.3,.8,.6,navy,8);finish('QuayLamp')
tube(0,0,14,1.4,28,'8b9bbd',8,1);box(0,0,28.4,3.4,7,1,navy,.4);ring(0,0,20,1.7,.4,.6,mint,8);finish('RailPylon')
box(0,0,0,126,1.8,1.1,'8b9bbd');box(0,-.95,.1,126,.15,.4,aqua);box(0,.95,.1,126,.15,.4,pink);finish('RailBeam')
boat(17,6.4,2.8,'e8f3fb',aqua,'2b3c63');box(0,1,3.6,4.4,6.4,2,'9fe8ff',1);[box(s*3.4,2,.2,.4,5,2.2,mint,.1) for s in (-1,1)];finish('Hydrofoil')
save();sheet(cols=8,step=(48,60),scale=520,cam=(70,-190,150))
