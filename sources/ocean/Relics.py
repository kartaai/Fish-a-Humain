from pathlib import Path
exec((Path(__file__).parent/'lib2.py').read_text(encoding='utf-8-sig'))
hull='7a4630';plank='a8693c';dark2='4f2d22';ALG=['3f9d6b','5bb56a']
def weeds(n,r,z=0,x=0,y=0):
 for k in range(n):
  a,b=disc(r);blade(x+a,y+b,z,u(1.4,4),.4,rng.choice(ALG))
# galleon split amidships: ribbed hull sections with decks, masts, torn sails
def hullrow(y,w,keel,top,n=9):
 return [(w*sin(-1.35+2.7*i/(n-1))*(1 if abs(i-(n-1)/2)<3 else .97),y,keel+(top-keel)*(1-cos(-1.35+2.7*i/(n-1)))/(1-cos(1.35))) for i in range(n)]
def half(y0,ys,tilt,sx):
 m=Euler((0,tilt,0)).to_matrix();T=lambda p:tuple(m@Vector(p)+Vector((sx,y0,0)))
 for a,b in zip(ys,ys[1:]):
  A,B=hullrow(*a),hullrow(*b)
  for i in range(1,len(A)):
   c=[hull,plank,dark2][i%3]
   quads([[T(p) for p in (A[i-1],B[i-1],B[i],A[i])],[T((p[0]*.92,p[1],p[2]+.35)) for p in (A[i-1],B[i-1],B[i],A[i])]],lambda *_:c)
  mid=((a[0]+b[0])/2)
  for s in (-1,1):sweep([T((s*a[1]*1.01,a[0],a[3])),T((s*b[1]*1.01,b[0],b[3]))],.42,.42,gold if a[3]>13 else plank,5)
  if a[3]<15:quads([[T(p) for p in ((-a[1]*.93,a[0],a[3]-2.2+k),(b[1]*-.93,b[0],b[3]-2.2+k),(b[1]*.93,b[0],b[3]-2.2+k),(a[1]*.93,a[0],a[3]-2.2+k))] for k in (0,.35)],lambda *_:plank)
 return T
T=half(-3,[(-27,.6,8,17),(-22,4,3,14.6),(-15,6.8,1,12.6),(-8,8,0,11.6),(-1,8.3,0,11.2)],.16,0)
sweep([T((0,-26,16)),T((0,-37,21))],.6,.25,hull,6)
sweep([T((0,-12,3)),T((0,-12,38))],.8,.45,hull,7);sweep([T((-9,-12,29)),T((9,-12,29))],.34,.34,plank,5)
for k in range(5):
 a=-8+k*4;quads([[T((a,-12.3,28.6)),T((a+3.7,-12.3,28.6)),T((a+3.2+u(-.4,.4),-13.6,18-u(0,7))),T((a+.5,-13.4,18-u(-2,6)))],[T((a,-12.1,28.6)),T((a+3.7,-12.1,28.6)),T((a+3.2,-13.4,18-u(0,4))),T((a+.5,-13.2,18))]],lambda *_:[cream,'e2d1a5',red][k%3])
T=half(9,[(3,8.3,0,11.4),(10,8,0,12.4),(17,7.2,1,16.5),(24,6.4,3,19),(27,5.6,6,20)],-.3,5)
sweep([T((0,12,3)),T((0,12,25))],.75,.5,hull,7)
for s in (-1,0,1):box(*T((s*3,27.3,14)),2.2,.5,3,gold,.2);box(*T((s*3,27.65,14)),1.6,.4,2.3,'1c3550',.2)
for k in range(5):
 x,y=u(-15,15),u(-4,8);tube(x,y,.9,1.1,2.4,plank,8,.9,(1.4,0,u(0,3)))
for k in range(3):sweep([(12+k*2.5,-8+k*3,.8),(15.5+k*2.5,-9+k*3,1.6)],.75,.55,iron,8)
weeds(34,20);staghorn(-7,2,1,2.4,pink,foam,3);fan(-10,-8,0,4,purple,'e3c4ff',.6);finish('Galleon')
# statue that tells the game: a fish king holding a fishing rod
M='8fa6a3';M2='6f8a8c';M3='b9c9bf'
for j in range(3):box(0,0,1+j*2,19-j*3.4,16-j*3.2,2,[M2,M,M3][j],.8)
rows=[]
for k,(q,h) in enumerate([(3.6,0),(5.4,2.5),(6.2,6),(5.8,9.6),(4.4,12.6),(2.2,14.4)]):
 rows.append([(q*cos(tau*i/10)*.86,q*sin(tau*i/10),6+h) for i in range(10)])
quads(rows,lambda i,j:[M,M3,M2][(i+j)%3])
for s in (-1,1):
 ball(s*3.3,-3.9,15.6,1.5,1.2,1.6,M3,8);ball(s*3.5,-4.9,15.7,.7,.5,.8,'1c3550',6)
 sweep([(s*4.8,-1,12),(s*8,-2.6,10.6),(s*8.8,-5,13)],1.3,.7,M,6)
for i in range(3):sweep([(0,2+i*1.6,19.6-i*1.6),(0,3.6+i*1.8,23-i*2)],1,.12,M2,5)
sweep([(-1.8,-6,11.6),(0,-6.5,11.1),(1.8,-6,11.6)],.35,.35,M2,5)
for k in range(8):
 a=tau*k/8;crystal(2.9*cos(a),2.9*sin(a),20,2.8,.6,gold,'ffe08a')
tube(0,0,20,3.2,1.1,gold,10)
sweep([(8.8,-5,6),(8.8,-5,13),(8.6,-6,24),(7.6,-9,33),(5.6,-13,37)],.55,.18,'7a5b3f',6)
sweep([(5.6,-13,37),(5.4,-14,24),(5.4,-14,10)],.07,.07,white,3);sweep([(5.4,-14,10),(5.4,-14,8.6),(6.2,-14,8),(6.8,-14,9)],.24,.1,gold,4)
weeds(24,10,5.8);weeds(22,13);finish('AnglerKing')
# sunken temple avenue
for s in (-1,1):
 for k in range(5):
  h=[17,17,9,17,6][(k+(s>0)*2)%5];y=k*9-18
  box(s*11,y,.8,5,5,1.6,PALE[2],.5);tube(s*11,y,h/2+1.6,1.8,h,PALE[0],10,1.55)
  for q in range(3):ring(s*11,y,2.4+q*h*.38,2,.4,.5,PALE[1],10)
  if h>10:box(s*11,y,h+2,5,5,1.2,PALE[1],.4)
  else:tube(s*14,y+3,1.4,1.6,7,PALE[0],10,1.6,(1.5,0,u(0,3)))
  if k%2==0:sweep([(s*9.4,y,h),(s*8.8,y-.8,h*.6),(s*9.6,y,h*.25)],.3,.12,jade,4)
box(0,21,2,30,14,4,PALE[2],1);box(0,21,5,25,11,2,PALE[0],.8)
for x in (-9,-3,3,9):tube(x,17,12,1.3,13,PALE[1],9)
box(0,21,19.4,25,12,2.2,PALE[0],.4);quads([[(-13,15,20.5),(13,15,20.5),(13,27,20.5),(-13,27,20.5)],[(-.6,16,27),(.6,16,27),(.6,26,27),(-.6,26,27)]],lambda i,j:PALE[1] if j%2 else PALE[2])
ring(0,14.8,23,2,.5,.5,gold,12,(1.57,0,0));ball(0,14.8,23,1.1,.4,1.1,aqua,8)
ball(0,21,9,2,2,2.6,mint,8);tube(0,21,6.6,2.6,1.4,gold,8)
for k in range(18):box(u(-7,7),u(-20,12),.12,u(2.4,4),u(2.4,4),.35,rng.choice(PALE),.2,(0,0,u(0,3)))
weeds(36,24);finish('SunkenTemple')
# whale skeleton, long enough to swim under the ribs
sp=[(0,k*4.6-26,8.5+3*sin(k*.32)) for k in range(14)]
for k,p in enumerate(sp):
 ball(*p,1.35,1.5,1.35,cream if k%2 else 'dfe7d4',7);sweep([p,(p[0],p[1]+.6,p[2]+2.7-.12*k)],.6,.2,cream,4)
 if 1<k<9:
  R=8.4-abs(k-4.5)*.85
  for s in (-1,1):sweep([p,(s*R*.75,p[1]-.4,p[2]+.8),(s*R,p[1]-1,p[2]-4),(s*R*.72,p[1]-1.6,-.6)],.62,.34,'efe9cf' if k%2 else cream,5)
rockmass(0,-33,3,6,8.5,8,['efe9cf',cream,'dfe7d4'],10,5,.07,None,.5)
for s in (-1,1):ball(s*4.8,-34,7.6,1.5,2,1.7,'2a4056',7);sweep([(s*4,-29,3),(s*4.6,-38,2),(s*2,-45,2.6)],1,.4,cream,6)
sweep([(0,-37,7),(0,-43,5.2),(0,-46,3.6)],2.6,.7,'efe9cf',6)
for s in (-1,1):sweep([(0,36,8),(s*4,39,7.6),(s*9,41,8.4)],.8,.2,cream,5)
weeds(40,20);staghorn(6,-18,0,2.6,'ff9124',foam,3);finish('WhaleBones')
for k in range(9):
 x,y=disc(8);r=u(.8,1.6);c=['b8643c','d58a4d','3f7f95'][k%3]
 pts=[(q*r,z*r) for q,z in [(.45,0),(1,.8),(1.15,1.7),(.75,2.6),(.38,3),(.6,3.4)]]
 quads([[(x+q*cos(tau*j/9),y+q*sin(tau*j/9),z-.2) for j in range(9)] for q,z in pts],lambda i,j:cream if i==2 else c)
 for s in (-1,1):sweep([(x+s*.5*r,y,3*r-.2),(x+s*1.15*r,y,2.8*r-.2),(x+s*1.05*r,y,2*r-.2)],.13*r,.13*r,c,4)
weeds(16,10);finish('Amphorae')
box(0,0,2.6,8.4,5.6,5,hull,.7)
for x in (-3.4,0,3.4):box(x,0,2.7,.7,5.9,5.2,gold,.3)
quads([[(-4.2,2.8,5.2),(4.2,2.8,5.2),(4.2,3.6,6.4),(-4.2,3.6,6.4)],[(-4.2,4.6,9.8),(4.2,4.6,9.8),(4.2,5.6,9.2),(-4.2,5.6,9.2)]],lambda i,j:plank)
for k in range(46):
 x,y=disc(3.4);ball(x*1.05,y*.66,5.2+u(0,1.3)*(1-abs(x)/5),.52,.52,.22,gold if k%5 else [red,aqua,purple][k%3],6)
for k in range(12):
 x,y=disc(8);ball(x,y-2,.16,.5,.5,.14,gold,6)
box(0,-2.95,3.5,1.3,.4,1.6,gold,.2);ball(0,-3.2,3.7,.3,.2,.4,'1c3550',5);weeds(10,8);finish('TreasureHoard')
for k in range(6):
 a=tau*k/6;x,y=12*cos(a),12*sin(a);h=[11,8,12,6,10,13][k]
 rockmass(x,y,-1,2.4,1.7,h,['5b6f86','6e839a','4b5e75'],6,5,.08,None,.35)
 for q in range(3):box(x*.86,y*.86,h*(.25+.2*q),.9,.9,.75,[aqua,mint,'9b71ff'][k%3],.2,(0,0,a))
tube(0,0,.4,8,.8,'5b6f86',12);ring(0,0,.9,6.6,.8,.4,mint,18);ring(0,0,.9,3.4,.6,.4,aqua,12);crystal(0,0,.8,8,1.8,aqua,'e6fbff')
weeds(20,14);finish('RuneCircle')
# little bathyscaphe
ball(0,0,6,6,8,5.8,'ffbb35',12);tube(0,-7.2,6,3.2,1.6,iron,12,3.2,(1.57,0,0));tube(0,-8.1,6,2.6,.5,glass,12,2.3,(1.57,0,0))
tube(0,1,12.4,2,3,'e08a24',10);ring(0,1,13.8,2.4,.6,.6,iron,10)
for s in (-1,1):sweep([(s*4,-5,1.6),(s*4.4,5,1.6)],.7,.7,iron,6);sweep([(s*3.4,-2,4),(s*4.1,-2,1.6)],.4,.4,iron,5);tube(s*5.7,0,6.2,1.2,.8,glass,8,1.2,(0,1.57,0));tube(s*3,-7,10,.8,1.4,white,7,1,(1.2,0,0))
ring(0,8.4,6,3,.6,1.2,iron,10,(1.57,0,0))
for k in range(4):box(1.3*cos(k*1.57),8.4,6+1.3*sin(k*1.57),1.5,.3,1.1,'e08a24',.1,(0,k*1.57,0))
weeds(16,9);finish('Bathyscaphe')
save();sheet(cols=5,step=(66,96),scale=335)
