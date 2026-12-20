# Convertit C:\AI\ile-tropicale\ile_manifest.json (sortie de build_ile.py) en module Luau
# src/server/Services/IleData.luau. Coordonnees laissees en repere Blender local ; la conversion vers Roblox
# (X = ORIGIN_X + x, Y = z, Z = -y) est faite par StartIsland.luau.
import json, sys, os
src = sys.argv[1] if len(sys.argv) > 1 else r"C:\AI\ile-tropicale\ile_manifest.json"
dst = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(__file__), "..", "..", "src", "server", "Services", "IleData.luau")
m = json.load(open(src, encoding="utf-8"))

def num(v):
    s = ("%.3f" % v).rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s

def vec(v):
    return "{" + ",".join(num(x) for x in v) + "}"

out = ["-- GENERE par sources/ile/manifest_to_luau.py depuis le manifeste Blender (build_ile.py). Ne pas modifier a la main.",
       "-- Reperes : coordonnees locales Blender (x, y, z) ; Roblox = (Origin.X + x, z, -y).", "return {"]
out.append("\tOrigin = %s," % vec(m["origin"]))
lv = m["levels"]
out.append("\tLevels = { Beach = %s, Village = %s, Terrace = %s, Hill = %s }," % (num(lv["beach"]), num(lv["village"]), num(lv["terrace"]), num(lv["hill"])))
h = m["heightmap"]
out.append("\tHeightmap = { Step = %d, X0 = %s, Y0 = %s, NX = %d, NY = %d," % (h["step"], num(h["x0"]), num(h["y0"]), h["nx"], h["ny"]))
out.append("\t\tH = {" + ",".join(num(v) for v in h["h"]) + "},")
out.append('\t\tM = "' + "".join(h["m"]) + '",')
out.append("\t},")
out.append("\tStatic = {")
for s in m["static"]:
    out.append('\t\t["%s"] = { Color = %s, Material = "%s", Center = %s, Size = %s },' % (s["name"], vec(s["color"]), s["material"], vec(s["center"]), vec(s["size"])))
out.append("\t},")
out.append("\tInstances = {")
for d in m["instances"]:
    extra = ""
    for k in ("color", "icon"):
        if k in d:
            extra += ', %s = "%s"' % (k.capitalize(), d[k])
    if "width" in d:
        extra += ", Width = %s" % num(d["width"])
    if "lean" in d:
        extra += ", Lean = %s" % num(d["lean"])
    if "colors" in d:
        extra += ", Colors = {" + ",".join('"%s"' % c for c in d["colors"]) + "}"
    if d.get("open"):
        extra += ", Open = true"
    out.append('\t\t{ Kind = "%s", Pos = %s, Rz = %s, Scale = %s%s },' % (d["kind"], vec(d["pos"]), num(d["rz"]), num(d["scale"]), extra))
out.append("\t},")
out.append("\tPhysics = {")
for p in m["physics"]:
    out.append('\t\t{ "%s", %s, %s, %s },' % (p["name"], vec(p["pos"]), vec(p["size"]), num(p["rz"])))
out.append("\t},")
out.append("\tColors = {")
for k, v in m["colors"].items():
    out.append('\t\t%s = { %s, "%s" },' % (k, vec(v), m["materials"][k]))
out.append("\t},")
out.append("}")
open(dst, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
print(dst, os.path.getsize(dst))
