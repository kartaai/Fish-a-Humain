# R6 joint modules. Reuse the game's bevel/primitive library and Blender export format.
from pathlib import Path
src=(Path(__file__).parent.parent/'lagon'/'build.py').read_text(encoding='utf-8')
exec(src[:src.index('def window(')])
skin='ffc28f'; black='251e34'; hair=['522d25','342032','a8542c']; sky='48cfff'
jobs=['Farmer','Cook','Architect','Worker','Optician','Scientist']
def b(x,y,z,w,d,h,c,t=.025,r=0):
    box(x,y,z,w,d,h,c,t,(0,r,0))
def lens(x,z,col,r=.22):
    ring(x,-.58,z,r,.064,.11,col,10,(pi/2,0,0))
def bar(x,z,w,h,col,r=0,y=-.56):
    b(x,y,z,w,.06,h,col,.01,r)
b(0,0,.53,1.12,.99,1.08,'ffffff',.13)
for x in [-.55,.55]:b(x,0,.44,.17,.22,.29,'ffdfcc',.06)
finish('Skin')
for i in range(3):
    for s in (-1,1):
        x=s*.25
        b(x,-.51,.49,.114,.046,.195,black,.023)
        b(x-.018,-.545,.548,.046,.024,.052,white)
        bar(x,.68,.202,.045,hair[i],s*[.11,-.21,.04][i],-.513)
        bar(s*.383,.336,.131,.045,'ee8562',0,-.52)
    if i==1:bar(0,.24,.28,.128,black,0,-.52);bar(0,.26,.23,.054,cream)
    else:
        bar(0,.216,.19,.05,black,0,-.52)
        for k in (-1,1):bar(k*.115,.245,.096,.05,black,-k*.68,-.52)
    finish('Face'+str(i))
    h=hair[i]
    b(0,0,1.002,1.212,1.105,.376,h,.155)
    b(0,.429,.612,1.16,.313,.68,h,.08)
    for k in (-1,1):b(.526*k,.06,.667,.18,.72,.56,h,.06)
    if i==0:
        for j in range(4):b(-.4+j*.252,-.48,.93+abs(j-1)*.059,.325,.216,.33,h,.049,-.27)
    if i==1:
        for j in range(5):ball(.22*j-.44,-.45,1.022+.03*(j%2),.196,.177,.239,h)
        ball(0,.65,.82,.41,.42,.49,h)
    if i==2:
        for k in (-1,1):
            b(.552*k,.24,.258,.28,.72,1.2,h,.11)
            b(.552*k,.19,-.27,.31,.66,.095,gold)
        b(-.25,-.45,.984,.648,.24,.341,h,.067,-.38)
    finish('Hair'+str(i))
bar(0,.26,.18,.23,black,0,-.519)
for s in [-1,1]:
    bar(.25*s,.74,.255,.056,black,s*.28,-.533)
    bar(.25*s,.5,.154,.235,black,0,-.527)
    bar(.27*s,.533,.048,.083,white)
finish('Surprise')
# Relative pivots: shoulders, ankles and neck are shared by all outfits.
b(0,0,-.45,.396,.54,.88,'ffffff',.071);b(0,0,-.78,.41,.565,.119,'c6d6e0')
finish('Sleeve')
b(0,0,-.986,.351,.466,.39,'ffffff',.08)
finish('Hand')
for i in range(3):
    b(0,0,-.564,.517,.663,1.167,[navy,iron,'392e44'][i],.07)
    b(0,0,-.873,.53,.69,.1,[teal,oak,red][i])
    b(0,-.072,-1.147,.558,.85,.39,[wood,navy,black][i],.09)
    b(0,-.063,-1.316,.57,.864,.105,black,.09)
    b(0,-.409,-1.044,.346,.166,.067,cream)
    finish('Boot'+str(i))
for i,j in enumerate(jobs):
    if i==0:
        tube(0,0,1.081,.991,.126,'e99f39',14,.923)
        tube(0,0,1.304,.653,.41,'ffcd62',12,.487)
        tube(0,0,1.222,.641,.112,red,12,.595)
        for k in range(3):b(.512+.058*k,-.421,1.389+.1*k,.1,.112,.23,lime,.013,.52)
    if i==1:
        tube(0,0,1.32,.642,.556,cream,12,.66)
        for k in range(7):
            a=k*tau/7;ball(.467*cos(a),.44*sin(a),1.651,.365,.346,.383,white)
        tube(0,0,1.205,.661,.092,red,12)
        ball(0,0,1.849,.565,.54,.297,white)
    if i==2:
        b(0,0,1.146,1.34,1.1,.312,navy,.14,.08)
        b(.61,-.134,.79,.087,.113,.84,gold,.01,.16)
        b(.68,-.13,1.206,.1,.13,.099,red)
        b(0,-.509,1.155,.44,.097,.097,teal)
    if i==3:
        tube(0,0,1.269,.701,.469,gold,12,.509)
        b(0,-.115,1.09,1.558,1.505,.139,'ffb108',.16)
        b(0,0,1.369,.227,1.264,.344,'ffe53c',.1)
        b(0,-.673,1.265,.374,.108,.188,white)
    if i==4:
        for k in (-1,1):lens(.262*k,.482,'44205a',.258);b(.521*k,-.256,.5,.099,.6,.078,teal)
        bar(0,.533,.132,.066,black)
        b(-.478,-.39,.957,.298,.128,.097,gold,.02,-.4)
    if i==5:
        for k in (-1,1):
            b(.548*k,.06,.622,.14,.889,.255,iron)
            lens(k*.269,.505,teal,.277)
            bar(.254*k,.365,.21,.057,glass,-.15,-.614)
        bar(0,.54,.155,.09,navy)
        for k in range(5):b(.19*k-.38,0,1.237,.31,.71,.47,white,.05,-.4)
    finish('Hat'+j)
    for v in range(3):
        base=[[leaf,teal,'f39a28'],[white,navy,'ffebc5'],[sea,'4b475a',teal],[roof,gold,teal],['6857b3',teal,sea],[white,'bdedff','dfd4ff']][i][v]
        b(0,0,.638,1.113,.733,1.273,base,.104)
        b(0,0,.144,1.151,.792,.205,wood if i in (0,3) else navy,.078)
        b(0,-.427,.151,.277,.073,.138,gold)
        for k in [-1,1]:b(.14*k,-.39,1.149,.243,.088,.251,cream,.031,k*.61)
        if i==0:
            b(0,-.398,.493,.89,.103,.75,[sea,navy,'87392a'][v])
            for k in (-1,1):
                bar(.344*k,.968,.143,.608,sea,0,-.41);bar(.344*k,.794,.12,.099,gold,0,-.48)
            bar(0,.513,.393,.235,sky,0,-.48)
        if i==1:
            for x in [-.194,.194]:
                for z in [.72,.93]:bar(x,z,.083,.086,black,0,-.398)
            bar(0,1.113,.32,.187,red)
            b(0,-.451,.264,.931,.13,.718,[red,teal,wood][v])
            b(.57,0,.36,.175,.44,.442,wood)
            for x in [-.14,.11]:tube(.59,x,.846,.039,.726,iron,6)
        if i==2:
            bar(0,.721,.14,.712,gold)
            bar(0,.688,.159,1.43,wood,-.694,-.463)
            b(-.499,-.258,.198,.491,.541,.517,oak,.055)
            for k in range(4):bar(-.43+k*.093,.81,.04,.16,cream)
        if i==3:
            for k in (-1,1):
                bar(.301*k,.743,.16,1.025,'efff60',0,-.409)
                b(.523*k,-.25,.148,.269,.487,.38,wood)
            bar(0,.558,1.099,.151,white,0,-.456)
            bar(.176,.159,.095,.48,iron,.21,-.51)
        if i>=4:
            for k in (-1,1):bar(k*.193,.779,.197,.807,cream,k*.254,-.406)
            bar(0,.837,.175,.386,teal if i==5 else red)
            bar(.353,.636,.257,.197,sky,0,-.454)
            if i==5:
                for k in range(3):tube(.273+k*.097,-.442,.773,.046,.297,[teal,red,gold][k],6)
        if v==1:
            for k in (-1,1):b(.464*k,.02,1.259,.309,.674,.091,gold)
        if v==2:bar(0,1.171,.916,.166,red,0,-.491)
        finish('Coat'+j+str(v))
    # Prop pivot at hand
    if i==0:
        tube(0,0,-.222,.45,.479,oak,10,.526)
        for z in [-.398,-.073]:ring(0,0,z,.537,.069,.089,wood,10)
        for k in range(5):
            a=k*tau/5
            ball(.299*cos(a),.297*sin(a),.059,.173,.172,.18,[red,lime,roof,leaf,gold][k])
            b(.3*cos(a),.294*sin(a),.266,.091,.087,.22,leaf)
        ring(0,0,.018,.49,.05,.083,wood,12,(pi/2,0,0))
    if i==1:
        b(0,-.263,0,.14,.796,.131,wood)
        tube(0,-.921,.022,.536,.169,navy,12,.631)
        ball(0,-.91,.121,.429,.413,.043,white)
        ball(0,-.94,.163,.211,.207,.095,gold)
    if i==2:
        for x in [-.116,.116]:
            tube(x,0,0,.151,1.437,cream,10,rot=(1.163,0,0))
            tube(x,0,0,.165,.261,sky,10,rot=(1.163,0,0))
        b(.231,-.341,0,.093,.962,.101,gold)
    if i==3:
        b(0,0,.153,.143,.178,1.335,oak,.036,.13)
        b(.096,0,.738,.719,.388,.312,iron,.045,.13)
        b(.425,0,.708,.128,.419,.348,navy)
    if i==4:
        b(0,0,.165,.111,.14,.582,gold)
        lensx=.227
        for k in [-1,1]:ring(k*lensx,0,.619,.228,.058,.103,navy,10,(pi/2,0,0))
        b(0,0,.619,.139,.11,.08,gold)
    if i==5:
        tube(0,0,.092,.331,.511,'14e4be',8,.147)
        tube(0,0,.468,.129,.333,glass,8)
        tube(0,0,.68,.153,.113,wood,8)
        b(.135,-.209,.09,.093,.109,.222,white)
    finish('Prop'+j)
# Prestige jewellery modules for the same skeleton
b(0,-.445,.332,1.135,.102,.127,'ffffff')
for k in [-1,1]:b(k*.483,0,1.237,.244,.747,.119,'ffffff')
finish('Braid')
for k in [-1,1]:
    for q in range(3):b(k*(.518+.083*q),0,1.312-.085*q,.264,.814,.155,'ffffff',.058,.151*k)
finish('Mantle')
ring(0,0,0,.648,.108,.161,'ffffff',12)
for k in range(8):tube(.57*cos(k*pi/4),.57*sin(k*pi/4),.205,.172,.372,'ffffff',4,.007)
finish('Crown')
for k in range(3):b(0,0,0,.088,.109,.656,'ffffff',.031,k*pi/3)
finish('Star')
tube(0,0,-.111,.214,.222,'ffffff',5,.163)
tube(0,0,.224,.165,.451,'ffffff',5,.002)
finish('Shard')
ring(0,0,0,1,.051,.041,'ffffff',24)
finish('Halo')
ball(0,0,0,.23,.23,.23,'ffffff',7);finish('Orb')
exec(src[src.index('# Indexed quantized'):src.index('# Contact sheet')])

for obj in assets.values():obj.hide_render=True;obj.hide_set(True)
arm=bpy.data.armatures.new("R6")
rig=bpy.data.objects.new("R6",arm);scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig
bpy.ops.object.mode_set(mode='EDIT')
for name,x,z,h in [('HumanoidRootPart',0,1.3,.24),('Torso',0,1.4,1.27),('Head',0,2.67,1),('Right Arm',-.79,2.56,-1.05),('Left Arm',.79,2.56,-1.05),('Right Leg',-.29,1.4,-1.32),('Left Leg',.29,1.4,-1.32)]:
    bone=arm.edit_bones.new(name);bone.head=(x,0,z);bone.tail=(x,0,z+h)
    if name!='HumanoidRootPart':bone.parent=arm.edit_bones['HumanoidRootPart' if name=='Torso' else 'Torso']
bpy.ops.object.mode_set(mode='OBJECT')
def draw(name,x,y,z,parent):
    a=assets[name].copy();scene.collection.objects.link(a);a.hide_render=False;a.hide_set(False)
    a.location=(x,y,z)
    a.parent=skeleton;a.parent_type='BONE';a.parent_bone=parent
    a.matrix_parent_inverse=(skeleton.matrix_world @ skeleton.pose.bones[parent].matrix @ __import__('mathutils').Matrix.Translation((0,skeleton.pose.bones[parent].length,0))).inverted()
for k,j in enumerate(jobs):
    x=(k-2.5)*3.58
    skeleton=rig.copy();skeleton.name=j;scene.collection.objects.link(skeleton);skeleton.location=(x,0,0)
    bpy.context.view_layer.update()
    for part in ('Skin','Face'+str(k%3),'Hair'+str(k%3),'Hat'+j):draw(part,x,0,2.67,'Head')
    draw('Coat'+j+str(k%3),x,0,1.4,'Torso')
    for s,side in [(-1,'Right'),(1,'Left')]:
        for part in ('Sleeve','Hand'):draw(part,x+s*.79,0,2.56,side+' Arm')
        draw('Boot'+str(k%3),x+s*.29,0,1.4,side+' Leg')
    draw('Prop'+j,x+.89,-.605,1.57,'Left Arm')
    skeleton.rotation_euler.z=.15
bpy.ops.object.camera_add(location=(0,-29,8))
cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,2.28))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=22.3;scene.camera=cam
exec(src[src.index("scene.render.engine="):].replace('1210','1350').replace('635','360').replace('Lagon.blend','Humains.blend'))
