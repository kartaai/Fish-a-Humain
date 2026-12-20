#!/usr/bin/env bash
# Verification : chemins du mapping, build Rojo temporaire, diff --check (non indexe et indexe).
# Chaque etape echoue explicitement : code de sortie != 0 si une etape echoue.
cd "$(git rev-parse --show-toplevel)" || exit 1
proj="${1:-default.project.json}"
for p in src/server src/client src/shared; do
  if [ ! -d "$p" ]; then echo "ECHEC : dossier manquant $p"; exit 1; fi
done
out="$(mktemp -d)/fah.rbxlx"
rojo build "$proj" -o "$out"
rc=$?
if [ $rc -ne 0 ]; then echo "ECHEC : rojo build (code $rc)"; exit 1; fi
echo "build OK"
git diff --check
rc=$?
if [ $rc -ne 0 ]; then echo "ECHEC : git diff --check (code $rc)"; exit 1; fi
git diff --cached --check
rc=$?
if [ $rc -ne 0 ]; then echo "ECHEC : git diff --cached --check (code $rc)"; exit 1; fi
echo "diff --check OK"
