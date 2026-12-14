# 01 — Marco Ético, Legal y Uso Responsable

[Volver al Índice General](../00-indice-general.md) | [Política de Seguridad (Raíz)](../../SECURITY.md)

---

## 1. Declaración de Propósito Ético

Este repositorio ha sido creado con un propósito **exclusivamente educativo, académico y de ciberseguridad defensiva (Blue Team)**. Su finalidad es estudiar cómo utilizar modelos de lenguaje *open-weight* alineados para fortalecer la detección de amenazas, el análisis estático seguro, la auditoría defensiva de código y el endurecimiento de sistemas dentro de laboratorios estrictamente aislados y autorizados.

> [!IMPORTANT]
> **Compromiso de No Maleficencia y Cero Riesgo de Plataforma:** Ningún archivo, script, notebook o guía de este repositorio está diseñado para actividades ofensivas no autorizadas, creación de malware, debilitamiento de salvaguardas de modelos de IA ni evasión de políticas de servicio de Google Colab o terceros.

---

## 2. Matriz de Uso Permitido vs. Estrictamente Prohibido

| Categoría | Actividades Permitidas (Enfoque Ético y Defensivo) | Actividades Prohibidas (Malicioso o Incumplimiento de ToS) |
| --- | --- | --- |
| **Análisis de código y vulnerabilidades** | Auditoría de código propio o autorizado (OWASP Top 10 / OWASP LLM Top 10), análisis de causa raíz, propuestas de parches y pruebas defensivas. | Desarrollo de exploits funcionales contra objetivos reales, automatización de intrusiones o explotación sin permiso escrito. |
| **Detección y respuesta (Blue Team)** | Redacción de reglas Sigma, YARA, Wazuh, `auditd` y `osquery`; correlación de telemetría en VMs aisladas (*Host-Only* / *Internal Network*). | Creación de técnicas de evasión de AV/EDR, ocultamiento de persistencia maliciosa o deshabilitación de defensas en equipos ajenos. |
| **Análisis de artefactos y phishing** | Análisis estático no destructivo de muestras educativas y cabeceras `.eml` (SPF/DKIM/DMARC) para mejorar la detección SOC. | Generación de correos de phishing, pretextos de ingeniería social, *credential harvesting* o creación/ofuscación de malware. |
| **Modelos de IA (LLMs)** | Uso de modelos estándar alineados (`qwen2.5-coder:7b`, `llama3.1:8b`) para apoyo defensivo en Colab interactivo, Ollama local o GPU dedicada. | Notebooks o scripts para remover salvaguardas (*abliteration* / *uncensoring*), distribución de modelos sin filtros o generación de contenido dañino. |
| **Google Colab e infraestructura** | Ejecución interactiva en `127.0.0.1` dentro del propio notebook de Colab ([01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb)) y cierre manual al terminar. | Abrir túneles o proxies remotos en Colab (`cloudflared`, `ngrok`, `localtunnel`), usar scripts *keep-alive*, ejecutar escaneos activos (`nmap`, `sqlmap`) o ataques DoS/DDoS. |

---

## 3. Reglas Operativas Blue Team e Higiene de Datos (OWASP LLM06)

1. **Aislamiento total en laboratorios:** Toda prueba de telemetría o simulación controlada debe ejecutarse exclusivamente en máquinas virtuales propias en red *Host-Only* o *Internal Network* (sin carpetas compartidas ni portapapeles y con *snapshots* limpios), nunca contra equipos, redes o dominios de terceros sin autorización escrita.
2. **Cero datos confidenciales en la nube o en Git:** Nunca versiones tokens (`LLM_API_TOKEN`), archivos `.env`, claves privadas (`.pem`, `.key`, `.pfx`), capturas de tráfico, logs reales de trabajo ni datos personales (PII). Trabaja siempre con muestras de laboratorio o texto estrictamente anonimizado.
3. **Higiene obligatoria en Google Colab:** Ejecuta siempre `Editar > Borrar todas las salidas` antes de guardar o versionar un `.ipynb` y desconecta el entorno de ejecución al concluir cada sesión.

### Controles Técnicos Complementarios
- **Protección contra fugas al analizar archivos:** Tanto [scripts/chat_defensivo.ps1](../../scripts/chat_defensivo.ps1) como [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb) bloquean por defecto archivos sensibles (`.env`, `.pem`, `.key`, `id_rsa`, `secrets.*`, etc.), aplican un límite de 512 KB y (en Colab) eliminan el archivo temporal de `/content` al finalizar el análisis.
- **Manejo seguro del token local:** Para hosts remotos dedicados, definir `$env:LLM_API_TOKEN` o usar la entrada oculta `-AsSecureString` en lugar de escribir credenciales en la línea de comandos.

---

## 4. Cumplimiento Estricto de Términos de Servicio de Plataformas

| Plataforma | Regla de Cumplimiento Aplicable |
| --- | --- |
| **Google Colab** | Uso 100% interactivo dentro del notebook sin puertos externos. Prohibido usar `cloudflared`, `ngrok`, `localtunnel`, proxies remotos, scripts *keep-alive*, escaneos de red activos o ejecución de malware. Ver [02 — Cumplimiento de ToS de Colab y Sesiones](../02-entorno-colab-y-hardware/02-cumplimiento-tos-colab-y-sesiones.md). |
| **Proveedores GPU Dedicados (opcional)** | Si se requiere exponer una API `/v1` para clientes externos de Windows, utilizar proveedores cuyo contrato permita endpoints HTTP/HTTPS (RunPod, Modal, Vast.ai o servidor propio) siempre sobre `https://` y con autenticación Bearer. |
| **GitHub** | Mantener el repositorio libre de malware, exploits weaponizados, credenciales reales, material infractor y contenido contrario a las Políticas de Uso Aceptable de GitHub. |

---

## 5. Gobernanza Permanente para Agentes de IA

Para garantizar que cualquier agente de IA que colabore en este proyecto mantenga de forma permanente el enfoque ético y rechace cualquier contenido malicioso o contrario a los ToS de Google Colab, el repositorio incorpora dos mecanismos nativos versionados:

1. **Regla permanente del repositorio:** [.agents/rules/AGENTS.md](../../.agents/rules/AGENTS.md) — directriz obligatoria siempre activa que prohíbe contenido malicioso, túneles en Colab y eliminación de salvaguardas.
2. **Skill especializada de ciberseguridad ética:** [.agents/skills/ciberseguridad-etica/SKILL.md](../../.agents/skills/ciberseguridad-etica/SKILL.md) — protocolo operativo paso a paso para clasificar solicitudes, redirigir hacia defensa y auditar el repositorio antes de cada commit.

---

## 6. Licenciamiento del Repositorio (GNU AGPLv3)

El proyecto adopta la licencia **[GNU Affero General Public License v3.0 (AGPL-3.0)](../../LICENSE)** con dos objetivos complementarios:

1. **Transparencia obligatoria (Copyleft fuerte con cláusula de red):** Quien redistribuya versiones modificadas o ejecute una versión modificada como servicio en red está obligado a poner a disposición el código fuente completo bajo la misma licencia `AGPL-3.0`.
2. **Protección legal del autor:** Incorpora de forma formal la exención de garantías y limitación de responsabilidad (Secciones 15 y 16).

De conformidad con la Sección 7 de `AGPL-3.0`, las directrices éticas y de ciberseguridad defensiva de este documento, [SECURITY.md](../../SECURITY.md) y [.agents/rules/AGENTS.md](../../.agents/rules/AGENTS.md) rigen la gobernanza y contribuciones del proyecto sin alterar ni contradecir el texto legal oficial de la licencia.

---

## 7. Documentos Relacionados

- Siguiente: [02 — Auditoría de Seguridad y Cumplimiento del Repositorio](02-auditoria-seguridad-repositorio.md)
- Licencia oficial: [LICENSE (GNU AGPLv3)](../../LICENSE)
- Política raíz: [SECURITY.md](../../SECURITY.md)
- Cumplimiento Colab: [02 — Cumplimiento de ToS de Colab y Sesiones](../02-entorno-colab-y-hardware/02-cumplimiento-tos-colab-y-sesiones.md)
