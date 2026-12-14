# 01 — Estado Actual del Proyecto y Decisiones Validadas

[Volver al Índice General](../00-indice-general.md)

**Última revisión:** 2026-12-14 | **Enfoque vigente:** Ciberseguridad defensiva exclusiva y cumplimiento estricto de Términos de Servicio de Google Colab (cero túneles externos, cero eliminación de salvaguardas).

---

## 1. Resumen Ejecutivo del Estado Actual

El repositorio pasó una auditoría integral de seguridad, ética y cumplimiento de plataformas ([02 — Auditoría de Seguridad del Repositorio](../06-etica-seguridad-y-cumplimiento/02-auditoria-seguridad-repositorio.md)) que derivó en una reestructuración limpia de la arquitectura:

- **Eliminación de riesgos de cuenta en Google Colab:** Se retiraron por completo `cloudflared`, los túneles externos y el proxy HTTP hacia fuera de Colab para cumplir estrictamente las restricciones del FAQ oficial de Google Colab (*prohibición de remote proxies y web service offerings*).
- **Notebook 100% interactivo dentro de Colab:** Se creó [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb), que ejecuta Ollama únicamente en loopback (`127.0.0.1:11434`) con interfaz `ipywidgets`, carga de archivos nativa y filtros OWASP LLM06.
- **Clientes PowerShell para entorno local o GPU dedicada:** Se refactorizaron los scripts locales en [scripts/test_llm_api.ps1](../../scripts/test_llm_api.ps1) y [scripts/chat_defensivo.ps1](../../scripts/chat_defensivo.ps1), predeterminados a Ollama local (`http://127.0.0.1:11434`) y compatibles con servidores GPU dedicados sobre HTTPS.
- **Enfoque 100% defensivo (cero *abliteration*):** Se eliminó el antiguo notebook de ortogonalización de rechazos (`abliteration`) y cualquier recomendación de modelos sin censura, dejando exclusivamente modelos estándar alineados (`qwen2.5-coder:7b`, `llama3.1:8b`).
- **Gobernanza ética permanente:** Se incorporaron `SECURITY.md`, la regla permanente `.agents/rules/AGENTS.md`, la skill local `.agents/skills/ciberseguridad-etica/SKILL.md` y el módulo documental `06-etica-seguridad-y-cumplimiento/`.

---

## 2. Matriz de Estado por Componente

| Componente | Ruta | Estado Actual | Detalle |
| --- | --- | --- | --- |
| Asistente defensivo interactivo en Colab (sin túneles) | [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb) | **Implementado — pendiente de corrida en Colab** | JSON/nbformat 4.5 validado con `outputs=0`; Ollama solo en `127.0.0.1:11434` + interfaz `ipywidgets` + controles OWASP LLM06. |
| Smoke test PowerShell | [scripts/test_llm_api.ps1](../../scripts/test_llm_api.ps1) | **Validado** | Parser PowerShell con `0` errores; default `http://127.0.0.1:11434`, exigencia de `https://` y token en hosts remotos verificados. |
| Chat defensivo PowerShell | [scripts/chat_defensivo.ps1](../../scripts/chat_defensivo.ps1) | **Validado** | Parser PowerShell con `0` errores; filtros de archivos sensibles en `/file`, límite de 512 KB, UTF-8 y `$SystemPrompt` defensivo verificados. |
| Políticas éticas, regla `.agents/rules/AGENTS.md` y skill local | [SECURITY.md](../../SECURITY.md) / [.agents/rules/AGENTS.md](../../.agents/rules/AGENTS.md) | **Validado** | Frontmatter válido, cero enlaces rotos, cero emojis y cero secretos. |
| Laboratorios Blue Team en VMs aisladas | [03-plan-laboratorios-defensa-con-ia.md](03-plan-laboratorios-defensa-con-ia.md) | **Hoja de ruta** | Guía estructurada por tracks defensivos para desplegar en VMs locales *Host-Only* / *Internal Network*. |

---

## 3. Registro Histórico de Hallazgos Técnicos y de Cumplimiento Resueltos

| # | Hallazgo / Incidente | Causa Raíz | Resolución Permanente Aplicada |
| --- | --- | --- | --- |
| **1** | `ERROR: This version requires zstd for extraction` al instalar Ollama en Colab. | El instalador de Ollama empaqueta `.tar.zst` y el contenedor base no trae `zstd`. | Se mantiene `apt-get update -qq && apt-get install -y -qq zstd pciutils` en la Celda 3 del notebook de Colab. |
| **2** | Riesgo de incumplimiento de ToS de Google Colab por túnel `cloudflared`. | El FAQ de Google Colab prohíbe proxies remotos y exposición de servicios web desde runtimes gestionados (riesgo incluso con unidades de pago). | Se eliminó todo túnel y proxy de Colab; se migró a ejecución 100% interactiva local (`127.0.0.1` + `ipywidgets`) y se orientaron los scripts PowerShell a Ollama local o servidores GPU dedicados. |
| **3** | Riesgo reputacional / *dual-use* por notebook de *abliteration* y mención de `dolphin3:8b`. | Técnicas para debilitar rechazos y modelos sin censura generan alertas innecesarias y no se requieren para ciberseguridad defensiva. | Se eliminó el notebook y su documentación; todo el repositorio usa exclusivamente modelos estándar alineados (`qwen2.5-coder:7b`, `llama3.1:8b`). |
| **4** | Exposición potencial de secretos en CLI PowerShell o al adjuntar archivos con `/file`. | Pasar `-ApiToken` por CLI queda en historial y `/file` no filtraba archivos de credenciales. | Se agregó `$env:LLM_API_TOKEN` / `-AsSecureString`, exigencia de `https://` en hosts remotos, bloqueo de archivos sensibles (OWASP LLM06) y límite de 512 KB. |

---

## 4. Criterio de Selección de Modelos Defensivos

En pruebas iniciales con modelos muy pequeños (`qwen2.5:1.5b`) se confirmó que son útiles solo como verificación rápida de red o sintaxis, pero presentan limitaciones de calidad y alucinación de identidad. Para trabajo defensivo real (reglas Sigma/YARA, triaje de logs y auditoría OWASP), se recomienda utilizar modelos estándar alineados de al menos **7B–8B** (`qwen2.5-coder:7b` o `llama3.1:8b`) en T4 o Windows local, y **14B–32B** en L4/A100.

Para detalles completos sobre cumplimiento de Colab, consulta [02 — Cumplimiento de ToS de Colab y Sesiones](../02-entorno-colab-y-hardware/02-cumplimiento-tos-colab-y-sesiones.md).
