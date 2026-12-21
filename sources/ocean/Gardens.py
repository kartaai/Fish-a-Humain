from pathlib import Path
exec((Path(__file__).parent/'lib2.py').read_text(encoding='utf-8-sig'))
# one mesh = one whole patch of planting, so a dense sea floor stays cheap in draw calls
G=['16ab78','2cc48a','0f8f6b','7ed957','aadc40']
for i,(cs,h,n) in enumerate([(G,3.8,120),(['1d9c86','35c9a3','8be36b'],6.6,96),(['d8405e','ff6d7c','a82a55'],4.1,105),(['35daeb','5bffdc','8e7bff'],4.9,84)]):
 for k in range(n):
  x,y=disc(15);blade(x,y,-.4,h*u(.55,1.3),u(.38,.78),rng.choice(cs),.36)
 for k in range(5):
  x,y=disc(13);rockmass(x,y,-.5,u(.7,1.8),u(.7,1.5),u(.7,1.5),ROCK,6,3)
 for k in range(4 if i<3 else 9):
  x,y=disc(14);h2=u(1.5,3.4)
  sweep(bend(x,y,0,h2,.5,.2,3),.13,.1,cs[0],4);ball(x+.5,y+.2,h2+.2,.55,.55,.5,[gold,pink,coral,foam][i],6)
 finish('Meadow'+str(i))
for i in range(2):
 for k in range(8):
  x,y=disc(12);h=u(34,62) if i==0 else u(20,40);a=u(0,6)
  pts=bend(x,y,-1,h,u(-5,5),u(-4,4),9,1.6,a);c=[jade,'2f9e58'][k%2]
  sweep(pts,.42,.2,c,5)
  for j in range(1,10):
   p=pts[j]
   for s in (-1,1):
    b=a+j*1.1+(0 if s>0 else pi);L=u(3,4.8)*(1.15-j*.05)
    q=(p[0]+L*.55*cos(b),p[1]+L*.55*sin(b),p[2]+L*.3);e=(p[0]+L*cos(b),p[1]+L*sin(b),p[2]-L*.1)
    sweep([p,q,e],.85,.07,lime if (j+k)%3==0 else c,3)
   if j%3==1:ball(p[0]+.5,p[1],p[2],.5,.5,.62,'d8c93f',5)
 for k in range(24):
  x,y=disc(13);blade(x,y,-.3,u(2,5),.32,rng.choice(G))
 finish('KelpGrove'+str(i))
pal=[(pink,'ffd0dc',coral,'ffc857'),('ff9124','ffe08a',purple,'d9b8ff'),('267aff','9fd4ff',pink,'ffd0dc'),(purple,'e3c4ff',mint,'c9fff0')]
for i,(a,b,c,d) in enumerate(pal):
 rockmass(0,0,-1,11,8,4.4,ROCK,10,5,.2,slate);rockmass(-7,5,-1,6,5,6.8,ROCK,8,5);rockmass(8,-3,-1,5,4,3,ROCK,8,4)
 for k in range(3):staghorn(u(-3,3),u(-3,3),3,2.6,a,b,4 if k==0 else 3,(u(-.3,.3),u(-.3,.3),1),.62)
 fan(-7,5,5.5,5.6,c,d,u(-.5,.5));fan(4,3,2.6,4.2,a,b,u(-.6,.6))
 table(7.6,-3,1.6,4,3,d,c);table(-2,-6.4,1.4,3,2,b,a)
 brain(3.6,-5.6,1.3,2.2,c,d);brain(-10,-1,.2,1.8,a,b)
 sponge(8.6,4,-.3,1.4,c,5);sponge(-5,-4.6,2,1,d,4)
 for k in range(4):
  t=k*1.7+i;anemone(9.6*cos(t),7.8*sin(t),-.2,u(.8,1.3),c,b,11,foam if i==3 else None)
 for k in range(12):
  x,y=disc(14);blade(x,y,-.3,u(1.5,3.6),.3,rng.choice(G))
 finish('CoralGarden'+str(i))
for k in range(6):
 x,y=disc(9);anemone(x,y,0,u(1.4,2.6),[pink,purple,coral][k%3],['ffd0dc','c9fff0','ffe08a'][k%3],19,[foam,white,gold][k%3])
rockmass(0,0,-1.2,7,6,2.6,ROCK,9,4);finish('AnemoneBed')
for k in range(5):
 x,y=disc(8);sponge(x,y,-.3,u(1.4,2.9),[gold,'ff7a5c',purple,'4fc3ff',pink][k],6)
finish('SpongeTowers')
rockmass(0,0,-1,4,3,3,ROCK,8,4);fan(0,0,1.6,13,'ff4f8f','ffb3cf',.1);fan(1.8,2,1,9,'c85bff','ecc8ff',-.35);finish('SeaFanGrand')
for k in range(7):
 x,y=disc(9);h=u(6,15);c=[aqua,'7b8cff',mint][k%3]
 pts=[(x+(.2+h*.09*(1-t/9))*cos(t*1.05),y+(.2+h*.09*(1-t/9))*sin(t*1.05),h*t/9) for t in range(10)]
 sweep(pts,.62,.25,c,5,'2a5fb0');ball(*pts[-1],.7,.7,.8,foam,6)
finish('SpiralGarden')
for k in range(9):
 x,y=disc(10);h=u(6,17);a=u(0,6);dx,dy=3*cos(a),3*sin(a)
 sweep(bend(x,y,-.3,h,dx,dy,5),.34,.14,'1c4f7c',5)
 e=(x+dx,y+dy,h-.3)
 quads([[(e[0]+q*cos(tau*j/7),e[1]+q*sin(tau*j/7),e[2]+z) for j in range(7)] for z,q in [(.6,.25),(.1,1.1),(-1.2,1.55),(-1.7,1.9)]][::-1],lambda i,j:[foam,'9b71ff',aqua][k%3])
 ball(e[0],e[1],e[2]-1.4,.55,.55,.7,'f6fff2',6)
finish('BloomGrove')
for k in range(13):
 x,y=disc(11);h=u(.9,2.6)
 tube(x,y,h/2,.34,h,'d9e8ff',6);r=h*.62
 quads([[(x+q*cos(tau*j/9),y+q*sin(tau*j/9),h+z) for j in range(9)] for z,q in [(-.1,r),(.35*r,r*.95),(.8*r,r*.5),(.92*r,.1)]],lambda i,j:[aqua,mint,purple][k%3] if (i+j)%3 else foam)
finish('GlowCaps')
for k in range(16):
 x,y=disc(12);c=[cream,pink,'ffe08a',foam][k%4];t=k%4
 if t==0:
  for i in range(5):sweep([(x,y,.35),(x+1.5*cos(i*tau/5),y+1.5*sin(i*tau/5),.22)],.5,.1,[coral,purple,gold][k%3],5)
 elif t==1:
  for i in range(-3,4):sweep([(x,y,.2),(x+1.4*sin(i*.36),y+1.4*cos(i*.36),.7)],.09,.32,c if i%2 else white,4)
 elif t==2:
  pts=[(x+(1.1-.1*i)*cos(i*.9),y+(1.1-.1*i)*sin(i*.9),.35+i*.2) for i in range(9)];sweep(pts,.6,.08,'ffc7a1',6,cream)
 else:ball(x,y,.4,.6,.6,.5,'35305e',7);[sweep([(x,y,.4),(x+1.3*cos(i),y+1.3*sin(i),.5+.9*abs(sin(i*2)))],.07,.02,'6b5cb8',3) for i in range(12)]
finish('ShellGarden')
save();sheet(cols=5,step=(46,52),scale=235)
