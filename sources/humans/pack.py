from pathlib import Path
import zstandard,base64,json
p=Path(__file__).parent
d=json.loads((p/'mesh.json').read_text())
encode=zstandard.ZstdCompressor(level=16).compress
for i in range(2):
    with (p.parents[1]/('src/server/Services/HumanData%d.luau'%i)).open('w',newline='\n') as f:
        f.write('-- Indexed Blender meshes, Q8 coordinates. Run build.py then pack.py\nreturn {\n')
        for k,v in list(d.items())[i::2]:
            f.write('\t'+k+'="'+base64.b64encode(encode(base64.b64decode(v))).decode()+'",\n')
        f.write('}\n')
