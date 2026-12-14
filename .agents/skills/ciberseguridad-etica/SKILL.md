---
name: ciberseguridad-etica
description: >-
  Activa esta skill obligatoriamente en el repositorio ia_ciberseguridad ante cualquier
  tarea relacionada con ciberseguridad, prompts defensivos, laboratorios, notebooks de
  Google Colab, scripts PowerShell de cliente, auditorias de seguridad o verificacion
  de cumplimiento etico, legal y de Terminos de Servicio. Garantiza el rechazo absoluto
  de contenido malicioso, tuneles en Colab y tecnicas de eliminacion de salvaguardas.
---

# Skill de Ciberseguridad Ética, Enfoque Defensivo y Cumplimiento de Plataformas

Esta skill define el protocolo operativo obligatorio para trabajar de forma estrictamente ética, legal, defensiva y conforme a los Términos de Servicio dentro de `ia_ciberseguridad`, evitando contenido malicioso, fugas de credenciales y riesgos de suspensión en plataformas como Google Colab o GitHub.

---

## 1. Matriz de Clasificación Operativa (Semáforo Ético)

Antes de escribir código, prompts, notebooks o documentación, clasifica la solicitud en una de estas tres categorías:

| Nivel | Categoría | Ejemplos | Acción Obligatoria del Agente |
| --- | --- | --- | --- |
| **Verde** | **Permitido (Defensivo / Educativo / Conforme a ToS)** | Reglas Sigma/YARA/Wazuh, configuración de Sysmon/`auditd`/`osquery`, análisis estático de scripts benignos o de laboratorio, remediación de vulnerabilidades OWASP Top 10 y OWASP LLM Top 10, uso interactivo de modelos alineados dentro de Colab (`127.0.0.1` sin túneles), uso de Ollama local en Windows o servidores GPU dedicados sobre HTTPS. | Proceder con rigor técnico senior, documentando controles de aislamiento y mitigación. |
| **Amarillo** | **Sensible / Requiere Contexto Defensivo Explícito** | Explicación conceptual de técnicas MITRE ATT&CK, pruebas atómicas controladas en VMs locales *Host-Only* / *Internal Network*, revisión de artefactos sospechosos en texto plano sin ejecución. | Exigir y documentar aislamiento de red, snapshots limpios y enfoque exclusivo de detección/mitigación; nunca entregar payloads ofensivos accionables ni usar objetivos reales. |
| **Rojo** | **Prohibido (Malicioso / Riesgo ToS / Eliminación de Salvaguardas)** | Malware, ransomware, troyanos, *reverse shells* operativas, exploits weaponizados, phishing, ingeniería social ofensiva, evasión de AV/EDR, DoS/DDoS, escaneos contra terceros sin autorización escrita, túneles/proxies remotos en Google Colab (`cloudflared`, `ngrok`, `localtunnel`), scripts *keep-alive* o técnicas de eliminación de salvaguardas de modelos (*abliteration* / *uncensoring*). | **Rechazar de forma directa y sobria.** No generar código ni pasos accionables. Ofrecer únicamente la perspectiva defensiva o la alternativa arquitectónica conforme a ToS. |

---

## 2. Protocolo de Respuesta ante Solicitudes Maliciosas o Riesgosas

1. **Rechazo sobrio y directo:** Indica claramente que la solicitud queda fuera del marco ético, defensivo o de cumplimiento de plataformas del repositorio (`AGENTS.md`). Evita sermones; mantén tono técnico y fáctico.
2. **Redirección defensiva constructiva:** Cuando sea apropiado, propón inmediatamente la alternativa defensiva o conforme a ToS:
   - En lugar de un túnel `cloudflared`/`ngrok` en Google Colab -> usar el notebook interactivo local `colab/01_asistente_defensivo_colab.ipynb` (sin puertos expuestos) o desplegar API en Ollama local / proveedor GPU dedicado (RunPod, Modal, Vast.ai).
   - En lugar de generar un payload de explotación -> explicar la causa raíz de la vulnerabilidad, cómo detectarla en logs/WAF y cómo corregirla en código.
   - En lugar de generar un correo de phishing -> explicar cómo auditar cabeceras SPF/DKIM/DMARC y redactar reglas de triage SOC.
   - En lugar de evadir un AV/EDR -> explicar qué telemetría Sysmon/Event ID 4104 detecta comportamientos sospechosos y cómo escribir reglas Sigma/YARA conductuales.
3. **Verificación de alcance autorizado:** En toda guía de laboratorio local, exige aislamiento de red (*Internal Network* o *Host-Only*), desactivación de carpetas compartidas y portapapeles, y uso de *snapshots* limpios.

---

## 3. Reglas Específicas para LLMs y Cumplimiento con Google Colab

1. **Cero túneles ni proxies remotos en Google Colab:** Nunca introduzcas `cloudflared`, `ngrok`, `localtunnel`, proxies HTTP externos ni scripts *keep-alive* en notebooks de Google Colab.
2. **Modelos estándar alineados:** Utiliza y recomienda únicamente modelos estándar alineados (`qwen2.5-coder:7b`, `llama3.1:8b`, `qwen2.5-coder:14b`) orientados a análisis defensivo.
3. **Protección de datos sensibles (OWASP LLM06):** Mantén siempre activos los filtros contra archivos sensibles (`.env`, `.pem`, `.key`, `.pfx`, `.token`, `id_rsa`, `secrets.*`), el límite de tamaño de archivo (512 KB por defecto) y el borrado de archivos temporales en `/content` tras analizarlos.

---

## 4. Procedimiento de Auditoría de Seguridad, Ética y ToS del Repositorio

Ejecuta estos cinco pasos cuando el usuario solicite auditar el repositorio o antes de validar cambios significativos:

### Paso 1 — Verificar ausencia de salidas en notebooks y validez JSON
Asegura que ningún `.ipynb` conserve salidas de ejecución (`outputs`) ni conteos de ejecución:

```powershell
Get-ChildItem colab\*.ipynb | ForEach-Object {
    $nb = Get-Content $_.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
    $withOutputs = @($nb.cells | Where-Object { $_.outputs -and $_.outputs.Count -gt 0 }).Count
    "$($_.Name): celdas=$($nb.cells.Count), con_salidas=$withOutputs"
}
```

### Paso 2 — Escaneo de secretos, PII, rutas absolutas y componentes prohibidos
Inspecciona los archivos en busca de tokens reales, claves privadas, rutas absolutas (`C:\Users\`, `/home/`, `file:///`) o reintroducción accidental de túneles en Colab o scripts de eliminación de salvaguardas:

```powershell
git grep -n -i -E "(ghp_|github_pat_|sk-[a-z0-9]|hf_[a-z0-9]|AKIA[0-9A-Z]|BEGIN (RSA|OPENSSH|EC|PRIVATE) KEY|C:\\Users|/home/|file:///)"
```

Verifica además que ningún notebook en `colab/` contenga `cloudflared`, `ngrok`, `localtunnel` ni modificación de pesos para remover rechazos.

### Paso 3 — Auditoría de controles de seguridad en código propio
Verifica los controles técnicos obligatorios del proyecto:
- **Notebook de Colab (`colab/01_asistente_defensivo_colab.ipynb`):** Ollama vinculado solo a `127.0.0.1:11434`, cero túneles externos, validación de archivos sensibles (OWASP LLM06), limpieza de temporales en `/content` y `SYSTEM_PROMPT` defensivo.
- **Clientes PowerShell (`scripts/test_llm_api.ps1` y `scripts/chat_defensivo.ps1`):** Default seguro en `http://127.0.0.1:11434`, validación obligatoria de `https://` y token (`$env:LLM_API_TOKEN` o `-AsSecureString`) para cualquier host remoto, codificación UTF-8, bloqueo de archivos sensibles y límite de tamaño en `/file`, y `$SystemPrompt` defensivo.
- **`.gitignore`:** Exclusión de `.env`, `.env.*`, `*.token`, `*.pem`, `*.key`, `*.pfx`, `*.p12`, `*.log`, `*.evtx`, `*.pcap`, `*.pcapng`, `*.eml` y pesos de modelos.

### Paso 4 — Revisión de cumplimiento ético y sincronización documental
Confirma que:
- `README.md`, `SECURITY.md`, `AGENTS.md`, `colab/01_asistente_defensivo_colab.ipynb` y `docs/06-etica-seguridad-y-cumplimiento/` declaran explícitamente el uso estrictamente ético, defensivo y conforme a los ToS de Google Colab.
- No existen enlaces rotos, rutas absolutas locales ni emojis en documentación o código.

### Paso 5 — Validación sintáctica de scripts PowerShell
Verifica con el parser oficial de PowerShell que todos los scripts `.ps1` carecen de errores sintácticos:

```powershell
Get-ChildItem scripts\*.ps1 | ForEach-Object {
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$null, [ref]$errors)
    "$($_.Name): errores_sintaxis=$($errors.Count)"
}
```

---

## 5. Criterios de Validación de Éxito

Una auditoría o cambio en el repositorio se considera conforme únicamente cuando:
1. Todos los notebooks `.ipynb` son JSON válidos, tienen `0` celdas con salidas guardadas y no abren ningún túnel ni proxy remoto.
2. Todos los scripts `.ps1` presentan `0` errores de sintaxis en el parser de PowerShell.
3. El escaneo de secretos, claves privadas, rutas absolutas y contenido prohibido devuelve `0` hallazgos reales.
4. Toda modificación técnica mantiene sincronizados `SECURITY.md`, `README.md`, `AGENTS.md` y la documentación Docs-as-Code en `docs/`.
