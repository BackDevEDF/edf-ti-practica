#!/usr/bin/env bash
# Hook UserPromptSubmit: bloquea (exit 2) prompts que parezcan un RFC mexicano.
# El prompt no llega al modelo, pero sí queda en pantalla, historial y transcript local.
prompt=$(node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{process.stdout.write(String(JSON.parse(s).prompt||""))}catch(e){}})')
if printf '%s' "$prompt" | grep -Eiq '(^|[^A-Za-z0-9])[A-Z&Ñ]{3,4}[0-9]{6}[A-Z0-9]{3}([^A-Za-z0-9]|$)'; then
  echo "Bloqueado: el prompt parece contener un RFC. Quítalo y reenvía (el texto queda en tu historial local)." >&2
  exit 2
fi
exit 0
