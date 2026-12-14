# 02 — Auditoría de Seguridad, Ética y Cumplimiento del Repositorio

[Volver al Índice General](../00-indice-general.md) | [Anterior: Marco Ético y Uso Responsable](01-marco-etico-y-uso-responsable.md)

**Fecha de auditoría:** 2026-12-14 | **Alcance:** Totalidad de los 22 archivos del repositorio (notebook de Colab, scripts PowerShell, reglas y skill de agentes, documentación Docs-as-Code, `LICENSE` y `.gitignore`).

---

## 1. Veredicto de Revisión de Código Malicioso, Secretos y Cumplimiento

| Área Auditada | Resultado | Detalle Verificado |
| --- | --- | --- |
| **Código malicioso / backdoors / exploits** | **Limpio (0 hallazgos)** | No existen payloads ofensivos, reverse shells, código ofuscado, mecanismos de persistencia, robo de credenciales ni tráfico hacia dominios no oficiales. |
| **Cumplimiento Google Colab ToS** | **Conforme (0 túneles / 0 proxies)** | Se eliminó por completo `cloudflared` y cualquier proxy externo en Colab. `01_asistente_defensivo_colab.ipynb` opera 100% en `127.0.0.1` dentro de la interfaz interactiva de Colab, y los scripts PowerShell rechazan activamente dominios de túneles efímeros (`trycloudflare.com`, `ngrok`, `loca.lt`). |
| **Enfoque defensivo sin *dual-use* sensible** | **Conforme (0 *abliteration*)** | Se retiró el notebook de eliminación de rechazos y toda recomendación de modelos sin censura; solo se emplean modelos estándar alineados (`qwen2.5-coder:7b`, `llama3.1:8b`). |
| **Secretos, tokens y credenciales** | **Limpio (0 hallazgos)** | No hay API keys, tokens, contraseñas ni archivos `.env` en el árbol de trabajo; `.gitignore` mantiene paridad con los filtros OWASP LLM06 de runtime. |
| **Salidas guardadas en notebooks (`.ipynb`)** | **Limpio (0 celdas con salida)** | `colab/01_asistente_defensivo_colab.ipynb` es JSON válido con `outputs: []` y `execution_count: null` en todas sus celdas. |
| **Datos personales (PII), enlaces y rutas locales** | **Limpio (0 hallazgos)** | Cero rutas absolutas locales (`C:\Users\`, `/home/`, `file:///`), cero enlaces Markdown rotos y cero emojis en los 22 archivos. Nota: el directorio local auditado no contiene carpeta `.git` inicializada; al inicializar o publicar en Git, utiliza un correo privado `users.noreply.github.com`. |

---

## 2. Hallazgos Identificados y Remediaciones Aplicadas

| ID | Severidad | Componente | Hallazgo Identificado | Remediación Aplicada |
| --- | --- | --- | --- | --- |
| **AUD-01** | Alta (Riesgo cuenta Google) | Antiguo `01_servidor_inferencia_t4.ipynb` | El uso de `cloudflared` y un proxy HTTP para exponer Ollama fuera de Google Colab entra en conflicto con las restricciones del FAQ de Colab (*connecting to remote proxies* / *web service offerings*), con riesgo de corte o suspensión de cuenta incluso con unidades de pago. | Se eliminó por completo `cloudflared` y el proxy externo. Se reemplazó por `colab/01_asistente_defensivo_colab.ipynb`, 100% interactivo dentro de Colab (`127.0.0.1` + `ipywidgets`) sin puertos expuestos. |
| **AUD-02** | Alta (Reputacional / Dual-Use) | Antiguo `02_abliteration_aprendizaje_t4.ipynb` y mención a `dolphin3:8b` | Un notebook que remueve rechazos con prompts de ataque en su conjunto de contraste y la recomendación de un modelo sin censura podían generar alertas en revisiones automáticas de Google Drive/Colab o GitHub. | Se eliminaron el notebook, su documentación y toda referencia a modelos sin censura, manteniendo un repositorio 100% defensivo basado en modelos estándar alineados. |
| **AUD-03** | Media | Scripts PowerShell (`scripts/*.ps1`) | Dependencia de URLs de túnel de Colab, exigencia de `-ApiToken` por argumento CLI (expuesto en historial), falta de validación `https://` y ausencia de bloqueo de archivos sensibles en `/file`. | Se reemplazaron por `scripts/test_llm_api.ps1` y `scripts/chat_defensivo.ps1` (predeterminados a Ollama local `127.0.0.1:11434`, `https://` obligatorio y `$env:LLM_API_TOKEN` / `-AsSecureString` en hosts remotos dedicados, rechazo activo de túneles efímeros, bloqueo OWASP LLM06 en `/file`, límite 512 KB y UTF-8). |
| **AUD-04** | Media (Supply Chain / Higiene) | Instalación de Ollama en Colab | Uso directo de `curl ... \| sh` sin paso intermedio de verificación/limpieza. | Se reemplazó por descarga a `/tmp/ollama_install.sh`, verificación `test -s`, ejecución y borrado inmediato del archivo temporal. |
| **AUD-05** | Media (Gobernanza) | Raíz del repositorio y `.gitignore` | Ausencia de `SECURITY.md`, regla permanente de ética (`.agents/rules/AGENTS.md`), skill de verificación ética y exclusiones de llaves/muestras en `.gitignore`. | Se crearon `SECURITY.md`, `.agents/rules/AGENTS.md`, `.agents/skills/ciberseguridad-etica/SKILL.md`, este módulo documental `06` y se amplió `.gitignore`. |
| **AUD-06** | Baja (Defensa en Profundidad) | `.gitignore`, `scripts/*.ps1` y `AGENTS.md` | Faltaban en `.gitignore` patrones de secretos presentes en runtime (`*.kdbx`, `id_rsa*`, `credentials.*`, `secrets.*`); los scripts PowerShell no rechazaban por código dominios de túneles efímeros; `AGENTS.md` carecía de mapa operativo y checklist de verificación pre-entrega. | Se amplió `.gitignore` para paridad OWASP LLM06, se añadió bloqueo activo de dominios de túneles efímeros en ambos `.ps1` (más `system` prompt defensivo en `test_llm_api.ps1`) y se completó `AGENTS.md` con secciones 7, 8 y 9. |

---

## 3. Lista de Verificación Pre-Commit Obligatoria

Antes de realizar cualquier `git commit` o `git push` sobre este repositorio, verifica los siguientes puntos:

1. **Cero salidas en notebooks:** Confirmar que todas las celdas de `colab/*.ipynb` tienen `"outputs": []` y `"execution_count": null`.
2. **Cero túneles en Colab y cero *abliteration*:** Confirmar que ningún archivo en `colab/` introduce `cloudflared`, `ngrok`, `localtunnel`, proxies remotos ni eliminación de salvaguardas.
3. **Cero secretos o credenciales:** Verificar que `git diff --cached` no contiene tokens, URLs privadas, correos personales, IPs privadas ni contraseñas.
4. **Sintaxis válida:** Comprobar que los `.ipynb` parsean como JSON válido y los scripts `.ps1` presentan `0` errores en el parser de PowerShell.
5. **Cumplimiento ético y documental:** Confirmar ausencia de material malicioso, enlaces absolutos o emojis, y sincronización entre código, `README.md`, `SECURITY.md`, `.agents/rules/AGENTS.md` y `docs/`.
