from pathlib import Path
exec((Path(__file__).parent/'lib.py').read_text(encoding='utf-8-sig'))
exec((Path(__file__).parent/'shore.py').read_text(encoding='utf-8-sig'))
town('Ice','2663a9',aqua,white)
cabin('SnowInn',red,navy,white);cabin('SnowLab','177ea8',teal,white)
for i in [-1,1]:
 box(i*6.8,0,4,.52,13,8,teal);box(i*3.6,0,9,8.35,13,.4,glass,.06,(0,i*.47,0))
for i in range(-3,4):
 x=i*2
 box(x,-6,4,.25,.32,8,white);box(x,-6,4.5,1.68,.22,5.7,glass)
 ball(x,-6.86,2,.95,.8,1.31,lime);tube(x,-6.88,1,.75,1,wood)
box(0,0,5,14,12,7,glass);box(0,-6.5,3,3,.6,6,navy);box(0,-6.9,3,2,.22,5,teal);finish('SnowGarden')
for i in range(4):
 x=i*10-15;h=u(24,56)
 tube(x,0,h*.32,18,h*.7,'568eca',7,8)
 tube(x,0,h*.82,9.74,h*.42,white,7,1.6)
 for j in (-1,1):tube(x+j*6,-7,h*.47,4,h*.3,glass,5,1)
finish('SnowRange')
for j in range(4):
 x=u(-8,8);y=u(-6,6);h=u(4,12)
 tube(x,y,-7,4,22,glass,6,9);tube(x,y,h/2,10,h,white,7,6)
finish('Berg')
for i in range(4):
 x=i*4
 tube(x,0,0,.73,8,wood)
 box(x,0,2,4.1,5,.6,oak);box(x,2,2.6,.72,.75,3,navy)
box(6,2,4,13,.47,.4,red);finish('Pier')
for i in [-1,1]:
 for j in range(4):tube(i*(14+j%2),j*7,8,6,24,glass,6,4)
for j in range(6):box(0,j*4,19,35,5,4,foam,.75,(0,sin(j)*.12,0));tube(sin(j)*7,j*4,16,.2,6,aqua,5,1.7)
finish('IceCave')
tube(0,0,3,.75,6,wood,7)
for i in range(3):
 tube(0,0,6+i*3,5-i,8,jade,7,.35);tube(0,0,7+i*3,4.52-i,6.6,white,7,.3)
finish('Fir')
save()

