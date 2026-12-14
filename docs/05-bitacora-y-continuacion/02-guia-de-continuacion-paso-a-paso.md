# 02 — Guía de Continuación Paso a Paso

[Volver al Índice General](../00-indice-general.md) | [Anterior: Estado Actual](01-estado-actual-y-hallazgos-validados.md)

Esta guía define el orden exacto de trabajo para operar el laboratorio de forma ética, defensiva y **100% conforme a los Términos de Servicio de Google Colab**.

---

## Ruta de Trabajo Recomendada

```mermaid
flowchart TD
    S0["Inicio de sesion defensiva"] --> R1["Paso 1: Probar el asistente interactivo en Google Colab\n(01_asistente_defensivo_colab.ipynb sin tuneles)"]
    R1 --> R2["Paso 2: Configurar Ollama local en Windows\n(test_llm_api.ps1 y chat_defensivo.ps1)"]
    R2 --> R3["Paso 3: Ejecutar Track 1 y Track 2 Blue Team\n(VMs aisladas Host-Only + Sysmon/auditd/Sigma)"]
    R3 --> R4["Paso 4: Escalado opcional\n(L4/A100 interactivo en Colab o servidor GPU dedicado HTTPS)"]
```

---

## Paso 1: Ejecutar el Asistente Defensivo en Google Colab (Sin Túneles)

**Objetivo:** Aprovechar tus unidades de GPU T4 (o L4/A100) en Google Colab de manera 100% interactiva y sin riesgo para tu cuenta de Google.

- [ ] Sube [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb) a Google Colab.
- [ ] Selecciona `Entorno de ejecución > Cambiar tipo de entorno de ejecución > GPU T4`.
- [ ] Ejecuta las **Celdas 1 a 6** en orden (descarga `qwen2.5-coder:7b` y levanta Ollama únicamente en `127.0.0.1:11434`).
- [ ] En la interfaz `ipywidgets` de la Celda 6, selecciona una plantilla defensiva (por ejemplo *Triaje de log SOC + Regla Sigma*) y prueba tanto una consulta directa como el botón `Subir archivo y analizar` con un log de prueba anonimizado.

Referencia completa: [01 — Asistente Defensivo en Colab](../03-notebooks-y-laboratorios/01-asistente-defensivo-colab.md) y [02 — Cumplimiento de ToS de Colab](../02-entorno-colab-y-hardware/02-cumplimiento-tos-colab-y-sesiones.md).

---

## Paso 2: Configurar Ollama Local en Windows para Consola y Editores

**Objetivo:** Usar [scripts/test_llm_api.ps1](../../scripts/test_llm_api.ps1), [scripts/chat_defensivo.ps1](../../scripts/chat_defensivo.ps1) y tus editores de código 100% en local, gratis y con privacidad total.

- [ ] Instala Ollama en Windows y descarga un modelo alineado acorde a tu RAM/GPU local (por ejemplo `ollama pull qwen2.5-coder:7b` o `ollama pull qwen2.5:1.5b` si el equipo tiene poca RAM).
- [ ] Ejecuta el *smoke test* local:
  ```powershell
  .\scripts\test_llm_api.ps1 -Model 'qwen2.5-coder:7b'
  ```
- [ ] Abre el chat defensivo en consola y prueba el comando `/file` adjuntando un archivo de prueba sin credenciales ni PII:
  ```powershell
  .\scripts\chat_defensivo.ps1 -Model 'qwen2.5-coder:7b'
  ```
- [ ] Opcional: Conecta `http://127.0.0.1:11434/v1` a tu editor (Cline / Continue / Roo Code) siguiendo [02 — Integración con Clientes OpenAI](../04-clientes-locales-e-integraciones/02-integracion-clientes-openai.md).

---

## Paso 3: Iniciar los Laboratorios Blue Team en VMs Aisladas

**Objetivo:** Practicar ingeniería de detección, correlación SIEM y análisis estático con telemetría real en un entorno controlado.

- [ ] Configura tus máquinas virtuales locales en modo **Internal Network** o **Host-Only** (sin internet, sin carpetas compartidas, sin portapapeles y con *snapshot* limpio base).
- [ ] Sigue de forma progresiva los tracks en [03 — Plan de Laboratorios Defensivos con IA](03-plan-laboratorios-defensa-con-ia.md):
  1. Track 1: Telemetría Windows (Sysmon) y Linux (`auditd` / `osquery`) + reglas Sigma.
  2. Track 2: Defensa frente a ataques acelerados por IA (scripts ofuscados de prueba, cabeceras `.eml` SPF/DKIM/DMARC, apps vulnerables locales como Juice Shop/DVWA).
  3. Track 3: Análisis estático de artefactos en REMnux / FLARE-VM (exportando solo texto plano).
  4. Track 4: Seguridad de aplicaciones LLM (OWASP Top 10 for LLM).

---

## Paso 4: Escalado Opcional para Modelos Mayores (14B–32B)

- [ ] **Trabajo interactivo ocasional en Colab:** Selecciona **GPU L4 (24 GB)** en [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb) y cambia `MODEL_NAME = "qwen2.5-coder:14b"` (sin abrir túneles).
- [ ] **API remota HTTPS para consola Windows o editores:** Si necesitas consumir modelos de 14B–70B desde PowerShell/Cline de forma externa, despliega Ollama o `vLLM` en un proveedor GPU dedicado que autorice endpoints HTTP/HTTPS (RunPod, Modal, Vast.ai o servidor propio) y conéctate mediante:
  ```powershell
  $env:LLM_API_TOKEN = '<TU_TOKEN_DEDICADO>'
  .\scripts\chat_defensivo.ps1 -BaseUrl 'https://<TU_ENDPOINT_DEDICADO>' -Model '<MODELO>'
  ```

---

## Recordatorio de Cierre de Cada Sesión en Colab

Al finalizar cualquier sesión en Google Colab:
1. Si modificaste el notebook y deseas guardarlo o subirlo a Git, ejecuta siempre `Editar > Borrar todas las salidas`.
2. Ejecuta `Entorno de ejecución > Desconectar y eliminar entorno de ejecución` para detener el consumo de unidades de cómputo.
