"""Blender 5.2. Units in studs. Local -Y is the street. Shared static meshes, separate joint pivots."""
import bpy, math, struct, base64, json, os, sys
from pathlib import Path
from math import sin,cos,pi,tau
from mathutils import Vector, Euler
bpy.ops.wm.read_factory_settings(use_empty=True)
root=Path(__file__).resolve().parents[2]
out=Path(__file__).parent
scene=bpy.context.scene
mats={}
assets={}
def mat(c):
    if c not in mats:
        m=bpy.data.materials.new(c)
        m.diffuse_color=tuple((int(c[i:i+2],16)/255)**2.2 for i in [0,2,4])+(1,)
        mats[c]=m
    return mats[c]
cream='fff1c5'; white='ecfffa'; wood='8f4931'; oak='cf8040'; roof='ec5325'; gold='ffbb35'; teal='13bba6'; sea='236898'; navy='183750'; glass='68dcff'; iron='53758b'; mint='5bffdc'; dark='213551'; red='c03831'; leaf='51b643'; lime='aadc40'; stone='c7bca4'; clay='b75739'
def begin():
    global vv,ff,cc,ids
    vv=[];ff=[];cc=[];ids={}
def solid(pos,rings,c,rot=(0,0,0),bottom=True,top=True):
    rot=Euler(rot).to_matrix()
    rows=[]
    for ring in rings:
        row=[]
        for p in ring:
            v=tuple(round(x,3) for x in (Vector(pos)+rot@Vector(p)))
            if v not in ids: ids[v]=len(vv);vv.append(v)
            row.append(ids[v])
        rows.append(row)
    def face(f):
        f=list(dict.fromkeys(f))
        if len(f)>2: ff.append(f);cc.append(c)
    if bottom: face(rows[0][::-1])
    for a,b in zip(rows,rows[1:]):
        for i in range(len(a)):face([a[i-1],a[i],b[i],b[i-1]])
    if top: face(rows[-1])
def box(x,y,z,w,d,h,c,be=0,r=(0,0,0),ground=False):
    a=w/2;b=d/2;t=min(be,a*.8,b*.8)
    pts=[(-a,-b),(a,-b),(a,b),(-a,b)] if not t else [(-a+t,-b),(a-t,-b),(a,-b+t),(a,b-t),(a-t,b),(-a+t,b),(-a,b-t),(-a,-b+t)]
    solid((x,y,z),[[(i,j,k) for i,j in pts] for k in [-h/2,h/2]],c,r,not ground)
def tube(x,y,z,r,h,c,n=10,rt=None,rot=(0,0,0),ground=False):
    solid((x,y,z),[[(q*cos(tau*i/n),q*sin(tau*i/n),k) for i in range(n)] for q,k in [(r,-h/2),(rt if rt!=None else r,h/2)]],c,rot,not ground)
def ball(x,y,z,w,d,h,c,n=7):
    solid((x,y,z),[[(w*q*cos(tau*i/n),d*q*sin(tau*i/n),h*k) for i in range(n)] for k,q in [(-.9,.35),(-.25,1),(.48,.86),(.94,.38)]],c)
def ring(x,y,z,R,w,h,c,n=32,rot=(0,0,0)):
    # closed annular band with an open centre
    rings=[[(q*cos(tau*i/n),q*sin(tau*i/n),k) for i in range(n)] for q,k in [(R,-h/2),(R,h/2),(R-w,h/2),(R-w,-h/2),(R,-h/2)]]
    solid((x,y,z),rings,c,rot,False,False)
def finish(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vv,[],ff);mesh.validate();mesh.update()
    pal=list(dict.fromkeys(cc))
    for c in pal:mesh.materials.append(mat(c))
    for f,c in zip(mesh.polygons,cc):f.material_index=pal.index(c)
    obj=bpy.data.objects.new(name,mesh); scene.collection.objects.link(obj)
    obj.location=(len(assets)%10*28,len(assets)//10*32,0)
    assets[name]=obj
    begin()
begin()
def window(x,y,z,w,h,side=False):
    def b(off,a,u,v,c):
        if side:box(x+off,y+a,z,.12,u,v,c)
        else:box(x+a,y-off,z,u,.12,v,c)
    b(0,0,w+.26,h+.25,navy);b(.07,0,w,h,glass if age<3 else mint)
    if age==1:b(.15,0,.11,h,cream)
    if side:box(x+.1,y,z-h/2,.32,w+.4,.16,cream)
    else:box(x,y-.1,z-h/2,w+.4,.32,.16,cream)
def gable(x,y,z,w,d,col):
    for s in (-1,1):
        box(x+s*w/4,y,z+w*.135,w*.59,d,.36,col,.06,(0,s*.49,0))
        box(x+s*w/4,y-d*.5,z+w*.135,w*.6,.22,.46,wood,.04,(0,s*.49,0))
        for i in range(1,4):box(x+s*w*i/8,y,z+w*(.3-i*.067),.13,d,.12,roof if col!=roof else 'ff8740')
    box(x,y,z+w*.275,.43,d+.15,.4,gold,.07)
def home(v):
    wall=[cream,'ffcc86','ffdca6'][v] if age==1 else ([clay,'dc8151','c55b42'][v] if age==2 else [white,'b5cfea','7ce3e0'][v])
    trim=[wood,navy,sea][age-1]
    stories=[1,2+v%2,3+v][age-1]
    box(0,0,.23,8,7.2,.46,stone if age<3 else iron,.28,ground=True)
    for k in range(stories):
        z=.45+3.45*k
        box(0,0,z+1.67,6.8,5.6,3.35,wall,.14 if age<3 else .65,ground=True)
        for x in (-2.15,2.15):
            window(x,-2.84,z+1.75,1.14,1.55)
            for s in [-1,1]:
                box(x/2*3.04,s*2.57,z+1.62,.31,.36,3.38,trim if age<3 else navy)
        for y in [-1.22,1.22]:
            window(3.43,y,z+1.76,1.35,1.68,True)
            box(-3.43,y,z+1.76,.12,1.46,1.63,sea)
        if k:
            window(0,-2.83,z+1.68,1.5,2)
            box(0,-3.22,z+.28,3.7,1.2,.28,trim,.16)
            box(0,-3.72,z+.87,3.6,.19,.77,glass if age==3 else cream)
            if age==3:box(0,-3.56,z+1.38,3.4,.4,.36,leaf,.08)
        box(0,0,z+3.36,7.29,6,.29,trim if age==1 else white,.24,ground=True)
        if age==3:box(0,0,z+3.55,7.15,5.94,.13,mint,.32)
    top=z+3.6
    box(0,-2.84,1.64,1.7,.22,2.55,navy)
    box(0,-3.44,.42,2.35,1.28,.25,cream)
    if age==1:
        solid((0,0,top),[[(-3.55,-.14,y),(3.55,-.14,y),(0,1.96,y)] for y in (-2.85,2.85)],wall,(pi/2,0,0))
        gable(0,0,top,8.2,6.54,[roof,'ca4129','ff7033'][v])
        tube(0,-2.78,top+1,.65,.27,wood,12,rot=(pi/2,0,0))
        tube(0,-2.95,top+1,.44,.16,glass,12,rot=(pi/2,0,0))
        box(2,1.4,top+1.42,.9,.95,3.1,clay)
        box(2,1.4,top+3,1.18,1.16,.45,cream)
    elif age==2:
        box(0,0,top,7.52,6.32,.39,iron,.15)
        tube(1.6,.7,top+1.12,1.14,2,teal,10)
        for i in [0,1.86]:tube(1.6,.7,top+.21+i,1.2,.22,navy)
        box(-1.6,1,top+.66,2.1,2,1.26,cream)
    else:
        box(0,0,top+.62,5.32,4.81,1.2,navy,.53)
        box(0,0,top+1.35,5.9,5.12,.34,white,.66)
        for i in (-1,1):box(i*1.35,-.3,top+1.8,2.41,3.41,.2,sea,.06,(.17,0,0))
        tube(2,1.8,top+2.7,.17,4,mint,6)
    finish('Home%d%d'%(age,v))
for age in (1,2,3):
    for v in range(3):home(v)
    # Municipal structure with paired wings. Civic functions attach at the facade.
    box(0,0,.32,10.4,8,.64,stone,.3,ground=True)
    for s in (-1,1):
        box(s*3,0,2.7,3.7,6,4.6,[cream,clay,white][age-1],.21)
        window(s*3,-3,2.85,2.5,2.6)
        box(s*3,0,5.1,4.3,6.43,.44,[roof,iron,teal][age-1],.2)
        if age==1:gable(s*3,0,5.26,4.35,6.7,roof)
        if age>1:
            for i in range(age-1):box(s*3,0,5.91+i*1.6,3.72,5.7,1.43,sea if i==0 else navy,.29)
            box(s*3,0,5.32+(age-1)*1.6,4.11,6,.29,cream,.14)
    box(0,0,3.3,3.6,6.4,6.6,navy,.4)
    box(0,-3.2,1.78,1.9,.21,2.8,teal)
    box(0,0,6.66,4.21,6.9,.48,gold if age<3 else mint,.32)
    finish('Hall'+str(age))
    box(0,0,.21,2.3,1.28,.42,navy,.18)
    tube(0,0,1.6,.17,2.7,iron)
    if age==1:box(0,0,3.08,.97,.92,1.13,gold,.14);tube(0,0,3.88,.89,.54,wood,4,.1)
    else:box(0,0,3.72,2.7,.59,.56,mint if age==3 else cream,.14)
    finish('Lamp'+str(age))
    # concentric sidewalks and short radial cross streets
    road=[stone,'53606b','284968'][age-1]
    edge=[cream,'afbcc3',mint][age-1]
    tube(0,0,.54,10,.26,road,36,ground=True)
    for R in [9,23,39,56]:
        ring(0,0,.55,R+2,4,.19,road,56)
        for D in (R-1.96,R+2.22):ring(0,0,.575,D,.34,.23,edge,56)
        if age>1:
            for i in range(28):
                a=tau*i/28
                box(R*cos(a),R*sin(a),.665,.19,1.24,.04,cream if age==2 else mint,r=(0,0,a))
    for i in range(4):
        a=i*pi/2
        L=75 if i==0 else 49
        box((7+L/2)*cos(a),(7+L/2)*sin(a),.61,L,3.88,.19,road,r=(0,0,a),ground=True)
    finish('Road'+str(age))
    tube(0,0,.39,4.3,.76,stone if age==1 else white,16,ground=True)
    tube(0,0,.8,3.87,.18,glass,16)
    tube(0,0,1.94,.8,2.3,cream,8,.49)
    if age<3:
        tube(0,0,2.93,1.2,.64,cream,12,2.31)
        tube(0,0,3.3,2.13,.14,teal,12)
        for i in range(6):tube(2.07*cos(i*tau/6),2.07*sin(i*tau/6),2,.09,2.63,glass,5)
    else:
        for i in range(3):ring(0,0,2.53+i*1.14,2.1-i*.35,.27,.25,mint,12)
    ball(0,0,4.09 if age<3 else 5.94,1.02,1.02,1.02,gold)
    finish('Fountain'+str(age))

for job in ['Farmer','Cook','Architect','Worker','Optician','Scientist']:
    if job=='Farmer':
        for s in (-1,1):
            box(s*2.52,-3.65,.53,2.4,1.52,.62,wood,.09)
            for i in range(3):
                ball(s*2.5+.68*(i-1),-3.63,1.12,.44,.47,.58,lime,5)
                ball(s*2.5+.68*(i-1),-3.99,1.16,.19,.16,.19,roof,5)
        for i in range(3):box(i-1,-3.22,3.54,.94,1.23,.22,leaf if i!=1 else lime,r=(.26,0,0))
    if job=='Cook':
        for i in range(9):
            c=red if i%2==0 else cream
            box((i-4)*.77,-3.68,3.3,.77,1.85,.21,c,r=(.26,0,0))
            box((i-4)*.77,-4.55,2.89,.77,.13,.43,c,.045)
        for x in (-2.32,2.32):
            tube(x,-4,.79,.15,1.38,wood)
            tube(x,-4,1.43,.88,.15,cream,10)
            tube(x,-4,1.57,.44,.14,red,8)
    if job=='Architect':
        box(-2.39,-3.28,1.76,2.07,.2,2.13,sea)
        for x in (-2.94,-2.36,-1.8):
            box(x,-3.42,1.76,.06,.12,1.78,white)
            box(-2.4,-3.42,1.76+x+2.36,1.79,.12,.06,white)
        box(2.4,-3.56,1.14,2.27,1.26,.19,wood)
        for i in range(3):box(1.71+i*.67,-3.6,1.65+.21*i,.59,.78,.85+i*.42,cream)
    if job=='Worker':
        for i in range(3):box(-2.36,-3.55,.63+i*.36,2.39,1.1,.29,oak)
        box(2.3,-3.47,1.96,.29,.26,2.34,wood,r=(0,.59,0))
        box(2.94,-3.48,2.85,1.47,.54,.67,iron,.06,(0,.59,0))
    if job=='Optician':
        box(0,-3.23,3.89,4.52,.3,1.63,teal,.14)
        for z,scale,x0 in [(3.9,1,0),(2,.4,-2.15),(2,.4,2.15)]:
            for i in [-1,1]:
                ring(x0+i*.93*scale,-3.5,z,.78*scale,.21*scale,.23,navy,12,(pi/2,0,0))
            box(x0,-3.52,z,.58*scale,.19,.16,navy)
    if job=='Scientist':
        for x in (-2.31,2.31):
            tube(x,-3.51,1.62,.49,2.22,glass)
            for k in (.55,2.8):tube(x,-3.51,k,.58,.23,white)
        for s in [-1,1]:ring(0,-3.26,3.7,1.09,.13,.17,teal,12,(pi/2,0,s*.83))
        ball(0,-3.31,3.69,.44,.44,.44,gold)
    finish(job)
# Commercial/industrial equipment on independent mounting points
for job in ['Chantier','Workshop','Farm','Labo','PowerPlant','ResearchCenter','AdvancedFactory','BaitFactory','Restaurant']:
    if job=='Chantier':
        box(0,0,3,.72,.72,6,gold)
        box(0,0,6,9,.78,.73,gold)
        box(-2.44,0,5.1,1.59,1.22,1.29,sea)
        tube(3.21,0,4,.09,3.64,navy,6);box(3.21,0,2.16,.72,.7,.71,oak)
    elif job in ['Workshop','BaitFactory','AdvancedFactory','PowerPlant']:
        for i in (-1,1):
            h={'Workshop':2,'BaitFactory':3,'AdvancedFactory':5,'PowerPlant':7}[job]+i*.46
            c={'Workshop':clay,'BaitFactory':teal,'AdvancedFactory':sea,'PowerPlant':white}[job]
            tube(i*1.12,0,h/2,.99,h,c,8,.75)
            for z in (.37,h-.57):tube(i*1.12,0,z,.98,.44,mint if job=='AdvancedFactory' else roof,8)
        if job=='PowerPlant':box(0,-1.24,2.39,1.1,.32,3.5,gold,r=(0,.4,0))
    elif job=='Farm':
        box(0,0,1.2,3.65,4.89,2.4,glass,.22)
        for i in range(4):box(0,-2.25+i*1.5,1.23,3.77,.14,2.56,cream)
        gable(0,0,2.44,4,5.2,leaf)
    elif job=='Restaurant':
        tube(0,0,1.44,.24,2.88,iron)
        tube(0,0,2.65,2.1,.58,red,16,rot=(pi/2,0,0))
        for x in (-.6,.6):
            box(x,-.37,2.55,.22,.21,2.36,cream)
            ball(x,-.37,3.28,.45,.2,.62,cream)
    else:
        ball(0,0,.81,2.36,2.36,2.18,teal if job=='Labo' else white,12)
        ring(0,0,1.14,2.52,.23,.24,navy,16)
    finish(job+'Top')
for i in range(2,6):
    if i==2:
        box(0,-3.75,.48,10.8,2.42,.75,oak,.18)
        for s in [-1,1]:box(s*4.74,-4.33,1.34,.9,.9,1.89,cream)
    if i==3:
        for s in [-1,1]:
            box(5.41*s,0,2.62,1.43,6.3,5.32,sea,.17)
            box(5.41*s,0,5.33,1.82,6.5,.4,cream)
    if i==4:
        for s in [-1,1]:
            tube(s*4.72,-4.32,3.42,.16,5.32,iron)
            tube(s*4.72,-4.32,6.23,.56,1.35,mint)
            for k in range(3):box(5.42*s,0,5.79+k*.52,1.66,6.33,.16,teal)
    if i==5:
        for s in [-1,1]:
            tube(5.46*s,1.92,5.5,.69,11,navy,8)
            tube(5.46*s,1.92,11.67,1.12,2.89,gold,8,.05)
        for i2 in range(5):box((i2-2)*.7,-3.79,5.84+abs(i2-2)*.36,.63,.49,.63,gold,r=(0,.77,0))
    finish('Tier'+str(i))
for i in range(3):
    tube(0,0,1.85,.48,3.7,wood,7,.31,ground=True)
    for x,y,z,q in [(0,0,4.81,2.73),(1.54,.4,3.84,1.51),(-1.59,-.34,4.29,1.71)]:
        ball(x,y,z,q,q,q,[leaf,'1c9b73','f79532'][i])
    ball(0,0,6,2.16,2,1.84,[lime,'59d07c','ffd24b'][i])
    finish('Tree'+str(i))
for x in [-1.4,1.4]:box(x,0,.62,.34,1.5,1.25,iron)
for z in [1.32,1.94]:box(0,.61,z,4.1,.23,.47,oak)
box(0,0,1,4,1.42,.23,oak);finish('Bench')
for i in range(4):
    box(i-1.5,0,.86,.27,.25,1.72,cream)
for z in [.45,1.3]:box(0,0,z,4,.16,.21,oak)
finish('Fence')
ring(0,0,.91,1.56,.43,1.82,stone,10)
tube(0,0,1.19,1.18,.2,sea)
for i in (-1,1):box(1.28*i,0,2.34,.22,.24,4.68,wood)
gable(0,0,4,3.8,3.49,roof);finish('Well')
box(0,0,.78,1.63,1.52,1.56,oak)
box(0,-.8,.78,.18,.12,2.1,wood,r=(0,.78,0))
tube(1.61,.3,.86,.7,1.72,oak,8)
for z in [.24,1.41]:tube(1.61,.3,z,.74,.15,iron,8)
finish('Crate')
for i in range(4):ball(i*.74-1.12,0,.68,.86,.81,.82,leaf if i%2 else lime)
finish('Hedge')
tube(0,0,.71,1.27,1.42,stone,8);ball(0,0,2.7,1.63,.69,.97,gold);tube(1.65,0,2.67,.88,.97,roof,4,.18,(0,-pi/2,0))
finish('Statue')
box(.69,0,1.1,1.38,.22,2.22,oak);ball(1.1,-.15,1,.14,.12,.14,gold);finish('Door')
tube(0,0,0,.52,3.99,navy,10,.79,(0,1.14,0))
tube(1.73,0,.81,.86,.48,gold,10,rot=(0,1.14,0));finish('Scope')
for i in range(3):box(0,0,0,.34,3.2,.23,teal,r=(0,0,pi*i/3))
ring(0,0,0,1.55,.25,.36,iron,12);finish('Wheel')
box(0,0,0,1.82,1.27,.69,white,.24);box(0,-.64,0,1.1,.22,.35,mint)
for x in (-1.22,1.22):ring(x,0,.1,.76,.26,.27,navy,8)
finish('Drone')
for i in range(3):ball(.32*i,0,.65*i,.42+i*.18,.49,.49,'ddede6',5)
finish('Puff')
for i,c in enumerate([leaf,red,sea,gold,'b78bff',teal]):
    box(0,0,1.14,.91,.64,1,c,.06);box(0,0,2,1,.92,.89,'ffbb88',.09)
    box(0,0,2.51,1.25,1.23,.21,oak if i==0 else c)
    box(0,0,2.77,.91,.85,.39,cream if i==1 else c,.12)
    for x in (-.22,.22):box(x,-.47,2,.11,.08,.14,navy)
    if i==4:box(0,-.49,2,.92,.09,.19,navy)
    finish('Citizen'+str(i))
box(0,0,-.34,.34,.45,.68,navy);finish('Leg')
box(0,0,-.34,.29,.4,.75,'ffd495');finish('Arm')
for i in range(6):
    if i==0:tube(0,0,.42,.055,1.63,wood,5);box(0,0,1.24,.57,.11,.31,iron)
    elif i==1:tube(0,0,0,.5,.16,white);ball(0,0,.15,.25,.27,.21,roof)
    elif i==2:box(0,0,0,.87,.19,.64,sea)
    elif i==3:box(0,0,.21,.1,.1,.98,wood);box(0,0,.68,.58,.26,.26,iron)
    elif i==4:ring(0,0,.3,.33,.1,.14,navy,8,(pi/2,0,0))
    else:tube(0,0,0,.23,.63,mint,6,.1)
    finish('Tool'+str(i))

# Ocean ring, docking iris, habitat shell and reef instances
for R,z,h,w,c in [(93,-1.7,2.1,5,iron),(92,-.42,.71,5,gold),(90,.22,.66,4,navy),(89,.63,.21,1,mint)]:
    ring(0,0,z,R,w,h,c,64)
for i in range(32):
    a=tau*i/32
    box(91*cos(a),91*sin(a),.12,4,5.6,1.21,iron,.6,(0,0,a))
    box(91*cos(a),91*sin(a),.8,1,4.6,.24,mint,r=(0,0,a))
finish('Rim')
for i,x in enumerate([77,82,89,96,102.5]):
    ring(x,0,8.4,9.96,1.65,1.7,iron if i%2 else gold,20,(0,pi/2,0))
    ring(x+1,0,8.4,9.12,.64,.34,mint,20,(0,pi/2,0))
for s in [-1,1]:box(90,8.92*s,8.4,26,1.2,2.3,navy)
box(90,0,.8,29,12,1.2,iron);finish('Gate')
for i in range(12):
    a=i*tau/12
    box(89*cos(a),89*sin(a),.83,1.3,6,.22,mint,r=(0,0,a))
finish('Beacons')
# Minimal curved air canopy, single-sided
solid((0,0,0),[[(86*cos(tau*i/48)*cos(j*pi/32),86*sin(tau*i/48)*cos(j*pi/32),86*sin(j*pi/32)) for i in range(48)] for j in range(17)],'a6eafa',bottom=False,top=False)
finish('Shell')
for i in range(10):
    x=1.5*sin(i)
    tube(x,0,5+i*10,.69,10.8,'689840',5,.53,rot=(0,.13*cos(i),0))
    box(x+3*(-1)**i,0,9+i*10,8,2,.61,'8aca4e',.59,(0,(-1)**i*.31,0))
ball(0,0,100,1.47,1.47,1.47,gold);finish('Kelp')
for i in range(4):
    ball(0,0,1.56,6,5.4,3.2,iron)
    for k in range(6):
        a=k*tau/6
        x,y=2.7*cos(a),2.7*sin(a)
        if i==0:
            tube(x,y,5.85,.56,6+sin(k),roof,5,.31,(0,.24,a));ball(x*1.25,y*1.25,8.78+.5*sin(k),.85,.83,.84,'ffa984',5)
        elif i==1:ball(x,y,4.8,2.2,2.04,2.4,gold if k%2 else roof,6)
        elif i==2:tube(x,y,5.55,.65,4.7+sin(k),mint,6,.33,(0,.45,a))
        else:box(x,y,5.4,2.2,.39,6.31,'c77bfa',.17,(0,.39,a))
        box(5*cos(a),5*sin(a),2,.46,.74,4.61,leaf,r=(0,.35,a))
    finish('Reef'+str(i+1))
for age in range(1,4):
    box(0,0,1.8*age,7,5.6,3.6*age,[cream,clay,white][age-1],.21,ground=True)
    box(0,0,3.6*age,7.77,6.33,1,[roof,iron,teal][age-1])
    finish('Outline'+str(age))
# Indexed quantized Roblox export. Preserve material boundaries, assign flat face normals in Luau.
export={}
for name,obj in assets.items():
    m=obj.data
    m.calc_loop_triangles()
    buf=bytearray(struct.pack('<HB',len(m.vertices),len(m.materials)))
    for c in m.materials:buf+=bytes.fromhex(c.name)
    for v in m.vertices:
        x,y,z=v.co
        buf+=struct.pack('<hhh',round(256*x),round(256*z),round(-256*y))
    for f in m.loop_triangles:buf+=struct.pack('<HHHB',*f.vertices,f.material_index)
    export[name]=base64.b64encode(buf).decode()
(out/'mesh.json').write_text(json.dumps(export))
print('EXPORT',len(assets),sum(len(o.data.loop_triangles) for o in assets.values()))
# Contact sheet, real Blender scene instances
for ob in assets.values():ob.hide_render=True
def instance(name,x,y,z=0):
    ob=assets[name].copy();scene.collection.objects.link(ob);ob.location=(x,y,z);ob.hide_render=False
for i in range(3):
    for k,job in enumerate(['Farmer','Cook','Architect','Worker','Optician','Scientist']):
        x=(k-2.5)*12;y=i*22
        instance('Home%d%d'%(i+1,k%3),x,y);instance(job,x,y);instance('Door',x-.67,y-3,.48)
    instance('Hall'+str(i+1),44,y);instance(['RestaurantTop','ChantierTop','LaboTop'][i],44,y,6.8)
    instance('Tree'+str(i),-41,y);instance('Fountain'+str(i+1),-52,y)
bpy.ops.object.camera_add(location=(28,-126,104))
cam=bpy.context.object;cam.rotation_euler=(Vector((0,22,6))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=119;scene.camera=cam
scene.render.engine='BLENDER_WORKBENCH'
s=scene.display.shading;s.light='STUDIO';s.color_type='MATERIAL';s.show_cavity=True;s.cavity_type='BOTH';s.show_shadows=True
scene.world=bpy.data.worlds.new("Abyss");scene.world.color=(.022,.08,.14)
scene.view_settings.view_transform='Standard'
scene.render.resolution_x=1210;scene.render.resolution_y=635;scene.render.resolution_percentage=100
scene.render.filepath=str(out/'Planche.png')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Lagon.blend'),compress=True)
bpy.ops.render.render(write_still=True)
