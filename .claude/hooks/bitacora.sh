#!/usr/bin/env bash
# Hook PostToolUse (todas las herramientas): una línea JSON por acción en bitacora/claude-AAAA-MM-DD.jsonl.
# Guarda quién, cuándo, sesión, herramienta y sobre qué (comando o ruta, máx. 200 caracteres).
# Nunca guarda la respuesta ni el contenido. Siempre sale con 0: la bitácora no debe estorbar.
raiz="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
mkdir -p "$raiz/bitacora" 2>/dev/null
node -e 'let d="";process.stdin.on("data",c=>d+=c).on("end",()=>{try{
  const e=JSON.parse(d),i=e.tool_input||{};
  const s=String(i.command||i.file_path||i.path||i.pattern||Object.keys(i).join(",")).replace(/\s+/g," ").slice(0,200);
  console.log(JSON.stringify({fecha:new Date().toISOString(),usuario:process.env.USER||process.env.USERNAME,sesion:e.session_id,herramienta:e.tool_name,sobre:s}));
}catch(x){}})' >> "$raiz/bitacora/claude-$(date +%F).jsonl" 2>/dev/null
exit 0
