import base64,zstandard,sys,json
from pathlib import Path
p=Path(__file__).parent
n=sys.argv[1]
d=json.loads((p/(n+'.json')).read_text())
encode=zstandard.ZstdCompressor(level=17).compress
out=p.parents[1]/'src/server/Services'/('Ocean'+n+'.luau')
with out.open('w',newline='\n') as f:
 f.write('-- Indexed Blender meshes, sources/ocean/'+n+'.py\nreturn {\n')
 for k,v in d.items():
  f.write('\t'+k+'="'+base64.b64encode(encode(base64.b64decode(v))).decode()+'",\n')
 f.write('}\n')
print(out.stat().st_size)
