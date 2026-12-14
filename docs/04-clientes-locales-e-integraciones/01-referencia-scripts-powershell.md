# 01 — Referencia de Scripts Cliente en PowerShell (Windows)

[Volver al Índice General](../00-indice-general.md)

Ambos scripts operan sin dependencias externas sobre PowerShell en Windows (`pwsh` o Windows PowerShell 5.1) y se comunican con cualquier API compatible con OpenAI (`/v1`) mediante `Invoke-RestMethod`. Por defecto apuntan a **Ollama local en Windows (`http://127.0.0.1:11434`)** y soportan **servidores GPU dedicados sobre HTTPS** (RunPod, Modal, Vast.ai o infraestructura propia).

> [!IMPORTANT]
> **Controles de seguridad y cumplimiento integrados en ambos scripts:**
> - **Cero túneles en Google Colab:** Ambos scripts rechazan activamente dominios de túneles efímeros (`*.trycloudflare.com`, `*.ngrok.io`, `*.ngrok-free.app`, `*.ngrok-free.dev`, `*.loca.lt`) y finalizan con error. Para usar GPUs de Colab sin riesgo de cuenta, emplea [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb).
> - **Transporte cifrado obligatorio:** Se exige esquema `https://` para cualquier host remoto (`http://` únicamente está permitido para `localhost`, `127.0.0.1` o `::1`).
> - **Protección de credenciales:** En `localhost` el token es opcional (Ollama local). Para hosts remotos es obligatorio y se resuelve mediante `$env:LLM_API_TOKEN`, `-ApiToken` o entrada oculta (`Read-Host -AsSecureString`), evitando exponer secretos en `ConsoleHost_history.txt`.
> - **Uso exclusivo defensivo:** No envíes credenciales reales, claves privadas ni datos personales (PII).

---

## 1. `scripts/test_llm_api.ps1`

Archivo fuente: [scripts/test_llm_api.ps1](../../scripts/test_llm_api.ps1) | **Estado:** Validado sintáctica y funcionalmente.

### Propósito
Ejecutar una prueba de humo (*smoke test*) en dos pasos contra Ollama local o un servidor GPU dedicado:
1. `[1/2]` Consulta `GET /v1/models` para validar conectividad, autenticación (si aplica) y listado de modelos.
2. `[2/2]` Envía un `POST /v1/chat/completions` en UTF-8 con `temperature = 0.2`, mide el tiempo total en segundos y muestra la respuesta.

### Parámetros

| Parámetro | Tipo | Obligatorio | Valor por Defecto | Descripción |
| --- | --- | --- | --- | --- |
| `-BaseUrl` | `string` | No | `"http://127.0.0.1:11434"` | URL base de Ollama local o de un servidor GPU dedicado (`https://...`; acepta con o sin sufijo `/v1`). |
| `-ApiToken` | `string` | No | Opcional en local; `$env:LLM_API_TOKEN` o prompt seguro en remoto | Token Bearer para hosts remotos. Se recomienda definir `$env:LLM_API_TOKEN` en la sesión. |
| `-Model` | `string` | No | `"qwen2.5:1.5b"` | Nombre del modelo cargado en el motor LLM. |
| `-Prompt` | `string` | No | `"Responde en una sola linea: conexion exitosa con el motor LLM defensivo."` | Mensaje de prueba enviado al modelo (codificado en UTF-8). |

### Ejemplos de Uso

Contra **Ollama local en Windows**:
```powershell
.\scripts\test_llm_api.ps1 `
  -Model 'qwen2.5-coder:7b' `
  -Prompt 'Lista 3 indicadores de compromiso comunes en scripts PowerShell ofuscados.'
```

Contra un **servidor GPU dedicado sobre HTTPS**:
```powershell
$env:LLM_API_TOKEN = 'TU_TOKEN_DEDICADO'
.\scripts\test_llm_api.ps1 `
  -BaseUrl 'https://tu-servidor-gpu-dedicado.ejemplo.com' `
  -Model 'qwen2.5-coder:14b'
```

### Códigos de Salida
- `0`: Ambos pasos (`/v1/models` y `/v1/chat/completions`) completaron con éxito.
- `1`: URL inválida o `http://` hacia host remoto, token faltante en host remoto, error de red, timeout (`20 s` en `/v1/models`, `120 s` en `/v1/chat/completions`), `401 Unauthorized` o `404`/`502`.

---

## 2. `scripts/chat_defensivo.ps1`

Archivo fuente: [scripts/chat_defensivo.ps1](../../scripts/chat_defensivo.ps1) | **Estado:** Validado sintáctica y funcionalmente.

### Propósito
Abrir una sesión de chat defensivo interactivo multi-turno en la terminal de Windows contra Ollama local o un servidor GPU dedicado, manteniendo el historial en memoria y permitiendo adjuntar archivos de texto plano (logs, scripts, código fuente) con filtros preventivos OWASP LLM06.

### Parámetros

| Parámetro | Tipo | Obligatorio | Valor por Defecto | Descripción |
| --- | --- | --- | --- | --- |
| `-BaseUrl` | `string` | No | `"http://127.0.0.1:11434"` | URL base de Ollama local o servidor GPU dedicado (`https://...`; acepta con o sin `/v1`). |
| `-ApiToken` | `string` | No | Opcional en local; `$env:LLM_API_TOKEN` o prompt seguro en remoto | Token Bearer para hosts remotos. |
| `-Model` | `string` | No | `""` (autodetección) | Modelo a usar. Si se omite, consulta `/v1/models` y selecciona el primer modelo disponible. |
| `-SystemPrompt` | `string` | No | Asistente técnico de ciberseguridad defensiva y educación ética en español | Instrucción de sistema inicial que limita las respuestas a prácticas defensivas, remediación y laboratorios autorizados. |
| `-Temperature` | `double` | No | `0.3` | Temperatura de muestreo enviada en `/v1/chat/completions`. |
| `-MaxFileSizeKB` | `int` | No | `512` | Límite máximo de tamaño de archivo permitido al usar `/file`. |

### Comandos Interactivos dentro del Chat

| Comando | Sintaxis | Comportamiento |
| --- | --- | --- |
| `/file` | `/file <ruta> [pregunta]` | Valida que el archivo no sea sensible (OWASP LLM06) ni exceda `-MaxFileSizeKB`, lo lee en UTF-8 y lo adjunta al mensaje junto con la pregunta defensiva. |
| `/models` | `/models` | Consulta `GET /v1/models` y muestra los modelos disponibles en el servidor LLM. |
| `/model` | `/model <nombre>` | Cambia el modelo activo para los siguientes turnos sin cerrar el chat ni borrar el historial. |
| `/clear` | `/clear` | Limpia el historial de mensajes y conserva únicamente el `$SystemPrompt`. |
| `/help` | `/help` | Imprime la tabla de comandos disponibles y recordatorio de seguridad. |
| `/exit` / `/quit` | `/exit` | Termina la sesión local de chat. |

### Controles Técnicos Destacados
- **Codificación UTF-8 explícita:** Configura `[Console]::OutputEncoding` y serializa el JSON a bytes UTF-8 en ambos scripts para evitar corrupción de tildes en Windows PowerShell.
- **Protección contra fuga de secretos en `/file` (OWASP LLM06):** Bloquea por defecto `.env`, `.env.*`, `*.pem`, `*.key`, `*.pfx`, `*.p12`, `*.token`, `*.kdbx`, `id_rsa*`, `id_ed25519*`, `credentials.*` y `secrets.*`.
- **Consistencia de historial ante errores:** Si una consulta falla (timeout de `180 s` o error de red), revierte automáticamente el último mensaje de usuario para no corromper el orden `user`/`assistant`.

### Ejemplo de Uso

```powershell
.\scripts\chat_defensivo.ps1 -Model 'qwen2.5-coder:7b'
```

Ejemplo de análisis de archivo dentro de la sesión:

```text
Tu: /file .\scripts\test_llm_api.ps1 Audita posibles mejoras de seguridad y manejo de errores en este script.
```
