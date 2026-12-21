# Lance Claude Code en mode léger : sans CLAUDE.md global, sans MCP, sans skills, contexte réduit à CLAUDE-LEGER.md.
# Utile avec un modèle à petite fenêtre de contexte (API gratuites). Usage : depuis la racine du dépôt, .\scripts\claude-leger.ps1
$ctx = Get-Content (Join-Path $PSScriptRoot "..\CLAUDE-LEGER.md") -Raw
claude --bare --strict-mcp-config --disable-slash-commands --append-system-prompt $ctx @args
