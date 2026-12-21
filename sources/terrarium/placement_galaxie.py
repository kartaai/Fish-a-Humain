import math, itertools, random
O=dict(MinX=-880,MaxX=760,MinZ=-780,MaxZ=780)
W={"Start":((75,0),(164,208),None),"Metropolis":((500,40),(120,160),(-1,0)),"Ice":((120,-560),(150,110),(0,1)),"Jungle":((300,540),(150,110),(0,-1)),"Volcano":((-430,560),(130,110),(0,-1))}
R=86
def rd(x,z,c,s): return math.hypot(max(0,abs(x-c[0])-s[0]/2),max(0,abs(z-c[1])-s[1]/2))
def spots(name):
    (cx,cz),(sx,sz),f=W[name]
    if not f: return []
    d=(sx/2+25) if f[0] else (sz/2+25)
    return [(cx+f[0]*d+(0 if f[0] else o), cz+f[1]*d+(o if f[0] else 0)) for o in (-50,0,50)]
SP=[p for n in W for p in spots(n)]
def bad1(x,z):
    if not(O['MinX']+140<=x<=O['MaxX']-230 and O['MinZ']+140<=z<=O['MaxZ']-140): return "bord"
    for (c,s,_) in W.values():
        if rd(x,z,c,s)<150: return "monde"
        if any(rd(x+R+t,z,c,s)<45 for t in range(17,121,8)): return "porte-monde"
    if min(math.hypot(x-a,z-b) for a,b in SP)<170: return "spot"
    return None
def badpair(p,q):
    if math.hypot(p[0]-q[0],p[1]-q[1])<DMIN: return True
    return any(math.hypot(p[0]+R+t-q[0],p[1]-q[1])<R+30 for t in range(17,121,8))
DMIN=250
best=None
G=(-60,10)
for rot in range(0,360,4):
  for pitch in (0.4,0.5,0.6,0.7,0.8,0.9,1.0,1.2):
    for r0 in range(200,321,20):
      for step in (60,70,80):
        P=[]
        for arm in (0,1):
          for i in range(6):
            r=r0+i*step; th=math.radians(rot)+arm*math.pi+pitch*(r-r0)/100
            P.append((round(G[0]+r*math.cos(th)),round(G[1]+r*math.sin(th))))
        if any(bad1(*p) for p in P): continue
        if any(badpair(a,b) or badpair(b,a) for a,b in itertools.combinations(P,2)): continue
        m=min(math.hypot(a[0]-b[0],a[1]-b[1]) for a,b in itertools.combinations(P,2))
        if not best or m>best[0]: best=(m,rot,pitch,r0,step,P)

C=[(x,z) for x in range(-740,541,20) for z in range(-640,641,20) if not bad1(x,z)]
print("candidats",len(C))
def lined(P):  # 3 terrariums presque alignes (ecart au segment < 9 % de sa longueur) : refuse
    for a,b,c in itertools.combinations(P,3):
        if max(math.hypot(a[0]-b[0],a[1]-b[1]),math.hypot(a[0]-c[0],a[1]-c[1]),math.hypot(b[0]-c[0],b[1]-c[1]))>700: continue
        for p,q,m in ((a,b,c),(a,c,b),(b,c,a)):
            L=math.hypot(q[0]-p[0],q[1]-p[1])
            t=((m[0]-p[0])*(q[0]-p[0])+(m[1]-p[1])*(q[1]-p[1]))/L**2
            if 0<t<1 and abs((q[0]-p[0])*(m[1]-p[1])-(q[1]-p[1])*(m[0]-p[0]))/L < 0.12*L: return True
    return False

def lined3(a,b,c): return lined([a,b,c])
random.seed(11); best=None
for trial in range(1500):
    P=[]; tries=0
    while len(P)<12 and tries<1500:
        tries+=1; c=random.choice(C)
        if any(math.hypot(c[0]-p[0],c[1]-p[1])<290 or badpair(c,p) or badpair(p,c) for p in P): continue
        if any(lined3(a,b,c) for a,b in itertools.combinations(P,2)): continue
        P.append(c)
    if len(P)<12: continue
    m=min(math.hypot(a[0]-b[0],a[1]-b[1]) for a,b in itertools.combinations(P,2))
    if not best or m>best[0]: best=(m,P)
P=sorted(best[1],key=lambda p:math.hypot(p[0]-75,p[1]))
print(round(best[0]),P)
