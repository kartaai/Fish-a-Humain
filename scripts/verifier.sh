#!/usr/bin/env bash
# Verification P0 : chemins du mapping + build Rojo vers un dossier temporaire.
set -e
cd "$(git rev-parse --show-toplevel)"
for p in src/server src/client src/shared; do [ -d "$p" ] || { echo "MANQUE $p"; exit 1; }; done
out="$(mktemp -d)/fah.rbxlx"
rojo build default.project.json -o "$out" && echo "build OK -> $out"
git diff --check && echo "diff --check OK"
