from pathlib import Path
exec((Path(__file__).parent/'lib2.py').read_text(encoding='utf-8-sig'))
def eye(x,y,z,r,c=navy):
 for s in (-1,1):ball(s*x,y,z,r*.8,r,r,cream,7);ball(s*(x+r*.45),y+r*.2,z,r*.5,r*.7,r*.7,c,6);ball(s*(x+r*.8),y+r*.42,z+r*.3,r*.2,r*.2,r*.22,white,4)
def body(seq,colf,n=10,z0=0):
 quads([[(w*cos(-tau*j/n),y,z0+z+h*sin(-tau*j/n)) for j in range(n)] for y,w,h,z in seq][::-1],colf)
def fluke(k,col,horiz=False,s=1,forked=True):
 for i in (-1,1):
  e=(1.5*i*s,-1.1*s,0) if horiz else (0,-1.15*s,i*1.15*s)
  m=(.7*i*s,-.35*s,0) if horiz else (0,-.4*s,i*.55*s)
  sweep([(0,.1,0),m,e],.34*s,.05,col,4)
 finish('Fluke'+str(k))
# 14 anglerfish: wide jaw and a glowing lure
body([(-2,.2,.26,.1),(-1.3,.7,.8,.1),(-.3,1.3,1.4,.1),(.7,1.5,1.55,0),(1.5,1.25,1.2,-.1),(1.95,.8,.7,-.25)],lambda i,j:['3b2f63','4a3b7a','2c2450'][(i+j)%3])
for k in range(9):
 a=-1.2+k*.3
 crystal(1.15*sin(a),1.5+.62*cos(a),-.75,.62,.12,cream,white);sweep([(1.05*sin(a),1.5+.6*cos(a),.55),(1.05*sin(a),1.55+.6*cos(a),0)],.12,.02,cream,4)
sweep([(0,.6,1.5),(0,1,2.7),(0,2.3,3),(0,3,2.2)],.12,.07,'4a3b7a',5);ball(0,3,2,.42,.42,.46,mint,8);eye(1.02,1.2,.62,.34,'2c2450')
for s in (-1,1):sweep([(s*1.3,0,-.2),(s*2.3,-.7,-.5)],.5,.08,'5b4a99',4)
sweep([(0,-.2,1.4),(0,-1.1,2.2)],.5,.06,'5b4a99',4);finish('Swimmer14');fluke(14,'5b4a99')
# 15 moray
pts=[(.55*sin(k*.8),2.4-k*.82,.12*sin(k*1.1)) for k in range(8)]
sweep(pts,.62,.42,'b8c93a',8,'8fa329');ball(0,2.7,.06,.6,.85,.62,'b8c93a',8);sweep([(0,3.2,-.2),(0,3.7,-.14)],.42,.16,'d7e265',6);eye(.42,3.05,.3,.17)
for k in range(7):sweep([(pts[k][0],pts[k][1],pts[k][2]+.5),(pts[k+1][0],pts[k+1][1],pts[k+1][2]+1)],.16,.05,'5f7a22',4)
finish('Swimmer15');sweep([(0,.2,0),(.4,-1,0),(-.1,-2.2,0),(.2,-3.2,0)],.42,.04,'b8c93a',6,'8fa329');finish('Fluke15')
# 16 narwhal
body([(-2.1,.24,.24,0),(-1.4,.62,.6,0),(-.5,1,.98,0),(.6,1.08,1.02,0),(1.5,.86,.84,.02),(2.05,.44,.46,0)],lambda i,j:'dfeaf2' if 1<=j<=4 else ['7f9cb5','93afc6','6d8aa4'][(i*2+j)%3])
sweep([(0,1.9,.1),(.1,3,.3),(0,4.1,.5),(.05,5.2,.72)],.17,.03,'fff1c5',6,'e0c98f');eye(.72,1.5,.16,.15)
for s in (-1,1):sweep([(s*.8,.6,-.5),(s*1.9,-.2,-1)],.44,.1,'7f9cb5',4)
finish('Swimmer16');fluke(16,'7f9cb5',True,1.1)
# 17 surgeon fish, 18 puffer
body([(-1.6,.1,.18,0),(-1.05,.26,.6,0),(-.3,.4,1.12,0),(.6,.42,1.1,0),(1.25,.32,.72,0),(1.7,.13,.24,0)],lambda i,j:'1c3f9e' if (i in (1,2) and j in (1,2,7,8)) else '2b7dff',10)
sweep([(0,.9,1),(0,0,1.5),(0,-1.1,1)],.16,.05,gold,4);sweep([(0,.6,-1),(0,-.1,-1.4),(0,-1,-.9)],.14,.05,gold,4);eye(.3,1.1,.26,.17)
for s in (-1,1):sweep([(s*.38,.4,-.1),(s*1,-.3,-.2)],.32,.05,gold,4)
finish('Swimmer17');fluke(17,gold,False,.85)
ball(0,0,0,1.25,1.35,1.2,'ffcf5c',12);ball(0,.1,-.35,1.12,1.2,.95,'fff4d6',12);ball(0,1.3,-.05,.34,.26,.26,'ff9d6b',7);eye(.82,.82,.42,.3)
for k in range(34):
 z=1-2*(k+.5)/34;a=k*2.4;r=(1-z*z)**.5
 if r*sin(a)>.8:continue
 d=Vector((r*cos(a),r*sin(a),z));sweep([d*1.1,d*1.62],.12,.01,'e09a3a',4)
finish('Swimmer18');fluke(18,'ff9d6b',False,.55)
# surface life: body + one wing template (mirrored pair)
def winged(name,bodyf,span,col,tip,chord):
 bodyf();finish(name)
 for s,q in ((-1,'L'),(1,'R')):
  A=[(0,chord*.5,0),(s*span*.5,chord*.55,.1),(s*span,-chord*.15,.02),(s*span*.55,-chord*.5,.05),(0,-chord*.5,0)]
  quads([[(x,y,z-.05) for x,y,z in A],[(x,y,z+.06) for x,y,z in A]],lambda i,j:tip if j in (2,3) else col);finish(name+'Wing'+q)
def gull():
 body([(-1.5,.1,.06,0),(-.8,.3,.24,0),(0,.44,.4,0),(.7,.34,.36,.06),(1,.3,.32,.22),(1.36,.12,.14,.24)],lambda i,j:white if j<6 else 'e6edf2',9);sweep([(0,1.3,.22),(0,1.85,.12)],.13,.02,'ff9b2e',5);eye(.24,1.12,.34,.08);quads([[(-.12,-1.3,0),(.12,-1.3,0),(.5,-2.1,.02),(-.5,-2.1,.02)],[(-.12,-1.3,.08),(.12,-1.3,.08),(.5,-2.1,.1),(-.5,-2.1,.1)]],lambda *_:white)
winged('Gull',gull,2.5,white,'46566b',.9)
def toucan():
 body([(-1.1,.12,.1,-.1),(-.6,.36,.36,0),(.1,.5,.55,.05),(.7,.42,.45,.2),(1.05,.3,.32,.3)],lambda i,j:'fff1c5' if i<2 and j in (6,7,8) else '1b2233',9);sweep([(0,1,.34),(0,1.7,.42),(0,2.4,.12)],.36,.08,'ff8a2b',6,'ffd23f');eye(.32,.95,.52,.13,'2b7dff');sweep([(0,-.9,-.1),(0,-2.1,-.3)],.22,.34,'1b2233',4);ball(0,-1,-.3,.26,.4,.2,red,5)
winged('Toucan',toucan,1.7,'1b2233','2c3a55',.95)
def parrot():
 body([(-1.1,.1,.1,-.1),(-.5,.34,.36,0),(.2,.46,.5,.05),(.7,.36,.4,.2),(1,.2,.24,.26)],lambda i,j:red if j<5 else 'ff5a4a',9);sweep([(0,.95,.3),(0,1.3,.12)],.22,.04,'fff1c5',5);eye(.28,.84,.42,.11);sweep([(0,-.9,0),(0,-2.9,-.5)],.2,.06,'2b7dff',4);sweep([(.12,-.9,0),(.2,-2.5,-.4)],.16,.05,gold,4)
winged('Parrot',parrot,1.7,gold,'2b7dff',1)
def penguin():
 quads([[(q*cos(tau*i/10),q*.9*sin(tau*i/10),z) for i in range(10)] for q,z in [(.6,.1),(.82,.7),(.78,1.5),(.56,2.1),(.6,2.5),(.4,2.95),(.08,3.1)]],lambda i,j:'22304a');ball(0,-.28,1.05,.62,.62,1,white,9);ball(0,-.26,2.48,.42,.4,.36,white,8);sweep([(0,-.6,2.5),(0,-1.05,2.4)],.17,.02,'ff9b2e',5);[ball(s*.22,-.62,2.66,.09,.07,.1,navy,5) for s in (-1,1)];[ball(s*.34,-.3,.08,.3,.5,.12,'ff9b2e',6) for s in (-1,1)]
penguin();finish('Penguin')
for s,q in ((-1,'L'),(1,'R')):sweep([(0,0,0),(s*.34,0,-.6),(s*.4,0,-1.25)],.24,.08,'22304a',4);finish('PenguinWing'+q)
ball(0,0,0,.95,.95,.42,'e8f3fb',10);ball(0,-.75,-.05,.36,.3,.28,aqua,7);tube(0,0,-.5,.4,.3,navy,8);[sweep([(.6*a,.6*b,.1),(1.5*a,1.5*b,.24)],.12,.1,iron,4) or ring(1.6*a,1.6*b,.3,.62,.14,.16,mint,10) for a in (-1,1) for b in (-1,1)];finish('SkyDrone')
for s,q in ((-1,'L'),(1,'R')):box(s*1.6,0,.36,1.1,3.3,.03,glass);finish('SkyDroneWing'+q)
sweep([(0,.6,0),(0,0,.05),(0,-.7,0)],.13,.08,navy,5);[sweep([(0,.6,.05),(s*.24,1.05,.3)],.03,.03,navy,3) for s in (-1,1)];finish('Butterfly')
for s,q in ((-1,'L'),(1,'R')):
 A=[(0,.3,0),(s*.9,.95,0),(s*1.15,.35,0),(s*.6,0,0),(s*.85,-.7,0),(s*.3,-.6,0)];quads([[(x,y,z-.02) for x,y,z in A],[(x,y,z+.03) for x,y,z in A]],lambda i,j:'3fa9ff' if j<4 else 'c85bff');finish('ButterflyWing'+q)
LOD=0
save();sheet(cols=8,step=(9,9),scale=76,cam=(24,40,30),look=(0,0,0))
