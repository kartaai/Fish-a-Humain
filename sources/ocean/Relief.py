from pathlib import Path
exec((Path(__file__).parent/'lib2.py').read_text(encoding='utf-8-sig'))
def drape(x,y,z,n=3,r=2.5):
 for k in range(n):
  a,b=disc(r);h=u(2,5);blade(x+a,y+b,z-.4,h,.42,rng.choice(['2cc48a','7ed957','d8405e','35c9a3']))
def ledge(x,y,z,w,d,h,cols=ROCK):
 rockmass(x,y,z,w,d,h,cols,9,4,.16,rng.choice(MOSS),.2)
# layered cliff walls
for i,L in enumerate((34,24)):
 for k in range(-2,3):
  h=L*u(.75,1.35);rockmass(k*11,u(-2,2),-2,8.6,7.5,h,ROCK,9,7,.14,rng.choice(MOSS),.3)
  for q in range(3):
   z=h*(.2+.24*q);ledge(k*11+u(-3,3),-6.2+q*.9,z,u(3.5,5.5),u(2.6,3.6),u(1.6,2.8));drape(k*11,-6.6+q,z+2,3)
   if q==1:fan(k*11+u(-2,2),-7.2,z+2,2.6,[pink,purple,'ff9124'][k%3],'ffd0dc',u(-.5,.5))
 finish('CliffWall'+str(i))
# natural arch: stacked boulders along a half ring
for i,R in enumerate((23,15)):
 for k in range(13):
  a=pi*k/12;w=R*(.36-.12*sin(a))
  rockmass(R*cos(a),u(-1.5,1.5),R*1.05*sin(a)-w*.75,w*1.15,w*.95,w*1.5,ROCK,8,4,.2,rng.choice(MOSS) if .2<a<2.9 else None,.3)
 for k in range(7):
  a=.6+k*.32;p=(R*.78*cos(a),u(-3,0),R*.8*sin(a));L=u(4,9)
  sweep([p,(p[0]+.5,p[1],p[2]-L*.5),(p[0]-.4,p[1],p[2]-L)],.3,.1,[jade,'7ed957'][k%2],4);ball(p[0]-.4,p[1],p[2]-L,.45,.45,.5,mint,5)
 fan(R*.95,-R*.3,4,4.5,'ff4f8f','ffb3cf',.4);drape(-R,-R*.3,3,6,4)
 finish('Arch'+str(i))
# open cavern you can swim through, glowing inside
for k in range(6):
 y=k*10-25
 for q in range(9):
  a=pi*q/8;rockmass(17*cos(a),y+u(-1.5,1.5),14.5*sin(a)-3,6.6,7.4,8.4,ROCK,8,4,.17,rng.choice(MOSS) if 1<q<7 else None,.25)
 for q in range(3):
  a=u(.35,2.8);b=(13*cos(a),y+u(-3,3),11*sin(a)-1);t=(cos(a)*-.5,sin(a)*-.35)
  crystal(b[0],b[1],b[2]-1.5,u(3,5.4),u(.6,1.1),[aqua,'9b71ff',mint][q],'e6fbff',t)
 for s in (-1,1):tube(s*u(8,11),y+u(-3,3),.8,.3,1.8,'d9e8ff',6);ball(s*9.5,y,2,1.1,1.1,.8,[mint,aqua,purple][k%3],7)
finish('CavernPass')
for k in range(5):
 for s in (-1,1):
  h=u(22,44);rockmass(s*u(16,20),k*14-28,-2,9,9.6,h,ROCK,9,7,.15,rng.choice(MOSS),.35)
  for q in range(2):
   z=h*u(.25,.7);ledge(s*11.5,k*14-28,z,4,3.6,2.2);drape(s*10.5,k*14-28,z+1.5,3)
finish('CanyonPass')
for i in range(2):
 z=-2
 for k in range(6-i):
  r=(13,9)[i]*(1-.1*k)+u(-1,1);h=u(9,13);rockmass(u(-1.5,1.5),u(-1.5,1.5),z,r,r*.92,h,ROCK,10,5,.16,rng.choice(MOSS),.12)
  for q in range(3):
   a=u(0,tau);drape((r-1)*cos(a),(r-1)*sin(a),z+h*.94,2,1)
  z+=h*.86
 staghorn(0,0,z+.4,3,[pink,mint][i],foam,4);finish('Pinnacle'+str(i))
for i,(a,b) in enumerate([(aqua,'d9fbff'),('9b71ff','e3d5ff'),(mint,'e0fff5')]):
 rockmass(0,0,-1.5,7,6,3,ROCK,9,4)
 for k in range(11):
  t=k*2.4;q=.55*(k**.5)*2;crystal(q*cos(t),q*sin(t),.6,u(5,8)*(1.7 if k==0 else 1-.045*k),u(.8,1.5),a,b,(.36*cos(t)*(k>0),.36*sin(t)*(k>0)))
 finish('Geode'+str(i))
rockmass(0,0,-1.5,24,17,9,ROCK,13,5,.13,'4f8a55',.18)
for k in range(5):
 x,y=disc(14);table(x,y*.7,7,u(2.5,4.4),u(1.6,3.4),[coral,pink,gold,purple,mint][k],cream)
for k in range(26):
 x,y=disc(17);blade(x,y*.7,7,u(1.6,4),.5,rng.choice(['2cc48a','7ed957','35c9a3']))
staghorn(3,2,7.2,3,'267aff',foam,4);finish('Plateau')
for k in range(9):
 x,y=disc(12);r=u(1.6,5);rockmass(x,y,-.8,r,r*u(.7,1),r*u(.7,1.3),ROCK,8,5,.2,rng.choice(MOSS))
finish('BoulderField')
save();sheet(cols=5,step=(76,82),scale=370)
