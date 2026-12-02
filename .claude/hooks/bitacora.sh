#!/usr/bin/env bash
# Hook PostToolUse (todas las herramientas): agrega una línea a bitacora/AAAA-MM-DD.log.
# Guarda hora | herramienta | resumen (comando o archivo). Nunca guarda la respuesta ni el contenido.
# El JSON llega por stdin; se lee con node (sin jq). Siempre sale con 0: la bitácora no debe estorbar.

linea=$(node -e '
let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{
  const j=JSON.parse(s),i=j.tool_input||{};
  const r=String(i.command||i.file_path||i.path||i.pattern||"-").replace(/\s+/g," ").slice(0,200);
  process.stdout.write((j.tool_name||"?")+" | "+r);
}catch(e){}})')

[ -n "$linea" ] || exit 0

raiz="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
mkdir -p "$raiz/bitacora" 2>/dev/null
printf '%s | %s\n' "$(date +%H:%M:%S)" "$linea" >> "$raiz/bitacora/$(date +%F).log" 2>/dev/null
exit 0
