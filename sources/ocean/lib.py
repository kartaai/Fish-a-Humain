from pathlib import Path
kit=(Path(__file__).parents[1]/'lagon/build.py').read_text(encoding="utf-8-sig")
exec(kit.split("def window")[0])
import random
rng=random.Random(741)
u=rng.uniform
def rod(a,b,w,col,r=None,n=5):
 a,b=Vector(a),Vector(b)
 tube(*((a+b)*.5),w,(a-b).length,col,n,r,(b-a).to_track_quat('Z','Y').to_euler())
def save():
 name7=Path(__file__).stem
 exec(kit[kit.index('export={}'):kit.index('# Contact sheet')].replace("'mesh.json'","'"+name7+".json'"),globals())
 for i,o in enumerate(assets.values()):o.location=(i%7*54,i//7*56,0)
 bpy.context.preferences.filepaths.save_version=0
 bpy.ops.wm.save_as_mainfile(filepath=str(out/(name7+'.blend')),compress=True)
pink='ff5b86'; coral='ff7341';foam='81f6ed'; purple='a463ea'; aqua='35daeb'; jade='16ab78'; rock='44628a'; slate='6386ab';deep='253e67'

