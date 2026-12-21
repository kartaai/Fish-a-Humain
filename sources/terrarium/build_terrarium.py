# Fish a Human! P5.3 · terrarium (dome, socle, relief, place centrale, 5 quartiers, entree des bulles).
# Source unique du modele : coordonnees LOCALES Roblox (x, y, z), y vers le haut, 1 unite = 1 stud,
# origine = centre du sol interieur de la parcelle (Config.Plots).
#   python build_terrarium.py                 -> ecrit terrarium_manifest.json et src/shared/TerrariumData.luau
#   blender -b -P build_terrarium.py          -> idem + construit la scene Blender, la sauvegarde et la rend
# Dans Blender, Roblox (x, y, z) = Blender (x, -z, y) : face d'entree des bulles vers +X dans les deux.
import json, math, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT_BLEND_DIR = "C:/AI/terrarium"

R = 60.0                      # rayon du dome (Config.TerrariumRadius)
SECTOR = 72.0                 # 5 quartiers
PATH_ANGLES = [0, 72, 144, 216, 288]          # chemins radiaux ; 0 = entree des bulles (+X)
DISTRICT_ANGLES = [36, 108, 180, 252, 324]    # centres des quartiers (ordre = Catalog.Districts)
ROWS = {  # par quartier : (rayon, nombre de maisons) ; 4 + 6 + 6 + 6 + 8 = 30 emplacements
    1: [(21, 2), (33, 2)],
    2: [(20, 2), (29, 2), (38, 2)],
    3: [(20, 2), (29, 2), (38, 2)],
    4: [(20, 2), (29, 2), (38, 2)],
    5: [(20, 2), (29, 3), (38, 3)],
}
HOUSE = {1: 8, 2: 6.5, 3: 6.5, 4: 6.5, 5: 6.5}
PLAZA_R, BOULEVARD_R, ECO_R = 11.0, 44.0, 51.0

COL = {
    "Metal": (92, 104, 118), "MetalDark": (58, 66, 78), "Trim": (60, 230, 215), "Glass": (205, 240, 255),
    "Grass": (118, 200, 96), "GrassDark": (86, 170, 80), "Path": (236, 214, 160), "Plaza": (246, 232, 196),
    "Mosaic": (70, 200, 215), "Pad": (214, 206, 190), "Trunk": (130, 92, 60), "Leaf": (72, 178, 92),
    "LeafLight": (120, 210, 96), "Flower": (255, 150, 170), "Brass": (230, 186, 92),
}

def rad(d): return math.radians(d)
def polar(r, a_deg, y=0.0): return (r * math.cos(rad(a_deg)), y, r * math.sin(rad(a_deg)))

# ----- matrices (colonnes right, up, back comme les CFrame Roblox) -----
def norm(v):
    l = math.sqrt(sum(c * c for c in v)) or 1.0
    return tuple(c / l for c in v)
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def identity(): return ((1, 0, 0), (0, 1, 0), (0, 0, 1))  # colonnes
def yaw(deg):
    # rotation autour de Y (comme CFrame.Angles(0, a, 0))
    c, s = math.cos(rad(deg)), math.sin(rad(deg))
    return ((c, 0, -s), (0, 1, 0), (s, 0, c))
def look(direction, up=(0, 1, 0)):
    f = norm(direction)
    if abs(f[0] * up[0] + f[1] * up[1] + f[2] * up[2]) > 0.98: up = (1, 0, 0)
    rgt = norm(cross(f, up))
    u = cross(rgt, f)
    return (rgt, u, (-f[0], -f[1], -f[2]))
def axis_x(direction):
    # cylindre Roblox : axe = X local ; RightVector = direction
    d = norm(direction)
    ref = (0, 1, 0) if abs(d[1]) < 0.95 else (0, 0, 1)
    back = norm(cross(d, ref))
    up = cross(back, d)
    return (d, up, back)
DISC = ((0, 1, 0), (-1, 0, 0), (0, 0, 1))  # CFrame.Angles(0, 0, pi/2) : cylindre a plat

parts = []
def add(name, shape, size, pos, rot=None, color="Metal", material="SmoothPlastic", transparency=0.0,
        collide=False, light=None, group="Decor"):
    parts.append({"Name": name, "Shape": shape, "Size": [round(s, 3) for s in size], "Pos": [round(p, 3) for p in pos],
                  "Rot": [[round(c, 5) for c in col] for col in (rot or identity())], "Color": list(COL[color]),
                  "Material": material, "Transparency": transparency, "Collide": collide, "Light": light, "Group": group})

def seg(name, a, b, thick, color, material, group, shape="Block"):
    d = (b[0] - a[0], b[1] - a[1], b[2] - a[2])
    ln = math.sqrt(sum(c * c for c in d))
    mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2)
    if shape == "Cylinder":
        add(name, "Cylinder", (ln, thick, thick), mid, axis_x(d), color, material, group=group)
    else:
        add(name, "Block", (thick, thick, ln), mid, look(d), color, material, group=group)

# ===== Socle metallique (sous le sol interieur, y = 0) =====
add("SocleBase", "Cylinder", (6, 2 * R + 14, 2 * R + 14), (0, -3, 0), DISC, "MetalDark", "DiamondPlate", collide=True, group="Socle")
add("SocleTop", "Cylinder", (0.6, 2 * R + 4, 2 * R + 4), (0, -0.3, 0), DISC, "Metal", "Metal", collide=True, group="Socle")
N_PANEL = 12
for k in range(N_PANEL):
    a = (k + 0.5) * 360 / N_PANEL
    out = (math.cos(rad(a)), 0, math.sin(rad(a)))
    chord = 2 * (R + 3) * math.sin(math.pi / N_PANEL) + 0.4
    add("RimPanel", "Block", (chord, 3.2, 3), polar(R + 3, a, 0.4), look(out), "Metal", "Metal", collide=True, group="Socle")
    # bande turquoise discrete sur la face exterieure ; 3 seulement portent une lumiere
    lt = {"Kind": "PointLight", "Range": 16, "Brightness": 0.7} if k % 4 == 0 else None
    add("GlowStrip", "Block", (chord - 1.2, 0.35, 0.3), polar(R + 4.55, a, 0.6), look(out), "Trim", "Neon", 0.25, light=lt, group="Socle")
    # contrefort a chaque jonction
    ab = k * 360 / N_PANEL
    add("Buttress", "Wedge", (1.6, 4.2, 4), polar(R + 6.4, ab, -0.9), look((math.cos(rad(ab)), 0, math.sin(rad(ab)))), "MetalDark", "Metal", group="Socle")

# ===== Dome transparent (une seule boule : collision exacte, une seule surface transparente) =====
add("Dome", "Ball", (2 * R, 2 * R, 2 * R), (0, 0, 0), None, "Glass", "SmoothPlastic", 0.86, collide=True, group="Dome")
RIB_N, RIB_SEG = 6, 5
for m in range(RIB_N):
    a = m * 360 / RIB_N + 30
    prev = None
    for k in range(RIB_SEG + 1):
        t = k / RIB_SEG * math.radians(84)
        p = (math.cos(rad(a)) * math.cos(t) * (R + 0.4), math.sin(t) * (R + 0.4) + 0.2, math.sin(rad(a)) * math.cos(t) * (R + 0.4))
        if prev: seg("Rib", prev, p, 0.7, "Brass", "Metal", "Dome")
        prev = p
add("Crown", "Cylinder", (1.2, 14, 14), (0, R + 0.2, 0), DISC, "Brass", "Metal", group="Dome")
add("Beacon", "Ball", (3, 3, 3), (0, R + 2.2, 0), None, "Trim", "Neon", 0.1, light={"Kind": "PointLight", "Range": 22, "Brightness": 1.1}, group="Dome")

# ===== Sol, place centrale, chemins =====
add("Ground", "Cylinder", (0.4, 2 * R + 2, 2 * R + 2), (0, 0.2, 0), DISC, "Grass", "Grass", collide=True, group="Ground")
add("Plaza", "Cylinder", (0.5, 2 * PLAZA_R, 2 * PLAZA_R), (0, 0.45, 0), DISC, "Plaza", "Pavement", group="Plaza")
add("PlazaMosaic", "Cylinder", (0.52, 8, 8), (0, 0.47, 0), DISC, "Mosaic", "SmoothPlastic", group="Plaza")
add("PlazaRing", "Cylinder", (0.55, 2 * PLAZA_R + 2, 2 * PLAZA_R + 2), (0, 0.35, 0), DISC, "Pad", "Slate", group="Plaza")
for a in PATH_ANGLES:
    outer = R - 2 if a == 0 else BOULEVARD_R
    r0 = PLAZA_R - 0.5
    add("Path", "Block", (outer - r0, 0.4, 4), polar((r0 + outer) / 2, a, 0.4), yaw(-a), "Path", "Pavement", group="Paths")
N_BLVD = 20
for k in range(N_BLVD):
    a0, a1 = k * 360 / N_BLVD, (k + 1) * 360 / N_BLVD
    p0, p1 = polar(BOULEVARD_R, a0, 0.4), polar(BOULEVARD_R, a1, 0.4)
    seg("Boulevard", p0, p1, 3, "Path", "Pavement", "Paths")
for p in parts:
    if p["Name"] == "Boulevard": p["Size"][1] = 0.4  # bande plate (largeur 3, epaisseur 0.4)

# ===== Quartiers : 30 emplacements de maisons (City dessine les maisons) =====
slots = {}
for d, ang in enumerate(DISTRICT_ANGLES, start=1):
    lst = []
    for (r, n) in ROWS[d]:
        spread = {2: 36.0, 3: 22.0 * 2}[n] if n in (2, 3) else 30.0
        offs = [-18, 18] if n == 2 else [-spread / 2, 0, spread / 2]
        if n == 2 and r >= 33: offs = [-16, 16]
        for o in offs:
            x, _, z = polar(r, ang + o)
            lst.append([round(x, 2), 0, round(z, 2)])
    slots[d] = lst

# ===== Anneau economique : 10 dalles (3 batiments historiques + 6 de civilisation + 1 libre) =====
eco = []
for ang in DISTRICT_ANGLES:
    for o in (-16, 16):
        eco.append(ang + o)
eco_pos = []
for a in eco:
    x, _, z = polar(ECO_R, a)
    eco_pos.append([round(x, 2), 0, round(z, 2)])
    add("EcoPad", "Block", (12, 0.35, 10), polar(ECO_R, a, 0.45), yaw(-a + 90), "Pad", "Concrete", group="Economy")

# ===== Espaces verts : buttes (Terrain), arbres blocky, massifs =====
greens = [a for a in PATH_ANGLES if a != 0]
for a in greens:
    for (dr, da, h) in ((0, 0, 9), (3, 9, 6.5), (-2, -8, 7.5)):
        base = polar(ECO_R + dr, a + da, 0)
        add("Trunk", "Block", (1.2, h, 1.2), (base[0], h / 2 + 0.4, base[2]), yaw(a), "Trunk", "Wood", group="Green")
        add("Canopy", "Block", (5.5, 4.5, 5.5), (base[0], h + 2.2, base[2]), yaw(a + 20), "Leaf" if da == 0 else "LeafLight", "Grass", group="Green")
for k, a in enumerate(DISTRICT_ANGLES):
    # massif de fleurs le long du boulevard, cote interieur
    add("Flowerbed", "Block", (5, 0.6, 2.4), polar(BOULEVARD_R - 3.2, a, 0.5), yaw(-a + 90), "Flower", "Grass", group="Green")

# ===== Entree des bulles de capture (sas sur le flanc +X) =====
EY = 9.0
ex = math.sqrt(R * R - EY * EY)
gate = (ex, EY, 0.0)
add("GateMembrane", "Cylinder", (0.4, 13, 13), (ex + 0.4, EY, 0), identity(), "Trim", "Neon", 0.65, light={"Kind": "PointLight", "Range": 18, "Brightness": 0.9}, group="Gate")
add("GateTube", "Cylinder", (9, 15, 15), (ex + 4.4, EY, 0), identity(), "Glass", "SmoothPlastic", 0.8, group="Gate")
for k in range(8):
    a0, a1 = k * 45, (k + 1) * 45
    p0 = (ex + 0.5, EY + 7.6 * math.sin(rad(a0)), 7.6 * math.cos(rad(a0)))
    p1 = (ex + 0.5, EY + 7.6 * math.sin(rad(a1)), 7.6 * math.cos(rad(a1)))
    seg("GateFrame", p0, p1, 1.4, "Brass", "Metal", "Gate")
    q0 = (ex + 9.0, EY + 7.6 * math.sin(rad(a0)), 7.6 * math.cos(rad(a0)))
    q1 = (ex + 9.0, EY + 7.6 * math.sin(rad(a1)), 7.6 * math.cos(rad(a1)))
    seg("GateFrame", q0, q1, 1.2, "Metal", "Metal", "Gate")
add("GatePylonL", "Block", (2, EY + 1, 2), (ex + 4.5, (EY + 1) / 2 - 1, -7.2), identity(), "MetalDark", "Metal", group="Gate")
add("GatePylonR", "Block", (2, EY + 1, 2), (ex + 4.5, (EY + 1) / 2 - 1, 7.2), identity(), "MetalDark", "Metal", group="Gate")
landing = polar(R - 9, 0, 0)
add("LandingPad", "Cylinder", (0.5, 10, 10), (landing[0], 0.55, landing[2]), DISC, "Pad", "Concrete", group="Gate")
add("LandingRing", "Cylinder", (0.3, 11, 11), (landing[0], 0.45, landing[2]), DISC, "Trim", "Neon", 0.3, group="Gate")

# ===== Relief (Terrain) : buttes au pied du dome, butte des espaces verts, talus de sable autour du socle =====
STEP, HALF = 4, 84
heights = []
def relief(x, z):
    r = math.hypot(x, z)
    a = (math.degrees(math.atan2(z, x)) + 360) % 360
    h, mat = 0.0, "G"
    # pied du dome (interieur), hors entree
    if 55 <= r <= R - 1.5 and not (a < 14 or a > 346):
        h = 2.5 + 1.5 * math.sin(a * 0.21) + 1.0 * math.sin(a * 0.07 + 1.3)
    # buttes des espaces verts
    for g in greens:
        gx, _, gz = polar(ECO_R, g)
        dd = math.hypot(x - gx, z - gz)
        if dd < 9: h = max(h, 3.5 * (1 - dd / 9) + 0.6)
    # talus exterieur autour du socle (raccord avec le fond marin, y local -2)
    if R + 8 <= r <= R + 20:
        t = (r - (R + 8)) / 12
        h = max(h, -2 + 3.5 * (1 - t) + 0.6 * math.sin(a * 0.3))
        mat = "S" if r > R + 10 else "R"
    return round(h, 2), mat
for xi in range(-HALF, HALF + 1, STEP):
    for zi in range(-HALF, HALF + 1, STEP):
        h, mat = relief(xi, zi)
        if h > 0.2 or (mat != "G" and h > -1.8):
            heights.append([xi, zi, h, mat])

layout = {
    "Radius": R, "Slots": slots, "House": HOUSE, "EconomyPads": eco_pos,
    # batiments historiques (Catalog.Buildings) et 6 batiments de civilisation, sur les dalles economiques
    "Buildings": {"Restaurant": eco_pos[2], "Chantier": eco_pos[4], "Labo": eco_pos[6]},
    "CivSpots": [eco_pos[i] for i in (3, 5, 7, 8, 9, 1)],
    "DecorSpots": [[round(polar(PLAZA_R + 3.5, 18 + 36 * k)[0], 2), 0, round(polar(PLAZA_R + 3.5, 18 + 36 * k)[2], 2)] for k in range(10)],
    "Gate": {"Outside": [round(ex + 16, 2), EY, 0], "Door": [round(ex + 0.4, 2), EY, 0], "Inside": [round(landing[0], 2), 3.0, 0]},
}
manifest = {"Parts": parts, "Layout": layout, "Relief": {"Step": STEP, "Cells": heights}}

# ===== Ecriture : manifeste JSON + module Luau genere =====
def lua(v, ind=""):
    if isinstance(v, dict):
        keys = sorted(v.keys(), key=lambda k: (isinstance(k, int), str(k)))
        items = []
        for k in keys:
            kk = "[%d]" % k if isinstance(k, int) else ("[\"%s\"]" % k if not k.isidentifier() else k)
            items.append("%s = %s" % (kk, lua(v[k], ind)))
        return "{ " + ", ".join(items) + " }"
    if isinstance(v, (list, tuple)): return "{" + ",".join(lua(x, ind) for x in v) + "}"
    if isinstance(v, bool): return "true" if v else "false"
    if v is None: return "nil"
    if isinstance(v, str): return "\"%s\"" % v
    if isinstance(v, float) and v == int(v): return str(int(v))
    return repr(v)

def write_outputs():
    os.makedirs(HERE, exist_ok=True)
    with open(os.path.join(HERE, "terrarium_manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=1)
    L = ["-- GENERE par sources/terrarium/build_terrarium.py (modele Blender du terrarium P5.3). Ne pas modifier a la main.",
         "-- Coordonnees locales Roblox autour du centre du sol interieur d'une parcelle (Config.Plots).",
         "-- Parts : { Name, Shape, Size, Pos, Rot (colonnes right, up, back), Color, Material, Transparency, Collide, Light, Group }",
         "return {",
         "\tRadius = %s," % lua(R),
         "\tLayout = %s," % lua({k: v for k, v in layout.items() if k != "Radius"}),
         "\tRelief = { Step = %d, Cells = {" % STEP]
    for c in heights: L.append("\t\t" + lua(c) + ",")
    L.append("\t} },")
    L.append("\tParts = {")
    for p in parts: L.append("\t\t" + lua(p) + ",")
    L.append("\t},")
    L.append("}")
    with open(os.path.join(REPO, "src", "shared", "TerrariumData.luau"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(L) + "\n")
    print("parts", len(parts), "relief", len(heights), "slots", sum(len(v) for v in slots.values()))

write_outputs()

# ===== Scene Blender (si lance dans Blender) =====
try:
    import bpy, bmesh
    from mathutils import Matrix
except ImportError:
    sys.exit(0)

def srgb_to_lin(c):
    c = c / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
root = bpy.data.collections.new("COL_Terrarium")
scene.collection.children.link(root)
groups = {}
mats = {}
def material(p):
    key = (tuple(p["Color"]), p["Material"], p["Transparency"])
    if key in mats: return mats[key]
    m = bpy.data.materials.new("M_%s_%d_%d_%d" % (p["Material"], *p["Color"]))
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    col = [srgb_to_lin(c) for c in p["Color"]] + [1]
    bsdf.inputs["Base Color"].default_value = col
    if p["Material"] == "Neon":
        bsdf.inputs["Emission Color"].default_value = col
        bsdf.inputs["Emission Strength"].default_value = 3
    if p["Material"] in ("Metal", "DiamondPlate"):
        bsdf.inputs["Metallic"].default_value = 0.8
        bsdf.inputs["Roughness"].default_value = 0.35
    if p["Transparency"] > 0:
        bsdf.inputs["Alpha"].default_value = 1 - p["Transparency"]
        try: m.surface_render_method = "BLENDED"
        except Exception: pass
    mats[key] = m
    return m

def geom(shape, size):
    bm = bmesh.new()
    sx, sy, sz = size
    if shape == "Block":
        bmesh.ops.create_cube(bm, size=1)
        bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=bm.verts)
    elif shape == "Ball":
        bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=12, radius=0.5)
        bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=bm.verts)
    elif shape == "Cylinder":
        bmesh.ops.create_cone(bm, cap_ends=True, segments=32, radius1=0.5, radius2=0.5, depth=1)
        # cone cree le long de Z : axe Roblox = X
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.pi / 2, 3, "Y"))
        bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=bm.verts)
    elif shape == "Wedge":
        v = [bm.verts.new(c) for c in [(-sx/2, -sy/2, -sz/2), (sx/2, -sy/2, -sz/2), (sx/2, -sy/2, sz/2), (-sx/2, -sy/2, sz/2),
                                         (-sx/2, sy/2, sz/2), (sx/2, sy/2, sz/2)]]
        for f in ((0, 1, 2, 3), (3, 2, 5, 4), (0, 4, 5, 1), (0, 3, 4), (1, 5, 2)): bm.faces.new([v[i] for i in f])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("mesh")
    bm.to_mesh(me)
    bm.free()
    return me

C = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # Roblox -> Blender
for p in parts:
    g = p["Group"]
    if g not in groups:
        col = bpy.data.collections.new("COL_" + g)
        root.children.link(col)
        groups[g] = col
    me = geom(p["Shape"], p["Size"])
    me.materials.append(material(p))
    ob = bpy.data.objects.new(p["Name"], me)
    r = p["Rot"]
    T = Matrix(((r[0][0], r[1][0], r[2][0], p["Pos"][0]), (r[0][1], r[1][1], r[2][1], p["Pos"][1]),
                (r[0][2], r[1][2], r[2][2], p["Pos"][2]), (0, 0, 0, 1)))
    ob.matrix_world = C @ T
    for k in ("Shape", "Material", "Group"): ob[k] = p[k]
    groups[g].objects.link(ob)

# relief : maillage low-poly (une case = un voxel Terrain de 4)
bm = bmesh.new()
for (x, z, h, mat) in heights:
    for q in ((x - 2, z - 2), (x + 2, z - 2), (x + 2, z + 2), (x - 2, z + 2)):
        pass
    top = [bm.verts.new((x + dx, -(z + dz), h)) for dx, dz in ((-2, -2), (2, -2), (2, 2), (-2, 2))]
    bm.faces.new(top)
me = bpy.data.meshes.new("relief")
bm.to_mesh(me)
bm.free()
rel = bpy.data.objects.new("Relief_Terrain", me)
me.materials.append(material({"Color": [110, 185, 90], "Material": "Grass", "Transparency": 0}))
rcol = bpy.data.collections.new("COL_Relief")
root.children.link(rcol)
rcol.objects.link(rel)

# lumiere et camera de controle
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
sun.data.energy = 3
sun.rotation_euler = (0.7, 0.2, 0.6)
scene.collection.objects.link(sun)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
scene.collection.objects.link(cam)
cam.location = (150, -120, 110)
d = Matrix.Translation((0, 0, 8)).to_translation() - cam.location
cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
scene.camera = cam
scene.world = bpy.data.worlds.new("W")
scene.world.color = (0.05, 0.25, 0.35)
scene.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE"
scene.render.resolution_x, scene.render.resolution_y = 1280, 800
os.makedirs(OUT_BLEND_DIR, exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT_BLEND_DIR, "Terrarium.blend"))
scene.render.filepath = os.path.join(OUT_BLEND_DIR, "rendu_terrarium.png")
bpy.ops.render.render(write_still=True)
cam.location = (0, -2, 150)
cam.rotation_euler = (0, 0, 0)
scene.render.filepath = os.path.join(OUT_BLEND_DIR, "rendu_terrarium_dessus.png")
bpy.ops.render.render(write_still=True)
print("BLEND OK", len(parts))
