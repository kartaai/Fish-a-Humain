# Fish a Human · Maisons V3 (6 metiers x 3 ages) + canne a peche, d'apres les fiches produit (21/12/2026).
# Repere Roblox : X droite, Y haut, Z vers la rue (facade). Origine : centre du sol du lot. Lot de reference 8 studs.
#   python build_maisons.py                       -> ecrit src/shared/HouseModels.luau (donnees des pieces)
#   blender -b -P build_maisons.py                -> construit tout dans Blender, rendus de controle + .blend + FBX
import math, os, sys

ROOT = os.path.dirname(os.path.abspath(__file__))
OUT_LUAU = os.path.join(ROOT, "..", "..", "src", "shared", "HouseModels.luau")
OUT_DIR = "C:/AI/maisons"

P = []  # pieces de l'objet en cours


def add(k, n, s, p, c, m="SmoothPlastic", r=(0, 0, 0), d=0, t=0):
    P.append(dict(k=k, n=n, s=tuple(s), p=tuple(p), c=tuple(c), m=m, r=tuple(r), d=d, t=t))


def box(n, sx, sy, sz, x, y, z, c, m="SmoothPlastic", **kw):  # y = bas de la piece
    add("B", n, (sx, sy, sz), (x, y + sy / 2, z), c, m, **kw)


def cyly(n, dia, h, x, y, z, c, m="SmoothPlastic", **kw):  # cylindre vertical, y = bas
    add("C", n, (h, dia, dia), (x, y + h / 2, z), c, m, r=(0, 0, 90), **kw)


def cylz(n, dia, th, x, y, z, c, m="SmoothPlastic", **kw):  # disque face a la rue, y = centre
    add("C", n, (th, dia, dia), (x, y, z), c, m, r=(0, 90, 0), **kw)


def cylx(n, dia, th, x, y, z, c, m="SmoothPlastic", **kw):  # disque face au cote, y = centre
    add("C", n, (th, dia, dia), (x, y, z), c, m, **kw)


def ball(n, dia, x, y, z, c, m="SmoothPlastic", **kw):  # y = centre
    add("S", n, (dia, dia, dia), (x, y, z), c, m, **kw)


def wedge(n, sx, sy, sz, x, y, z, c, m="SmoothPlastic", yaw=0, **kw):  # y = bas ; pente vers -Z local (haut a +Z)
    add("W", n, (sx, sy, sz), (x, y + sy / 2, z), c, m, r=(0, yaw, 0), **kw)


# Couleurs communes
CREAM, DARK, WHITE = (240, 225, 195), (45, 45, 50), (245, 245, 240)
TEAL_GLASS, LAMP, GOLD = (70, 215, 205), (255, 225, 120), (225, 175, 60)
GREEN, BROWN, STONE = (70, 160, 70), (130, 80, 45), (155, 150, 145)


def window(x, y, w, h, z, frame, face=1, arch=False, lamp=True, glass=TEAL_GLASS):
    """Fenetre sur la facade z (face=1 rue, -1 arriere) : cadre, vitre, lampe interieure."""
    box("WinFrame", w + 0.3, h + 0.3, 0.2, x, y - 0.15, z + face * 0.05, frame)
    box("WinGlass", w, h, 0.2, x, y, z + face * 0.12, glass, "Glass", t=0.15)
    if arch:
        cylz("WinArchF", w + 0.3, 0.2, x, y + h, z + face * 0.05, frame)
        cylz("WinArch", w, 0.2, x, y + h, z + face * 0.12, glass, "Glass", t=0.15)
    if lamp:
        ball("WinLamp", 0.35, x, y + h * 0.75, z - face * 0.15, LAMP, "Neon", d=1)


def lantern(x, y, z):
    box("Lantern", 0.4, 0.55, 0.4, x, y, z, DARK, "Metal", d=1)
    ball("LanternLight", 0.3, x, y + 0.28, z, LAMP, "Neon", d=1)


def plant(x, z, pot=BROWN, leaf=GREEN, flowers=False):
    cyly("Pot", 0.9, 0.8, x, 0, z, pot, "Wood", d=1)
    ball("Leaves", 1.1, x, 1.2, z, leaf, "Grass", d=1)
    if flowers:
        for dx in (-0.3, 0.3):
            ball("Flower", 0.3, x + dx, 1.65, z + 0.2, WHITE, d=1)


def flowerbox(x, y, z, w=1.6):
    box("FlowerBox", w, 0.4, 0.45, x, y, z, BROWN, "Wood", d=1)
    for i in range(3):
        ball("Flower", 0.35, x - w / 3 + i * w / 3, y + 0.5, z, WHITE if i != 1 else (250, 210, 80), d=1)
        ball("Leaf", 0.4, x - w / 3 + i * w / 3, y + 0.3, z + 0.15, GREEN, "Grass", d=1)


def path(x, d):
    box("Path", 1.6, 0.08, 5.0 - d / 2, x, 0, (5.0 + d / 2) / 2, (215, 200, 170), "Slate")


# ===================== Maisons (age 1 : village, fideles aux fiches) =====================
HOUSES = {}


def cook():  # Cuisinier : restaurant brique rouge, store raye, enseigne poele
    RED = (190, 55, 45)
    D, F = 6.4, 3.2
    box("Plinth", 8.2, 0.8, 6.6, 0, 0, 0, CREAM, "Slate")
    box("Walls", 7.8, 5.0, D, 0, 0.8, 0, RED, "Brick")
    box("BandLow", 8.0, 0.5, D + 0.2, 0, 0.8, 0, CREAM)
    box("Cornice", 8.4, 0.6, 6.8, 0, 5.8, 0, CREAM)
    box("Parapet", 7.8, 1.4, D, 0, 6.4, 0, RED, "Brick")
    box("Cap", 8.3, 0.4, 6.7, 0, 7.8, 0, CREAM)
    for x in (-3.5, 3.5):
        for z in (-2.8, 2.8):
            box("CapBlock", 1.4, 0.7, 1.2, x, 7.9, z, CREAM)
    for i in range(8):  # store raye rouge et blanc, retombee festonnee
        col = RED if i % 2 == 0 else WHITE
        wedge("Awning", 1.0, 1.1, 1.5, -3.5 + i, 4.5, F + 0.75, col, yaw=180)
        ball("Scallop", 0.9, -3.5 + i, 4.5, F + 1.35, col, d=1)
    for x in (-3.95, 3.95):
        wedge("AwningSide", 0.15, 1.1, 1.5, x, 4.5, F + 0.75, RED, yaw=180)
    box("DoorFrame", 2.0, 3.2, 0.2, 0, 0.8, F + 0.05, CREAM)
    box("Door", 1.4, 2.4, 0.2, 0, 0.8, F + 0.15, (180, 40, 40))
    cylz("DoorArch", 1.4, 0.2, 0, 3.2, F + 0.15, (180, 40, 40))
    box("DoorWin", 0.8, 0.8, 0.1, 0, 2.6, F + 0.27, TEAL_GLASS, "Glass")
    ball("Knob", 0.2, 0.5, 1.9, F + 0.3, GOLD, "Metal", d=1)
    for x in (-2.6, 2.6):
        window(x, 1.5, 2.2, 2.4, F, (30, 95, 95))
        lantern(x / 2.6 * 1.25, 2.9, F + 0.35)
    for x in (-2.0, 2.0):
        window(x, 2.2, 1.8, 1.6, -F, CREAM, face=-1)
    cylz("SignBack", 3.2, 0.25, 0.6, 8.7, F - 0.1, RED)
    cylz("Pan", 2.7, 0.3, 0.6, 8.7, F + 0.1, (40, 40, 45), "Metal")
    cylz("Egg", 1.9, 0.12, 0.6, 8.7, F + 0.3, WHITE)
    ball("Yolk", 0.8, 0.6, 8.7, F + 0.4, (250, 190, 30))
    box("PanHandle", 0.4, 2.0, 0.3, 2.3, 9.2, F + 0.1, (40, 40, 45), "Metal", r=(0, 0, -50))
    cyly("Barrel", 1.1, 1.0, -3.5, 0, F + 0.9, BROWN, "Wood", d=1)
    ball("BarrelPlant", 1.3, -3.5, 1.4, F + 0.9, GREEN, "Grass", d=1)
    flowerbox(-2.4, 1.0, F + 0.4)
    cyly("TableLeg", 0.15, 1.1, 2.8, 0, F + 1.0, DARK, "Metal", d=1)
    cyly("TableTop", 1.3, 0.12, 2.8, 1.1, F + 1.0, WHITE, d=1)
    cyly("TableCloth", 1.35, 0.1, 2.8, 1.14, F + 1.0, RED, d=1)
    ball("Vase", 0.35, 2.8, 1.45, F + 1.0, WHITE, d=1)
    for x in (1.8, 3.8):
        box("ChairSeat", 0.7, 0.15, 0.7, x, 0.6, F + 1.0, RED, d=1)
        box("ChairBack", 0.7, 0.9, 0.12, x, 0.75, F + 0.6, BROWN, "Wood", d=1)
    path(0, 2 * F)
    return dict(split=5.8, W=7.8, D=2 * F, x0=0)


def worker():  # Ouvrier : atelier briques, toit en sheds vitres, cheminee, tuyaux, enseigne marteau
    BR, ST = (200, 85, 55), (65, 67, 75)
    F = 3.1
    box("Plinth", 8.0, 0.7, 6.6, 0, 0, 0, (130, 120, 115), "Slate")
    box("Walls", 7.6, 5.0, 2 * F, 0, 0.7, 0, BR, "Brick")
    box("SteelBand", 7.9, 0.35, 2 * F + 0.3, 0, 3.6, 0, ST, "Metal")
    box("SteelTop", 7.9, 0.35, 2 * F + 0.3, 0, 5.5, 0, ST, "Metal")
    for x in (-3.8, 3.8):
        for z in (-F, F):
            box("Post", 0.4, 5.0, 0.4, x, 0.7, z, ST, "Metal")
    for i, x in enumerate((-1.9, 1.9)):  # deux sheds
        wedge("Shed", 2 * F + 0.2, 2.5, 3.8, x, 5.85, 0, ST, "Metal", yaw=-90)
        wedge("ShedGlass", 0.1, 2.0, 3.0, x + 0.3, 5.95, F + 0.15, TEAL_GLASS, "Glass", yaw=-90, t=0.1)
    box("ChimneyBase", 1.3, 5.2, 1.3, -3.0, 5.85, -1.6, BR, "Brick")
    box("ChimneyCap", 1.6, 0.5, 1.6, -3.0, 11.05, -1.6, ST, "Metal")
    box("ChimneyBand", 1.5, 0.35, 1.5, -3.0, 9.0, -1.6, ST, "Metal")
    cylz("SignPlate", 2.6, 0.25, 0.3, 4.9, F + 0.15, ST, "Metal")
    box("HammerHandle", 0.35, 1.7, 0.2, 0.15, 4.0, F + 0.35, (240, 190, 40), r=(0, 0, -40))
    box("HammerHead", 1.3, 0.55, 0.3, 0.75, 5.2, F + 0.35, (240, 190, 40), r=(0, 0, -40))
    box("DoorArchB", 2.0, 3.1, 0.2, -0.3, 0.7, F + 0.05, (175, 70, 45), "Brick")
    box("Door", 1.4, 2.4, 0.2, -0.3, 0.7, F + 0.15, ST)
    cylz("DoorArch", 1.4, 0.2, -0.3, 3.1, F + 0.15, ST)
    box("DoorWin", 0.8, 0.7, 0.1, -0.3, 2.5, F + 0.27, TEAL_GLASS, "Glass")
    lantern(-1.6, 2.8, F + 0.35)
    lantern(1.0, 2.8, F + 0.35)
    window(2.4, 1.8, 1.3, 1.3, F, ST)
    for x in (-1.8, 1.8):
        window(x, 1.8, 1.5, 1.4, -F, ST, face=-1)
    cyly("Pipe", 0.6, 4.2, -4.1, 0, 1.4, (120, 120, 125), "Metal")
    cylx("PipeElbow", 0.6, 0.9, -3.7, 4.0, 1.4, (120, 120, 125), "Metal")
    cylz("Gear", 1.1, 0.25, -2.6, 2.7, F + 0.2, (120, 120, 125), "Metal", d=1)
    ball("GearHub", 0.35, -2.6, 2.7, F + 0.35, (90, 90, 95), "Metal", d=1)
    for y in (0, 1.0):
        box("Crate", 1.0, 1.0, 1.0, -3.5, y, F + 0.75, (165, 100, 50), "WoodPlanks", d=1)
    for i in range(3):
        box("Plank", 1.8, 0.3, 0.7, -2.0, i * 0.3, F + 1.0 - i * 0.05, (245, 185, 50), "Wood", d=1)
    box("BenchTop", 2.0, 0.2, 0.9, 2.6, 1.0, F + 0.8, (150, 90, 45), "Wood", d=1)
    for x in (1.8, 3.4):
        box("BenchLeg", 0.2, 1.0, 0.2, x, 0, F + 0.8, (120, 70, 40), "Wood", d=1)
    cylz("Saw", 0.9, 0.08, 3.1, 1.65, F + 0.8, (190, 190, 195), "Metal", d=1)
    box("Vice", 0.5, 0.4, 0.4, 2.1, 1.2, F + 0.8, (60, 120, 140), "Metal", d=1)
    path(-0.3, 2 * F)
    return dict(split=5.5, W=7.6, D=2 * F, x0=0)


def optician():  # Opticien : boutique verte haute, dome cuivre, lunettes geantes
    MINT, MD, COP = (150, 215, 185), (80, 165, 145), (195, 105, 65)
    F = 2.9
    box("Plinth", 6.6, 0.8, 6.2, 0, 0, 0, MD)
    box("Floor1", 6.0, 4.6, 2 * F, 0, 0.8, 0, MINT)
    box("Balcony", 6.6, 0.6, 6.4, 0, 5.4, 0, CREAM)
    box("Floor2", 5.6, 4.0, 2 * F - 0.4, 0, 6.0, 0, MINT)
    box("Cornice", 6.2, 0.6, 6.0, 0, 10.0, 0, CREAM)
    for x in (-2.95, 2.95):
        for z in (-F, F):
            box("Pilaster", 0.6, 9.2, 0.6, x, 0.8, z, CREAM)
    ball("Dome", 5.2, 0, 10.6, 0, COP, "Metal")
    cyly("DomeRing", 5.4, 0.35, 0, 10.6, 0, (170, 90, 55), "Metal")
    box("Dormer", 1.0, 1.0, 0.8, 0, 11.0, 2.2, CREAM)
    box("DormerGlass", 0.7, 0.7, 0.1, 0, 11.15, 2.62, TEAL_GLASS, "Glass")
    cyly("Knob", 0.8, 0.4, 0, 13.1, 0, COP, "Metal")
    for x in (-2.8, 2.8):
        for z in (-2.6, 2.6):
            ball("Finial", 0.45, x, 10.9, z, COP, "Metal", d=1)
    box("DoorFrame", 1.9, 3.3, 0.2, 0, 0.8, F + 0.05, CREAM)
    box("Door", 1.3, 2.5, 0.2, 0, 0.8, F + 0.15, (25, 100, 110))
    cylz("DoorArch", 1.3, 0.2, 0, 3.3, F + 0.15, TEAL_GLASS, "Glass")
    for x in (-2.0, 2.0):
        window(x, 1.4, 1.5, 2.4, F, (25, 100, 110))
        add("C", "Awning", (1.9, 1.7, 1.7), (x, 4.1, F + 0.15), (30, 120, 125))
        lantern(x / 2 * 0.95, 3.0, F + 0.35)
        window(x * 0.85, 6.8, 1.3, 1.9, F - 0.2, (25, 100, 110), arch=True)
        box("Rail", 1.7, 0.6, 0.1, x * 0.85, 6.0, F + 0.35, (25, 90, 100), "Metal", d=1)
        flowerbox(x * 0.85, 6.0, F + 0.15)
        window(x * 0.9, 1.6, 1.3, 2.0, -F, (25, 100, 110), face=-1, arch=True)
        window(x * 0.85, 6.8, 1.3, 1.9, -F + 0.2, (25, 100, 110), face=-1, arch=True)
        box("FlowerPot", 0.7, 0.7, 0.7, x * 0.8, 0, F + 0.9, CREAM, d=1)
        ball("Flowers", 0.8, x * 0.8, 1.0, F + 0.9, WHITE, d=1)
    NAVY, LENS = (30, 50, 120), (170, 230, 255)
    for x in (-1.05, 1.05):  # lunettes geantes
        cylz("GlassRim", 1.9, 0.3, x, 5.7, F + 0.55, NAVY)
        cylz("GlassLens", 1.45, 0.2, x, 5.7, F + 0.75, LENS, "Glass", t=0.2)
    box("GlassBridge", 0.5, 0.25, 0.25, 0, 5.85, F + 0.6, NAVY)
    path(0, 2 * F)
    return dict(split=5.4, W=6.0, D=2 * F, x0=0)


def scientist():  # Scientifique : observatoire violet, coupole vitree, telescope dore, fiole
    PUR, PD = (125, 65, 175), (95, 45, 140)
    F = 3.2
    box("Plinth", 7.8, 0.8, 6.8, 0, 0, 0, PD)
    box("Lower", 7.4, 4.6, 2 * F, 0, 0.8, 0, PUR, "Brick")
    box("Terrace", 7.8, 0.5, 6.8, 0, 5.4, 0, CREAM)
    cyly("Tower", 4.8, 4.2, 0, 5.9, -0.3, PUR, "Brick")
    cyly("TowerRing", 5.2, 0.5, 0, 10.1, -0.3, CREAM)
    ball("Cupola", 4.6, 0, 10.6, -0.3, (110, 220, 235), "Glass", t=0.3)
    for a in (0, 60, 120):
        add("C", "CupolaRib", (0.15, 4.7, 4.7), (0, 10.6, -0.3), GOLD, "Metal", r=(0, a, 0))
    cyly("CupolaCap", 0.9, 0.4, 0, 12.85, -0.3, GOLD, "Metal")
    add("C", "Telescope", (3.2, 0.75, 0.75), (1.5, 12.0, 0.5), GOLD, "Metal", r=(0, -20, 35))
    add("C", "TelescopeEye", (0.2, 0.6, 0.6), (2.8, 12.95, 0.05), DARK, "Metal", r=(0, -20, 35))
    for x in (-3.5, 3.5):  # balustrades dorees de la terrasse
        box("RailSide", 0.12, 0.12, 6.4, x, 6.6, 0, GOLD, "Metal", d=1)
        for z in (-2.6, 0, 2.6):
            cyly("Baluster", 0.2, 0.8, x, 5.9, z, GOLD, "Metal", d=1)
            ball("BalTop", 0.3, x, 6.8, z, GOLD, "Metal", d=1)
    box("RailFront", 7.0, 0.12, 0.12, 0, 6.6, 3.2, GOLD, "Metal", d=1)
    box("Portico", 2.8, 4.4, 0.8, -0.6, 0.8, F + 0.3, CREAM)
    box("Door", 1.4, 2.4, 0.2, -0.6, 0.8, F + 0.75, PD)
    cylz("DoorArch", 1.4, 0.2, -0.6, 3.2, F + 0.75, TEAL_GLASS, "Glass")
    box("SignPlate", 1.4, 1.4, 0.2, -0.6, 3.9, F + 0.75, (60, 40, 80))
    ball("Flask", 0.8, -0.6, 4.4, F + 0.9, (200, 120, 255), "Neon")
    cylz("FlaskNeck", 0.3, 0.2, -0.6, 5.0, F + 0.9, (230, 200, 255))
    window(2.3, 1.5, 1.9, 2.5, F, (40, 40, 110), arch=True)
    window(-2.9, 1.8, 0.9, 1.8, F, (40, 40, 110), arch=True)
    window(0, 7.0, 1.5, 1.8, 2.1, (40, 40, 110), arch=True)
    for x in (-2.2, 2.2):
        window(x, 1.6, 1.4, 2.2, -F, (40, 40, 110), face=-1, arch=True)
    for x in (-3.4, 3.5):
        wedge("Crystal", 0.5, 0.9, 0.5, x, 0.8, F + 0.4, (230, 150, 255), "Neon", d=1)
    lantern(-2.2, 2.6, F + 0.4)
    lantern(1.0, 2.6, F + 0.8)
    ball("Orb", 0.6, -2.6, 6.2, 2.4, (215, 170, 255), "Neon", d=1)
    path(-0.6, 2 * F + 1.4)
    return dict(split=5.4, W=7.4, D=2 * F, x0=0)


def architect():  # Architecte : villa moderne blanche, toit monopente bleu, grandes baies
    NAVY, BLUE = (35, 60, 145), (40, 85, 195)
    F = 3.1
    box("Plinth", 8.2, 0.5, 6.6, 0, 0, 0, (150, 150, 155), "Slate")
    box("Walls", 7.8, 7.5, 2 * F, 0, 0.5, 0, WHITE)
    wedge("Gable", 2 * F, 2.6, 7.8, 0, 8.0, 0, WHITE, yaw=90)
    add("B", "Roof", (8.8, 0.4, 2 * F + 0.8), (0, 9.5, 0), BLUE, r=(0, 0, 17.2))
    box("Facia", 7.9, 0.3, 0.2, 0, 7.9, F + 0.1, NAVY)
    box("BigFrame", 4.6, 5.6, 0.2, -1.5, 2.6, F + 0.05, NAVY)
    box("BigGlass", 4.2, 5.2, 0.2, -1.5, 2.8, F + 0.12, TEAL_GLASS, "Glass", t=0.15)
    for x in (-2.9, -1.5, -0.1):
        box("Mullion", 0.12, 5.2, 0.1, x, 2.8, F + 0.25, NAVY, d=1)
    box("Transom", 4.2, 0.12, 0.1, -1.5, 5.4, F + 0.25, NAVY, d=1)
    for x in (-2.6, -1.0):
        ball("Pendant", 0.4, x, 6.6, F - 0.3, LAMP, "Neon", d=1)
    box("Stairs", 1.6, 0.25, 1.6, -2.4, 2.0, F - 0.9, (140, 90, 50), "Wood", d=1)
    box("Canopy", 2.2, 0.3, 1.0, -0.6, 3.0, F + 0.5, WHITE)
    box("Door", 1.2, 2.5, 0.2, -0.6, 0.5, F + 0.3, NAVY)
    lantern(-1.6, 2.2, F + 0.45)
    lantern(0.4, 2.2, F + 0.45)
    box("Column", 0.5, 7.5, 0.4, 1.0, 0.5, F + 0.1, WHITE)
    window(2.6, 1.0, 1.4, 2.4, F, NAVY)
    box("BalconySlab", 2.8, 0.3, 1.4, 2.6, 4.3, F + 0.6, WHITE)
    box("BalconyRail", 2.8, 0.9, 0.1, 2.6, 4.6, F + 1.25, (120, 210, 230), "Glass", t=0.35)
    window(2.6, 4.8, 1.4, 1.8, F, NAVY)
    box("Banner", 1.5, 1.8, 0.15, 2.6, 6.2, F + 0.15, WHITE)
    box("CompassL", 0.15, 1.3, 0.1, 2.35, 6.4, F + 0.28, NAVY, r=(0, 0, -18))
    box("CompassR", 0.15, 1.3, 0.1, 2.85, 6.4, F + 0.28, NAVY, r=(0, 0, 18))
    ball("CompassTop", 0.3, 2.6, 7.7, F + 0.28, GOLD, "Metal")
    box("DrawBoard", 1.6, 0.1, 1.1, 2.8, 1.3, F + 1.1, (90, 170, 220), r=(30, 0, 0), d=1)
    for x in (2.2, 3.4):
        box("DrawLeg", 0.12, 1.3, 0.12, x, 0, F + 1.1, BROWN, "Wood", d=1)
    cyly("Stool", 0.5, 0.7, 1.7, 0, F + 1.3, NAVY, d=1)
    cyly("Rolls", 0.5, 1.0, 3.7, 0, F + 0.5, (240, 235, 215), d=1)
    plant(-3.4, F + 0.8, pot=(150, 150, 155))
    plant(3.6, F + 1.6 - 0.9, pot=(150, 150, 155))
    flowerbox(-3.6, 3.6, F + 0.3, w=0.9)
    for x in (-2.0, 2.0):
        window(x, 1.5, 2.4, 2.0, -F, NAVY, face=-1)
        window(x, 4.8, 2.4, 2.0, -F, NAVY, face=-1)
    path(-0.6, 2 * F)
    return dict(split=4.2, W=7.8, D=2 * F, x0=0)


def farmer():  # Agriculteur : ferme jaune a colombages, toit vert, silo, potager
    YEL, TIM, GRN = (240, 200, 75), (135, 85, 45), (70, 140, 60)
    F, X = 2.9, -1.0
    box("Plinth", 6.4, 1.0, 6.2, X, 0, 0, STONE, "Cobblestone")
    box("Walls", 6.0, 3.4, 2 * F, X, 1.0, 0, YEL, "WoodPlanks")
    for x in (X - 2.95, X + 2.95):
        for z in (-F, F):
            box("Timber", 0.35, 3.4, 0.35, x, 1.0, z, TIM, "Wood")
    box("Beam", 6.2, 0.35, 0.3, X, 3.3, F + 0.05, TIM, "Wood")
    wedge("RoofF", 6.8, 2.4, 3.4, X, 4.4, F / 2 + 0.25, GRN, "Slate", yaw=180)
    wedge("RoofB", 6.8, 2.4, 3.4, X, 4.4, -F / 2 - 0.25, GRN, "Slate")
    wedge("GableL", 3.6, 2.2, 1.9, X - 0.95, 4.4, 1.9, GRN, "Slate", yaw=90)
    wedge("GableR", 3.6, 2.2, 1.9, X + 0.95, 4.4, 1.9, GRN, "Slate", yaw=-90)
    wedge("GableWallL", 0.2, 1.6, 1.35, X - 0.68, 4.4, F + 0.4, YEL, "WoodPlanks", yaw=90)
    wedge("GableWallR", 0.2, 1.6, 1.35, X + 0.68, 4.4, F + 0.4, YEL, "WoodPlanks", yaw=-90)
    box("GableWin", 0.9, 0.7, 0.1, X, 4.6, F + 0.55, TEAL_GLASS, "Glass")
    flowerbox(X, 4.3, F + 0.65, w=1.0)
    box("TimberX1", 0.2, 1.8, 0.1, X - 0.45, 4.5, F + 0.6, TIM, "Wood", r=(0, 0, 35), d=1)
    box("TimberX2", 0.2, 1.8, 0.1, X + 0.45, 4.5, F + 0.6, TIM, "Wood", r=(0, 0, -35), d=1)
    box("DoorFrame", 2.2, 2.5, 0.2, X, 1.0, F + 0.05, TIM, "Wood")
    box("Door", 1.8, 2.2, 0.2, X, 1.0, F + 0.15, (75, 125, 55), "WoodPlanks")
    box("DoorX", 0.15, 2.4, 0.1, X - 0.45, 1.1, F + 0.27, (60, 100, 45), r=(0, 0, 37), d=1)
    box("DoorX2", 0.15, 2.4, 0.1, X + 0.45, 1.1, F + 0.27, (60, 100, 45), r=(0, 0, -37), d=1)
    for x in (X - 2.0, X + 2.0):
        window(x, 1.8, 0.9, 1.0, F, TIM)
        box("ShutterL", 0.4, 1.1, 0.12, x - 0.75, 1.75, F + 0.2, (80, 130, 60), "Wood")
        box("ShutterR", 0.4, 1.1, 0.12, x + 0.75, 1.75, F + 0.2, (80, 130, 60), "Wood")
        window(x, 1.8, 0.9, 1.0, -F, TIM, face=-1)
    lantern(X - 1.4, 2.6, F + 0.35)
    lantern(X + 1.4, 2.6, F + 0.35)
    cyly("SiloBase", 2.8, 1.2, 3.0, 0, -0.8, STONE, "Cobblestone")
    cyly("Silo", 2.4, 6.0, 3.0, 1.2, -0.8, YEL, "WoodPlanks")
    ball("SiloDome", 2.4, 3.0, 7.2, -0.8, (150, 145, 160), "Metal")
    cyly("SiloTop", 0.5, 0.4, 3.0, 8.3, -0.8, (120, 115, 130), "Metal")
    for x in (2.6, 3.4):
        box("LadderRail", 0.12, 6.0, 0.12, x, 1.2, 0.45, TIM, "Wood", d=1)
    for i in range(8):
        box("Rung", 0.8, 0.1, 0.1, 3.0, 1.6 + i * 0.7, 0.45, TIM, "Wood", d=1)
    ball("Wheat", 0.8, 3.0, 5.5, 0.45, (250, 200, 40), "Neon", d=1)
    for x, fruit in ((X - 2.0, (245, 130, 40)), (X + 2.1, (220, 40, 35))):
        box("Planter", 2.0, 0.6, 0.9, x, 0, F + 1.0, (150, 95, 50), "WoodPlanks", d=1)
        for k in range(4):
            ball("Veg", 0.38, x - 0.7 + k * 0.47, 0.75, F + 1.0, fruit, d=1)
            ball("VegLeaf", 0.3, x - 0.7 + k * 0.47, 1.0, F + 1.0, GREEN, "Grass", d=1)
    ball("Sack", 0.9, 3.6, 0.45, 1.3, (215, 185, 130), "Fabric", d=1)
    ball("Sack2", 0.75, 3.0, 0.38, 1.7, (215, 185, 130), "Fabric", d=1)
    plant(-4.0 + 0.3, -1.0)
    path(X, 2 * F)
    return dict(split=4.4, W=6.0, D=2 * F, x0=X)


BUILDERS = {"Farmer": farmer, "Cook": cook, "Architect": architect, "Worker": worker, "Optician": optician, "Scientist": scientist}
EMBLEM = {"Farmer": (250, 200, 40), "Cook": (240, 70, 60), "Architect": (60, 140, 255), "Worker": (255, 200, 40),
          "Optician": (90, 200, 255), "Scientist": (210, 120, 255)}


# ===================== Ages 2 et 3 : un etage de plus, materiaux industriels puis futuristes =====================
def vspan(q):
    k, s, p, r = q["k"], q["s"], q["p"], q["r"]
    if r == (0, 0, 0) and k in ("B", "W"):
        return p[1] - s[1] / 2, p[1] + s[1] / 2, True
    if k == "C" and r == (0, 0, 90):
        return p[1] - s[0] / 2, p[1] + s[0] / 2, True
    return p[1], p[1], False


def lighten(c, a):
    return tuple(int(v + (255 - v) * a) for v in c)


def evolve(base, info, age, job):
    if age == 1:
        return [dict(q) for q in base]
    split, W, D, X = info["split"], info["W"], info["D"], info["x0"]
    FL = 3.0
    out = []
    for q in base:
        q = dict(q)
        lo, hi, vert = vspan(q)
        if q["n"] == "Path":
            out.append(q)
            continue
        if hi <= split + 0.01:
            pass
        elif lo >= split - 0.01 or (not vert and q["p"][1] > split):
            q["p"] = (q["p"][0], q["p"][1] + FL, q["p"][2])
        else:  # piece qui traverse la limite : on l'allonge (murs, piliers, silo, tuyaux)
            s = list(q["s"])
            s[0 if q["k"] == "C" else 1] += FL
            q["s"], q["p"] = tuple(s), (q["p"][0], q["p"][1] + FL / 2, q["p"][2])
        if age == 3:
            if q["m"] in ("Brick", "WoodPlanks", "Cobblestone", "Slate", "Wood"):
                q["m"], q["c"] = "SmoothPlastic", lighten(q["c"], 0.3)
            if q["m"] == "Glass":
                q["c"] = (140, 240, 255)
            if q["n"] == "WinLamp":
                q["c"] = (150, 245, 255)
        elif q["m"] in ("SmoothPlastic",) and q["c"] == CREAM:
            q["c"], q["m"] = (150, 155, 165), "Metal"  # age 2 : boiseries cremes -> acier
        out.append(q)
    global P
    P = out
    fz = D / 2
    top = max(vspan(q)[1] for q in out if q["n"] != "Telescope" and abs(q["p"][0] - X) < max(1.5, q["s"][0] / 2) and abs(q["p"][2]) < max(1.5, q["s"][2] / 2))
    nwin = max(2, int(W // 2.4))
    if age == 2:
        ST = (70, 72, 80)
        box("FloorBandA", W + 0.3, 0.35, D + 0.3, X, split, 0, ST, "Metal")
        box("FloorBandB", W + 0.3, 0.35, D + 0.3, X, split + FL - 0.35, 0, ST, "Metal")
        for i in range(nwin):
            x = X - W / 2 + W * (i + 0.5) / nwin
            window(x, split + 0.8, 1.2, 1.4, fz, ST)
            window(x, split + 0.8, 1.2, 1.4, -fz, ST, face=-1)
        cyly("Stack", 0.9, top + 1.5, X + W / 2 - 0.5, 0, -D / 2 - 0.2, (110, 110, 115), "Metal")
        cyly("StackRing", 1.1, 0.3, X + W / 2 - 0.5, top + 1.2, -D / 2 - 0.2, (200, 60, 40), "Metal")
        box("Generator", 1.6, 1.4, 0.9, X - W / 2 + 1.2, 0, -D / 2 - 0.45, (120, 125, 130), "DiamondPlate")
        box("GenVent", 1.2, 0.3, 0.1, X - W / 2 + 1.2, 0.9, -D / 2 - 0.95, (60, 60, 65), "Metal", d=1)
        cyly("SidePipe", 0.45, split + FL, X + W / 2 + 0.25, 0, D / 4, (120, 120, 125), "Metal")
    else:
        CY = (80, 240, 255)
        box("GlassFloor", W - 0.3, FL - 0.3, D - 0.3, X, split + 0.15, 0, (120, 220, 255), "Glass", t=0.25)
        box("NeonA", W + 0.2, 0.15, D + 0.2, X, split, 0, CY, "Neon")
        box("NeonB", W + 0.2, 0.15, D + 0.2, X, split + FL - 0.15, 0, CY, "Neon")
        for i in range(nwin + 1):
            x = X - W / 2 + W * i / nwin
            box("Fin", 0.15, FL - 0.3, 0.3, x, split + 0.15, fz, (230, 235, 245), "Metal")
        ball("CoreLight", 1.2, X, split + FL / 2, 0, lighten(EMBLEM[job], 0.2), "Neon", d=1)
        add("C", "Halo", (0.15, W * 0.4, W * 0.4), (X, top + 2.0, 0), EMBLEM[job], "Neon", r=(0, 0, 90))
        cyly("Mast", 0.2, 2.2, X, top, 0, (220, 225, 235), "Metal")
        ball("MastTip", 0.4, X, top + 2.3, 0, EMBLEM[job], "Neon")
        box("Solar", 2.0, 0.12, 1.4, X - W / 2 + 1.3, top - 0.2, -D / 2 + 1.0, (30, 50, 110), "Glass", r=(-20, 0, 0))
        box("Strip", 0.15, split + FL, 0.15, X - W / 2 - 0.05, 0, fz + 0.05, CY, "Neon", d=1)
        box("Strip2", 0.15, split + FL, 0.15, X + W / 2 + 0.05, 0, fz + 0.05, CY, "Neon", d=1)
    res = P
    P = []
    return res


# ===================== Canne a peche (repere de la canne : poignee en bas, scion vers +Y, moulinet a +X) =====================
def rod():
    OR, BRN, NAVY, TEALC, ORA = (235, 145, 40), (110, 65, 40), (35, 45, 95), (60, 210, 210), (245, 110, 30)
    cyly("ButtCap", 0.46, 0.22, 0, 0, 0, ORA)
    cyly("RodHandle", 0.42, 1.15, 0, 0.22, 0, BRN, "Wood")
    for y in (0.3, 1.0):
        cyly("GripRing", 0.48, 0.1, 0, y, 0, TEALC)
    for y in (0.55, 0.75):
        ball("GripGem", 0.14, 0, y, 0.21, GOLD, "Metal")
    cyly("ReelSeat", 0.46, 0.16, 0, 1.37, 0, NAVY)
    ball("SeatBolt", 0.12, 0.24, 1.45, 0, GOLD, "Metal")
    cyly("RodLow", 0.34, 1.5, 0, 1.53, 0, OR, "Wood")
    cyly("Ferrule", 0.38, 0.12, 0, 2.3, 0, (250, 200, 40), "Metal")
    cyly("Mid", 0.27, 1.6, 0, 3.03, 0, OR, "Wood")  # segment flexible 1 (os Mid)
    for y, pre in ((2.6, ""), (3.7, "Mid_")):
        cyly(pre + "GuideBand", 0.32, 0.12, 0, y, 0, NAVY)
        cylz(pre + "GuideRing", 0.42, 0.1, 0.34, y + 0.06, 0, NAVY)
        ball(pre + "GuideBolt", 0.1, 0.17, y + 0.06, 0.08, GOLD, "Metal")
    cyly("Tip", 0.2, 1.5, 0, 4.63, 0, OR, "Wood")  # scion flexible (os Tip)
    cyly("Tip_Band", 0.24, 0.1, 0, 5.0, 0, NAVY)
    cylz("Tip_Ring", 0.34, 0.08, 0.28, 5.05, 0, NAVY)
    cylz("Tip_TopRing", 0.3, 0.08, 0, 6.15, 0, NAVY)
    cylx("Reel", 0.95, 0.36, 0.42, 1.6, 0, NAVY)  # moulinet
    cylx("Reel_Face", 0.6, 0.06, 0.62, 1.6, 0, TEALC)
    cylx("Crank", 0.22, 0.1, 0.68, 1.6, 0, GOLD, "Metal")  # manivelle (animee autour de +X)
    box("Crank_Arm", 0.08, 0.5, 0.1, 0.72, 1.8, 0, GOLD, "Metal")
    ball("Crank_Knob", 0.2, 0.76, 2.07, 0, ORA)
    res = list(P)
    P.clear()
    return res


# ===================== Sortie Luau =====================
def collect():
    houses, infos = {}, {}
    for job, fn in BUILDERS.items():
        P.clear()
        info = fn()
        base = list(P)
        P.clear()
        houses[job] = {a: evolve(base, info, a, job) for a in (1, 2, 3)}
        infos[job] = info
    return houses, rod()


def check(houses):
    bad = []
    for job, ages in houses.items():
        for a, parts in ages.items():
            for q in parts:
                lo, hi, _ = vspan(q)
                x, z = q["p"][0], q["p"][2]
                if abs(x) > 4.7 or abs(z) > 5.05 or hi > 19:
                    bad.append((job, a, q["n"], round(x, 2), round(z, 2), round(hi, 2)))
    return bad


def luau(houses, rodparts):
    pal, mats = [], []

    def ci(c):
        if c not in pal:
            pal.append(c)
        return pal.index(c) + 1

    def mi(m):
        if m not in mats:
            mats.append(m)
        return mats.index(m) + 1

    def row(q):
        f = lambda v: ("%.3f" % v).rstrip("0").rstrip(".")
        vals = [q["k"]] + [f(v) for v in q["s"] + q["p"] + q["r"]] + [str(ci(q["c"])), str(mi(q["m"])), str(q["d"]), f(q["t"])]
        return '{"%s",%s,"%s"}' % (vals[0], ",".join(vals[1:]), q["n"])

    body = []
    for job, ages in houses.items():
        body.append("\t%s = {" % job)
        for a in (1, 2, 3):
            body.append("\t\t{ -- age %d" % a)
            body.append("\t\t\t" + ",\n\t\t\t".join(row(q) for q in ages[a]) + ",")
            body.append("\t\t},")
        body.append("\t},")
    rodrows = ",\n\t".join(row(q) for q in rodparts)
    head = ("-- GENERE par sources/maisons/build_maisons.py (Maisons V3, 21/12/2026) : ne pas modifier a la main.\n"
            "-- Piece : { forme B/C/S/W, taille xyz, position xyz, rotation xyz (degres), couleur, materiau, detail (LOD), transparence, nom }\n"
            "-- Repere : X droite, Y haut, Z vers la rue ; origine au centre du sol d'un lot de 8 studs.\n")
    s = head + "local M = {}\n"
    s += "M.Palette = {\n\t" + ",\n\t".join("Color3.fromRGB(%d, %d, %d)" % c for c in pal) + ",\n}\n"
    s += "M.Materials = { " + ", ".join('"%s"' % m for m in mats) + " }\n"
    s += "M.Houses = {\n" + "\n".join(body) + "\n}\n"
    s += "M.Rod = {\n\t" + rodrows + ",\n}\nreturn M\n"
    return s


# ===================== Squelette de la canne (Blender) =====================
ROD_BONES = [  # nom, tete (y rod), queue, parent ; memes articulations que les Weld du jeu (RodRoot/RodMid/RodTip/RodCrank)
    ("Root", 0.0, 1.53, None), ("Low", 1.53, 3.03, "Root"), ("Mid", 3.03, 4.63, "Low"), ("Tip", 4.63, 6.13, "Mid"),
    ("Line", 6.13, 6.9, "Tip"), ("Reel", 1.6, 1.6, "Root"), ("Crank", 1.6, 1.6, "Reel")]
ROD_ACTIONS = {  # os -> [(image, rotation X en degres)] ; 24 i/s
    "Repos": {"Root": [(1, 0), (24, 2), (48, 0)], "Tip": [(1, 0), (24, -3), (48, 0)]},
    "Lancer": {"Root": [(1, 0), (8, 45), (14, -50), (20, -20), (30, 0)], "Mid": [(1, 0), (8, 10), (14, -15), (20, 5), (30, 0)],
               "Tip": [(1, 0), (8, 15), (14, -25), (18, 10), (24, -5), (30, 0)]},
    "Tension": {"Root": [(1, -4), (6, -8), (12, -4)], "Mid": [(1, -10), (6, -16), (12, -10)], "Tip": [(1, -18), (4, -26), (8, -16), (12, -18)],
                "Crank": [(1, 0), (12, 360)]},
    "Remontee": {"Root": [(1, -6), (24, 10)], "Tip": [(1, -14), (24, 0)], "Crank": [(1, 0), (6, 360), (12, 720), (18, 1080), (24, 1440)]},
}


def rig_rod(coll, origin):
    import bpy
    arm = bpy.data.armatures.new("CanneSquelette")
    ob = bpy.data.objects.new("Canne_Rig", arm)
    coll.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    for n, a, b, par in ROD_BONES:
        e = arm.edit_bones.new(n)
        if a == b:  # moulinet / manivelle : os le long de l'axe du moulinet (+X)
            e.head, e.tail = (origin[0] + 0.42, origin[1], a), (origin[0] + 0.9, origin[1], a)
        else:
            e.head, e.tail = (origin[0], origin[1], a), (origin[0], origin[1], b)
        if par:
            e.parent = arm.edit_bones[par]
    bpy.ops.object.mode_set(mode="OBJECT")
    owner = lambda n: ("Tip" if n.startswith("Tip") else "Mid" if n.startswith("Mid") else "Crank" if n.startswith("Crank")
                       else "Reel" if n.startswith("Reel") else "Low" if n in ("RodLow", "Ferrule", "GuideBand", "GuideRing", "GuideBolt") else "Root")
    for o in list(coll.objects):
        if o.type == "MESH":
            mw = o.matrix_world.copy()
            o.parent, o.parent_type, o.parent_bone = ob, "BONE", owner(o.name.split(".")[0])
            o.matrix_world = mw
    ob.animation_data_create()
    for name, tracks in ROD_ACTIONS.items():
        act = bpy.data.actions.new("Canne_" + name)
        act.use_fake_user = True
        ob.animation_data.action = act
        for bone, keys in tracks.items():
            pb = ob.pose.bones[bone]
            pb.rotation_mode = "XYZ"
            axis = 1 if bone in ("Reel", "Crank") else 0  # manivelle : rotation autour de son propre axe
            for f, deg in keys:
                pb.rotation_euler = (0, 0, 0)
                pb.rotation_euler[axis] = math.radians(deg)
                pb.keyframe_insert("rotation_euler", frame=f)
        tr = ob.animation_data.nla_tracks.new()
        tr.name = name
        tr.strips.new(name, 1, act)
    ob.animation_data.action = bpy.data.actions["Canne_Repos"]


# ===================== Blender =====================
def blender_build(houses, rodparts):
    import bpy
    from mathutils import Matrix, Euler
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    P2B = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))  # Roblox (x,y,z) -> Blender (x,-z,y)
    meshes = {}

    def unit(kind):
        if kind in meshes:
            return meshes[kind]
        if kind == "B":
            bpy.ops.mesh.primitive_cube_add(size=1)
        elif kind == "C":
            bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=0.5, depth=1, rotation=(0, math.pi / 2, 0))
            bpy.ops.object.transform_apply(rotation=True)
        elif kind == "S":
            bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=0.5)
        o = bpy.context.object
        if kind == "W":
            me = bpy.data.meshes.new("W")
            v = [(x, -z, y) for (x, y, z) in [(-.5, -.5, -.5), (.5, -.5, -.5), (.5, -.5, .5), (-.5, -.5, .5), (-.5, .5, .5), (.5, .5, .5)]]
            me.from_pydata(v, [], [(0, 1, 2, 3), (3, 2, 5, 4), (0, 3, 4), (1, 5, 2), (0, 4, 5, 1)])
        else:
            me = o.data
            bpy.data.objects.remove(o)
        me.name = "U_" + kind
        meshes[kind] = me
        return me

    mats = {}

    def mat(c, m, t):
        key = (c, m, t)
        if key not in mats:
            mm = bpy.data.materials.new("M_%d_%d_%d_%s" % (c + (m,)))
            col = [v / 255 for v in c] + [1 - t]
            mm.diffuse_color = col
            mm.use_nodes = True
            b = mm.node_tree.nodes.get("Principled BSDF")
            b.inputs["Base Color"].default_value = col
            b.inputs["Roughness"].default_value = 0.2 if m in ("Glass", "Metal") else 0.6
            if m == "Neon":
                b.inputs["Emission Color"].default_value = col
                b.inputs["Emission Strength"].default_value = 3
            mats[key] = mm
        return mats[key]

    def make(coll, parts, origin):
        for q in parts:
            o = bpy.data.objects.new(q["n"], unit(q["k"]))
            rx, ry, rz = (math.radians(a) for a in q["r"])
            R = Euler((rx, 0, 0)).to_matrix() @ Euler((0, ry, 0)).to_matrix() @ Euler((0, 0, rz)).to_matrix()
            Rb = P2B @ R @ P2B.transposed()
            S = Matrix.Diagonal(q["s"])
            M3 = Rb @ P2B @ S @ P2B.transposed()
            px, py, pz = q["p"]
            M = M3.to_4x4()
            M.translation = (origin[0] + px, origin[1] - pz, py)
            o.matrix_world = M
            o.color = [v / 255 for v in q["c"]] + [1]
            coll.objects.link(o)
            o.material_slots[0].link = "OBJECT"
            o.material_slots[0].material = mat(q["c"], q["m"], q["t"])

    for k in ("B", "C", "S", "W"):  # maillages unitaires partages, un emplacement de materiau lie a l'objet
        me = unit(k)
        if not me.materials:
            me.materials.append(None)
    jobs = list(houses.keys())
    for j, job in enumerate(jobs):
        for a in (1, 2, 3):
            coll = bpy.data.collections.new("COL_%s_Age%d" % (job, a))
            sc.collection.children.link(coll)
            make(coll, houses[job][a], ((a - 1) * 90.0 + j * 12.0, 0.0))
    coll = bpy.data.collections.new("COL_Canne")
    sc.collection.children.link(coll)
    make(coll, rodparts, (-10.0, 0.0))
    rig_rod(coll, (-10.0, 0.0))
    # rendu
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "OBJECT"
    sc.display.shading.show_shadows = True
    sc.render.resolution_x, sc.render.resolution_y = 1800, 1100
    sc.render.film_transparent = False
    sc.world = bpy.data.worlds.new("W")
    sc.world.color = (0.92, 0.94, 0.97)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.type = "ORTHO"

    def shot(name, loc, target, scale):
        cam.location = loc
        d = (target[0] - loc[0], target[1] - loc[1], target[2] - loc[2])
        import mathutils
        cam.rotation_euler = mathutils.Vector(d).to_track_quat("-Z", "Y").to_euler()
        cam.data.ortho_scale = scale
        sc.render.filepath = os.path.join(OUT_DIR, name)
        bpy.ops.render.render(write_still=True)

    os.makedirs(OUT_DIR, exist_ok=True)
    for a in (1, 2, 3):
        cx = (a - 1) * 90.0 + 30
        shot("age%d_34.png" % a, (cx + 45, -55, 38), (cx, 0, 5), 76)
        shot("age%d_face.png" % a, (cx, -60, 7), (cx, 0, 7), 76)
    sc.render.resolution_x, sc.render.resolution_y = 800, 1000
    shot("canne.png", (-2, -8, 3.5), (-10, 0, 3.0), 8)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT_DIR, "MaisonsV3.blend"))
    try:
        bpy.ops.export_scene.fbx(filepath=os.path.join(OUT_DIR, "MaisonsV3.fbx"), apply_scale_options="FBX_SCALE_UNITS")
    except Exception as e:
        print("FBX non exporte :", e)


if __name__ == "__main__":
    houses, rodparts = collect()
    bad = check(houses)
    n = {j: [len(houses[j][a]) for a in (1, 2, 3)] for j in houses}
    print("pieces par age :", n, "canne :", len(rodparts))
    if bad:
        print("HORS LOT :", bad)
        sys.exit(1)
    if "bpy" in sys.modules:
        blender_build(houses, rodparts)
    else:
        open(OUT_LUAU, "w", encoding="utf-8", newline="\n").write(luau(houses, rodparts))
        print("ecrit", OUT_LUAU, os.path.getsize(OUT_LUAU), "octets")
