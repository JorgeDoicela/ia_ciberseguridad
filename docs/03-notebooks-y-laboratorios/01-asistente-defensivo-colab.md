# 01 — Notebook: Asistente Interactivo de Ciberseguridad Defensiva en Colab

[Volver al Índice General](../00-indice-general.md) | Archivo fuente: [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb)

**Estado:** Implementado — validado sintácticamente (JSON/nbformat 4.5, 0 celdas con salidas guardadas), listo para ejecución interactiva en Google Colab (GPU T4, L4 o A100).

---

## 1. Propósito

Proporcionar un asistente interactivo de ciberseguridad defensiva ejecutado **100% dentro de Google Colab** sobre `127.0.0.1:11434` (sin túneles `cloudflared`, sin proxies remotos y sin puertos expuestos), respetando estrictamente los Términos de Servicio de Google Colab.

---

## 2. Especificación Celda por Celda

| Celda | Título / Función | Qué hace exactamente | Salida esperada |
| --- | --- | --- | --- |
| **Celda 1** | Verificación de GPU y disco | Ejecuta `nvidia-smi` (nombre, VRAM total y libre) y `df -h /content`. | Confirmación de la GPU asignada (ej. `Tesla T4`, `15360 MiB`) y espacio en `/content`. |
| **Celda 2** | Configuración de sesión | Define `MODEL_NAME` (`"qwen2.5-coder:7b"`), `TEMPERATURE` (`0.2`), `OLLAMA_PORT = 11434`, `MAX_FILE_SIZE_KB = 512` y el `SYSTEM_PROMPT` defensivo en español. | Imprime modelo, temperatura y endpoint interno `http://127.0.0.1:11434/v1`. |
| **Celda 3** | Instalación de dependencias | Instala `zstd` y `pciutils` vía `apt-get`, los paquetes Python `openai` e `ipywidgets`, y descarga/verifica/ejecuta/limpia el instalador oficial de Ollama (`/tmp/ollama_install.sh`). | Imprime la versión instalada de `ollama`. |
| **Celda 4** | Arranque local de Ollama | Inicia `ollama serve` vinculado únicamente a `127.0.0.1:11434` (log en `/tmp/ollama.log`), verifica disponibilidad en `/api/tags` y ejecuta `ollama pull <MODEL_NAME>`. | `Ollama activo en 127.0.0.1. Descargando modelo...` seguido de `Modelo <MODEL_NAME> listo para uso interactivo local.` |
| **Celda 5** | Cliente Python y controles OWASP LLM06 | Configura el cliente `OpenAI` local hacia `127.0.0.1:11434/v1`, registra filtros de bloqueo para nombres sensibles (`SENSITIVE_FILE_PATTERNS`) y define las funciones `chat()`, `analizar_archivo()`, `subir_y_analizar()`, `limpiar_historial()`, `listar_modelos()` y `cambiar_modelo()`. Ejecuta un *smoke test* local rápido. | Listado de modelos cargados y confirmación de respuesta en una línea con latencia medida. |
| **Celda 6** | Interfaz interactiva `ipywidgets` | Renderiza dentro del propio notebook un selector de plantillas defensivas (triaje SOC/Sigma, análisis estático/YARA, auditoría OWASP Top 10, consulta libre), caja de prompt y botones `Enviar consulta`, `Subir archivo y analizar` y `Limpiar historial`. | Panel interactivo operativo directamente debajo de la celda. |
| **Celda 7** | Ejemplos y diagnóstico opcional | Ejemplos comentados de invocación directa desde Python (`chat(...)`, `subir_y_analizar(...)`), comando `!tail -n 30 /tmp/ollama.log` y recordatorio de borrado de salidas y desconexión del runtime. | Sin ejecución por defecto (celda de referencia). |

---

## 3. Variables Configurables (Celda 2)

| Variable | Valor por Defecto | Opciones / Notas |
| --- | --- | --- |
| `MODEL_NAME` | `"qwen2.5-coder:7b"` | Prueba rápida: `"qwen2.5:1.5b"`. T4 16 GB: `"qwen2.5-coder:7b"` o `"llama3.1:8b"`. L4/A100: `"qwen2.5-coder:14b"`. |
| `TEMPERATURE` | `0.2` | Valor bajo recomendado para precisión técnica en auditoría y reglas Sigma/YARA. |
| `OLLAMA_PORT` | `11434` | Puerto loopback interno (`127.0.0.1`). Nunca se expone fuera de Colab. |
| `MAX_FILE_SIZE_KB` | `512` | Límite máximo de archivo permitido en `analizar_archivo()` y `subir_y_analizar()`. |

---

## 4. Controles de Seguridad Integrados en el Notebook

1. **Cero exposición de red:** Sin `cloudflared`, sin `ngrok`, sin proxy HTTP externo.
2. **Protección contra fuga de secretos (OWASP LLM06):** `es_archivo_sensible()` bloquea automáticamente archivos como `.env`, `.env.*`, `*.pem`, `*.key`, `*.pfx`, `*.p12`, `*.token`, `*.kdbx`, `id_rsa*`, `id_ed25519*`, `credentials.*` y `secrets.*`.
3. **Limpieza automática de archivos subidos:** `subir_y_analizar(..., eliminar_al_terminar=True)` borra de `/content` el archivo cargado por el usuario en un bloque `finally` inmediatamente después de generar el análisis.
4. **Higiene antes de guardar:** Antes de descargar o subir cambios del `.ipynb` a Git, ejecuta siempre `Editar > Borrar todas las salidas`.

---

## 5. Carga de Modelos Adicionales en Caliente

Sin reiniciar el entorno, puedes descargar otro modelo alineado en una nueva celda:

```python
!ollama pull llama3.1:8b
cambiar_modelo("llama3.1:8b")
```

---

## 6. Catálogo de Resolución de Fallos

| Síntoma / Error | Causa Raíz | Solución |
| --- | --- | --- |
| `ERROR: This version requires zstd for extraction` en Celda 3 | El instalador de Ollama empaqueta `.tar.zst` y el contenedor base no incluye `zstd`. | Resuelto en Celda 3 con `apt-get install -y -qq zstd pciutils`. |
| `WARNING: systemd is not running` en Celda 3 | Comportamiento normal en contenedores Colab antes de iniciar `ollama serve` en la Celda 4. | No requiere acción; continuar con la Celda 4. |
| `Ollama no respondió en 127.0.0.1:11434` en Celda 4 | El proceso de Ollama tardó más de 30 s o falló al iniciar. | Revisar `!tail -n 30 /tmp/ollama.log` y re-ejecutar la Celda 4. |
| `Bloqueado por politica OWASP LLM06` al subir un archivo | El nombre del archivo coincide con patrones de secretos o claves privadas (`.env`, `.key`, `.pem`, etc.). | Crea una copia anonimizada sin credenciales ni PII antes de subirlo. |
| Error `OOM` (memoria GPU insuficiente) | El modelo seleccionado excede la VRAM de la GPU asignada. | Cambia `MODEL_NAME` a `qwen2.5-coder:7b` o `qwen2.5:1.5b` en T4, o selecciona GPU L4/A100. |
