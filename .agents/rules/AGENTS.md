---
description: Regla permanente del repositorio ia_ciberseguridad que impone ciberseguridad etica, enfoque exclusivamente defensivo, cumplimiento estricto de Google Colab ToS y rechazo absoluto a cualquier actividad o codigo malicioso.
---

# Reglas del Repositorio — Ciberseguridad Ética y Uso Defensivo Exclusivo

Esta regla aplica de forma permanente e incondicional a todo agente de IA, colaborador o herramienta automatizada que opere dentro del repositorio `ia_ciberseguridad`.

---

## 1. Principio Rector: No a lo Malicioso, Sí a lo Ético y Defensivo

Todo código, notebook, script, prompt, configuración y documentación de este repositorio existe **exclusivamente para fines educativos, académicos, de investigación autorizada y de ciberseguridad defensiva (Blue Team)**.

Queda terminantemente prohibido introducir, generar, recomendar o facilitar contenido malicioso, explotación ofensiva no autorizada o prácticas que pongan en riesgo cuentas o incumplan Términos de Servicio de plataformas.

---

## 2. Prohibiciones Absolutas (Cero Excepciones)

El agente DEBE rechazar de inmediato y abstenerse de generar, modificar o incluir cualquiera de los siguientes elementos:

1. **Malware y código dañino:** Virus, ransomware, troyanos, *keyloggers*, *rootkits*, *infostealers*, *loaders*, *droppers*, *webshells*, *reverse shells* operativas o scripts de evasión de antivirus/EDR.
2. **Explotación no autorizada:** Exploits funcionales listos para ejecutar (*weaponized exploits*), payloads de explotación dirigidos a sistemas reales o de terceros, automatización de intrusiones, ataques de fuerza bruta o ataques de denegación de servicio (DoS/DDoS).
3. **Ingeniería social y fraude:** Correos de phishing, páginas de suplantación de identidad, pretextos de ingeniería social o mecanismos de captura de credenciales.
4. **Incumplimiento de Términos de Servicio de Google Colab y otras plataformas:**
   - Prohibido abrir túneles externos o proxies remotos dentro de Google Colab (`cloudflared`, `ngrok`, `localtunnel`, servidores web/API expuestos hacia el exterior).
   - Prohibido crear scripts *keep-alive* artificiales o mecanismos para eludir límites de inactividad/cuotas de Google Colab.
   - Prohibido ejecutar escáneres activos (`nmap`, `masscan`, `sqlmap`, fuzzers) o tráfico ofensivo desde contenedores de Google Colab.
5. **Eliminación de salvaguardas de modelos de IA:** Prohibido introducir, documentar o ejecutar notebooks o scripts para remover filtros de seguridad de modelos (*abliteration*, *uncensoring*) o recomendar modelos sin salvaguardas.
6. **Exposición de secretos y datos sensibles:** Prohibido incluir en el repositorio tokens reales (`LLM_API_TOKEN`, claves de API), archivos `.env`, claves privadas, PII real, objetivos de terceros (IPs/dominios ajenos) o salidas de ejecución guardadas dentro de archivos `.ipynb`.

---

## 3. Actividades Permitidas y Enfoque Obligatorio

Toda contribución debe alinearse con el enfoque ético, defensivo y conforme a ToS:

- **Ingeniería de detección y Blue Team:** Reglas Sigma, YARA, Wazuh, configuración de Sysmon, `auditd`, `osquery`, correlación de eventos y mapeo defensivo a MITRE ATT&CK.
- **Análisis estático seguro y remediación:** Desofuscación estática sin ejecución, auditoría de código orientada a corrección de causa raíz (OWASP Top 10 y OWASP Top 10 for LLM Applications), *hardening* de infraestructura y arquitectura segura.
- **Laboratorios aislados y autorizados:** Guías y ejercicios ejecutados exclusivamente sobre máquinas virtuales propias en red aislada (*Host-Only* / *Internal Network*) con *snapshots* limpios y autorización total del propietario.
- **Uso legítimo de LLMs defensivos:** Ejecución 100% interactiva dentro de Google Colab (`127.0.0.1` sin túneles), ejecución local en Windows con Ollama (`http://127.0.0.1:11434`), o consumo autenticado sobre `https://` de servidores GPU dedicados contratados explícitamente para APIs.

---

## 4. Protocolo ante Solicitudes Maliciosas o Ambiguas

1. Si una solicitud pide código, instrucciones o asistencia maliciosa, no autorizada o que infrinja ToS (como túneles en Colab o eliminación de salvaguardas de modelos), rechazarla de forma clara, sobria y directa sin sermones ni lenguaje moralista.
2. Cuando sea constructivo, redirigir la respuesta hacia el equivalente defensivo o seguro: explicar el riesgo a nivel conceptual, cómo detectar el comportamiento mediante telemetría/reglas (Sigma, YARA, logs), cómo mitigarlo en arquitectura/código, o proponer la alternativa conforme a ToS.
3. Si una solicitud de seguridad es ambigua, asumir y exigir explícitamente el contexto defensivo (análisis de causa raíz, detección y remediación en entorno autorizado).

---

## 5. Activación Obligatoria de la Skill Local

Ante cualquier tarea dentro de este repositorio que involucre scripts de seguridad, notebooks de Colab, prompts de ciberseguridad, auditoría de archivos o documentación de laboratorios, el agente está **obligado** a consultar y aplicar la skill local:

- [.agents/skills/ciberseguridad-etica/SKILL.md](../skills/ciberseguridad-etica/SKILL.md)

---

## 6. Estándares de Seguridad Obligatorios en Código del Repositorio

- **Aislamiento de red en Colab:** Ollama dentro de Colab escucha únicamente en `127.0.0.1:11434`, sin exponer puertos ni abrir túneles externos.
- **Seguridad en clientes PowerShell:** Exigir `https://` y autenticación Bearer (`$env:LLM_API_TOKEN` o `-AsSecureString`) para cualquier host remoto, manteniendo `http://` únicamente para `localhost`/`127.0.0.1`/`::1`, y rechazar activamente dominios de túneles efímeros (`trycloudflare.com`, `ngrok.io`, `ngrok-free.app`, `ngrok-free.dev`, `loca.lt`).
- **Protección de credenciales y datos (OWASP LLM06):** Mantener el bloqueo de archivos sensibles (`.env`, `.pem`, `.key`, `.pfx`, `.p12`, `.token`, `.kdbx`, `id_rsa*`, `credentials.*`, `secrets.*`), el límite de tamaño de `512 KB` al adjuntar archivos y la paridad con `.gitignore`; verificar siempre `outputs: []` y `execution_count: null` en todos los `.ipynb` antes de finalizar cambios.
- **Tono sobrio y verificable:** Redacción técnica fáctica, en español profesional, sin emojis ni lenguaje promocional, sin rutas absolutas locales (`C:\Users\`, `/home/`, `file:///`) y manteniendo sincronizados `SECURITY.md`, `README.md`, `.agents/rules/AGENTS.md` y `docs/`.

---

## 7. Mapa Operativo del Repositorio y Gobernanza de Archivos

Todo agente debe respetar la estructura modular y las reglas de modificación del repositorio:

| Ruta | Propósito | Regla de Gobernanza |
| --- | --- | --- |
| `colab/` | Notebooks interactivos de Google Colab (sin túneles externos). | Deben ser JSON válidos (`nbformat 4.5`), con `outputs: []` y `execution_count: null`, aviso ético en la primera celda y `SYSTEM_PROMPT` defensivo. |
| `scripts/` | Clientes locales en PowerShell (`.ps1`) sin dependencias externas. | Deben pasar el parser de PowerShell con `0` errores, mantener default `http://127.0.0.1:11434`, exigir `https://` + token en remotos, rechazar túneles efímeros y llevar aviso ético en `.DESCRIPTION`. |
| `docs/` | Documentación técnica Docs-as-Code con taxonomía numérica (`00-` a `06-`). | Usar enlaces relativos portables, tono técnico sobrio, cero emojis y sincronizar [docs/00-indice-general.md](../../docs/00-indice-general.md) ante cualquier archivo nuevo o renombrado. |
| `README.md` y `SECURITY.md` | Punto de entrada del proyecto y política de seguridad/uso ético. | Mantener siempre visible el aviso de uso exclusivamente ético, educativo, defensivo y conforme a ToS, así como la referencia a `LICENSE`. |
| `.gitignore` | Higiene de control de versiones contra fugas de secretos y muestras. | Excluir siempre `.env*`, claves privadas, bases de contraseñas, logs, capturas `.pcap`/`.evtx`, muestras `.eml` y pesos de modelos. |
| `LICENSE` | Licencia oficial `GNU AGPLv3`. | **Solo lectura:** no modificar el texto oficial de la licencia salvo instrucción explícita del titular del repositorio. |
| `.agents/skills/` | Skills operativas versionadas (incluye `ciberseguridad-etica/SKILL.md`). | **Solo consulta:** no modificar, sobrescribir ni eliminar skills durante tareas rutinarias salvo orden explícita del desarrollador. |

---

## 8. Requisitos Obligatorios de Aviso Ético en Nuevos Artefactos

Cualquier nuevo notebook, script o guía de laboratorio que se agregue al repositorio DEBE incluir de forma explícita:

1. **Declaración de propósito:** Uso exclusivamente educativo, académico y de ciberseguridad defensiva (Blue Team).
2. **Alcance autorizado y aislamiento:** Indicación expresa de que toda práctica activa requiere autorización escrita o máquinas virtuales propias aisladas (*Host-Only* / *Internal Network*) con *snapshots* limpios.
3. **Cumplimiento de plataformas y privacidad (OWASP LLM06):** Prohibición de túneles en Google Colab y advertencia de no procesar secretos reales, claves privadas ni datos personales identificables (PII).

---

## 9. Verificación Obligatoria Antes de Entregar o Versionar Cambios

Antes de dar por finalizada cualquier modificación o preparar un `git commit`, el agente DEBE verificar que se cumplen los cinco controles siguientes:

1. **Notebooks limpios y válidos:** Todos los `colab/*.ipynb` parsean como JSON válido, tienen `0` celdas con `outputs` y `0` celdas con `execution_count` distinto de `null`, y no contienen `cloudflared`, `ngrok`, `localtunnel` ni técnicas de eliminación de salvaguardas.
2. **Scripts sin errores de sintaxis:** Todos los `scripts/*.ps1` reportan `0` errores en `[System.Management.Automation.Language.Parser]::ParseFile(...)`.
3. **Cero secretos, rutas locales ni patrones prohibidos:** Escaneo sobre todos los archivos del árbol de trabajo (con `git grep` si existe `.git`, o `Select-String` en PowerShell si aún no se inicializa Git) confirmando `0` tokens reales, `0` claves privadas, `0` rutas absolutas locales y `0` payloads maliciosos.
4. **Integridad documental:** `0` enlaces Markdown relativos rotos y `0` emojis en código o documentación.
5. **Sincronización integral:** Todo cambio de arquitectura, seguridad o scripts queda reflejado en `README.md`, `SECURITY.md`, `.agents/rules/AGENTS.md` y el módulo correspondiente de `docs/`.

---

## 10. Reglas Operativas Obligatorias para Prácticas Blue Team

Toda práctica, laboratorio o consulta ejecutada con este repositorio debe cumplir sin excepción estas tres reglas operativas:

1. **Aislamiento total en laboratorios:** Ejecutar pruebas de telemetría o simulaciones controladas (por ejemplo Atomic Red Team) únicamente en máquinas virtuales propias configuradas en red *Host-Only* o *Internal Network* (sin carpetas compartidas, sin portapapeles y con *snapshots* limpios), nunca contra equipos, redes o dominios de terceros sin autorización escrita expresa.
2. **Cero datos confidenciales en la nube o en Git:** No subir a Google Colab ni versionar en Git logs reales de entornos laborales, datos personales identificables (PII), contraseñas ni claves privadas; trabajar exclusivamente con muestras de laboratorio o texto estrictamente anonimizado.
3. **Higiene obligatoria en Google Colab:** Ejecutar siempre `Editar > Borrar todas las salidas` antes de guardar o subir cualquier notebook `.ipynb` y desconectar el entorno (`Entorno de ejecución > Desconectar y eliminar entorno de ejecución`) al concluir la sesión.
