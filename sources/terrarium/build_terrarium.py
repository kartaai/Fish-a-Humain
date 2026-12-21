# Fish a Human! P5.3 · terrarium v2 (dome, socle, relief, place centrale, 5 quartiers, 30 lots, sas des bulles).
# Source unique du modele : coordonnees LOCALES Roblox (x, y, z), y vers le haut, 1 unite = 1 stud,
# origine = centre du sol interieur de la parcelle (Config.Plots). Entree des bulles vers +X.
#   python build_terrarium.py          -> verifie le plan (aucun chevauchement), ecrit le manifeste et src/shared/TerrariumData.luau
#   blender -b -P build_terrarium.py   -> idem + scene Blender sauvegardee + rendus de controle (C:/AI/terrarium)
# Dans Blender, Roblox (x, y, z) = Blender (x, -z, y).
import json, math, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT_BLEND_DIR = "C:/AI/terrarium"

R = 86.0                                   # rayon du dome = Config.TerrariumRadius
AVENUES = [0, 72, 144, 216, 288]           # avenues radiales ; 0 = sas des bulles
BISECT = [36, 108, 180, 252, 324]          # axes des quartiers (ordre = Catalog.Districts)
NEED = {1: 4, 2: 6, 3: 6, 4: 6, 5: 8}      # places par quartier (sauvegardes : ordre et nombre inchanges)
COUNTS = {1: [2, 2], 2: [3, 3], 3: [3, 3], 4: [3, 3], 5: [3, 5]}   # lots par rangee (rue interieure, boulevard)
HOUSE = {1: 8, 2: 6.5, 3: 6.5, 4: 6.5, 5: 6.5}
AVE_W = 5.0
PLAZA_R, RING_ROAD = 14.0, 17.0            # place, rue circulaire de la place
STREET_IN, STREET_OUT = 31.0, 35.0         # rue des quartiers
BLVD_IN, BLVD_OUT = 59.0, 63.0             # boulevard
ECO_R, ECO_PAD = 72.0, 8.0                 # dalles economiques (rondes : batiments orientables)
GATE_Y, GATE_RT = 8.4, 8.0                 # axe et rayon du tube du sas

COL = {
    "Metal": (92, 104, 118), "MetalDark": (52, 60, 72), "Trim": (60, 230, 215), "Glass": (205, 240, 255),
    "Grass": (112, 196, 92), "Lawn": (126, 206, 100), "Path": (232, 212, 164), "Road": (206, 196, 176),
    "Plaza": (244, 232, 204), "Mosaic": (70, 196, 210), "Pad": (226, 220, 206), "Curb": (176, 170, 160),
    "Trunk": (124, 88, 58), "Leaf": (70, 170, 86), "LeafLight": (118, 204, 92), "LeafDark": (52, 140, 78),
    "Flower": (255, 140, 170), "FlowerY": (255, 214, 90), "Brass": (226, 182, 90), "Wood": (158, 108, 70),
    "Stone": (198, 204, 210), "Water": (80, 210, 240),
}

def rad(d): return math.radians(d)
def polar(r, a, y=0.0): return (r * math.cos(rad(a)), y, r * math.sin(rad(a)))
def norm(v):
    l = math.sqrt(sum(c * c for c in v)) or 1.0
    return tuple(c / l for c in v)
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
IDENT = ((1, 0, 0), (0, 1, 0), (0, 0, 1))      # colonnes right, up, back (comme CFrame)
def yawm(a):                                  # = CFrame.Angles(0, a, 0), a en radians ; back = (sin a, 0, cos a)
    c, s = math.cos(a), math.sin(a)
    return ((c, 0, -s), (0, 1, 0), (s, 0, c))
def facing(dx, dz): return math.atan2(dx, dz)  # yaw dont l'axe +Z local pointe vers (dx, dz)
def look(d, up=(0, 1, 0)):                    # axe Z local le long de d
    f = norm(d)
    if abs(f[0] * up[0] + f[1] * up[1] + f[2] * up[2]) > 0.98: up = (1, 0, 0)
    rgt = norm(cross(f, up)); u = cross(rgt, f)
    return (rgt, u, (-f[0], -f[1], -f[2]))
DISC = ((0, 1, 0), (-1, 0, 0), (0, 0, 1))      # CFrame.Angles(0, 0, pi/2) : cylindre a plat

parts = []
def add(name, shape, size, pos, rot=None, color="Metal", material="SmoothPlastic", transparency=0.0,
        collide=False, light=None, group="Decor"):
    parts.append({"Name": name, "Shape": shape, "Size": [round(s, 3) for s in size], "Pos": [round(p, 3) for p in pos],
                  "Rot": [[round(c, 5) for c in col] for col in (rot or IDENT)], "Color": list(COL[color]),
                  "Material": material, "Transparency": transparency, "Collide": collide, "Light": light, "Group": group})
def disc(name, radius, top, color, material, group, collide=False, thick=None, y0=0.0):
    h = thick or (top - y0)
    add(name, "Cylinder", (h, 2 * radius, 2 * radius), (0, top - h / 2, 0), DISC, color, material, 0, collide, group=group)
def seg(name, a, b, thick, color, material, group):
    d = (b[0] - a[0], b[1] - a[1], b[2] - a[2]); ln = math.sqrt(sum(c * c for c in d))
    mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2)
    add(name, "Block", (thick, thick, ln + thick * 0.35), mid, look(d), color, material, group=group)

# ---------- empreintes au sol pour le controle des chevauchements ----------
shapes = []   # (kind, name, data, cat) ; rect (cx, cz, yaw, sx, sz) | circle (cx, cz, r)
def rect(name, cx, cz, yaw, sx, sz, cat): shapes.append(("rect", name, (cx, cz, yaw, sx, sz), cat))
def circle(name, cx, cz, r, cat): shapes.append(("circle", name, (cx, cz, r), cat))
def inside(shape, x, z, pad=0.0):
    k, _, d, _ = shape
    if k == "circle": return math.hypot(x - d[0], z - d[1]) < d[2] + pad
    cx, cz, a, sx, sz = d
    dx, dz = x - cx, z - cz
    lx = dx * math.cos(a) - dz * math.sin(a)      # right = (cos a, -sin a)
    lz = dx * math.sin(a) + dz * math.cos(a)      # back  = (sin a,  cos a)
    return abs(lx) < sx / 2 + pad and abs(lz) < sz / 2 + pad
def samples(shape, step=0.5):
    k, _, d, _ = shape
    if k == "circle":
        n = int(d[2] / step)
        for i in range(-n, n + 1):
            for j in range(-n, n + 1):
                x, z = i * step, j * step
                if x * x + z * z <= d[2] ** 2: yield d[0] + x, d[1] + z
    else:
        cx, cz, a, sx, sz = d
        nx, nz = int(sx / 2 / step), int(sz / 2 / step)
        for i in range(-nx, nx + 1):
            for j in range(-nz, nz + 1):
                lx, lz = i * step, j * step
                yield cx + lx * math.cos(a) + lz * math.sin(a), cz - lx * math.sin(a) + lz * math.cos(a)
def on_road(x, z, margin, am=None):
    am = margin if am is None else am
    r = math.hypot(x, z)
    if r < RING_ROAD + margin: return True
    if STREET_IN - margin < r < STREET_OUT + margin or BLVD_IN - margin < r < BLVD_OUT + margin: return True
    if r > R - 6 - margin: return True    # pied du dome (verre courbe) : rien de haut
    for av in AVENUES:
        t = x * math.cos(rad(av)) + z * math.sin(rad(av))
        lat = abs(-x * math.sin(rad(av)) + z * math.cos(rad(av)))
        if t > 0 and lat < AVE_W / 2 + am: return True
    return False
def free(shape, margin, cats=None, road=None):
    for x, z in samples(shape):
        if on_road(x, z, margin if road is None else road, margin): return False
        for o in shapes:
            if (cats is None or o[3] in cats) and inside(o, x, z, margin * 0.5): return False
    return True

# ===== 1. Lots (30) : rangees en arc, orientees vers leur rue =====
def row_positions(r, L, n, bis):
    span = (L + 1.6) / (r - L / 2)
    return [bis + math.degrees((i - (n - 1) / 2) * span) for i in range(n)]
slots, yaws = {}, {}
def rows(L):  # (rayon, sens de la facade)
    h = (L + 1) / 2   # les coins d'un lot carre depassent l'arc : rayon calcule sur la diagonale
    return [(STREET_OUT + 0.3 + h, "in"), (math.sqrt((BLVD_IN - 0.3) ** 2 - h * h) - h, "out"),
            (math.sqrt((STREET_IN - 0.3) ** 2 - h * h) - h, "out")]
for d, bis in enumerate(BISECT, start=1):
    L = HOUSE[d] + 2
    lst, yl = [], []
    for ri, (r, face) in enumerate(rows(L)):
        if len(lst) >= NEED[d]: break
        best = []
        for n in range(1, 6):
            cand = []
            for a in row_positions(r, L, n, bis):
                x, _, z = polar(r, a)
                sgn = 1 if face == "out" else -1
                cand.append((x, z, facing(sgn * math.cos(rad(a)), sgn * math.sin(rad(a)))))
            if all(free(("rect", "t", (x, z, y, L + 1, L + 1), "lot"), 1.6, ["lot"], road=0.1) for x, z, y in cand): best = cand
        assert ri < len(COUNTS[d]) or not best, "rangee en trop"
        want = COUNTS[d][ri] if ri < len(COUNTS[d]) else 0
        assert len(best) >= want, "quartier %d rangee %d : %d places possibles, %d voulues" % (d, ri, len(best), want)
        best = [c for c in best if True]
        if len(best) > want:   # refaire la rangee avec exactement 'want' lots, centres sur l'axe
            best = []
            for a in row_positions(r, L, want, bis):
                x, _, z = polar(r, a)
                sgn = 1 if face == "out" else -1
                best.append((x, z, facing(sgn * math.cos(rad(a)), sgn * math.sin(rad(a)))))
        for x, z, y in best:
            rect("Lot", x, z, y, L + 1, L + 1, "lot")
            lst.append([round(x, 2), 0, round(z, 2)]); yl.append(round(y, 4))
    assert len(lst) == NEED[d], "quartier %d : %d places sur %d" % (d, len(lst), NEED[d])
    slots[d], yaws[d] = lst, yl

# ===== 2. Dalles economiques (10), aire d'arrivee, decorations achetees =====
eco = []
for bis in BISECT:
    for o in (-17, 17):
        x, _, z = polar(ECO_R, bis + o)
        circle("Eco", x, z, ECO_PAD + 0.5, "eco"); eco.append([round(x, 2), 0, round(z, 2)])
LAND = R - 16
circle("Landing", LAND, 0, 6.5, "gate")
decor = [[round(polar(9.5, a)[0], 2), 0, round(polar(9.5, a)[2], 2)] for a in (0, 60, 120, 180, 240, 300)]
for bis in BISECT[:4]:
    x, _, z = polar(24, bis); decor.append([round(x, 2), 0, round(z, 2)])
    rect("DecorGarden", x, z, 0, 5, 5, "decor")

# ===== 3. Socle metallique =====
add("SocleBase", "Cylinder", (6, 2 * R + 14, 2 * R + 14), (0, -3, 0), DISC, "MetalDark", "DiamondPlate", collide=True, group="Socle")
add("SocleTop", "Cylinder", (0.6, 2 * R + 3, 2 * R + 3), (0, -0.3, 0), DISC, "Metal", "Metal", collide=True, group="Socle")
NP = 36
for k in range(NP):
    a = (k + 0.5) * 360 / NP
    out = (math.cos(rad(a)), 0, math.sin(rad(a)))
    ab = k * 360 / NP
    if min(ab, 360 - ab) > 14:
        add("Buttress", "Wedge", (1.6, 4.4, 4.2), polar(R + 5.4, ab, -0.8), look((math.cos(rad(ab)), 0, math.sin(rad(ab)))), "MetalDark", "Metal", group="Socle")
    if min(a, 360 - a) < 10: continue                         # passage du sas
    chord = 2 * (R + 2.2) * math.sin(math.pi / NP) + 0.3
    add("RimPanel", "Block", (chord, 3.4, 2.4), polar(R + 2.2, a, 0.5), look(out), "Metal", "Metal", collide=True, group="Socle")
    lt = {"Kind": "PointLight", "Range": 18, "Brightness": 0.6} if k % 9 == 4 else None
    add("GlowStrip", "Block", (chord - 1.0, 0.35, 0.3), polar(R + 3.5, a, 0.9), look(out), "Trim", "Neon", 0.25, light=lt, group="Socle")

# ===== 4. Dome =====
add("Dome", "Ball", (2 * R, 2 * R, 2 * R), (0, 0, 0), None, "Glass", "SmoothPlastic", 0.86, collide=True, group="Dome")
for m in range(6):
    a = m * 60 + 30
    prev = None
    for k in range(7):
        t = rad(k / 6 * 86)
        p = (math.cos(rad(a)) * math.cos(t) * (R + 0.4), math.sin(t) * (R + 0.4) + 0.3, math.sin(rad(a)) * math.cos(t) * (R + 0.4))
        if prev: seg("Rib", prev, p, 0.8, "Brass", "Metal", "Dome")
        prev = p
add("Crown", "Cylinder", (1.2, 16, 16), (0, R + 0.2, 0), DISC, "Brass", "Metal", group="Dome")
add("Beacon", "Ball", (3.4, 3.4, 3.4), (0, R + 2.4, 0), None, "Trim", "Neon", 0.1, light={"Kind": "PointLight", "Range": 24, "Brightness": 1.0}, group="Dome")

# ===== 5. Sol : disques concentriques etages (aucune surface coplanaire) =====
disc("Ground", R - 0.3, 0.4, "Grass", "Grass", "Ground", collide=True, y0=-0.2)
disc("Boulevard", BLVD_OUT, 0.5, "Road", "Pavement", "Paths", thick=0.3)
disc("LawnOuter", BLVD_IN, 0.55, "Lawn", "Grass", "Ground", thick=0.3)
disc("Street", STREET_OUT, 0.6, "Road", "Pavement", "Paths", thick=0.3)
disc("LawnInner", STREET_IN, 0.65, "Grass", "Grass", "Ground", thick=0.3)
disc("RingRoad", RING_ROAD, 0.7, "Road", "Pavement", "Paths", thick=0.3)
disc("Plaza", PLAZA_R, 0.75, "Plaza", "Pavement", "Plaza", thick=0.3)
disc("PlazaMosaic", 9, 0.77, "Mosaic", "SmoothPlastic", "Plaza", thick=0.3)
disc("PlazaInner", 7, 0.79, "Plaza", "Pavement", "Plaza", thick=0.3)
for av in AVENUES:
    end = R - 12 if av else R - 10
    r0 = PLAZA_R + 1
    add("Avenue", "Block", (AVE_W, 0.35, end - r0), polar((r0 + end) / 2, av, 0.63), look((math.cos(rad(av)), 0, math.sin(rad(av)))), "Path", "Pavement", group="Paths")
    if av:
        x, _, z = polar(end, av)
        add("AvenueEnd", "Cylinder", (0.35, 7, 7), (x, 0.63, z), DISC, "Path", "Pavement", group="Paths")
add("FountainBasin", "Cylinder", (1.0, 9, 9), (0, 1.25, 0), DISC, "Stone", "Marble", group="Plaza")
add("FountainWater", "Cylinder", (0.2, 7.6, 7.6), (0, 1.7, 0), DISC, "Water", "Glass", 0.25, group="Plaza")
add("FountainColumn", "Cylinder", (3.6, 1.6, 1.6), (0, 3.4, 0), DISC, "Stone", "Marble", group="Plaza")
add("FountainBowl", "Cylinder", (0.6, 4, 4), (0, 5.4, 0), DISC, "Stone", "Marble", group="Plaza")
add("FountainTop", "Ball", (1.6, 1.6, 1.6), (0, 6.3, 0), None, "Water", "Neon", 0.2, group="Plaza")
for bis in BISECT:
    dirv = (math.cos(rad(bis)), 0, math.sin(rad(bis)))
    add("Bench", "Block", (4, 0.5, 1.4), polar(12.3, bis, 1.35), look(dirv), "Wood", "Wood", group="Plaza")
    add("BenchBack", "Block", (4, 1.2, 0.3), polar(12.95, bis, 1.95), look(dirv), "Wood", "Wood", group="Plaza")

# ===== 6. Lots, dalles economiques =====
for d in slots:
    L = HOUSE[d] + 2
    for (x, _, z), y in zip(slots[d], yaws[d]):
        add("LotBorder", "Block", (L + 1, 0.3, L + 1), (x, 0.72, z), yawm(y), "Curb", "Concrete", group="Lots")
        add("Lot", "Block", (L, 0.3, L), (x, 0.74, z), yawm(y), "Pad", "Concrete", group="Lots")
for x, _, z in eco:
    add("EcoBorder", "Cylinder", (0.3, 2 * ECO_PAD + 1, 2 * ECO_PAD + 1), (x, 0.72, z), DISC, "Curb", "Concrete", group="Economy")
    add("EcoPad", "Cylinder", (0.3, 2 * ECO_PAD, 2 * ECO_PAD), (x, 0.74, z), DISC, "Pad", "Concrete", group="Economy")

# ===== 7. Sas des bulles : tube vitre qui traverse le dome, pose sur une plateforme =====
GX0, GX1 = R - 7, R + 16
add("GateTube", "Cylinder", (GX1 - GX0, 2 * GATE_RT, 2 * GATE_RT), ((GX0 + GX1) / 2, GATE_Y, 0), IDENT, "Glass", "SmoothPlastic", 0.82, group="Gate")
add("GateDeck", "Block", (GX1 + 1 - (R - 12), 0.4, 8), ((GX1 + 1 + R - 12) / 2, 0.9, 0), IDENT, "Path", "Pavement", group="Gate")
add("GatePlinth", "Block", (GX1 + 2 - (R - 0.2), 3.5, 2 * (R + 2) * math.sin(rad(10))), ((GX1 + 2 + R - 0.2) / 2, -1.3, 0), IDENT, "Metal", "Metal", collide=True, group="Gate")
add("GatePier", "Block", (GX1 + 2 - (R + 7), 6, 14), ((GX1 + 2 + R + 7) / 2, -6, 0), IDENT, "MetalDark", "DiamondPlate", group="Gate")
def tube_ring(name, xf, rr, thick, color, mat, n=24):
    pts = []
    for k in range(n + 1):
        a = k * 2 * math.pi / n
        y, z = GATE_Y + rr * math.sin(a), rr * math.cos(a)
        pts.append((xf(y, z), y, z))
    for k in range(n): seg(name, pts[k], pts[k + 1], thick, color, mat, "Gate")
RT = GATE_RT + 0.4
tube_ring("GateMouth", lambda y, z: GX0, RT, 1.0, "Brass", "Metal")
tube_ring("GateCollar", lambda y, z: math.sqrt(max(0, R * R - y * y - z * z)), RT + 0.2, 1.6, "Brass", "Metal")
tube_ring("GateRing", lambda y, z: R + 8, RT, 0.9, "Metal", "Metal")
tube_ring("GatePortal", lambda y, z: GX1, RT + 0.3, 1.8, "Brass", "Metal")
tube_ring("GateGlow", lambda y, z: GX1 + 0.6, RT - 0.2, 0.5, "Trim", "Neon")
add("GateMembrane", "Cylinder", (0.25, 2 * GATE_RT - 0.4, 2 * GATE_RT - 0.4), (GX1 + 0.5, GATE_Y, 0), IDENT, "Trim", "Neon", 0.7,
    light={"Kind": "PointLight", "Range": 20, "Brightness": 0.9}, group="Gate")
add("LandingPad", "Cylinder", (0.3, 12, 12), (LAND, 0.84, 0), DISC, "Pad", "Concrete", group="Gate")
add("LandingRing", "Cylinder", (0.25, 13, 13), (LAND, 0.8, 0), DISC, "Trim", "Neon", 0.3, group="Gate")

# ===== 8. Verdure : collines (Terrain), arbres, massifs, lampadaires =====
hills = []
for bis in BISECT:
    x, _, z = polar(R - 13, bis)
    hills.append([round(x, 2), -5, round(z, 2), 8.5]); circle("Hill", x, z, 7.2, "hill")
def tree(x, z, h, kind):
    a = (x * 7 + z * 3) % 90
    add("Trunk", "Block", (1.3, h, 1.3), (x, h / 2 + 0.4, z), yawm(rad(a)), "Trunk", "Wood", group="Green")
    leaf = ("Leaf", "LeafLight", "LeafDark")[kind % 3]
    add("Canopy", "Block", (6, 3.2, 6), (x, h + 1.2, z), yawm(rad(a)), leaf, "Grass", group="Green")
    add("CanopyTop", "Block", (4, 2.4, 4), (x, h + 3.8, z), yawm(rad(a + 45)), leaf, "Grass", group="Green")
trees, k = [], 0
for a in range(0, 360, 3):
    if min(a, 360 - a) < 16: continue
    x, _, z = polar(R - 8.5, a)
    if any(math.hypot(x - tx, z - tz) < 10 for tx, tz in trees): continue
    s = ("rect", "Tree", (x, z, 0, 6.4, 6.4), "tree")
    if all(not inside(o, px, pz) for px, pz in samples(s) for o in shapes) and not any(
            abs(-x * math.sin(rad(av)) + z * math.cos(rad(av))) < AVE_W / 2 + 4 and x * math.cos(rad(av)) + z * math.sin(rad(av)) > 0 for av in AVENUES):
        trees.append((x, z)); shapes.append(s); tree(x, z, 6 + (k % 3) * 1.5, k); k += 1
for i, bis in enumerate(BISECT):   # jardins de l'anneau interieur
    for o in (-16, 16):
        x, _, z = polar(23.5, bis + o)
        s = ("rect", "Bush", (x, z, 0, 4.6, 4.6), "tree")
        if free(s, 0.6, ["lot", "decor"]):
            shapes.append(s)
            if i % 2 == 0: tree(x, z, 4.5, i + (o > 0))
            else:
                add("Bush", "Block", (4, 2.2, 4), (x, 1.5, z), yawm(rad(bis)), "LeafDark", "Grass", group="Green")
                add("Flowers", "Block", (3, 0.6, 3), (x, 2.8, z), yawm(rad(bis + 45)), "Flower" if o > 0 else "FlowerY", "Grass", group="Green")
for av in AVENUES:                 # lampadaires
    for r in (24, 44, 62):
        if av == 0 and r == 62: continue
        for side in (-1, 1):
            x = r * math.cos(rad(av)) - side * (AVE_W / 2 + 0.9) * math.sin(rad(av))
            z = r * math.sin(rad(av)) + side * (AVE_W / 2 + 0.9) * math.cos(rad(av))
            if not any(inside(o, x, z, 0.5) for o in shapes):
                shapes.append(("rect", "Lamp", (x, z, 0, 0.8, 0.8), "lamp"))
                add("LampPost", "Block", (0.5, 5.6, 0.5), (x, 3.2, z), None, "MetalDark", "Metal", group="Lamps")
                add("LampHead", "Block", (1.1, 1.1, 1.1), (x, 6.4, z), None, "FlowerY", "Neon", 0.1, group="Lamps")

# ===== 9. Controles =====
def check():
    errs = []
    for s in shapes:
        if s[3] == "lot" and any(on_road(x, z, 0.05) for x, z in samples(s)): errs.append("lot sur une rue %s" % ([round(v, 1) for v in s[2][:2]],))
    for i, s in enumerate(shapes):
        for o in shapes[i + 1:]:
            if any(inside(o, x, z) for x, z in samples(s, 1.0)):
                errs.append("chevauchement %s / %s a %s" % (s[1], o[1], [round(v, 1) for v in s[2][:2]]))
    for p in parts:
        if p["Group"] in ("Dome", "Socle", "Gate") or p["Name"] == "Ground": continue
        x, y, z = p["Pos"]
        if p["Shape"] == "Cylinder":
            top, rr = y + p["Size"][0] / 2, (p["Size"][1] / 2 if p["Size"][1] > 30 else math.hypot(x, z) + p["Size"][1] / 2)
        else:
            rt, bk = p["Rot"][0], p["Rot"][2]
            hx, hz = p["Size"][0] / 2, p["Size"][2] / 2
            top = y + p["Size"][1] / 2
            rr = max(math.hypot(x + sx * hx * rt[0] + sz * hz * bk[0], z + sx * hx * rt[2] + sz * hz * bk[2]) for sx in (-1, 1) for sz in (-1, 1))
        if rr * rr + top * top > (R - 0.5) ** 2: errs.append("depasse du dome : %s" % p["Name"])
    return errs
errs = check()
if errs:
    print("\n".join(sorted(set(errs))[:40])); sys.exit("PLAN INVALIDE")

# relief exterieur (talus sable/roche autour du socle, raccord au fond a y = -2)
STEP, cells = 4, []
for xi in range(-112, 113, STEP):
    for zi in range(-112, 113, STEP):
        r = math.hypot(xi, zi)
        if not (R + 9 <= r <= R + 26) or (xi > 0 and abs(zi) < 14): continue
        a = math.degrees(math.atan2(zi, xi))
        h = round(-2 + 3.6 * (1 - (r - R - 9) / 17) + 0.7 * math.sin(rad(a) * 5), 2)
        if h > -1.6: cells.append([xi, zi, h, "R" if r < R + 13 else "S"])

layout = {
    "Slots": slots, "Yaws": yaws, "House": HOUSE, "EconomyPads": eco,
    "Buildings": {"Restaurant": eco[1], "Chantier": eco[3], "Labo": eco[5]},
    "CivSpots": [eco[i] for i in (7, 9, 0, 2, 4, 6)],
    "DecorSpots": decor,
    "Gate": {"Outside": [round(GX1 + 18, 2), GATE_Y, 0], "Door": [round(GX1 + 0.5, 2), GATE_Y, 0], "Inside": [LAND, 3.0, 0]},
}
manifest = {"Radius": R, "Parts": parts, "Layout": layout, "Hills": hills, "Relief": {"Step": STEP, "Cells": cells}}

def lua(v):
    if isinstance(v, dict):
        keys = sorted(v.keys(), key=lambda k: (isinstance(k, int), str(k)))
        return "{ " + ", ".join(("[%d]" % k if isinstance(k, int) else k) + " = " + lua(v[k]) for k in keys) + " }"
    if isinstance(v, (list, tuple)): return "{" + ",".join(lua(x) for x in v) + "}"
    if isinstance(v, bool): return "true" if v else "false"
    if v is None: return "nil"
    if isinstance(v, str): return "\"%s\"" % v
    if isinstance(v, float) and v == int(v): return str(int(v))
    return repr(v)
with open(os.path.join(HERE, "terrarium_manifest.json"), "w", encoding="utf-8") as f: json.dump(manifest, f, indent=1)
L = ["-- GENERE par sources/terrarium/build_terrarium.py (modele Blender du terrarium P5.3). Ne pas modifier a la main.",
     "-- Coordonnees locales Roblox autour du centre du sol interieur d'une parcelle (Config.Plots) ; sas des bulles vers +X.",
     "return {", "\tRadius = %s," % lua(R), "\tLayout = %s," % lua(layout), "\tHills = %s," % lua(hills),
     "\tRelief = { Step = %d, Cells = {" % STEP] + ["\t\t" + lua(c) + "," for c in cells] + ["\t} },", "\tParts = {"] + \
    ["\t\t" + lua(p) + "," for p in parts] + ["\t},", "}"]
with open(os.path.join(REPO, "src", "shared", "TerrariumData.luau"), "w", encoding="utf-8", newline="\n") as f: f.write("\n".join(L) + "\n")
print("OK parts", len(parts), "arbres", len(trees), "relief", len(cells), "places", {d: len(v) for d, v in slots.items()})

# ===== Scene Blender =====
try:
    import bpy, bmesh
    from mathutils import Matrix, Vector
except ImportError:
    sys.exit(0)
def lin(c):
    c = c / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
root = bpy.data.collections.new("COL_Terrarium"); scene.collection.children.link(root)
groups, mats = {}, {}
def material(p):
    key = (tuple(p["Color"]), p["Material"], p["Transparency"])
    if key in mats: return mats[key]
    m = bpy.data.materials.new("M_%s_%d_%d_%d" % (p["Material"], *p["Color"])); m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF"); col = [lin(c) for c in p["Color"]] + [1]
    b.inputs["Base Color"].default_value = col
    if p["Material"] == "Neon":
        b.inputs["Emission Color"].default_value = col; b.inputs["Emission Strength"].default_value = 3
    if p["Material"] in ("Metal", "DiamondPlate"):
        b.inputs["Metallic"].default_value = 0.8; b.inputs["Roughness"].default_value = 0.35
    if p["Transparency"] > 0:
        b.inputs["Alpha"].default_value = 1 - p["Transparency"]
        try: m.surface_render_method = "BLENDED"
        except Exception: pass
    mats[key] = m
    return m
def geom(shape, size):
    bm = bmesh.new(); sx, sy, sz = size
    if shape == "Block":
        bmesh.ops.create_cube(bm, size=1); bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=bm.verts)
    elif shape == "Ball":
        bmesh.ops.create_uvsphere(bm, u_segments=32, v_segments=16, radius=0.5); bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=bm.verts)
    elif shape == "Cylinder":
        bmesh.ops.create_cone(bm, cap_ends=True, segments=48, radius1=0.5, radius2=0.5, depth=1)
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.pi / 2, 3, "Y"))
        bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=bm.verts)
    elif shape == "Wedge":
        v = [bm.verts.new(c) for c in [(-sx/2, -sy/2, -sz/2), (sx/2, -sy/2, -sz/2), (sx/2, -sy/2, sz/2), (-sx/2, -sy/2, sz/2), (-sx/2, sy/2, sz/2), (sx/2, sy/2, sz/2)]]
        for f in ((0, 1, 2, 3), (3, 2, 5, 4), (0, 4, 5, 1), (0, 3, 4), (1, 5, 2)): bm.faces.new([v[i] for i in f])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("mesh"); bm.to_mesh(me); bm.free()
    return me
C = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
def link(ob, g):
    if g not in groups:
        col = bpy.data.collections.new("COL_" + g); root.children.link(col); groups[g] = col
    groups[g].objects.link(ob)
for p in parts:
    me = geom(p["Shape"], p["Size"]); me.materials.append(material(p))
    ob = bpy.data.objects.new(p["Name"], me); r = p["Rot"]
    ob.matrix_world = C @ Matrix(((r[0][0], r[1][0], r[2][0], p["Pos"][0]), (r[0][1], r[1][1], r[2][1], p["Pos"][1]),
                                  (r[0][2], r[1][2], r[2][2], p["Pos"][2]), (0, 0, 0, 1)))
    link(ob, p["Group"])
hm = material({"Color": [112, 196, 92], "Material": "Grass", "Transparency": 0})
for x, yc, z, rr in hills:
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=12, radius=rr)
    me = bpy.data.meshes.new("hill"); bm.to_mesh(me); bm.free(); me.materials.append(hm)
    ob = bpy.data.objects.new("Hill", me); ob.location = (x, -z, yc); link(ob, "Relief")
rm = material({"Color": [190, 178, 140], "Material": "Sand", "Transparency": 0})
bm = bmesh.new()
for x, z, h, _ in cells:
    bm.faces.new([bm.verts.new((x + dx, -(z + dz), h)) for dx, dz in ((-2, -2), (2, -2), (2, 2), (-2, 2))])
me = bpy.data.meshes.new("talus"); bm.to_mesh(me); bm.free(); me.materials.append(rm)
link(bpy.data.objects.new("Talus_Terrain", me), "Relief")
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); sun.data.energy = 3.2
sun.rotation_euler = (0.6, 0.25, 0.8); scene.collection.objects.link(sun)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scene.collection.objects.link(cam); scene.camera = cam
scene.world = bpy.data.worlds.new("W"); scene.world.color = (0.05, 0.22, 0.32)
eng = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
scene.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in eng else "BLENDER_EEVEE"
scene.render.resolution_x, scene.render.resolution_y = 1280, 800
os.makedirs(OUT_BLEND_DIR, exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT_BLEND_DIR, "Terrarium.blend"))
def shot(name, loc, target, lens=35):
    cam.location = Vector(loc); cam.data.lens = lens
    cam.rotation_euler = (Vector(target) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = os.path.join(OUT_BLEND_DIR, name); bpy.ops.render.render(write_still=True)
shot("rendu_vue34.png", (170, -150, 120), (0, 0, 5))
shot("rendu_dessus.png", (0, -1, 230), (0, 0, 0), 30)
shot("rendu_sas.png", (125, -45, 22), (80, 0, 8))
shot("rendu_interieur.png", (-30, 20, 14), (40, -30, 2), 24)
print("BLEND OK")
