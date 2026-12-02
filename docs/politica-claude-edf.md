# Política de uso de Claude Code en EDF TI

Borrador v0.1 · 2026-12-02. Lo que no está decidido lleva **[pendiente]**.

## 1. Datos que nunca entran a Claude
- Credenciales: archivos `.env*`, carpeta `llaves/`, `~/.ssh/`, y valores de tokens o contraseñas. Se bloquean con reglas `deny` en `settings.json`.
- RFC de personas o empresas en un prompt: lo bloquea el hook `bloquea-rfc.sh` (exit 2). El texto no llega al modelo, pero queda en pantalla, historial y transcript local, así que además se borra de ahí a mano.
- Los scripts nunca imprimen secretos, solo `ruta:línea` (decisión 3).
- Otros datos personales o de clientes (CURP, cuentas, datos de nómina): **[pendiente]** lista y detección.

## 2. Modos permitidos
- Modo normal con confirmación y modo plan: permitidos.
- `--dangerously-skip-permissions` / `bypassPermissions`: no permitido en equipos de TI. **[pendiente]** confirmar la excepción para contenedores desechables.
- Auto-aceptar ediciones: **[pendiente]**.
- Siempre pide confirmación: `git push`, `docker`, `systemctl`, `ssh`. Siempre denegado: `sudo`, `rm -rf`, `iptables`, `ufw`, `docker compose down -v`, `docker volume rm`, `docker system prune`.
- Base de datos solo como lector; producción solo con aprobación humana (`docs/diagnostico.md`).

## 3. Quién aprueba un MCP o un hook
- Propuesta: **[pendiente]** responsable de TI para ambos (nombre y suplente por definir) con revisión del revisor de solo lectura (`.claude/agents/revisor.md`) antes del merge.
- Un hook o MCP nuevo entra por pull request a `main`, nunca por configuración local.
- Los MCP deben ser de solo lectura. Lista permitida inicial: `inventario-csv`. **[pendiente]** el MCP `inventario` falló al conectar y no está evaluado.
- Capas: hook de Claude (`exige-auditoria.sh`) → `.githooks/pre-push` → check obligatorio `auditoria` en GitHub. La capa 3 es la única que `--no-verify` no salta.

## 4. Qué se registra y dónde
- `bitacora/claude-AAAA-MM-DD.jsonl` (local, ignorada por Git): una línea JSON con fecha, usuario, sesión, herramienta y comando o ruta (hasta 200 caracteres). Nunca contenido de archivos ni respuestas.
- `reportes/auditoria-AAAA-MM-DD.md` (auditoría diaria) y `reportes/auditoria.json` (CI, también como artefacto del workflow).
- Transcripts locales de Claude Code: contienen todo lo escrito. Retención y acceso: **[pendiente]**.
- Bitácora centralizada fuera de la máquina: **[pendiente]**.

## 5. Primer día de una persona nueva
1. Clonar el repositorio y leer `CLAUDE.md` y `docs/`.
2. Activar la capa 2: `git config core.hooksPath .githooks`.
3. Instalar el plugin `edf-ti` desde el marketplace `edf-ti-practica`.
4. Correr una vez la skill `auditoria-diaria` y `./scripts/revisa-secretos.sh`.
5. Ver las reglas de bash (`.claude/rules/scripts.md`) y los agentes `auditor` y `revisor`.
6. Firmar la política: **[pendiente]** proceso y capacitación.
- Trabajo en rama, no en `main` dentro del repo de práctica; en los demás proyectos rige la regla global (commit en `main` y push).

## 6. Uso y modelos
- Agente `auditor`: Haiku (barato, solo lectura). Revisión y planes: modelo de la sesión.
- Modelo por defecto del equipo, modelos permitidos y límite de gasto mensual por persona: **[pendiente]**.
- Cuenta: **[pendiente]** cuenta de organización obligatoria (sin cuentas personales).

## Apéndice: borrador de `managed-settings.json`
Rutas: Windows `C:\Program Files\ClaudeCode\`, Linux `/etc/claude-code/`, macOS `/Library/Application Support/ClaudeCode/`. Los nombres de las claves deben validarse contra la versión instalada. Los valores `[pendiente]` se resuelven antes de desplegar; JSON no admite comentarios, así que se listan abajo.

```json
{
  "permissions": {
    "disableBypassPermissionsMode": "disable",
    "deny": [
      "Read(**/.env)", "Read(**/.env.*)", "Read(**/llaves/**)", "Read(~/.ssh/**)",
      "Bash(cat .env*)", "Bash(rm -rf *)", "Bash(sudo *)",
      "Bash(iptables *)", "Bash(ufw *)",
      "Bash(docker compose down -v*)", "Bash(docker volume rm *)", "Bash(docker system prune*)"
    ],
    "ask": ["Bash(git push *)", "Bash(docker *)", "Bash(systemctl *)", "Bash(ssh *)"]
  },
  "allowManagedPermissionRulesOnly": true,
  "allowManagedHooksOnly": true,
  "allowManagedMcpServersOnly": true,
  "allowedMcpServers": [{ "serverName": "inventario-csv" }],
  "hooks": {
    "UserPromptSubmit": [{ "hooks": [{ "type": "command", "command": "bash /etc/claude-code/hooks/bloquea-rfc.sh" }] }],
    "PostToolUse": [{ "hooks": [{ "type": "command", "command": "bash /etc/claude-code/hooks/bitacora.sh" }] }]
  }
}
```
Pendientes del borrador:
- `model` y `availableModels`: **[pendiente]** (sección 6).
- `forceLoginMethod` y organización: **[pendiente]**.
- Ruta de los hooks: los scripts actuales usan `$CLAUDE_PROJECT_DIR`; hay que copiarlos a la ruta administrada. **[pendiente]** distribución a Windows, Linux y macOS.
- `exige-auditoria.sh` se queda en el proyecto, porque depende de `reportes/` del repo.
- Con `allowManagedPermissionRulesOnly` las reglas `allow` del proyecto (`git status`, `revisa-secretos.sh`) dejan de aplicar; **[pendiente]** decidir si se agregan aquí.
