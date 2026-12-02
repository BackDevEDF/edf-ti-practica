#!/usr/bin/env bash
# Hook PreToolUse (solo Bash): no deja hacer git commit ni git push sin la auditoría diaria de hoy.
# Exit 2 = bloquea la herramienta y manda stderr a Claude. Exit 0 = deja pasar.
# El JSON del evento llega por stdin; se lee con node (sin jq).
cmd=$(node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{process.stdout.write(String((JSON.parse(s).tool_input||{}).command||""))}catch(e){}})')

# Solo nos importan commit y push.
printf '%s' "$cmd" | grep -Eq 'git +(commit|push)' || exit 0

raiz="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
hoy=$(date +%F)
if [ ! -f "$raiz/reportes/auditoria-$hoy.md" ]; then
  echo "Bloqueado: no existe reportes/auditoria-$hoy.md. Corre la skill auditoria-diaria primero." >&2
  exit 2
fi
exit 0
