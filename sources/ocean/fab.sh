#!/usr/bin/env bash
# Generate several libraries at once: bash fab.sh Gardens Relief ... (one Blender process each)
cd "$(dirname "$0")"; B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"
for f in "$@"; do ( r=$("$B" -b --threads 4 -P $f.py 2>&1 | grep -E "EXPORT|Error|line [0-9]" | cut -c1-300); echo "$f: $r $(python pack.py $f)" ) & done; wait
