import base64,zstandard,sys,json
from pathlib import Path
# Studio scripts stay under 190 KB: a big library is split in numbered modules (OceanShores, OceanShores1, ...)
p=Path(__file__).parent
n=sys.argv[1]
d=json.loads((p/(n+'.json')).read_text())
encode=zstandard.ZstdCompressor(level=19).compress
out=p.parents[1]/'src/server/Services'
parts=[[]];size=0
for k,v in d.items():
 line='\t'+k+'="'+base64.b64encode(encode(base64.b64decode(v))).decode()+'",\n'
 if size+len(line)>185000:parts.append([]);size=0
 parts[-1].append(line);size+=len(line)
for old in out.glob('Ocean'+n+'*.luau'):old.unlink()
for i,l in enumerate(parts):
 with (out/('Ocean'+n+(str(i) if i else '')+'.luau')).open('w',newline='\n') as f:
  f.write('-- Indexed Blender meshes, sources/ocean/'+n+'.py\nreturn {\n'+''.join(l)+'}\n')
print(len(parts),sum(len(x) for l in parts for x in l))
