# 01 — Visión General y Fronteras de Arquitectura

[Volver al Índice General](../00-indice-general.md)

---

## 1. Propósito del Sistema

El proyecto establece un entorno reproducible y estrictamente defensivo para utilizar modelos de lenguaje de pesos abiertos (*open-weight*) alineados en tareas de análisis de código, triaje de logs, reglas Sigma/YARA y aprendizaje Blue Team, separando de forma estricta dos modalidades de ejecución para garantizar **cero riesgo de incumplimiento de Términos de Servicio en Google Colab**:

1. **Modalidad A — Google Colab Interactivo (Sin Túneles):** Aprovecha las GPUs de Google Colab (NVIDIA T4, L4, A100) ejecutando Ollama exclusivamente en loopback (`127.0.0.1:11434`) y consumiéndolo desde Python e `ipywidgets` dentro del propio navegador de Colab. No abre túneles externos ni proxies remotos.
2. **Modalidad B — Clientes PowerShell / OpenAI en Windows:** Permite trabajar desde la terminal o editor local de Windows contra **Ollama instalado localmente (`http://127.0.0.1:11434`)** o contra un **servidor GPU dedicado** contratado explícitamente para alojar APIs sobre HTTPS (RunPod, Modal, Vast.ai o infraestructura propia).

---

## 2. Topología de Ambas Modalidades

```mermaid
flowchart LR
    subgraph MODA["Modalidad A: Google Colab Interactivo (Cero Tuneles)"]
        UI["Notebook Colab + ipywidgets\n(Navegador autenticado en Google)"]
        PY["Cliente Python OpenAI SDK\n+ Filtro OWASP LLM06"]
        OLC["Ollama Server (127.0.0.1:11434)\nSolo Loopback Interno"]
        UI --> PY
        PY -- "HTTP Loopback Interno" --> OLC
    end

    subgraph MODB["Modalidad B: Equipo Local (Windows) + Laboratorios Aislados"]
        PS["scripts/test_llm_api.ps1\nscripts/chat_defensivo.ps1"]
        EXT["Editores / Python SDK / Open WebUI"]
        OLL["Ollama Local Windows\n(http://127.0.0.1:11434)"]
        LAB["VMs Aisladas (Host-Only / Internal)\nLogs en texto plano sin PII"]
        LAB -. "Exportacion texto plano" .-> PS
        PS -- "HTTP Loopback" --> OLL
        EXT -- "HTTP Loopback" --> OLL
    end

    subgraph DED["Opcional: Servidor GPU Dedicado para API"]
        API["Endpoint Dedicado HTTPS (/v1)\n(RunPod / Modal / Vast.ai / Propio)"]
    end

    PS -. "HTTPS + Bearer Token ($env:LLM_API_TOKEN)" .-> API
    EXT -. "HTTPS + Bearer Token" .-> API
```

---

## 3. Fronteras de Seguridad y Responsabilidades

| Componente | Responsabilidad Permitida | Responsabilidad Prohibida |
| --- | --- | --- |
| **Google Colab (`01_asistente_defensivo_colab.ipynb`)** | Inferencia interactiva local (`127.0.0.1:11434`) de modelos estándar alineados para análisis defensivo (código, logs anonimizados, Sigma/YARA) con carga interactiva y limpieza inmediata de archivos temporales. | Abrir túneles externos (`cloudflared`, `ngrok`, `localtunnel`), exponer proxies/servidores web remotos, usar scripts *keep-alive*, ejecutar escaneos activos o malware, o deshabilitar salvaguardas de modelos. |
| **Clientes PowerShell (`scripts/*.ps1`)** | Consultar Ollama local (`http://127.0.0.1:11434`) o servidores GPU dedicados sobre `https://` con Bearer Token (`$env:LLM_API_TOKEN`), bloqueando envío de archivos sensibles (`.env`, `.pem`, `.key`) en `/file`. | Transmitir tokens por HTTP plano hacia hosts remotos, conectarse a túneles en Google Colab o adjuntar secretos/PII reales. |
| **Equipo Local (Windows) y VMs** | Alojar laboratorios Blue Team en máquinas virtuales estrictamente aisladas (*Host-Only* / *Internal Network*) con *snapshots* limpios y exportar únicamente texto plano anonimizado. | Almacenar secretos reales en Git o dirigir pruebas contra redes o sistemas de terceros sin autorización escrita. |

> [!IMPORTANT]
> Ningún componente de este repositorio abre túneles hacia ni desde Google Colab. Si necesitas una API `/v1` accesible desde tu consola o editor en Windows, utiliza **Ollama local** o un **proveedor GPU dedicado** cuyo contrato permita alojar endpoints HTTP/HTTPS.

---

## 4. Registro de Decisiones Arquitectónicas (ADR)

| ID | Decisión | Alternativa Descartada | Justificación Técnica y de Cumplimiento |
| --- | --- | --- | --- |
| **ADR-01** | Ejecutar Ollama en Google Colab únicamente en `127.0.0.1:11434` con interfaz `ipywidgets` interna (sin túneles). | Exponer Ollama desde Colab mediante `cloudflared` / `ngrok` y proxy externo. | El FAQ oficial de Google Colab prohíbe expresamente *"connecting to remote proxies"* y *"web service offerings not related to interactive compute"*. Eliminar todo túnel garantiza cumplimiento estricto de ToS y protege la cuenta de Google. |
| **ADR-02** | Reorientar `scripts/test_llm_api.ps1` y `scripts/chat_defensivo.ps1` hacia Ollama local (`127.0.0.1:11434`) por defecto y servidores GPU dedicados sobre HTTPS. | Scripts exclusivos para URLs temporales de Colab (`*.trycloudflare.com`). | Permite reutilizar la consola interactiva de Windows con cero riesgo de cuenta (100% local en PC o contra servidores dedicados autorizados por contrato). |
| **ADR-03** | Instalar `zstd` y `pciutils` vía `apt-get` y descargar/validar `/tmp/ollama_install.sh` antes de ejecutarlo en Colab. | Ejecutar `curl ... \| sh` sin `zstd`. | Las versiones recientes de Ollama empaquetan el binario en `.tar.zst` (no incluido en el contenedor base de Colab); descargar, verificar tamaño no vacío y eliminar el script temporal evita pipes ciegos a shell. |
| **ADR-04** | Utilizar sesiones interactivas bajo demanda y cierre explícito del entorno en Colab. | Scripts *keep-alive* artificiales o autoclic. | Los *keep-alive* violan los ToS de Google Colab (riesgo de suspensión) y consumen unidades de cómputo en vacío. |
| **ADR-05** | Retirar del repositorio cualquier notebook de eliminación de salvaguardas (*abliteration*) y usar exclusivamente modelos estándar alineados (`qwen2.5-coder:7b`, `llama3.1:8b`). | Mantener un notebook de ortogonalización de rechazos y modelos sin censura. | Los modelos estándar alineados cubren por completo el análisis de logs, auditoría defensiva y reglas Sigma/YARA sin introducir riesgos de doble uso (*dual-use*) ni alertas de contenido en Google Drive/Colab o GitHub. |
| **ADR-06** | Incorporar controles OWASP LLM06 directamente en los clientes (notebook y PowerShell): bloqueo de archivos sensibles, límite de 512 KB y limpieza de temporales en `/content`. | Lectura abierta de cualquier archivo sin filtro ni límite. | Reduce el riesgo de enviar accidentalmente archivos `.env`, claves privadas (`.pem`, `.key`, `id_rsa`) o archivos masivos a un entorno en la nube. |

---

## 5. Documentos Relacionados

- Siguiente: [02 — Modos de Ejecución y Seguridad de Red](02-modos-de-ejecucion-y-seguridad-de-red.md)
- Cumplimiento Colab: [02 — Cumplimiento de ToS de Colab y Sesiones](../02-entorno-colab-y-hardware/02-cumplimiento-tos-colab-y-sesiones.md)
- Gobernanza y ética: [01 — Marco Ético y Uso Responsable](../06-etica-seguridad-y-cumplimiento/01-marco-etico-y-uso-responsable.md)
