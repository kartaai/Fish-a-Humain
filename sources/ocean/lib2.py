# Extra sculpting helpers on top of lib.py: faceted rocks, swept tubes, corals.
from pathlib import Path
exec((Path(__file__).parent/'lib.py').read_text(encoding='utf-8-sig'))
def quads(rows,colf,closed=True,bottom=True,top=True):
 idx=[]
 for r in rows:
  o=[]
  for p in r:
   v=tuple(round(q,3) for q in p)
   if v not in ids: ids[v]=len(vv);vv.append(v)
   o.append(ids[v])
  idx.append(o)
 def put(f,c):
  f=list(dict.fromkeys(f))
  if len(f)>2: ff.append(f);cc.append(c)
 if bottom: put(idx[0][::-1],colf(0,0))
 for i,(a,b) in enumerate(zip(idx,idx[1:])):
  for j in range(0 if closed else 1,len(a)):put([a[j-1],a[j],b[j],b[j-1]],colf(i,j))
 if top: put(idx[-1],colf(len(idx),0))
ROCK=['5f7fae','7191bd','4f6c98']; PALE=['c7bca4','d8cfb8','b3a78f']; ICE=['bfeeff','9fdcf7','e9fbff','7cc4ea']; MOSS=['4a9a6c','5fae5e','7d9a6a']; STEEL=['2b3c63','35497a','24345a']
def rockmass(x,y,z,w,d,h,cols=ROCK,n=8,rows=5,j=.18,cap=None,taper=.45):
 rings=[]
 for k in range(rows):
  t=k/(rows-1);q=(1-taper*t**1.6)*(1 if 0<k<rows-1 else .93)
  rings.append([(x+w*q*cos(tau*i/n+k*.13)*(1+u(-j,j)),y+d*q*sin(tau*i/n+k*.13)*(1+u(-j,j)),z+h*t+(u(-j,j)*h*.14 if 0<k<rows-1 else 0)) for i in range(n)])
 quads(rings,lambda i,k:(cap if cap and i>=rows-1 else rng.choice(cols)))
def sweep(pts,r0,r1,col,n=5,col2=None,cap=True):
 rows=[];pts=[Vector(p) for p in pts]
 for i,p in enumerate(pts):
  t=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
  a=t.cross(Vector((.13,1,.21))).normalized();b=t.cross(a)
  r=r0+(r1-r0)*i/(len(pts)-1)
  rows.append([p+r*(a*cos(tau*j/n)-b*sin(tau*j/n))*(-1) for j in range(n)][::-1])
 quads(rows,lambda i,k:(col2 if col2 and i%2 else col),True,cap,cap)
def bend(x,y,z,h,dx,dy,k=5,w=0,ph=0):
 return [(x+dx*(i/k)**1.7+w*sin(ph+i*1.3)*(i/k),y+dy*(i/k)**1.7+w*cos(ph+i*1.1)*(i/k),z+h*i/k) for i in range(k+1)]
def blade(x,y,z,h,r,col,lean=.3):
 a=u(0,tau);l=h*lean*u(.4,1.3)
 sweep(bend(x,y,z,h,l*cos(a),l*sin(a),3),r,.02,col,3)
def disc(r):
 a=u(0,tau);q=r*u(.02,1)**.5
 return q*cos(a),q*sin(a)
def staghorn(x,y,z,s,col,tip,depth=3,d=(0,0,1),r=.5):
 v=Vector(d).normalized();p=Vector((x,y,z));q=p+v*s*u(.8,1.2)
 sweep([p,(p+q)/2+Vector((u(-.1,.1),u(-.1,.1),0))*s,q],r,r*.7,col if depth>1 else tip,5)
 if depth>1:
  for i in range(3 if depth>2 else 2):
   a=u(0,tau);w=Vector((cos(a)*.8,sin(a)*.8,u(.65,1.2)))
   staghorn(*q,s*.72,col,tip,depth-1,v*.35+w,r*.68)
def fan(x,y,z,s,col,rim,yaw=0):
 c0,s0=cos(yaw),sin(yaw)
 P=lambda a,b:(x+c0*a,y+s0*a,z+b)
 sweep([P(0,0),P(0,s*.35)],.12*s,.1*s,rim,5)
 for i in range(-4,5):
  a=i*.3;L=s*(1.15-.045*abs(i))
  pts=[P(0,s*.25)]+[P(sin(a*(.6+.13*t))*L*t/4,s*.25+cos(a*(.6+.13*t))*L*t/4) for t in range(1,5)]
  sweep(pts,.055*s,.03*s,col,4)
 for t in (.45,.7,.95):
  sweep([P(sin(i*.27)*s*1.05*t,s*.25+cos(i*.27)*s*1.05*t) for i in range(-4,5)],.032*s,.032*s,rim,4)
def brain(x,y,z,r,a,b):
 rows=[[(x+r*q*cos(tau*i/12)*(1+.05*(i%2)),y+r*q*sin(tau*i/12)*(1+.05*(i%2)),z+r*.8*k) for i in range(12)] for k,q in [(0,.86),(.3,1),(.62,.87),(.86,.56),(.98,.2)]]
 quads(rows,lambda i,k:a if (i+k)%2 else b)
def table(x,y,z,r,h,a,b):
 sweep([(x,y,z),(x+.2,y,z+h)],r*.22,r*.3,b,6)
 rows=[[(x+q*r*cos(tau*i/11)*(1+.12*sin(i*2.7)),y+q*r*sin(tau*i/11)*(1+.12*sin(i*2.7)),z+h+k) for i in range(11)] for k,q in [(-.25,.55),(.12,1),(.42,.94),(.46,.4)]]
 quads(rows,lambda i,k:b if i==1 else a)
def anemone(x,y,z,s,base,ten,n=13,tip=None):
 tube(x,y,z+.5*s,.75*s,s,base,8,1.05*s)
 for i in range(n):
  a=i*2.399;q=s*(.25+.75*(i/n)**.5);L=s*u(1.1,1.7)
  p=(x+q*cos(a),y+q*sin(a),z+s)
  sweep(bend(*p,L,.7*q*cos(a),.7*q*sin(a),3),.16*s,.1*s,ten,4)
  if tip:ball(p[0]+.7*q*cos(a),p[1]+.7*q*sin(a),p[2]+L,.17*s,.17*s,.17*s,tip,5)
def sponge(x,y,z,s,col,n=4):
 for i in range(n):
  a=tau*i/n+u(0,1);h=s*u(1.4,3.2);dx,dy=.75*s*cos(a),.75*s*sin(a)
  sweep([(x+dx*.5,y+dy*.5,z),(x+dx,y+dy,z+h*.5),(x+dx*1.25,y+dy*1.25,z+h)],.36*s,.52*s,col,8)
  tube(x+dx*1.25,y+dy*1.25,z+h+.02,.34*s,.08,'2a2450',8)
def crystal(x,y,z,h,r,a,b,lean=(0,0)):
 k=6;R=lambda t,q:[(x+lean[0]*h*t+q*cos(tau*i/k),y+lean[1]*h*t+q*sin(tau*i/k),z+h*t) for i in range(k)]
 quads([R(0,r*.75),R(.68,r),R(1,.03)],lambda i,j:b if j%2 else a)
def sheet(render=True,cam=(60,-150,110),look=(0,0,8),cols=5,step=(58,62),scale=250):
 """Workbench contact sheet of every asset in this library."""
 import bpy
 k=list(assets.values())
 for i,o in enumerate(k):o.location=((i%cols-(cols-1)/2)*step[0],(i//cols)*step[1],0)
 rows=(len(k)-1)//cols
 mid=Vector((0,rows*step[1]/2,look[2]))
 bpy.ops.object.camera_add(location=mid+Vector(cam))
 c=bpy.context.object;c.rotation_euler=(mid-c.location).to_track_quat('-Z','Y').to_euler()
 c.data.type='ORTHO';c.data.ortho_scale=scale;c.data.clip_end=2000;scene.camera=c
 scene.render.engine='BLENDER_WORKBENCH';s=scene.display.shading
 s.light='STUDIO';s.color_type='MATERIAL';s.show_cavity=True;s.cavity_type='BOTH';s.show_shadows=True
 scene.world=scene.world or bpy.data.worlds.new('Abyss');scene.world.color=(.03,.11,.2)
 scene.view_settings.view_transform='Standard'
 scene.render.resolution_x=1500;scene.render.resolution_y=950
 scene.render.filepath=str(out/('Planche_'+Path(__file__).stem+'.png'))
 bpy.ops.render.render(write_still=True)
 print('TRIS',{n:sum(len(p.vertices)-2 for p in o.data.polygons) for n,o in assets.items()})

_finish=finish
def finish(name):
 """Same as lib.finish, with outward normals guaranteed (Roblox culls back faces)."""
 import bmesh
 _finish(name)
 m=assets[name].data;b=bmesh.new();b.from_mesh(m);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(m);b.free()

_save=save
def lod(name,ratio):
 """Far version '<name>_L': thin planting keeps a third of its blades, thicker; solid shapes are decimated."""
 import bmesh
 b=bmesh.new();b.from_mesh(assets[name].data);b.verts.ensure_lookup_table()
 if name.startswith(('Meadow','KelpGrove','ShellGarden','AnemoneBed')):
  seen=set();isl=[]
  for v in b.verts:
   if v in seen:continue
   st=[v];seen.add(v);g=[]
   while st:
    q=st.pop();g.append(q)
    for e in q.link_edges:
     o=e.other_vert(q)
     if o not in seen:seen.add(o);st.append(o)
   isl.append(g)
  keep=max(1,round(1/(ratio*1.25)));dead=[]
  for i,g in enumerate(isl):
   if i%keep:dead+=g
   elif len(g)<40:
    cx=sum(v.co.x for v in g)/len(g);cy=sum(v.co.y for v in g)/len(g)
    for v in g:v.co.x=cx+(v.co.x-cx)*1.7;v.co.y=cy+(v.co.y-cy)*1.7
  bmesh.ops.delete(b,geom=dead,context='VERTS')
 m=bpy.data.meshes.new(name+'_L');b.to_mesh(m);b.free()
 for q in assets[name].data.materials:m.materials.append(q)
 o=bpy.data.objects.new(name+'_L',m);scene.collection.objects.link(o)
 if not name.startswith(('Meadow','KelpGrove','ShellGarden','AnemoneBed')):
  d=o.modifiers.new('d','DECIMATE');d.ratio=ratio
  e=o.evaluated_get(bpy.context.evaluated_depsgraph_get());o.data=bpy.data.meshes.new_from_object(e);o.modifiers.clear()
 assets[name+'_L']=o
def save():
 for n in list(assets):
  t=sum(len(p.vertices)-2 for p in assets[n].data.polygons)
  if t>900 and LOD and not n.endswith(('Coast','Ground')):lod(n,LOD if t<6000 else LOD*.75)
 _save()
LOD=.2
