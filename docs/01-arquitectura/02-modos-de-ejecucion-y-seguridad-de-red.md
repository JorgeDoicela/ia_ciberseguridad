# 02 — Modos de Ejecución y Seguridad de Red

[Volver al Índice General](../00-indice-general.md) | [Anterior: Visión General](01-vision-general-y-fronteras.md)

---

## 1. Flujo en Modalidad A: Google Colab Interactivo (Loopback Interno)

En [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb), ningún puerto sale del contenedor de Colab. El tráfico de inferencia ocurre exclusivamente en la interfaz loopback (`127.0.0.1`) entre el kernel Python del notebook y el proceso local `ollama serve`:

```mermaid
sequenceDiagram
    autonumber
    participant USR as Usuario en Navegador (Sesion Google Colab)
    participant NB as Kernel Python + ipywidgets (Colab)
    participant OL as Ollama Server (127.0.0.1:11434)

    USR->>NB: Escribe consulta defensiva o sube log anonimizado (files.upload)
    NB->>NB: Valida nombre sensible (OWASP LLM06) y limite <= 512 KB
    NB->>OL: POST http://127.0.0.1:11434/v1/chat/completions (stream=True)
    OL-->>NB: Respuesta streaming SSE (tokens en tiempo real)
    NB-->>USR: Muestra respuesta en widget Output
    NB->>NB: Elimina archivo temporal subido de /content
```

### Garantías de Aislamiento en Modalidad A
- **Puertos externos expuestos:** `0` (sin `cloudflared`, sin `ngrok`, sin proxy público).
- **Dirección de escucha de Ollama:** estrictamente `OLLAMA_HOST=127.0.0.1:11434`.
- **Persistencia de archivos subidos:** `subir_y_analizar()` elimina automáticamente cada archivo temporal de `/content` al concluir el análisis (`eliminar_al_terminar=True`).

---

## 2. Flujo en Modalidad B: Clientes Windows hacia Ollama Local o GPU Dedicada

Los scripts [scripts/test_llm_api.ps1](../../scripts/test_llm_api.ps1) y [scripts/chat_defensivo.ps1](../../scripts/chat_defensivo.ps1) operan bajo dos escenarios claros:

```mermaid
sequenceDiagram
    autonumber
    participant CLI as PowerShell Windows (chat_defensivo.ps1)
    participant VAL as Validador Local (HTTPS + LLM06)
    participant DST as Ollama Local (127.0.0.1:11434) o Servidor GPU Dedicado (HTTPS)

    CLI->>VAL: Valida URI absoluta, esquema seguro y archivo (/file)
    alt Host remoto con HTTP plano o URL sin esquema
        VAL-->>CLI: Error inmediato y salida (exit 1)
    else Archivo sensible (.env, .key, .pem) o > 512 KB
        VAL-->>CLI: Bloqueo OWASP LLM06 (no envia archivo)
    else Valido
        CLI->>DST: POST /v1/chat/completions (UTF-8 + Bearer Token si es remoto)
        DST-->>CLI: 200 OK (respuesta OpenAI compatible)
    end
```

### Política de Transporte y Autenticación por Tipo de Destino

| Tipo de Destino | Esquema Permitido | Autenticación Bearer | Uso Recomendado |
| --- | --- | --- | --- |
| **Loopback local (`127.0.0.1`, `localhost`, `::1`)** | `http://` o `https://` | Opcional (Ollama local no requiere token) | Trabajo diario 100% privado en tu equipo Windows con Ollama instalado localmente. |
| **Host remoto (Servidor GPU dedicado)** | **Solo `https://`** (rechaza `http://`) | **Obligatoria** (`$env:LLM_API_TOKEN`, `-ApiToken` o prompt `-AsSecureString`) | Proveedores GPU diseñados para exponer APIs (RunPod, Modal, Vast.ai, vLLM/Ollama en servidor propio con TLS). |

---

## 3. Contrato HTTP Compatible con OpenAI (`/v1`)

Tanto el cliente Python en Colab como los scripts PowerShell consumen únicamente dos rutas estándar de inferencia y lectura:

| Método | Ruta | Propósito | Códigos de Respuesta |
| --- | --- | --- | --- |
| `GET` | `/v1/models` | Lista los modelos disponibles en el motor LLM. | `200 OK`, `401 Unauthorized` (host remoto) |
| `POST` | `/v1/chat/completions` | Ejecuta inferencia de chat defensivo (soporta `stream: true` en Python y `stream: false` en PowerShell). | `200 OK`, `400 Bad Request`, `401 Unauthorized`, `404 Not Found` |

### Ejemplo de Payload (`POST /v1/chat/completions`)

```json
{
  "model": "qwen2.5-coder:7b",
  "temperature": 0.2,
  "messages": [
    {
      "role": "system",
      "content": "Eres un asistente tecnico de ciberseguridad defensiva."
    },
    {
      "role": "user",
      "content": "Explica como detectar fuerza bruta SSH en auth.log y escribe una regla Sigma."
    }
  ]
}
```

---

## 4. Controles Compartidos contra Fuga de Secretos (OWASP LLM06)

Tanto el notebook de Colab como `scripts/chat_defensivo.ps1` implementan los mismos filtros preventivos antes de leer o enviar cualquier archivo adjunto:

1. **Bloqueo de nombres sensibles:** Rechaza automáticamente `.env`, `.env.*`, `*.pem`, `*.key`, `*.pfx`, `*.p12`, `*.token`, `*.kdbx`, `id_rsa*`, `id_dsa*`, `id_ecdsa*`, `id_ed25519*`, `credentials.*` y `secrets.*`.
2. **Límite de tamaño:** `512 KB` por defecto (`MAX_FILE_SIZE_KB` en Colab / `-MaxFileSizeKB` en PowerShell) para evitar enviar volcados completos de logs o repositorios por error.
3. **Protección del historial CLI en Windows:** Los scripts aceptan `$env:LLM_API_TOKEN` o lectura oculta `-AsSecureString` en lugar de exigir contraseñas en texto plano como argumento CLI.
