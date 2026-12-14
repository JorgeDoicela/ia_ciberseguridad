# 02 — Integración con Clientes Compatibles con OpenAI

[Volver al Índice General](../00-indice-general.md) | [Anterior: Scripts PowerShell](01-referencia-scripts-powershell.md)

Tanto **Ollama local en Windows** (`http://127.0.0.1:11434/v1`) como cualquier **servidor GPU dedicado** (RunPod, Modal, Vast.ai o vLLM/Ollama en servidor propio sobre HTTPS) exponen los endpoints estándar `/v1/models` y `/v1/chat/completions`, permitiendo conectar SDKs, editores e interfaces gráficas locales sin adaptadores adicionales.

> [!IMPORTANT]
> No conectes editores externos ni SDKs locales a Google Colab mediante túneles (`cloudflared` / `ngrok`). Si deseas usar GPUs de Colab de forma segura, trabaja directamente dentro de [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb).

---

## 1. Datos de Conexión Universales

| Campo | Ollama Local (Windows) | Servidor GPU Dedicado (HTTPS) |
| --- | --- | --- |
| **Base URL** | `http://127.0.0.1:11434/v1` | `https://<TU_ENDPOINT_DEDICADO>/v1` |
| **API Key** | `"ollama-local"` (valor simbólico requerido por el SDK) | `$env:LLM_API_KEY` (token real del proveedor dedicado) |
| **Model ID** | Nombre exacto en `/v1/models` (ej. `qwen2.5-coder:7b`) | Nombre del modelo desplegado (ej. `qwen2.5-coder:14b`) |

---

## 2. Integración en Python (SDK Oficial de OpenAI)

Requisito: `pip install openai`

```python
import os
from openai import OpenAI

client = OpenAI(
    base_url=os.environ.get("LLM_BASE_URL", "http://127.0.0.1:11434/v1"),
    api_key=os.environ.get("LLM_API_KEY", "ollama-local"),
)

response = client.chat.completions.create(
    model="qwen2.5-coder:7b",
    temperature=0.2,
    messages=[
        {"role": "system", "content": "Eres un analista de ciberseguridad defensiva."},
        {"role": "user", "content": "Genera una regla Sigma para detectar PowerShell con -EncodedCommand."},
    ],
)

print(response.choices[0].message.content)
```

### Ejemplo con Streaming en Python

```python
stream = client.chat.completions.create(
    model="qwen2.5-coder:7b",
    stream=True,
    messages=[{"role": "user", "content": "Explica conceptualmente que es una vulnerabilidad SSRF y como mitigarla en backend."}],
)

for chunk in stream:
    delta = chunk.choices[0].delta.content
    if delta:
        print(delta, end="", flush=True)
```

---

## 3. Extensiones de Editor de Código (Cline, Continue, Roo Code)

Para usar Ollama local o tu servidor GPU dedicado como asistente defensivo de auditoría de código en tu editor:
1. Abre la configuración de proveedor en la extensión (**Cline**, **Continue** o **Roo Code**).
2. Selecciona **Ollama** (en modo local) o **OpenAI Compatible** (en servidor GPU dedicado HTTPS).
3. Configura:
   - **Base URL:** `http://127.0.0.1:11434/v1` (local) o `https://<TU_ENDPOINT_DEDICADO>/v1` (remoto).
   - **API Key:** `ollama-local` (local) o tu clave desde variable de entorno (remoto).
   - **Model ID:** `qwen2.5-coder:7b` (o el modelo activo).
4. Nunca incluyas archivos `.env`, secretos ni datos confidenciales en el contexto enviado a servidores externos.

---

## 4. Interfaces Gráficas Locales (Tipo ChatGPT)

Si prefieres interfaz web/escritorio en tu equipo Windows conectada a Ollama local:
- **Open WebUI** (Docker local): `Ajustes > Conexiones > Ollama API` -> `http://host.docker.internal:11434`.
- **Cherry Studio / AnythingLLM**: selecciona el proveedor **Ollama** (`http://127.0.0.1:11434`) u **OpenAI Compatible** para servidores dedicados HTTPS.

---

## 5. Escalado a vLLM en Servidores GPU Dedicados (Hoja de Ruta)

**Estado:** Hoja de ruta (no aprovisionado automáticamente en este repositorio).

Cuando se requieran modelos grandes (14B–70B) y ventanas de contexto extensas (64K–256K tokens) expuestos como API para clientes en Windows:
- Desplegar `vllm serve <modelo> --host 127.0.0.1 --port 8000 --api-key <TOKEN>` detrás de un proxy inverso TLS (`Caddy` o `Nginx` con HTTPS) dentro de un proveedor GPU dedicado que autorice endpoints HTTP/HTTPS (RunPod, Modal, Vast.ai o VM propia).
- Los scripts `scripts/test_llm_api.ps1` y `scripts/chat_defensivo.ps1` funcionan sin cambios apuntando a `https://<tu-servidor-dedicado>`.
