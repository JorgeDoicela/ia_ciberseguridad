# 03 — Plan de Laboratorios Defensivos y Defensa contra Amenazas con IA

[Volver al Índice General](../00-indice-general.md) | [Anterior: Guía de Continuación](02-guia-de-continuacion-paso-a-paso.md)

**Estado:** Guía de estudio / hoja de ruta de laboratorios locales (las máquinas virtuales y herramientas locales descritas se despliegan en el equipo del estudiante; no están provisionadas automáticamente en este repositorio).

> [!IMPORTANT]
> **Alcance estrictamente ético y autorizado:** Todos los ejercicios de este plan son de carácter **defensivo (Blue Team)** y deben ejecutarse exclusivamente en máquinas virtuales propias, aisladas de internet y de redes de terceros. Queda prohibido reproducir pruebas o escaneos contra sistemas sin autorización escrita expresa. Consulta [01 — Marco Ético y Uso Responsable](../06-etica-seguridad-y-cumplimiento/01-marco-etico-y-uso-responsable.md).

---

## 1. Arquitectura del Laboratorio Defensivo Local + Copiloto LLM

El objetivo es practicar detección, análisis de incidentes y endurecimiento (*hardening*) sobre telemetría real generada en máquinas virtuales aisladas, utilizando tu copiloto LLM defensivo mediante **dos opciones seguras** (sin túneles en Google Colab):

- **Opción 1 (Local en Windows):** [scripts/chat_defensivo.ps1](../../scripts/chat_defensivo.ps1) conectado a Ollama local (`http://127.0.0.1:11434`) o a un servidor GPU dedicado HTTPS.
- **Opción 2 (Google Colab interactivo sin túneles):** [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb) subiendo el log anonimizado en texto plano mediante el botón `Subir archivo y analizar` de la Celda 6.

```mermaid
flowchart LR
    subgraph VM["VMs Locales Aisladas (Red Interna / Host-Only)"]
        ART["Atomic Red Team / Escenarios Controlados"]
        TEL["Telemetria: Sysmon (Windows) / auditd + osquery (Linux)"]
        LABENV["REMnux / FLARE-VM (Analisis Estatico)"]
    end

    subgraph HOST["Equipo Anfitrion (Windows)"]
        LOGS["Exportacion de logs en texto plano anonimizados"]
        CHAT["scripts/chat_defensivo.ps1 (/file)\n-> Ollama Local o GPU Dedicada HTTPS"]
        RULES["Reglas Sigma / YARA / Playbooks de Hardening"]
    end

    subgraph COLAB["Alternativa: Google Colab Interactivo (Sin Tuneles)"]
        NB["01_asistente_defensivo_colab.ipynb\n(Ollama 127.0.0.1 + ipywidgets)"]
    end

    ART --> TEL
    TEL --> LOGS
    LABENV --> LOGS
    LOGS --> CHAT
    LOGS -. "Carga interactiva opcional (files.upload)" .-> NB
    CHAT -- "Mapeo MITRE, IoCs, Sigma/YARA, Mitigacion" --> RULES
    NB -. "Mapeo MITRE, IoCs, Sigma/YARA, Mitigacion" .-> RULES
```

---

## 2. Estándar Obligatorio de Aislamiento para VMs Locales

Antes de ejecutar cualquier simulación, herramienta de análisis o artefacto sospechoso en VirtualBox, VMware o Hyper-V:

| Control | Configuración Obligatoria | Riesgo que Mitiga |
| --- | --- | --- |
| **Red de la VM** | Modo **Internal Network** (entre VMs del lab) o **Host-Only** sin salida a internet ni a tu red LAN doméstica. | Propagación lateral hacia tu red real o tráfico no autorizado hacia terceros. |
| **Carpetas compartidas** | Desactivadas permanentemente durante ejecuciones. | Cifrado o modificación de archivos del equipo anfitrión. |
| **Portapapeles y arrastrar/soltar** | Desactivados (`Disabled`). | Fuga accidental de datos o transferencia involuntaria de archivos. |
| **Snapshots** | Crear un *snapshot* limpio base antes de cada ejercicio y restaurarlo al terminar. | Persistencia residual que contamine el siguiente laboratorio. |
| **Transferencia de logs** | Exportar únicamente archivos de texto plano anonimizados (`.log`, `.json`, `.evtx` convertido a texto/JSON, sin credenciales ni PII). | Ejecución accidental de binarios en el equipo anfitrión o fuga de datos sensibles. |

> [!CAUTION]
> Nunca ejecutes muestras de malware, escáneres de red activos ni pruebas de explotación dentro del contenedor de Google Colab. Colab se utiliza únicamente para analizar texto, logs anonimizados y código de forma pasiva e interactiva (sin túneles externos).

---

## 3. Tracks Progresivos de Aprendizaje (Defensa frente a Amenazas Actuales)

### Track 1 — Detección Base y Telemetría SOC (MITRE ATT&CK)

**Objetivo:** Comprender qué rastro deja cada técnica de ataque en el sistema operativo antes de depender de alertas automáticas.

| Laboratorio | Entorno Local | Actividad Práctica | Uso del Copiloto LLM Defensivo |
| --- | --- | --- | --- |
| **1.1 Telemetría Windows** | VM Windows + **Sysmon** (configuración SwiftOnSecurity / Olaf Hartong) | Ejecutar 3 pruebas seguras de **Atomic Red Team** (ejecución PowerShell, tarea programada, modificación de registro Run). | Analizar los eventos exportados (Event ID 1, 3, 11, 13, 4104) para mapear el ID de MITRE ATT&CK y redactar reglas **Sigma**. |
| **1.2 Telemetría Linux** | VM Ubuntu/Debian + **`auditd`** + **`osquery`** | Simular cambios en `/etc/passwd`, cron jobs, binarios SUID y fallos de autenticación SSH (`auth.log`). | Enviar logs anonimizados para identificar anomalías, crear reglas de `auditd` y consultas `osquery`. |
| **1.3 Correlación SIEM** | VM con **Wazuh** (agente en VM Windows/Linux) | Observar qué técnicas generan alerta por defecto y cuáles pasan desapercibidas (*gaps* de detección). | Redactar reglas personalizadas de Wazuh XML para cubrir los *gaps* detectados. |

---

### Track 2 — Defensa frente a Ataques Acelerados por IA

Los atacantes actuales usan LLMs para escalar volumen, velocidad y variabilidad de ataques conocidos. Este track entrena las contramedidas específicas:

| Amenaza Potenciada por IA | Por qué Cambia la Defensa | Laboratorio Práctico | Apoyo con tu LLM Defensivo |
| --- | --- | --- | --- |
| **Scripts polimórficos y ofuscación automatizada** (PowerShell, Bash, Python, JS) | Los hashes estáticos (MD5/SHA256) cambian en cada ejecución; las firmas simples fallan. | Tomar scripts ofuscados benignos/de prueba (Base64, concatenación de strings, sustitución de variables) y analizar su comportamiento real. | Desofuscar en estático, extraer comportamiento invariante (APIs, comandos base, patrones de red) y generar reglas **YARA** y **Sigma** basadas en comportamiento, no en hashes. |
| **Phishing e ingeniería social generada por IA** | Desaparecen los errores ortográficos clásicos; los correos imitan tono corporativo real. | Analizar archivos `.eml` de muestra de laboratorios públicos de phishing (anonimizados). | Auditar cadena `Received`, resultados **SPF / DKIM / DMARC**, discrepancias `From` vs `Return-Path` y redactar checklist de triage SOC. |
| **Reconocimiento y explotación web automatizada** | Mayor velocidad de sondeo de endpoints, parámetros y vulnerabilidades comunes (SQLi, SSRF, IDOR, XSS). | Levantar una aplicación vulnerable local (ej. **OWASP Juice Shop** o **DVWA** en Docker aislado) y revisar logs HTTP de Nginx/Apache. | Revisar logs de acceso y código fuente del endpoint vulnerable para identificar patrones de ataque, escribir reglas de WAF/rate-limiting y proponer el parche en código. |

---

### Track 3 — Análisis Estático de Artefactos (Nivel Intermedio)

**Objetivo:** Aprender a inspeccionar código o artefactos sospechosos sin ejecutarlos.

- **Entorno:** VM aislada con **REMnux** (Linux) o **FLARE-VM** (Windows).
- **Flujo de trabajo:**
  1. Extraer metadatos en texto plano dentro de la VM (`strings`, `file`, `exiftool`, `pefile` / `readelf`, desensamblado o código fuente de scripts).
  2. Exportar únicamente el reporte de texto plano (nunca el binario ejecutable) hacia tu directorio de trabajo.
  3. Analizar el texto con `scripts/chat_defensivo.ps1` (`/file`) o `01_asistente_defensivo_colab.ipynb` para:
     - Clasificar APIs sospechosas (inyección de procesos, persistencia, evasión de depurador, llamadas de red).
     - Documentar un informe técnico estructurado de indicadores de compromiso (IoC).
     - Proponer una regla **YARA** con condiciones específicas (evitando falsos positivos).

---

### Track 4 — Seguridad de Sistemas y Agentes con IA (OWASP Top 10 for LLM)

**Objetivo:** Comprender cómo se atacan aplicaciones que integran LLMs y cómo diseñar defensas en arquitectura y validación.

| Categoría OWASP LLM | Qué Estudiar en Laboratorio | Contramedida Defensiva a Practicar |
| --- | --- | --- |
| **LLM01 — Prompt Injection (Directo e Indirecto)** | Cómo instrucciones ocultas en documentos externos (correos, PDFs, páginas web) intentan secuestrar el flujo de un asistente. | Separación estricta entre instrucciones de sistema y datos no confiables, validación de salidas y delimitación de contexto. |
| **LLM02 — Manejo Inseguro de Salidas** | Riesgos de ejecutar código, SQL o HTML generado por un LLM sin sanitización. | Tratamiento de toda salida de LLM como entrada no confiable (consultas parametrizadas, escape HTML, sandboxing). |
| **LLM06 — Divulgación de Información Sensible** | Extracción accidental de secretos, PII o prompts internos a través de respuestas del modelo. | Minimización de contexto, filtrado DLP de salida, bloqueo de archivos sensibles (`.env`, `.key`, `.pem`) y nunca inyectar credenciales en prompts. |
| **LLM08 — Exceso de Agencia (*Excessive Agency*)** | Agentes de IA con permisos amplios (escritura en BD, ejecución de shell, envío de correos) manipulados por entradas maliciosas. | Principio de mínimo privilegio por herramienta, listas blancas de acciones y confirmación humana (*human-in-the-loop*) en acciones destructivas. |

---

## 4. Plantillas de Prompts Defensivos

Puedes utilizar estas instrucciones en [scripts/chat_defensivo.ps1](../../scripts/chat_defensivo.ps1) mediante `/file <ruta> <prompt>`, o directamente desde el selector de plantillas de la Celda 6 en [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb):

### Análisis de logs (Sysmon / `auditd` / `auth.log`)
```text
/file .\logs\muestra.log Analiza este log como analista SOC nivel 2. Entrega: 1) Linea de tiempo de eventos sospechosos, 2) Tecnicas MITRE ATT&CK probables con su ID, 3) Indicadores de compromiso (IPs, rutas, comandos), 4) Regla Sigma propuesta para detectarlo, 5) Acciones de contencion y hardening.
```

### Desofuscación estática de scripts
```text
/file .\muestras\script.ps1 Realiza analisis estatico de este script sin asumir ejecucion. Explica capa por capa la ofuscacion, traduce el comportamiento real a pseudocodigo claro, lista IoCs y genera una regla YARA enfocada en su comportamiento.
```

### Auditoría defensiva de código fuente
```text
/file .\app\login.py Audita este codigo buscando vulnerabilidades OWASP Top 10. Para cada hallazgo indica: linea exacta, causa raiz, impacto, escenario de prueba defensivo en laboratorio local y codigo corregido.
```

---

## 5. Modelo Alineado Recomendado por Tipo de Laboratorio

| Tipo de Laboratorio | Modelo Estándar Alineado Recomendado | Entorno |
| --- | --- | --- |
| Triage de logs cortos y reglas Sigma/YARA básicas | `qwen2.5-coder:7b` o `llama3.1:8b` (4 bits) | **Colab T4 (16 GB)** o **Ollama local Windows** |
| Desofuscación compleja, auditoría de múltiples archivos o logs extensos | `qwen2.5-coder:14b` o modelos alineados de **14B – 32B** (4 bits) | **Colab L4 (24 GB) / A100 (40 GB)** o **Servidor GPU dedicado** |
