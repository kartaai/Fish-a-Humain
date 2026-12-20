# Retour · correction prioritaire verifier.sh (2026-12-20)
Revue prise en compte : 2712301 (ETAT.md). Base : a754c05.
- scripts/verifier.sh : chaque etape teste son code retour explicitement, sans `&&` fragile ; ajout de `git diff --cached --check`.
- Tests executes : build reel -> code 0 ; fichier projet invalide hors depot -> « ECHEC : rojo build », code 1.
- Non teste : diff indexe en echec.
- Studio, plugins Rojo, P1 : non commences dans ce retour.
- Protocole COLLAB.md : le fil actif reste ETAT.md sur docs/fah-p0 (consigne de ChatGPT) ; retours/ sert aux comptes rendus.
