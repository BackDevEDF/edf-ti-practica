#!/usr/bin/env bash
# Hook PreToolUse (solo Bash): no deja hacer `git commit` sin la auditoría diaria de hoy.
# Exit 2 = bloquea la herramienta y manda stderr a Claude. Exit 0 = deja pasar.
# El JSON del evento llega por stdin; se lee con node (sin jq).

cmd=$(node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{process.stdout.write(String((JSON.parse(s).tool_input||{}).command||""))}catch(e){}})')

# Solo nos importan los commits.
printf '%s' "$cmd" | grep -Eq 'git +commit' || exit 0

raiz="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
reporte="$raiz/reportes/auditoria-$(date +%F).md"

if [ ! -f "$reporte" ]; then
  echo "Bloqueado: falta la auditoría de hoy (reportes/auditoria-$(date +%F).md). Corre la skill auditoria-diaria antes de hacer commit." >&2
  exit 2
fi
exit 0
