from pathlib import Path
exec((Path(__file__).parent/'lib.py').read_text(encoding='utf-8-sig'))
exec((Path(__file__).parent/'shore.py').read_text(encoding='utf-8-sig'))
town('Jungle',wood,gold,leaf)
cabin('Lodge',oak,lime,wood)
for s in [-1,1]:
 for j in [-1,1]:tube(6*s,j*5,3,.68,7,wood,7)
 for j in range(7):
  box(j*2.35-7,s*7,6,2.1,14,.62,oak)
  rod((s*6,7,16),(s*(6+.7*cos(j)),7-j*2,11+sin(j)*3),.67,jade,.13)
finish('Stilts')
for j in range(16):
 z=1.5*cos(j*tau/15);x=j*1.6-12
 box(x,0,z,1.42,5,.45,oak)
 for s in [-1,1]:
  if j%3==0:box(x,s*2.41,z+1,.32,.32,3.8,wood)
  if j:rod((x-1.6,s*2.41,2.5+1.5*cos((j-1)*tau/15)),(x,s*2.41,z+2.5),.165,wood)
finish('VineBridge')
for j in range(4):
 x,y=u(-7,7),u(-6,6);h=u(17,32)
 rod((x,y,0),(x+1,y,h),1.48,wood,.63)
 for s in range(4):
  a=s*1.57
  ball(x+4*cos(a),y+4*sin(a),h,6.6,6.6,5.6,[jade,lime,leaf,'1e8248'][s])
  rod((x+3*cos(a),y+3*sin(a),h),(x+5*cos(a),y+5*sin(a),h-11),.26,jade)
finish('Canopy')
for j in range(5):
 size=33-4*j
 box(0,0,2+j*4,size,size,4,stone,1.2)
 box(0,0,4+j*4,size+1,size+1,.64,jade,.8)
for i in [-1,1]:
 for j in [-1,1]:box(i*5,j*4,24,2.6,2.6,9,stone,.42)
 ball(10*i,0,9,6,6,4,leaf)
box(0,0,29,17,14,2,wood,.34);box(0,0,31,14,12,2,gold)
for j in range(20):box(0,-19+j*.71,j+.51,6,1.4,1.2,cream)
finish('SunTemple')
for i in range(-2,3):tube(i*7,0,15,7,34,rock,7,5);ball(i*7,0,32,7,5,3,leaf)
finish('Karst')
for j in range(7):box(j*1.7-5,0,14,1.8,1+sin(j)**2,35,foam if j%3 else glass,.15)
for j in range(6):ball(j*2-5,0,.32,3,3,1.83,white)
finish('Falls')
for j in range(7):
 a=j*tau/7
 p=(11*cos(a),11*sin(a),12)
 rod((0,0,27),p,3.24,wood,1.83);rod(p,(19*cos(a),19*sin(a),0),1.9,wood,.49)
tube(0,0,28,5,11,wood,8,7);finish('Roots')
for j in range(10):
 x,y=u(-6,6),u(-2,2)
 ball(x,y,.4,u(1,3),2,u(1,2.4),[lime,jade,leaf][j%3],6)
 if j%2==0:
  for i in range(5):ball(x+.6*cos(i*1.257),y+.6*sin(i*1.257),2.1,.55,.49,.33,pink if j%4 else coral,5)
  ball(x,y,2.32,.42,.42,.34,gold,5)
finish('Hibiscus')
for j in range(4):ball(j*5,0,-1.89,6,6+sin(j)*2,2.36,'f1cd83',8)
finish('Beachlet')
save()
