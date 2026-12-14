# 01 — Matriz de GPUs, VRAM, Disco y Unidades en Google Colab

[Volver al Índice General](../00-indice-general.md)

---

## 1. Matriz Comparativa de Hardware para Inferencia Defensiva en Google Colab

Los consumos en unidades por hora son aproximados y pueden variar según la tarifa vigente de Google Colab y la selección de RAM del sistema (*High-RAM*). Todas las cargas de trabajo de este repositorio corresponden a **inferencia interactiva de modelos estándar alineados** dentro del propio notebook de Colab.

| Acelerador | VRAM | Consumo aprox. (unidades/h) | Horas con 200 u/mes | Horas con ~380 u | Modelos Alineados Recomendados (4 bits, Q4_K_M) |
| --- | --- | --- | --- | --- | --- |
| **CPU** | 0 GB | ~0.0 – 0.1 | N/A | N/A | Solo pruebas rápidas con `qwen2.5:1.5b` |
| **NVIDIA T4** | 16 GB | ~1.1 – 1.6 | ~125 – 180 h | ~235 – 345 h | `qwen2.5-coder:7b` (~4.7 GB) o `llama3.1:8b` (~4.9 GB) |
| **NVIDIA L4** | 24 GB | ~1.5 – 2.0 | ~100 – 133 h | ~190 – 250 h | `qwen2.5-coder:14b` (~9.0 GB) hasta 32B (~19 GB) |
| **NVIDIA A100 40 GB** | 40 GB | ~5.3 – 7.0 | ~28 – 37 h | ~54 – 71 h | Modelos de 32B (Q6/Q8) o 70B en 4 bits con contexto moderado |
| **NVIDIA A100 80 GB** | 80 GB | ~6.8 – 8.9 | ~22 – 29 h | ~42 – 55 h | Modelos de 70B en 4 u 8 bits con contexto amplio |

---

## 2. Reglas Físicas de VRAM: Modelos Densos vs. Mixture-of-Experts (MoE)

Al seleccionar un modelo para una GPU específica, el tamaño total de los pesos en memoria determina si el modelo cabe en VRAM:

- **Regla de estimación rápida de VRAM para pesos:**
  - **FP16 / BF16 (16 bits):** ~2 bytes por parámetro (un modelo de 7B requiere ~14 GB).
  - **INT8 / Q8_0 (8 bits):** ~1 byte por parámetro (un modelo de 32B requiere ~32 GB).
  - **INT4 / Q4_K_M (4 bits):** ~0.55 – 0.65 bytes por parámetro incluyendo metadatos de cuantización (un modelo de 7B ocupa ~4.7 GB; uno de 14B ocupa ~9 GB; uno de 32B ocupa ~19 GB; uno de 70B ocupa ~40 GB).
  - Además de los pesos, debe reservarse VRAM adicional para el **KV cache** (crece con la longitud del contexto y el tamaño de los logs analizados).

> [!IMPORTANT]
> **Consideración con modelos Mixture-of-Experts (MoE):** Aunque un modelo MoE solo active una fracción de parámetros por token, la GPU necesita cargar en memoria el **total de parámetros** para que el *router* seleccione qué expertos activar. Por ello, modelos de >300B parámetros totales no caben en una sola T4, L4 ni A100.

---

## 3. Espacio en Disco Efímero (`/content`)

En Google Colab, el almacenamiento asignado al contenedor es efímero y se elimina al desconectar el entorno:

- El disco temporal disponible suele oscilar entre **~112 GB y ~235 GB** según el tipo de instancia.
- Los modelos descargados por Ollama (`ollama pull`) se guardan dentro del disco efímero del contenedor y deben descargarse nuevamente al iniciar una sesión nueva (un modelo de 7B en 4 bits tarda ~15–30 segundos en la red de Colab).
- La Celda 1 de [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb) ejecuta `df -h /content` para verificar espacio disponible antes de descargar el modelo.

---

## 4. Estrategia de Optimización de Unidades

1. **Pruebas rápidas del notebook:** Usar `qwen2.5:1.5b` en T4 (~1.0 GB VRAM).
2. **Trabajo diario defensivo en T4 (16 GB):** Usar **`qwen2.5-coder:7b`** o **`llama3.1:8b`** (~4.7–4.9 GB VRAM), dejando ~10 GB libres para analizar scripts y fragmentos extensos de logs con bajo consumo (~1.1–1.6 u/h).
3. **Análisis complejos (múltiples archivos o logs largos):** Escalar a **GPU L4 (24 GB)** (~1.5–2.0 u/h) con `qwen2.5-coder:14b` o `qwen2.5-coder:32b`, reservando A100 solo cuando sea estrictamente necesario.
4. **Cierre explícito:** Al terminar cada sesión, ejecutar siempre `Entorno de ejecución > Desconectar y eliminar entorno de ejecución` para detener de inmediato el consumo de unidades.
