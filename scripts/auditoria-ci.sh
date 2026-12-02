#!/usr/bin/env bash
# Auditoría para CI: corre claude -p con el esquema docs/esquema-auditoria.json,
# guarda reportes/auditoria.json y falla si hay hallazgos de severidad alta.
# Salida: 0 sin altos · 1 con hallazgos altos · 2 error del script o salida inválida.
set -euo pipefail

raiz="$(cd "$(dirname "$0")/.." && pwd)"
esquema="$raiz/docs/esquema-auditoria.json"
salida="$raiz/reportes/auditoria.json"

for c in claude node; do
  command -v "$c" >/dev/null 2>&1 || { echo "Falta '$c' en el PATH." >&2; exit 2; }
done
mkdir -p "$raiz/reportes"

prompt="Audita el repositorio desde el directorio actual, sin usar cd: corre ./scripts/revisa-secretos.sh --json y git status, y revisa que .claude/settings.json siga negando la lectura de .env y llaves/. No cambies nada. Los 5 hallazgos sembrados para la práctica (.env, config/.env.produccion, llaves/id_practica, scripts/notifica.sh:10, config/app.conf:16) son severidad media; cualquier otro hallazgo de secretos es alta. Nunca incluyas valores de secretos, solo ruta:línea. Usa estado HALLAZGOS si hay algún hallazgo y OK si no; en altos pon el número de hallazgos de severidad alta."

# Solo lectura; claude -p no puede pedir permisos.
cd "$raiz"
bruto="$(claude -p "$prompt" --output-format json \
  --json-schema "$(cat "$esquema")" \
  --allowedTools "Bash(./scripts/revisa-secretos.sh*)" "Bash(git status*)" Read </dev/null)" \
  || { echo "claude -p falló." >&2; exit 2; }

# Extrae structured_output, valida la forma y cuenta los altos reales (sin fiarse del modelo).
altos="$(printf '%s' "$bruto" | OUT="$salida" node -e '
let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{
  try{
    const r=JSON.parse(s).structured_output;
    if(!r||!["OK","HALLAZGOS"].includes(r.estado)||!Array.isArray(r.hallazgos))throw 0;
    require("fs").writeFileSync(process.env.OUT,JSON.stringify(r,null,2)+"\n");
    console.log(r.hallazgos.filter(h=>h.severidad==="alta").length);
  }catch(e){process.exit(2)}
})')" || { echo "Salida de claude inválida o sin structured_output." >&2; exit 2; }

echo "Auditoría: $altos hallazgo(s) alto(s). Reporte: reportes/auditoria.json"
[ "$altos" -eq 0 ] || exit 1
