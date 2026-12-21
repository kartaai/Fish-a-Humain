from pathlib import Path
exec((Path(__file__).parent/'lib.py').read_text(encoding='utf-8-sig'))
def fronds(x,y,h,col,n=6):
 for i in range(n):
  a=tau*i/n
  k=u(.7,1.3)*h
  def tip(q,w,z):
   return [(x+q*cos(a)+w*sin(a+t),y+q*sin(a)+w*cos(a+t),z) for t in (0,1.57,3.14,4.71)]
  solid((0,0,0),[tip(0,.15,0),tip(.18*k,.077*k,.4*k),tip(.29*k,.04*k,.8*k),tip(.45*k,0,k)],col if i%2 else mint)
for i,(c,h) in enumerate([(jade,26),(lime,5),('0792a2',2),(red,9),(aqua,6),(purple,14),(pink,3),('a0e454',8),('5057cc',11)]):
 if i==5:
  p=(0,0,0)
  for j in range(16):
   v=(2*cos(j*.76),2*sin(j*.76),j+.8)
   rod(p,v,.31,c);p=v
   if j%2:ball(*v,.65,.65,.65,mint,5)
 elif i==0:
  for j in range(4):
   x,y=u(-5,5),u(-3,3);z=u(22,39)
   rod((x,y,0),(x+1,y,z),.32,jade,.07)
   for k in range(1,9):
    a=x+k/9;d=k*z/10
    rod((a,y,d),(a+(-1)**k*2,y+sin(k)*1.5,d+4),.79,jade if k%3 else lime,.045,4)
 elif i==6:
  tube(0,0,1,1.1,2,coral,8,2)
  for k in range(11):
   a=tau*k/11;p=(2*cos(a),2*sin(a),u(3,5))
   rod((cos(a),sin(a),1),p,.28,pink);ball(*p,.34,.34,.38,cream,5)
 else:
  for j in range(4):fronds(u(-5,5),u(-5,5),h,c,5)
 finish('TidePlant'+str(i))
def branch(x,y,z,c,fan):
 for j in range(-2,3):
  p=(x,y,z)
  for k in range(3):
   q=(p[0]+j*.61+u(-.35,.35),y+(0 if fan else sin(j)*k),p[2]+u(1.1,2))
   rod(p,q,.48-k*.09,c,.38-k*.08)
   if k:rod(q,(q[0]+(-1)**j*1.14,q[1],q[2]+.7),.26,c,.14)
   p=q
  ball(*p,.31,.31,.33,foam,4)
for i,c in enumerate([pink,coral,'267aff',purple,mint]):
 ball(0,0,1,8,6,3,rock)
 ball(-4,1,2,5,4,4,slate)
 branch(-3,0,4,c,i%2)
 for j in range(4):
  x,y=u(1,5),u(-3,2);h=u(2,5)
  tube(x,y,2+h*.5,1,h,c,7,.89);ring(x,y,2+h,.96,.29,.29,gold,7);tube(x,y,2+h,.64,.04,deep,7)
 for j in range(3):tube(-2,-3,2+.62*j,2.4-j*.25,.44,[coral,purple,pink][j],8,2.54-j*.25)
 finish('Atoll'+str(i))
for i,name in enumerate(['Boulders','Escarpment','StoneGate','Grotto','Seamount','Ravine','Prisms','Mesa']):
 for j in range([5,6,2,5,7,8,8,4][i]):
  x,y=u(-8,8),u(-5,5);w=u(3,7);h=u(3,8)
  if i==1:x,y,h=j*7,0,u(17,34)
  if i==2:x,y,h=(j*2-1)*15,0,21
  if i==3:x,y,h=15*cos(j*pi/4),15*sin(j*pi/4),16
  if i==4:h=52-3*abs(x)
  if i==5:x,y,h=(-1)**j*14,j//2*9,u(12,21)
  if i==6:
   z=h*2;v=(x*1.38,y*1.38,z)
   rod((x,y,0),v,1.7,glass if j%2 else aqua,1.3)
   rod(v,(v[0]+.4,v[1],z+3),1.31,foam,0);continue
  if i==7:w,h=10,12
  tube(x,y,h*.44,w*1.31,h,rock,7,w*.79);tube(x,y,h*.94,w*.91,h*.14,slate,7,w*.72)
 if i in (2,3):
  ball(0,3,19 if i==2 else 16,22,9 if i==2 else 19,5,slate)
  for k in range(-3,4):tube(k*3,0,14,.05,u(3,7),aqua,5,1.4)
 finish(name)
for i in range(5):rod((0,0,.4),(cos(i*tau/5)*3.2,sin(i*tau/5)*3.2,.36),.88,coral,.17)
ball(0,0,.5,1.13,1.13,.53,gold);finish('SeaStar')
for i in range(-3,4):rod((0,0,.32),(3*sin(i*.36),3*cos(i*.36),.4),.18,cream if i%2 else pink,.6)
finish('Conch')
for i in [-1,1]:
 for j in range(5):
  box(i*(4+j*.48),0,1+j*1.18,.66,25-j*1.5,1.06,wood if j%2 else oak,.15)
 box(0,i*11,2,9,1,5,wood)
box(0,0,2,9,21,.8,oak);rod((0,0,2),(4,1,21),.55,wood);rod((-5,0,15),(10,0,15),.42,wood)
for j in range(5):box(-3+j*2,.4,12,1.94,.27,u(4,8),cream if j%2 else red)
for i in range(4):ring(-6,-7+i*4,5,1,.3,1,gold,9,(0,1.57,0))
finish('Wreck')
ring(0,0,7,1.6,.5,.61,iron,10,(1.57,0,0));box(0,0,3,.8,.8,7,navy)
for i in [-1,1]:rod((0,0,0),(i*4,0,2.2),.48,iron);tube(i*4,0,2.49,.89,2,iron,4,0)
box(0,0,5,5,.65,.62,iron);finish('Mooring')
box(0,0,2,6,4,4,wood,.33);tube(0,0,4,2,6,oak,10,rot=(0,1.57,0))
for i in (-2,2):box(i,0,2.1,.51,4.21,4.3,gold);ring(i,0,4,2.09,.2,.52,gold,10,(0,1.57,0))
box(0,-2.14,3,1.2,.42,1.4,gold);box(0,-2.38,3,.4,.11,.61,navy);finish('Coffer')
for j in range(5):
 x=j*6-12;h=[12,12,5,3,9][j]
 tube(x,0,h*.5,1.62,h,stone,8);box(x,0,h,4,4,1,cream,.32);box(x,0,.72,4.4,4.4,1.5,slate)
box(-9,0,13,13,4,2,stone,.27);finish('Vestige')
for j in range(4):box(0,0,1+j*2,15-j*2,14-j*2,2,rock,.38)
box(0,0,13,8,7,11,slate,.85);box(0,-4,13,1.85,2.33,4,stone)
for i in [-1,1]:
 box(2*i,-3.6,15,2.2,.42,.71,mint);box(i*2,-4,16,4.4,1.2,1.15,rock,.1,(0,-i*.18,0))
tube(0,0,19,7,2,rock,8,6);finish('Sentinel')
for k in range(10):
 x=k*2;w=5-k*.32
 ball(x,0,1,1.32,1,1,cream,5)
 for j in (-1,1):
  rod((x,0,1),(x,j*w,2),.35,stone);rod((x,j*w,2),(x,j*w*.64,w+2),.35,cream,.09)
ball(-4,0,2,5,4,3.4,stone)
for j in (-1,1):ball(-5,j*3.35,2.66,1.22,.93,1.2,deep)
finish('Fossil')
save()
