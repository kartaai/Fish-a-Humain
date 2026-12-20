# Fish a Human! · Ile tropicale de depart, construite dans Blender (scene "IleTropicale").
# Fidele a l'image de reference (sources/ile/reference.jpg) : plage, ponton, parasols, restaurant, opticien,
# place fleurie, maisons crepi creme a toits orange et volets turquoise, cabinet d'architecte vitre, atelier en bois,
# ferme et potager, observatoire sur la colline, palmiers, rochers, eau turquoise.
# Unites : 1 unite Blender = 1 stud. Blender X = Roblox X, Blender Y = Roblox -Z, Blender Z = Roblox Y (hauteur absolue).
# Origine locale de l'ile = Roblox (ORIGIN_X, 0, 0). La surface de l'eau est a z = 8, la plage a z = 10.
# Sorties : sol (carte de hauteurs -> Terrain Roblox), decor statique (maillages par couleur), prototypes animes
# avec squelettes (palmier, parasol, store, telescope, enseigne, porte) + leurs instances, volumes de collision.
# Lancement dans Blender : exec(open(r"...\build_ile.py").read())
import bpy, bmesh, math, json, os, random
from mathutils import Vector, Matrix

ORIGIN_X = 75
EXPORT = globals().get("EXPORT", False)
OUT = r"C:\AI\ile-tropicale"
rng = random.Random(20261221)

# ---------------- Palette (couleurs de l'image) et materiaux Roblox ----------------
PAL = {
    "Sand": ((238, 210, 160), "Sand"), "SandWet": ((215, 185, 135), "Sand"),
    "Grass": ((115, 180, 65), "Grass"), "GrassDark": ((70, 145, 55), "Grass"),
    "Rock": ((150, 150, 145), "Slate"), "RockDark": ((115, 115, 112), "Slate"),
    "Paving": ((228, 200, 160), "Pavement"), "Stone": ((185, 170, 150), "Cobblestone"),
    "Wall": ((247, 234, 208), "SmoothPlastic"), "WallWhite": ((248, 248, 244), "SmoothPlastic"),
    "Roof": ((232, 112, 48), "SmoothPlastic"), "RoofDark": ((196, 84, 38), "SmoothPlastic"),
    "Teal": ((38, 172, 172), "SmoothPlastic"), "TealLight": ((90, 210, 205), "SmoothPlastic"),
    "Wood": ((168, 108, 58), "WoodPlanks"), "WoodDark": ((112, 72, 40), "Wood"),
    "Glass": ((165, 215, 235), "Glass"), "WindowDark": ((60, 90, 110), "Glass"),
    "Red": ((222, 54, 50), "SmoothPlastic"), "White": ((250, 250, 248), "SmoothPlastic"),
    "Pink": ((238, 105, 170), "SmoothPlastic"), "Magenta": ((205, 60, 150), "SmoothPlastic"),
    "Yellow": ((250, 212, 70), "SmoothPlastic"), "Blue": ((35, 85, 200), "SmoothPlastic"),
    "Leaf": ((58, 158, 58), "SmoothPlastic"), "LeafLight": ((112, 200, 72), "SmoothPlastic"),
    "Trunk": ((150, 108, 68), "Wood"), "Coconut": ((110, 75, 40), "SmoothPlastic"),
    "Dark": ((52, 52, 58), "Metal"), "Metal": ((160, 165, 170), "Metal"),
    "Lamp": ((255, 225, 140), "Neon"), "Soil": ((120, 80, 48), "Ground"),
    "Veg": ((85, 175, 60), "SmoothPlastic"), "Orange": ((245, 150, 40), "SmoothPlastic"),
    "Water": ((70, 215, 215), "Glass"),
}

def material(key):
    name = "FAH_" + key
    m = bpy.data.materials.get(name)
    if not m:
        m = bpy.data.materials.new(name)
        c = PAL[key][0]
        m.diffuse_color = (c[0] / 255, c[1] / 255, c[2] / 255, 1)
        m.use_nodes = True
        bsdf = m.node_tree.nodes.get("Principled BSDF")
        if bsdf:
            # couleurs sRGB -> lineaires pour le rendu
            lin = [((v / 255 + 0.055) / 1.055) ** 2.4 for v in c]
            bsdf.inputs["Base Color"].default_value = (lin[0], lin[1], lin[2], 1)
            bsdf.inputs["Roughness"].default_value = 0.15 if key in ("Glass", "WindowDark", "Water") else 0.75
            if key == "Lamp":
                bsdf.inputs["Emission Color"].default_value = (lin[0], lin[1], lin[2], 1)
                bsdf.inputs["Emission Strength"].default_value = 3.0
            if key in ("Glass", "Water"):
                bsdf.inputs["Alpha"].default_value = 0.55
    return m

# ---------------- Scene et collections ----------------
scn = bpy.data.scenes.get("IleTropicale") or bpy.data.scenes.new("IleTropicale")
for o in list(scn.objects):
    bpy.data.objects.remove(o, do_unlink=True)
for c in list(scn.collection.children):
    scn.collection.children.unlink(c)

def coll(name):
    c = bpy.data.collections.get(name) or bpy.data.collections.new(name)
    if c.name not in scn.collection.children:
        scn.collection.children.link(c)
    for o in list(c.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    return c

C_GROUND, C_STATIC, C_PROTO, C_ANIM, C_PHYS, C_RENDER = (coll(n) for n in (
    "COL_Ile_Sol", "COL_Ile_Statique", "COL_Ile_Prototypes", "COL_Ile_Anime", "COL_Ile_Physique", "COL_Ile_Rendu"))

# ---------------- Accumulateur de geometrie : un maillage par (groupe, couleur) ----------------
GEO = {}

def zone_of(group):
    return "Plage" if group == "Beach" else ("Nature" if group == "Nature" else "Village")

def bm_for(group, color):
    k = (zone_of(group), color)
    if k not in GEO:
        GEO[k] = bmesh.new()
    return GEO[k]

def W(x, y, z):  # local ile -> coordonnees Blender (on garde l'origine Blender = origine locale de l'ile)
    return Vector((x, y, z))

def mat_of(loc, rz=0.0, size=(1, 1, 1), rx=0.0, ry=0.0):
    return (Matrix.Translation(Vector(loc)) @ Matrix.Rotation(rz, 4, "Z") @ Matrix.Rotation(ry, 4, "Y")
            @ Matrix.Rotation(rx, 4, "X") @ Matrix.Diagonal((size[0], size[1], size[2], 1)))

def box(g, col, loc, size, rz=0.0, rx=0.0, ry=0.0, bm=None):
    bm = bm or bm_for(g, col)
    bmesh.ops.create_cube(bm, size=1.0, matrix=mat_of(loc, rz, size, rx, ry))

def cyl(g, col, loc, r, h, seg=12, rz=0.0, rx=0.0, ry=0.0, r2=None, bm=None):
    bm = bm or bm_for(g, col)
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r, radius2=r if r2 is None else r2,
                          depth=h, matrix=mat_of(loc, rz, (1, 1, 1), rx, ry))

def ball(g, col, loc, rad, seg=10, rz=0.0, bm=None):
    bm = bm or bm_for(g, col)
    rad = rad if isinstance(rad, (tuple, list)) else (rad, rad, rad)
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=max(6, seg // 2 + 1), radius=1.0, matrix=mat_of(loc, rz, rad))

def poly(g, col, verts, faces, bm=None):
    bm = bm or bm_for(g, col)
    vs = [bm.verts.new(Vector(v)) for v in verts]
    for f in faces:
        try:
            bm.faces.new([vs[i] for i in f])
        except ValueError:
            pass

def gable(g, col, cx, cy, base_z, w, d, h, rz, over=1.2, gcol=None):
    """Toit a deux pans : faitage le long de l'axe local Y (profondeur d), pignons face +-Y."""
    hw, hd = w / 2 + over, d / 2 + over
    T = Matrix.Translation((cx, cy, base_z)) @ Matrix.Rotation(rz, 4, "Z")
    P = [T @ Vector(p) for p in ((-hw, -hd, 0), (hw, -hd, 0), (0, -hd, h), (-hw, hd, 0), (hw, hd, 0), (0, hd, h))]
    t = 0.6  # epaisseur des pans
    P2 = [p + Vector((0, 0, t)) for p in P]
    poly(g, col, P + P2, [(0, 2, 5, 3), (1, 4, 5, 2), (6, 9, 11, 8), (7, 8, 11, 10), (0, 3, 9, 6), (1, 7, 10, 4), (0, 6, 8, 2), (1, 2, 8, 7),
                          (3, 5, 11, 9), (4, 10, 11, 5)])
    # pignons (murs triangulaires) dans la couleur des murs
    if gcol:
        hw2, hd2 = w / 2, d / 2 - 0.05
        Q = [T @ Vector(p) for p in ((-hw2, -hd2, 0), (hw2, -hd2, 0), (0, -hd2, h - 0.4), (-hw2, hd2, 0), (hw2, hd2, 0), (0, hd2, h - 0.4))]
        poly(g, gcol, Q, [(0, 1, 2), (3, 5, 4)])

def L(cx, cy, rz):
    """Repere local d'un batiment : renvoie f(x, y, z) -> point monde."""
    c, s = math.cos(rz), math.sin(rz)
    return lambda x, y, z: (cx + x * c - y * s, cy + x * s + y * c, z)

# ---------------- Sol : fonction de hauteur et materiau (source unique pour Blender et Roblox) ----------------
BEACH_TOP, VILLAGE_TOP, TERRACE_TOP, HILL_TOP = 10.0, 12.0, 16.0, 22.0
RX, RY = 82.0, 104.0
HILL = (52.0, -50.0, 15.0)

def shore_x(y):  # ligne de rivage de la plage (face a l'ouest, cote peche)
    return -76 + 5 * math.sin(y / 17.0) + 3 * math.sin(y / 7.0 + 1.3)

def rim(x, y):  # distance normalisee au bord de l'ile (1 = bord), avec bord irregulier
    a = math.atan2(y / RY, x / RX)
    wob = 1 + 0.06 * math.sin(a * 5 + 0.7) + 0.035 * math.sin(a * 11 + 2.1)
    return math.sqrt((x / RX) ** 2 + (y / RY) ** 2) / wob

SEA_FLOOR = -170  # fond de l'ocean du jeu (Config.Ocean.Floor = -168)

def ground(x, y):
    """Renvoie (hauteur, materiau). Plage plate a 10 cote ouest, village a 12, terrasses a 16, colline a 22."""
    d = rim(x, y)
    front = x < -44
    if front and abs(y) < 92:
        sx = shore_x(y)
        if x >= sx:
            h = BEACH_TOP
            if d > 1.02:
                h = BEACH_TOP - (d - 1.02) * 60
            return max(h, SEA_FLOOR), "Sand"
        dist = sx - x  # pente douce sous l'eau puis talus jusqu'au fond
        h = BEACH_TOP - dist * 0.45 if dist < 20 else 1 - (dist - 20) * 2.4
        h = min(h, VILLAGE_TOP - max(d - 1.0, 0) * 140)  # raccord continu avec le talus rocheux des cotes
        return max(h, SEA_FLOOR), ("Sand" if h > -6 else "SandWet")
    if d > 1.0:
        return max(VILLAGE_TOP - (d - 1.0) * 140, SEA_FLOOR), "Rock"
    if x < 26:
        h, m = VILLAGE_TOP, "Grass"
    else:
        h, m = TERRACE_TOP, "Grass"
    hx, hy, hr = HILL
    dh = math.hypot(x - hx, y - hy)
    if dh < hr:
        h, m = HILL_TOP, "Grass"
    elif dh < hr + 6:
        h = max(h, HILL_TOP - (dh - hr) * (HILL_TOP - h) / 6)
    if d > 0.9:  # rebord rocheux
        m = "Rock"
        h += (d - 0.9) * 25
    return h, m

PATHS = [  # (x0, y0, x1, y1, largeur) : allees pavees
    (-46, 0, 26, 0, 9), (-20, -40, -20, 44, 6), (-20, 40, -46, 46, 5), (-20, -40, -46, -44, 5),
    (10, 0, 10, 52, 5), (10, 0, 10, -44, 5), (26, 0, 40, 0, 6), (40, 0, 40, 46, 4), (40, 0, 40, -30, 4),
]
PLAZA = (-14.0, 0.0, 15.0)

def on_path(x, y):
    if math.hypot(x - PLAZA[0], y - PLAZA[1]) < PLAZA[2]:
        return True
    for x0, y0, x1, y1, w in PATHS:
        vx, vy = x1 - x0, y1 - y0
        L2 = vx * vx + vy * vy
        t = max(0, min(1, ((x - x0) * vx + (y - y0) * vy) / L2))
        if math.hypot(x0 + t * vx - x, y0 + t * vy - y) < w / 2:
            return True
    return False

def ground_mat(x, y):
    h, m = ground(x, y)
    if m == "Grass" and on_path(x, y):
        m = "Paving"
    return h, m

# Maillage du sol (pas de 2) avec une couleur par face, et carte de hauteurs (pas de 4) pour Roblox
STEP = 2
X0, X1, Y0, Y1 = -200, 120, -140, 140
bmg = {}
for xi in range(int((X1 - X0) / STEP)):
    for yi in range(int((Y1 - Y0) / STEP)):
        x, y = X0 + xi * STEP, Y0 + yi * STEP
        cx, cy = x + STEP / 2, y + STEP / 2
        h0, m = ground_mat(cx, cy)
        if h0 <= -20:
            continue
        pts = [(x, y), (x + STEP, y), (x + STEP, y + STEP), (x, y + STEP)]
        key = m if m != "SandWet" else "SandWet"
        bm = bmg.setdefault(key, bmesh.new())
        vs = [bm.verts.new((px, py, ground(px, py)[0])) for px, py in pts]
        bm.faces.new(vs)

for key, bm in bmg.items():
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.01)
    me = bpy.data.meshes.new("Sol_" + key)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("Sol_" + key, me)
    ob.data.materials.append(material(key if key in PAL else "Sand"))
    ob["fah_role"] = "ground"
    C_GROUND.objects.link(ob)

HMAP_STEP = 4
hmap = {"step": HMAP_STEP, "x0": X0, "y0": Y0, "nx": int((X1 - X0) / HMAP_STEP) + 1, "ny": int((Y1 - Y0) / HMAP_STEP) + 1, "h": [], "m": []}
MCODE = {"Sand": "S", "SandWet": "W", "Grass": "G", "Rock": "R", "Paving": "P"}
for xi in range(hmap["nx"]):
    for yi in range(hmap["ny"]):
        x, y = X0 + xi * HMAP_STEP, Y0 + yi * HMAP_STEP
        h, m = ground_mat(x, y)
        hmap["h"].append(round(h, 1))
        hmap["m"].append(MCODE.get(m, "G"))

# ---------------- Volumes de collision (boites invisibles dans Roblox) ----------------
PHYS = []

def phys(name, loc, size, rz=0.0):
    PHYS.append({"name": name, "pos": [round(v, 2) for v in loc], "size": [round(v, 2) for v in size], "rz": round(rz, 4)})
    me = bpy.data.meshes.new("PHYS_" + name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0, matrix=mat_of(loc, rz, size))
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("PHYS_" + name, me)
    ob.display_type = "WIRE"
    ob.hide_render = True
    C_PHYS.objects.link(ob)

# ---------------- Instances animees (prototypes avec squelette) ----------------
INST = []

def inst(kind, loc, rz=0.0, scale=1.0, extra=None):
    d = {"kind": kind, "pos": [round(v, 2) for v in loc], "rz": round(rz, 4), "scale": round(scale, 3)}
    if extra:
        d.update(extra)
    INST.append(d)

# ---------------- Elements de batiments ----------------
def window(g, P, x, y, z, rz, w=2.6, h=3.2, flowers=True):
    """Fenetre sur la facade avant (normale locale -X) : vitre sombre, cadre blanc, volets turquoise, jardiniere fleurie."""
    box(g, "WindowDark", P(x - 0.05, y, z), (0.3, w, h), rz)
    box(g, "White", P(x - 0.1, y, z - h / 2 - 0.15), (0.5, w + 0.6, 0.3), rz)
    for s in (-1, 1):
        box(g, "Teal", P(x - 0.2, y + s * (w / 2 + 0.75), z), (0.25, 1.3, h + 0.2), rz)
    if flowers:
        box(g, "Wood", P(x - 0.55, y, z - h / 2 - 0.6), (0.9, w + 0.4, 0.7), rz)
        for k in range(4):
            ball(g, "Pink" if k % 2 == 0 else "Magenta", P(x - 0.7, y - w / 2 + 0.3 + k * (w - 0.6) / 3, z - h / 2 - 0.05), 0.55, 6, rz)

def door_slot(g, P, x, y, z0, rz, color="Teal"):
    """Encadrement de porte ; la porte elle-meme est une instance animee (s'ouvre devant les PNJ)."""
    box(g, "White", P(x - 0.1, y, z0 + 3.4), (0.4, 4.4, 7.0), rz)
    box(g, "WindowDark", P(x - 0.12, y, z0 + 3.2), (0.42, 3.4, 6.4), rz)
    hx, hy, hz = P(x - 0.35, y - 1.7, z0)
    inst("Door", (hx, hy, hz), rz, 1.0, {"color": color})

def house(name, cx, cy, rz, w=14, d=12, floors=2, z0=VILLAGE_TOP, balcony=False, roof="Roof", wall="Wall"):
    """Maison crepi creme, toit orange a deux pans, volets turquoise. Facade (porte) cote local -X."""
    g = name
    P = L(cx, cy, rz)
    H = floors * 7.0
    box(g, "Stone", P(0, 0, z0 + 0.4), (w + 0.8, d + 0.8, 0.8), rz)
    box(g, wall, P(0, 0, z0 + H / 2), (w, d, H), rz)
    # corniche et toit (faitage parallele a la facade)
    box(g, "White", P(0, 0, z0 + H + 0.2), (w + 0.6, d + 0.6, 0.4), rz)
    gable(g, roof, *P(0, 0, 0)[:2], z0 + H + 0.4, d, w, 5.5, rz + math.pi / 2, 1.3, wall)
    # cheminee
    box(g, wall, P(w * 0.2, d * 0.28, z0 + H + 5.0), (1.8, 1.8, 4.0), rz)
    box(g, "RoofDark", P(w * 0.2, d * 0.28, z0 + H + 7.1), (2.3, 2.3, 0.5), rz)
    fx = -w / 2
    door_slot(g, P, fx, -d * 0.18 if d > 10 else 0, z0, rz)
    for f in range(floors):
        zc = z0 + 3.9 + f * 7.0
        ys = (d * 0.22,) if f == 0 else (-d * 0.25, d * 0.25)
        for yy in ys:
            window(g, P, fx, yy, zc, rz)
        # fenetres laterales
        for s in (-1, 1):
            box(g, "WindowDark", P(0, s * (d / 2 + 0.05), zc), (2.4, 0.3, 3.0), rz)
            for t in (-1, 1):
                box(g, "Teal", P(t * 1.95, s * (d / 2 + 0.2), zc), (1.2, 0.25, 3.2), rz)
    if balcony and floors > 1:
        zb = z0 + 7.0
        box(g, "Wood", P(fx - 1.4, 0, zb), (2.8, d * 0.7, 0.4), rz)
        for k in range(9):
            box(g, "White", P(fx - 2.7, -d * 0.35 + k * d * 0.7 / 8, zb + 1.0), (0.25, 0.25, 2.0), rz)
        box(g, "White", P(fx - 2.7, 0, zb + 2.0), (0.35, d * 0.7, 0.3), rz)
        for k in range(5):
            ball(g, "Pink" if k % 2 else "Magenta", P(fx - 2.5, -d * 0.3 + k * d * 0.15, zb + 2.4), 0.7, 6, rz)
    # fleurs grimpantes (bougainvillier) en facade
    for k in range(6):
        ball(g, "Magenta" if k % 2 else "Pink", P(fx - 0.6, d / 2 - 0.8, z0 + 1.5 + k * 1.6), (0.9, 1.1, 0.9), 6, rz)
    ball(g, "Leaf", P(fx - 0.7, d / 2 - 0.5, z0 + 1.0), (1.1, 1.4, 1.3), 6, rz)
    phys(name, (cx, cy, z0 + (H + 5) / 2), (w, d, H + 5), rz)

def restaurant(cx, cy, rz):
    g = "Restaurant"
    P = L(cx, cy, rz)
    w, d, H, z0 = 14, 20, 7.5, VILLAGE_TOP
    box(g, "Stone", P(0, 0, z0 + 0.4), (w + 0.8, d + 0.8, 0.8), rz)
    box(g, "Wall", P(0, 0, z0 + H / 2), (w, d, H), rz)
    box(g, "White", P(0, 0, z0 + H + 0.2), (w + 0.6, d + 0.6, 0.4), rz)
    gable(g, "Roof", cx, cy, z0 + H + 0.4, d, w, 5.0, rz + math.pi / 2, 1.3, "Wall")
    fx = -w / 2
    door_slot(g, P, fx, 0, z0, rz)
    for yy in (-6.0, 6.0):
        box(g, "WindowDark", P(fx - 0.05, yy, z0 + 3.6), (0.3, 4.4, 4.0), rz)
        box(g, "White", P(fx - 0.1, yy, z0 + 1.4), (0.5, 4.8, 0.3), rz)
    # enseigne ronde (couverts) au-dessus de la porte
    cyl(g, "WoodDark", P(fx - 0.4, 0, z0 + H + 2.4), 2.2, 0.4, 16, rz, 0, math.pi / 2)
    cyl(g, "White", P(fx - 0.62, 0, z0 + H + 2.4), 1.7, 0.1, 16, rz, 0, math.pi / 2)
    box(g, "WoodDark", P(fx - 0.7, -0.5, z0 + H + 2.4), (0.1, 0.25, 2.2), rz)
    box(g, "WoodDark", P(fx - 0.7, 0.5, z0 + H + 2.4), (0.1, 0.25, 2.2), rz)
    # store raye (instance animee) et terrasse
    sx, sy, sz = P(fx - 0.3, 0, z0 + 6.0)
    inst("Awning", (sx, sy, sz), rz, 1.0, {"width": d - 1, "colors": ["Red", "White"]})
    hx, hy, hz = P(fx - 10.5, d / 2 - 1, z0)
    inst("Sign", (hx, hy, hz + 0.01), rz, 1.0, {"icon": "Restaurant"})
    for i, (tx, ty) in enumerate(((-12, -6), (-12, 2), (-18, -2), (-18, 6))):
        px, py, _ = P(fx + tx + 7, ty, 0)
        z0 = ground(px, py)[0]
        cyl(g, "WoodDark", (px, py, z0 + 1.5), 0.25, 3.0, 8)
        cyl(g, "White", (px, py, z0 + 3.0), 1.6, 0.25, 14)
        cyl(g, "WoodDark", (px, py, z0 + 0.1), 0.9, 0.2, 10)
        for k in range(4):
            a = k * math.pi / 2 + 0.3
            box(g, "Wood", (px + math.cos(a) * 2.4, py + math.sin(a) * 2.4, z0 + 1.0), (1.2, 1.2, 0.3), a)
            box(g, "Wood", (px + math.cos(a) * 2.9, py + math.sin(a) * 2.9, z0 + 2.0), (0.25, 1.2, 1.8), a)
            for s in (-1, 1):
                cyl(g, "Wood", (px + math.cos(a) * 2.4 + math.cos(a + math.pi / 2) * s * 0.45, py + math.sin(a) * 2.4 + math.sin(a + math.pi / 2) * s * 0.45, z0 + 0.45), 0.12, 0.9, 6)
        if i % 2 == 0:
            inst("Parasol", (px, py, z0 + 3.1), rng.uniform(0, 6.28), 0.75, {"colors": ["Red", "White"]})
    # muret de terrasse
    for yy in (-d / 2 - 2, d / 2 + 2):
        a, b, _ = P(fx - 10, yy, 0)
        box(g, "Stone", (a, b, BEACH_TOP + 0.7), (14, 0.8, 1.4), rz)
    phys("Restaurant", (cx, cy, VILLAGE_TOP + (H + 5) / 2), (w, d, H + 5), rz)

def optician(cx, cy, rz):
    g = "Optician"
    P = L(cx, cy, rz)
    w, d, H, z0 = 12, 14, 9, VILLAGE_TOP
    box(g, "Stone", P(0, 0, z0 + 0.4), (w + 0.8, d + 0.8, 0.8), rz)
    box(g, "WallWhite", P(0, 0, z0 + H / 2), (w, d, H), rz)
    box(g, "WallWhite", P(0, 0, z0 + H + 0.5), (w + 0.8, d + 0.8, 1.0), rz)
    box(g, "Teal", P(-w / 2 - 0.1, 0, z0 + H - 0.4), (0.3, d + 0.2, 0.6), rz)
    fx = -w / 2
    door_slot(g, P, fx, -3.5, z0, rz)
    box(g, "WindowDark", P(fx - 0.05, 2.5, z0 + 3.2), (0.3, 6.0, 4.4), rz)
    box(g, "White", P(fx - 0.15, 2.5, z0 + 0.9), (0.5, 6.4, 0.4), rz)
    # grand panneau lunettes bleues au-dessus de la vitrine
    box(g, "White", P(fx - 0.3, 0, z0 + H + 2.6), (0.4, 10.5, 4.0), rz)
    for s in (-1, 1):
        cyl(g, "Blue", P(fx - 0.55, s * 2.3, z0 + H + 2.6), 1.7, 0.3, 20, rz, 0, math.pi / 2)
        cyl(g, "White", P(fx - 0.72, s * 2.3, z0 + H + 2.6), 1.25, 0.1, 20, rz, 0, math.pi / 2)
    box(g, "Blue", P(fx - 0.6, 0, z0 + H + 3.1), (0.4, 1.4, 0.4), rz)
    sx, sy, sz = P(fx - 0.3, 2.5, z0 + 6.2)
    inst("Awning", (sx, sy, sz), rz, 1.0, {"width": 7.5, "colors": ["Teal", "TealLight"]})
    phys("Optician", (cx, cy, z0 + (H + 4) / 2), (w, d, H + 4), rz)

def architect(cx, cy, rz):
    """Cabinet d'architecte : grande facade vitree, toit vitre a deux pans, panneau bleu 'A'."""
    g = "Architect"
    P = L(cx, cy, rz)
    w, d, H, z0 = 14, 16, 9, VILLAGE_TOP
    box(g, "Stone", P(0, 0, z0 + 0.4), (w + 0.8, d + 0.8, 0.8), rz)
    box(g, "Wall", P(1.5, 0, z0 + H / 2), (w - 3, d, H), rz)
    fx = -w / 2
    box(g, "Glass", P(fx + 0.4, 0, z0 + H / 2), (0.4, d - 0.4, H), rz)
    for k in range(5):
        box(g, "Dark", P(fx + 0.2, -d / 2 + 0.2 + k * (d - 0.4) / 4, z0 + H / 2), (0.5, 0.35, H), rz)
    for z in (z0 + 0.2, z0 + H / 2, z0 + H):
        box(g, "Dark", P(fx + 0.2, 0, z), (0.5, d, 0.35), rz)
    gable(g, "Glass", cx, cy, z0 + H, w, d, 6.0, rz, 0.6)
    for k in range(5):
        a, b, _ = P(0, -d / 2 + k * d / 4, 0)
        gable(g, "Dark", a, b, z0 + H + 0.05, w, 0.3, 6.0, rz, 0.65)
    door_slot(g, P, fx + 0.2, -d / 2 + 3, z0, rz, "Dark")
    # panneau bleu 'A'
    box(g, "Blue", P(fx - 0.2, d / 2 + 0.9, z0 + 7.0), (0.5, 3.2, 3.6), rz)
    for s in (-1, 1):
        box(g, "White", P(fx - 0.5, d / 2 + 0.9 + s * 0.55, z0 + 7.0), (0.15, 0.35, 2.6), rz, s * 0.38)
    box(g, "White", P(fx - 0.5, d / 2 + 0.9, z0 + 6.7), (0.15, 1.0, 0.3), rz)
    # tables a dessin visibles derriere la vitre
    for k in (-1, 1):
        box(g, "Wood", P(fx + 3, k * 3.5, z0 + 2.4), (2.4, 3.6, 0.25), rz, 0, -0.3)
        box(g, "Dark", P(fx + 3, k * 3.5, z0 + 1.2), (0.25, 0.25, 2.4), rz)
    phys("Architect", (cx, cy, z0 + (H + 6) / 2), (w, d, H + 6), rz)

def workshop(cx, cy, rz):
    """Atelier de l'ouvrier : grange en bois, avant ouvert, etabli, caisses, roue dentee au pignon."""
    g = "Workshop"
    P = L(cx, cy, rz)
    w, d, H, z0 = 14, 18, 8, VILLAGE_TOP
    box(g, "Stone", P(0, 0, z0 + 0.4), (w + 0.8, d + 0.8, 0.8), rz)
    box(g, "Wood", P(1.5, 0, z0 + H / 2), (w - 3, d, H), rz)
    for k in range(4):
        box(g, "WoodDark", P(-w / 2 + 0.5, -d / 2 + 0.6 + k * (d - 1.2) / 3, z0 + H / 2), (0.9, 0.9, H), rz)
    box(g, "WoodDark", P(-w / 2 + 0.5, 0, z0 + H - 0.4), (1.0, d, 0.8), rz)
    gable(g, "WoodDark", cx, cy, z0 + H, d, w, 6.5, rz + math.pi / 2, 1.4, "Wood")
    # roue dentee sur le pignon avant
    gx, gy, gz = P(-w / 2 - 1.2, 0, z0 + H + 2.6)
    cyl(g, "Orange", (gx, gy, gz), 1.6, 0.4, 16, rz, 0, math.pi / 2)
    for k in range(8):
        a = k / 8 * 6.283
        tx, ty, tz = P(-w / 2 - 1.2, math.cos(a) * 1.9, z0 + H + 2.6 + math.sin(a) * 1.9)
        box(g, "Orange", (tx, ty, tz), (0.4, 0.6, 0.6), rz, a)
    cyl(g, "WoodDark", (gx, gy, gz), 0.6, 0.5, 10, rz, 0, math.pi / 2)
    # etabli, outils, caisses, tonneaux
    box(g, "Wood", P(-2, 0, z0 + 2.2), (3, 8, 0.4), rz)
    for s in (-1, 1):
        box(g, "WoodDark", P(-2, s * 3.5, z0 + 1.1), (2.6, 0.4, 2.2), rz)
    for i in range(6):
        bx, by, _ = P(-w / 2 - 3 - (i % 2) * 2.2, -d / 2 + 2 + i * 1.9, 0)
        box(g, "Wood", (bx, by, z0 + 1.0 + (i % 3 == 0) * 2.0), (2, 2, 2), rz + i * 0.2)
    for s in (-1, 1):
        bx, by, _ = P(-w / 2 - 2, s * (d / 2 + 2), 0)
        cyl(g, "WoodDark", (bx, by, z0 + 1.4), 1.1, 2.8, 12)
    hx, hy, hz = P(-w / 2 - 1.0, d / 2 + 1.2, z0)
    inst("Sign", (hx, hy, hz), rz, 1.0, {"icon": "Workshop"})
    # la porte de l'atelier est l'avant ouvert : point d'entree pour les PNJ
    inst("Door", P(-w / 2 + 0.2, -2.2, z0), rz, 1.0, {"color": "WoodDark", "open": True})
    phys("Workshop_back", P(1.5, 0, z0 + (H + 6) / 2), (w - 3, d, H + 6), rz)

def farm(cx, cy, rz):
    """Ferme : maison + potager cloture en rangs, epouvantail."""
    house("FarmHouse", cx, cy, rz, 13, 12, 1, TERRACE_TOP)
    g = "Farm"
    P = L(cx, cy, rz)
    z0 = TERRACE_TOP
    ox, oy = -4, -20  # potager devant / a cote de la maison
    gw, gd = 22, 18
    for i in range(6):
        rx_, ry_, _ = P(ox - gw / 2 + 2 + i * (gw - 4) / 5, oy, 0)
        box(g, "Soil", (rx_, ry_, z0 + 0.35), (2.2, gd - 3, 0.7), rz)
        for j in range(6):
            px, py, _ = P(ox - gw / 2 + 2 + i * (gw - 4) / 5, oy - gd / 2 + 2.5 + j * (gd - 5) / 5, 0)
            col = ("Veg", "LeafLight", "Orange", "Veg", "Red", "Leaf")[i]
            ball(g, col, (px, py, z0 + 1.2), (0.8, 0.8, 0.7), 6)
    # cloture en bois
    for side in range(4):
        for k in range(12):
            t = k / 11
            if side == 0:
                lx, ly = ox - gw / 2 + t * gw, oy - gd / 2
            elif side == 1:
                lx, ly = ox - gw / 2 + t * gw, oy + gd / 2
            elif side == 2:
                lx, ly = ox - gw / 2, oy - gd / 2 + t * gd
            else:
                if 0.4 < t < 0.6:
                    continue
                lx, ly = ox + gw / 2, oy - gd / 2 + t * gd
            px, py, _ = P(lx, ly, 0)
            box(g, "Wood", (px, py, z0 + 1.2), (0.35, 0.35, 2.4), rz)
    for side, (a, b, c, e) in enumerate(((ox - gw / 2, oy - gd / 2, ox + gw / 2, oy - gd / 2), (ox - gw / 2, oy + gd / 2, ox + gw / 2, oy + gd / 2),
                                         (ox - gw / 2, oy - gd / 2, ox - gw / 2, oy + gd / 2))):
        for zz in (z0 + 0.9, z0 + 1.9):
            p1, p2 = P(a, b, zz), P(c, e, zz)
            mx, my = (p1[0] + p2[0]) / 2, (p1[1] + p2[1]) / 2
            ln = math.hypot(p2[0] - p1[0], p2[1] - p1[1])
            box(g, "Wood", (mx, my, zz), (ln, 0.25, 0.3), math.atan2(p2[1] - p1[1], p2[0] - p1[0]))
    # epouvantail
    px, py, _ = P(ox, oy, 0)
    box(g, "WoodDark", (px, py, z0 + 2.5), (0.3, 0.3, 5), rz)
    box(g, "WoodDark", (px, py, z0 + 4.0), (0.3, 3.6, 0.3), rz)
    ball(g, "Yellow", (px, py, z0 + 5.4), 0.8, 8)
    cyl(g, "Wood", (px, py, z0 + 6.1), 1.3, 0.2, 10)
    hx, hy, hz = P(-7.6, 7.0, z0)
    inst("Sign", (hx, hy, hz), rz, 1.0, {"icon": "Farm"})

def observatory(cx, cy, rz):
    """Observatoire du scientifique sur la colline : tour blanche, balcon, coupole turquoise, telescope qui tourne."""
    g = "Observatory"
    z0 = HILL_TOP
    cyl(g, "Stone", (cx, cy, z0 + 0.5), 10.5, 1.0, 24)
    cyl(g, "WallWhite", (cx, cy, z0 + 5.0), 7.5, 9.0, 24)
    cyl(g, "WallWhite", (cx, cy, z0 + 9.6), 9.2, 0.6, 24)
    for k in range(24):
        a = k / 24 * 6.283
        box(g, "White", (cx + math.cos(a) * 9.0, cy + math.sin(a) * 9.0, z0 + 10.6), (0.25, 0.25, 1.6))
    bm = bm_for(g, "Teal")
    bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=12, radius=1.0, matrix=mat_of((cx, cy, z0 + 9.9), 0, (7.3, 7.3, 7.3)))
    # garder la demi-sphere haute
    for v in [v for v in bm.verts if v.co.z < z0 + 9.85]:
        v.co.z = z0 + 9.9
    box(g, "Dark", (cx + math.cos(rz) * -6.2, cy + math.sin(rz) * -6.2, z0 + 13.5), (1.6, 2.0, 7.0), rz, 0, -0.75)
    for k in range(4):
        a = k / 4 * 6.283 + 0.4
        box(g, "WindowDark", (cx + math.cos(a) * 7.55, cy + math.sin(a) * 7.55, z0 + 5.5), (0.3, 2.0, 3.0), a)
    door_slot(g, L(cx, cy, rz), -7.4, 0, z0, rz)
    inst("Telescope", (cx, cy, z0 + 15.5), rz, 1.0)
    phys("Observatory", (cx, cy, z0 + 8), (15, 15, 16), 0)
    # escalier de la colline vers les terrasses
    for k in range(8):
        sx, sy, _ = L(cx, cy, rz)(-11 - k * 1.6, 0, 0)
        box(g, "Stone", (sx, sy, HILL_TOP - 0.4 - k * (HILL_TOP - TERRACE_TOP) / 8), (1.6, 5, 0.8), rz)

def lamp(g, x, y, z0):
    cyl(g, "Dark", (x, y, z0 + 2.6), 0.18, 5.2, 8)
    cyl(g, "Dark", (x, y, z0 + 0.2), 0.5, 0.4, 8)
    box(g, "Dark", (x, y, z0 + 5.3), (1.3, 1.3, 0.25))
    box(g, "Lamp", (x, y, z0 + 5.9), (0.9, 0.9, 1.1))
    box(g, "Dark", (x, y, z0 + 6.6), (1.4, 1.4, 0.3))

def bench(g, x, y, z0, rz):
    P = L(x, y, rz)
    box(g, "Wood", P(0, 0, z0 + 1.1), (1.4, 4, 0.3), rz)
    box(g, "Wood", P(0.6, 0, z0 + 1.9), (0.25, 4, 1.2), rz)
    for s in (-1, 1):
        box(g, "Dark", P(0, s * 1.7, z0 + 0.55), (1.4, 0.25, 1.1), rz)

def palm(x, y, z0, scale=1.0):
    inst("Palm", (x, y, z0), rng.uniform(0, 6.28), scale, {"lean": round(rng.uniform(-0.25, 0.25), 3)})
    PHYS.append({"name": "PalmTrunk", "pos": [round(x, 2), round(y, 2), round(z0 + 8 * scale, 2)], "size": [1.6, 1.6, 16 * scale], "rz": 0})

def bush(g, x, y, z0, r=1.6, flower=None):
    ball(g, "Leaf", (x, y, z0 + r * 0.6), (r, r, r * 0.8), 8)
    ball(g, "LeafLight", (x + r * 0.4, y - r * 0.3, z0 + r * 0.9), (r * 0.6, r * 0.6, r * 0.5), 6)
    if flower:
        for k in range(3):
            ball(g, flower, (x + rng.uniform(-r, r) * 0.6, y + rng.uniform(-r, r) * 0.6, z0 + r * 1.3), 0.45, 6)

def rock(g, x, y, z, r):
    col = "Rock" if rng.random() < 0.6 else "RockDark"
    ball(g, col, (x, y, z), (r * rng.uniform(0.9, 1.3), r * rng.uniform(0.9, 1.2), r * rng.uniform(0.7, 1.0)), 7, rng.uniform(0, 6.28))
    PHYS.append({"name": "Rock", "pos": [round(x, 2), round(y, 2), round(z, 2)], "size": [round(r * 1.6, 2), round(r * 1.6, 2), round(r * 1.4, 2)], "rz": 0})

# ---------------- Village ----------------
F = -math.pi * 0  # facade vers -X (la plage)
restaurant(-36, 44, 0)
optician(-36, -46, 0)
house("House_A", -2, 30, 0, 14, 12, 2, balcony=True)
house("House_B", -2, -28, 0, 14, 12, 2)
house("House_C", 20, 50, 0, 13, 12, 2, balcony=True)
house("House_D", 22, -54, 0, 13, 12, 2)
house("House_E", -24, 68, -0.35, 12, 11, 1)
house("House_F", -26, -70, 0.35, 12, 11, 1)
house("House_G", 58, 22, math.pi / 2, 12, 12, 2, z0=TERRACE_TOP)
architect(19, 18, 0)
workshop(20, -17, 0)
farm(52, 58, 0)
observatory(HILL[0], HILL[1], 0)

# Place centrale : massif fleuri rond, bancs, reverberes
g = "Plaza"
px, py, _ = PLAZA
cyl(g, "Stone", (px, py, VILLAGE_TOP + 0.5), 5.0, 1.0, 24)
cyl(g, "Soil", (px, py, VILLAGE_TOP + 1.05), 4.4, 0.2, 24)
bush(g, px, py, VILLAGE_TOP + 1.1, 2.2, "Pink")
for k in range(10):
    a = k / 10 * 6.283
    ball(g, ("Red", "Yellow", "Pink", "Magenta")[k % 4], (px + math.cos(a) * 3.4, py + math.sin(a) * 3.4, VILLAGE_TOP + 1.7), 0.7, 6)
PHYS.append({"name": "Flowerbed", "pos": [px, py, VILLAGE_TOP + 1.5], "size": [9.5, 9.5, 3], "rz": 0})
for a in (0.8, 2.35, 3.95, 5.5):
    lamp(g, px + math.cos(a) * 11, py + math.sin(a) * 11, VILLAGE_TOP)
for a in (math.pi / 2, -math.pi / 2):
    bench(g, px + math.cos(a) * 8.5, py + math.sin(a) * 8.5, VILLAGE_TOP, a)
for (x, y) in ((-44, 12), (-44, -12), (8, 6), (8, -6), (36, 6), (-20, 30), (-20, -30)):
    lamp(g, x, y, VILLAGE_TOP)
for (x, y) in ((-6, 12), (-6, -12)):
    for k in range(3):
        bush(g, x + k * 3.2, y, VILLAGE_TOP, 1.3, ("Pink", "Yellow", "Magenta")[k])

# Muret entre plage et village (avec escalier central et deux escaliers lateraux)
g = "Walls"
STAIRS_Y = ((-6, 6), (40, 50), (-50, -40))
y = -88.0
while y < 88:
    x = -45.0
    gap = any(a - 0.5 <= y <= b + 0.5 for a, b in STAIRS_Y)
    if not gap and rim(x, y) < 1.0:
        box(g, "Stone", (x, y + 1.0, VILLAGE_TOP - 0.6), (2.0, 2.0, 3.2))
        box(g, "Stone", (x - 0.2, y + 1.0, VILLAGE_TOP + 0.9), (2.4, 2.1, 0.6))
    y += 2.0
for a, b in STAIRS_Y:
    for k in range(3):
        box(g, "Stone", (-46.5 - k * 1.5, (a + b) / 2, VILLAGE_TOP - 0.35 - k * 0.67), (1.5, b - a, 0.7))
PHYS.append({"name": "SeaWall", "pos": [-45, -47, VILLAGE_TOP - 0.5], "size": [2, 82, 3], "rz": 0})
# Mur de terrasse (village -> terrasses) avec escalier
y = -80.0
while y < 82:
    x = 26.0
    if not (-4 <= y <= 4 or 40 <= y <= 48) and rim(x, y) < 0.98 and math.hypot(x - HILL[0], y - HILL[1]) > HILL[2] + 4:
        box(g, "Stone", (x, y + 1.0, (VILLAGE_TOP + TERRACE_TOP) / 2), (2.0, 2.0, TERRACE_TOP - VILLAGE_TOP + 0.6))
    y += 2.0
for a, b in ((-4, 4), (40, 48)):
    for k in range(6):
        box(g, "Stone", (25.0 + k * 1.2, (a + b) / 2, VILLAGE_TOP + 0.33 + k * 0.67), (1.2, b - a, 0.67))

# Plage : ponton, parasols, transats, coquillages, bouees decoratives
g = "Beach"
for k in range(16):
    x = shore_x(56) + 6 - k * 2.0
    box(g, "Wood", (x, 56, 9.3), (1.8, 7.0, 0.4))
for k in range(0, 16, 3):
    x = shore_x(56) + 6 - k * 2.0
    for s in (-1, 1):
        cyl(g, "WoodDark", (x, 56 + s * 3.3, 6.0), 0.4, 8.0, 8)
PHYS.append({"name": "Dock", "pos": [shore_x(56) + 6 - 15, 56, 9.3], "size": [32, 7, 0.4], "rz": 0})
for (x, y) in ((-62, -52), (-55, -64), (-60, 28)):
    inst("Parasol", (x, y, BEACH_TOP), rng.uniform(0, 6.28), 1.0, {"colors": ["Red", "White"]})
    for s in (-1, 1):
        lx, ly = x + 2.5, y + s * 2.6
        box(g, "Wood", (lx, ly, BEACH_TOP + 0.6), (5.0, 1.8, 0.3), 0, 0, 0)
        box(g, "Wood", (lx - 2.4, ly, BEACH_TOP + 1.2), (1.6, 1.8, 0.3), 0, 0, 0.7)
        box(g, "White", (lx + 0.3, ly, BEACH_TOP + 0.8), (3.6, 1.6, 0.15))
for k in range(26):
    y = rng.uniform(-80, 80)
    x = rng.uniform(shore_x(y) + 2, -50)
    ball(g, ("White", "Pink", "Orange")[k % 3], (x, y, BEACH_TOP + 0.15), (0.5, 0.4, 0.25), 6, rng.uniform(0, 6.28))

# Vegetation, palmiers et rochers du rebord
g = "Nature"
palm_spots = [(-52, 70), (-50, -76), (-42, 26), (-42, -28), (-56, 84), (-8, 82), (8, 90), (30, 86), (52, 82), (70, 62), (80, 30), (84, 0),
              (80, -28), (70, -66), (50, -86), (28, -84), (4, -88), (-20, -88), (-28, 86), (44, 10), (64, -16), (36, -40), (-10, 46),
              (-30, -54), (36, 66), (-34, 20)]
for (x, y) in palm_spots:
    h, m = ground(x, y)
    if h > 9:
        palm(x, y, h, rng.uniform(0.85, 1.15))
for k in range(70):
    a = rng.uniform(0, 6.283)
    x, y = math.cos(a) * RX * 0.97, math.sin(a) * RY * 0.97
    if x < -50 and abs(y) < 86:
        continue  # pas de rochers sur la plage
    h, _ = ground(x, y)
    rock(g, x, y, h - 1.0, rng.uniform(3.0, 6.0))
def free_spot(x, y, margin=2.0):
    for ph in PHYS:
        px, py, _ = ph["pos"]
        sx, sy = ph["size"][0] / 2 + margin, ph["size"][1] / 2 + margin
        if abs(x - px) < max(sx, sy) and abs(y - py) < max(sx, sy):
            return False
    return True
placed = 0
for k in range(900):
    if placed >= 170:
        break
    x, y = rng.uniform(-42, 78), rng.uniform(-92, 92)
    if rim(x, y) > 0.92 or on_path(x, y) or not free_spot(x, y):
        continue
    h, _ = ground(x, y)
    bush(g, x, y, h, rng.uniform(1.0, 2.2), rng.choice([None, None, "Pink", "Yellow", "Magenta", "Red"]))
    placed += 1
# haies fleuries le long des allees
for x0, y0, x1, y1, w in PATHS:
    n = int(math.hypot(x1 - x0, y1 - y0) / 4)
    for k in range(n + 1):
        t = k / max(n, 1)
        nx_, ny_ = -(y1 - y0), (x1 - x0)
        ln = math.hypot(nx_, ny_)
        for s in (-1, 1):
            x = x0 + (x1 - x0) * t + nx_ / ln * s * (w / 2 + 1.3)
            y = y0 + (y1 - y0) * t + ny_ / ln * s * (w / 2 + 1.3)
            if rim(x, y) > 0.92 or on_path(x, y) or not free_spot(x, y, 0.5) or rng.random() < 0.35:
                continue
            h, _ = ground(x, y)
            bush(g, x, y, h, 1.0, rng.choice(["Pink", "Yellow", "Magenta", None]))

# ---------------- Prototypes animes avec squelette ----------------
def new_rig(name, bones):
    """bones : liste (nom, tete, queue, parent)."""
    arm = bpy.data.armatures.new(name + "_Rig")
    ob = bpy.data.objects.new(name, arm)
    C_PROTO.objects.link(ob)
    bpy.context.window.scene = scn
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for bn, head, tail, parent in bones:
        b = arm.edit_bones.new(bn)
        b.head, b.tail = Vector(head), Vector(tail)
        if parent:
            b.parent = arm.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    return ob

def skinned(rig, col, bm, weights):
    """Cree un maillage d'une couleur lie au squelette ; weights(v) -> nom d'os."""
    me = bpy.data.meshes.new(rig.name + "_" + col)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(rig.name + "_" + col, me)
    ob.data.materials.append(material(col))
    C_PROTO.objects.link(ob)
    ob.parent = rig
    mod = ob.modifiers.new("Armature", "ARMATURE")
    mod.object = rig
    groups = {}
    for v in me.vertices:
        bn = weights(v.co)
        if bn not in groups:
            groups[bn] = ob.vertex_groups.new(name=bn)
        groups[bn].add([v.index], 1.0, "REPLACE")
    return ob

def proto_palm():
    H = 16.0
    bones = [("Trunk1", (0, 0, 0), (0.4, 0, H / 3), None), ("Trunk2", (0.4, 0, H / 3), (1.3, 0, 2 * H / 3), "Trunk1"),
             ("Trunk3", (1.3, 0, 2 * H / 3), (2.6, 0, H), "Trunk2")]
    NF = 9
    crown = Vector((2.6, 0, H))
    for i in range(NF):
        a = i / NF * 6.283
        tip = crown + Vector((math.cos(a) * 7.5, math.sin(a) * 7.5, -2.2))
        bones.append(("Frond%d" % (i + 1), tuple(crown), tuple(tip), "Trunk3"))
    rig = new_rig("Palm", bones)
    bt = bmesh.new()
    for k in range(8):
        t0, t1 = k / 8, (k + 1) / 8
        p0 = Vector((2.6 * t0 ** 1.8, 0, H * t0))
        p1 = Vector((2.6 * t1 ** 1.8, 0, H * t1))
        mid, dirv = (p0 + p1) / 2, (p1 - p0)
        ang = math.atan2(dirv.x, dirv.z)
        r = 0.85 - 0.3 * t0
        bmesh.ops.create_cone(bt, cap_ends=True, segments=8, radius1=r + 0.15, radius2=r, depth=dirv.length,
                              matrix=Matrix.Translation(mid) @ Matrix.Rotation(ang, 4, "Y"))
    skinned(rig, "Trunk", bt, lambda co: "Trunk1" if co.z < H / 3 else ("Trunk2" if co.z < 2 * H / 3 else "Trunk3"))
    for colname, sel in (("Leaf", 0), ("LeafLight", 1)):
        bl = bmesh.new()
        for i in range(NF):
            if i % 2 != sel:
                continue
            a = i / NF * 6.283
            # palme : bande arquee de folioles
            for s in range(6):
                t = (s + 0.5) / 6
                pos = crown + Vector((math.cos(a) * 7.5 * t, math.sin(a) * 7.5 * t, 1.2 * math.sin(t * 3.0) - 3.2 * t * t))
                wdt = 3.2 * math.sin(t * math.pi) + 0.5
                bmesh.ops.create_cube(bl, size=1.0, matrix=Matrix.Translation(pos) @ Matrix.Rotation(a, 4, "Z")
                                      @ Matrix.Rotation(-0.35 + t * 0.6, 4, "Y") @ Matrix.Diagonal((1.45, wdt, 0.18, 1)))
        def wf(co, H=H, NF=NF):
            d = co - crown
            ang = math.atan2(d.y, d.x) % 6.283
            return "Frond%d" % (int(round(ang / 6.283 * NF)) % NF + 1)
        skinned(rig, colname, bl, wf)
    bc = bmesh.new()
    for k in range(3):
        a = k / 3 * 6.283
        bmesh.ops.create_uvsphere(bc, u_segments=8, v_segments=6, radius=0.7, matrix=Matrix.Translation(crown + Vector((math.cos(a) * 0.9, math.sin(a) * 0.9, -0.9))))
    skinned(rig, "Coconut", bc, lambda co: "Trunk3")
    return rig

def proto_parasol():
    rig = new_rig("Parasol", [("Pole", (0, 0, 0), (0, 0, 5.5), None), ("Canopy", (0, 0, 5.5), (0, 0, 7.0), "Pole")])
    bp = bmesh.new()
    bmesh.ops.create_cone(bp, cap_ends=True, segments=8, radius1=0.15, radius2=0.15, depth=6.6, matrix=Matrix.Translation((0, 0, 3.3)))
    skinned(rig, "WoodDark", bp, lambda co: "Pole" if co.z < 5.5 else "Canopy")
    NS = 8
    for col, par in (("Red", 0), ("White", 1)):
        bm = bmesh.new()
        for k in range(NS):
            if k % 2 != par:
                continue
            a0, a1 = k / NS * 6.283, (k + 1) / NS * 6.283
            top = bm.verts.new((0, 0, 6.8))
            v0 = bm.verts.new((math.cos(a0) * 4.2, math.sin(a0) * 4.2, 5.2))
            v1 = bm.verts.new((math.cos(a1) * 4.2, math.sin(a1) * 4.2, 5.2))
            top2 = bm.verts.new((0, 0, 6.6))
            v02 = bm.verts.new((math.cos(a0) * 4.2, math.sin(a0) * 4.2, 5.0))
            v12 = bm.verts.new((math.cos(a1) * 4.2, math.sin(a1) * 4.2, 5.0))
            bm.faces.new((top, v0, v1))
            bm.faces.new((top2, v12, v02))
            bm.faces.new((v0, v02, v12, v1))
        skinned(rig, col, bm, lambda co: "Canopy")
    return rig

def proto_awning():
    """Store a lambrequin, largeur 1 (mise a l'echelle en Y a l'instance), bascule autour de la charniere."""
    rig = new_rig("Awning", [("Hinge", (0, 0, 0), (-0.5, 0, 0), None), ("Flap", (-3.2, 0, -1.6), (-3.6, 0, -2.4), "Hinge")])
    NS = 8
    for col, par in (("Red", 0), ("White", 1)):
        bm = bmesh.new()
        for k in range(NS):
            if k % 2 != par:
                continue
            y0, y1 = -0.5 + k / NS, -0.5 + (k + 1) / NS
            bmesh.ops.create_cube(bm, size=1.0, matrix=Matrix.Translation((-1.6, (y0 + y1) / 2, -0.8)) @ Matrix.Rotation(-0.46, 4, "Y")
                                  @ Matrix.Diagonal((3.6, y1 - y0, 0.15, 1)))
            # lambrequin festonne
            bmesh.ops.create_cube(bm, size=1.0, matrix=Matrix.Translation((-3.25, (y0 + y1) / 2, -2.1)) @ Matrix.Diagonal((0.12, (y1 - y0) * 0.95, 1.0, 1)))
        skinned(rig, col, bm, lambda co: "Flap" if co.z < -1.6 else "Hinge")
    return rig

def proto_telescope():
    rig = new_rig("Telescope", [("Base", (0, 0, 0), (0, 0, 1.0), None), ("Tube", (0, 0, 1.0), (-6.0, 0, 4.0), "Base")])
    bb = bmesh.new()
    bmesh.ops.create_cone(bb, cap_ends=True, segments=12, radius1=1.4, radius2=1.0, depth=1.6, matrix=Matrix.Translation((0, 0, 0.3)))
    skinned(rig, "Metal", bb, lambda co: "Base")
    bt = bmesh.new()
    d = Vector((-6.0, 0, 3.0))
    ang = math.atan2(d.x, d.z)
    bmesh.ops.create_cone(bt, cap_ends=True, segments=14, radius1=1.0, radius2=1.3, depth=8.0,
                          matrix=Matrix.Translation(Vector((0, 0, 1.0)) + d.normalized() * 3.0) @ Matrix.Rotation(ang, 4, "Y"))
    skinned(rig, "WallWhite", bt, lambda co: "Tube")
    br = bmesh.new()
    bmesh.ops.create_cone(br, cap_ends=True, segments=14, radius1=1.45, radius2=1.45, depth=0.6,
                          matrix=Matrix.Translation(Vector((0, 0, 1.0)) + d.normalized() * 6.9) @ Matrix.Rotation(ang, 4, "Y"))
    skinned(rig, "Dark", br, lambda co: "Tube")
    return rig

def proto_sign():
    """Enseigne suspendue : poteau, potence, panneau qui se balance (os Board)."""
    rig = new_rig("Sign", [("Post", (0, 0, 0), (0, 0, 6.5), None), ("Board", (1.6, 0, 6.3), (1.6, 0, 4.6), "Post")])
    bp = bmesh.new()
    bmesh.ops.create_cube(bp, size=1.0, matrix=Matrix.Translation((0, 0, 3.4)) @ Matrix.Diagonal((0.4, 0.4, 6.8, 1)))
    bmesh.ops.create_cube(bp, size=1.0, matrix=Matrix.Translation((1.0, 0, 6.6)) @ Matrix.Diagonal((2.4, 0.3, 0.3, 1)))
    skinned(rig, "WoodDark", bp, lambda co: "Post")
    bb = bmesh.new()
    bmesh.ops.create_cube(bb, size=1.0, matrix=Matrix.Translation((1.6, 0, 5.2)) @ Matrix.Diagonal((2.4, 0.25, 1.8, 1)))
    skinned(rig, "Wood", bb, lambda co: "Board")
    bi = bmesh.new()
    bmesh.ops.create_cube(bi, size=1.0, matrix=Matrix.Translation((1.6, 0, 5.2)) @ Matrix.Diagonal((1.6, 0.32, 1.1, 1)))
    skinned(rig, "Yellow", bi, lambda co: "Board")
    return rig

def proto_door():
    """Porte a charniere (os Hinge a l'origine = gond), 3.2 x 6.2."""
    rig = new_rig("Door", [("Hinge", (0, 0, 0), (0, 0, 1.0), None), ("Leaf", (0, 0.1, 0), (0, 1.6, 0), "Hinge")])
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0, matrix=Matrix.Translation((0, 1.6, 3.1)) @ Matrix.Diagonal((0.3, 3.2, 6.2, 1)))
    skinned(rig, "Teal", bm, lambda co: "Leaf")
    bk = bmesh.new()
    bmesh.ops.create_uvsphere(bk, u_segments=6, v_segments=4, radius=0.22, matrix=Matrix.Translation((-0.25, 2.8, 3.0)))
    skinned(rig, "Yellow", bk, lambda co: "Leaf")
    return rig

PROTOS = {"Palm": proto_palm(), "Parasol": proto_parasol(), "Awning": proto_awning(), "Telescope": proto_telescope(),
          "Sign": proto_sign(), "Door": proto_door()}
# prototypes alignes a l'ecart pour l'export
for i, (k, rig) in enumerate(PROTOS.items()):
    rig.location = (200 + i * 25, 0, 0)

# instances dans la scene (copies liees, pour le rendu fidele et la verification visuelle)
for d in INST:
    rig = PROTOS[d["kind"]]
    new = rig.copy()
    new.location = d["pos"]
    new.rotation_euler = (0, 0, d["rz"])
    s = d["scale"]
    if d["kind"] == "Awning":
        new.scale = (1, d.get("width", 8), 1)
    else:
        new.scale = (s, s, s)
    if d["kind"] == "Palm":
        new.rotation_euler = (0, d.get("lean", 0) * 0.6, d["rz"])
    C_ANIM.objects.link(new)
    for ch in rig.children:
        c2 = ch.copy()
        c2.parent = new
        c2.modifiers["Armature"].object = new
        C_ANIM.objects.link(c2)

# ---------------- Objets statiques finaux (un maillage par groupe et couleur) ----------------
STATIC = []
for (gname, col), bm in GEO.items():
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.001)
    me = bpy.data.meshes.new("%s_%s" % (gname, col))
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("%s_%s" % (gname, col), me)
    ob.data.materials.append(material(col))
    ob["fah_color"] = col
    C_STATIC.objects.link(ob)
    vs = [v.co for v in me.vertices]
    lo = [min(v[i] for v in vs) for i in range(3)]
    hi = [max(v[i] for v in vs) for i in range(3)]
    STATIC.append({"name": ob.name, "color": list(PAL[col][0]), "material": PAL[col][1], "tris": sum(len(p.vertices) - 2 for p in me.polygons),
                   "center": [round((lo[i] + hi[i]) / 2, 3) for i in range(3)], "size": [round(hi[i] - lo[i], 3) for i in range(3)]})

# ---------------- Eau turquoise (rendu Blender seulement ; Roblox garde son eau Terrain) ----------------
me = bpy.data.meshes.new("Eau")
bm = bmesh.new()
bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=420)
bm.to_mesh(me)
bm.free()
water = bpy.data.objects.new("Eau", me)
water.location = (0, 0, 8.0)
water.data.materials.append(material("Water"))
C_RENDER.objects.link(water)

# ---------------- Manifeste pour Roblox ----------------
os.makedirs(OUT, exist_ok=True)
manifest = {
    "origin": [ORIGIN_X, 0, 0], "axes": "Blender X=Roblox X, Blender Y=Roblox -Z, Blender Z=Roblox Y",
    "levels": {"beach": BEACH_TOP, "village": VILLAGE_TOP, "terrace": TERRACE_TOP, "hill": HILL_TOP},
    "static": STATIC, "instances": INST, "physics": PHYS, "heightmap": hmap,
    "colors": {k: list(v[0]) for k, v in PAL.items()}, "materials": {k: v[1] for k, v in PAL.items()},
}
with open(os.path.join(OUT, "ile_manifest.json"), "w", encoding="utf-8") as f:
    json.dump(manifest, f, separators=(",", ":"))

result = {"static_objects": len(STATIC), "max_tris": max(s["tris"] for s in STATIC), "total_tris": sum(s["tris"] for s in STATIC),
          "instances": {k: sum(1 for d in INST if d["kind"] == k) for k in PROTOS}, "physics": len(PHYS),
          "hmap": [hmap["nx"], hmap["ny"]]}


# ---------------- Exports FBX (1 unite Blender = 1 stud) ----------------
def export(objs, path, types):
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    for o in objs:
        o.hide_set(False)
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.fbx(filepath=path, use_selection=True, global_scale=0.01, apply_unit_scale=True, apply_scale_options="FBX_SCALE_ALL",
                             object_types=types, mesh_smooth_type="FACE", use_mesh_modifiers=False, add_leaf_bones=False,
                             bake_anim=False, path_mode="COPY", embed_textures=True)

if EXPORT:
    bpy.context.window.scene = scn
    export(list(C_STATIC.objects), os.path.join(OUT, "Ile_Statique.fbx"), {"MESH"})
    export(list(C_PROTO.objects), os.path.join(OUT, "Ile_Anime.fbx"), {"MESH", "ARMATURE"})
