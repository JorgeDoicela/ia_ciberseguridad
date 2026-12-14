# Política de Seguridad, Cumplimiento y Uso Ético

Este repositorio (`ia_ciberseguridad`) tiene una finalidad **exclusivamente educativa, académica y de ciberseguridad defensiva (Blue Team)**.

---

## 1. Alcance y Uso Permitido

Todo el código, notebook, scripts y documentación contenidos en este proyecto están diseñados únicamente para:

- Uso interactivo de modelos de lenguaje *open-weight* alineados dentro de Google Colab (sin túneles externos ni proxies) para análisis defensivo (revisión de código, triaje de logs, reglas Sigma/YARA y mitigación de vulnerabilidades).
- Consumo de Ollama local en Windows (`http://127.0.0.1:11434`) o de servidores GPU dedicados contratados explícitamente para APIs sobre HTTPS.
- Prácticas de laboratorio Blue Team ejecutadas exclusivamente sobre máquinas virtuales propias en red aislada (*Host-Only* / *Internal Network*) o sobre entornos con autorización escrita verificable.

## 2. Usos Estrictamente Prohibidos

Queda terminantemente prohibido emplear o introducir en este repositorio cualquiera de los siguientes elementos:

- Acceso no autorizado, escaneo intrusivo, explotación de vulnerabilidades o pruebas sobre sistemas, redes o cuentas de terceros sin autorización escrita explícita.
- Desarrollo, adaptación, ofuscación, distribución o ejecución de malware, ransomware, troyanos, *backdoors*, herramientas de robo de credenciales o campañas de phishing e ingeniería social.
- Ataques de denegación de servicio (DoS/DDoS) o interferencia con la disponibilidad de servicios.
- Notebooks, scripts o procedimientos orientados a eliminar o debilitar salvaguardas de seguridad de modelos de IA (*abliteration* / *uncensoring*).
- Apertura de túneles externos o proxies remotos dentro de Google Colab (`cloudflared`, `ngrok`, `localtunnel`, servidores web externos) o scripts *keep-alive* artificiales contrarios al FAQ y Términos de Servicio de Google Colab.

## 3. Controles de Seguridad Implementados en el Repositorio

| Componente | Control Implementado |
| --- | --- |
| Notebook interactivo (`colab/01_asistente_defensivo_colab.ipynb`) | Ollama vinculado únicamente a `127.0.0.1:11434` sin puertos expuestos ni túneles externos; bloqueo por defecto de archivos sensibles (OWASP LLM06), límite de 512 KB y borrado automático de archivos temporales tras analizarlos; `SYSTEM_PROMPT` estrictamente defensivo. |
| Scripts PowerShell (`scripts/test_llm_api.ps1` y `scripts/chat_defensivo.ps1`) | Predeterminados a `http://127.0.0.1:11434` (local); exigencia obligatoria de `https://` y autenticación Bearer (`$env:LLM_API_TOKEN` o entrada oculta `-AsSecureString`) para cualquier host remoto; rechazo activo de dominios de túneles efímeros (`trycloudflare.com`, `ngrok`, `loca.lt`); bloqueo de archivos sensibles y límite de tamaño en `/file`; codificación UTF-8 explícita. |
| Higiene de Git (`.gitignore` y notebooks) | Exclusión de secretos (`.env*`, claves privadas, `id_rsa*`, `.kdbx`, `credentials.*`, `secrets.*`), logs, capturas de red, muestras `.eml` y pesos locales; obligación de mantener todas las celdas `.ipynb` con `outputs: []` y `execution_count: null` antes de hacer commit. |
| Gobernanza de Agentes (`.agents/rules/AGENTS.md` y `.agents/skills/ciberseguridad-etica/`) | Regla permanente ampliada (mapa de archivos, avisos éticos obligatorios y checklist pre-entrega) y skill operativa que bloquean contenido malicioso, túneles en Colab y técnicas de eliminación de salvaguardas. |

## 4. Reglas Operativas Blue Team e Higiene de Credenciales

1. **Aislamiento total en laboratorios:** Ejecuta pruebas de telemetría o simulaciones (por ejemplo Atomic Red Team) únicamente en tus propias máquinas virtuales en red *Host-Only* o *Internal Network*, nunca contra equipos, redes o dominios de terceros sin autorización escrita.
2. **Cero datos confidenciales en la nube o en Git:** Nunca versiones tokens (`LLM_API_TOKEN`), archivos `.env`, claves privadas, logs reales de trabajo ni datos personales reales (PII); utiliza siempre muestras de laboratorio o texto estrictamente anonimizado.
3. **Higiene obligatoria en Colab:** Antes de guardar o hacer commit de cualquier notebook `.ipynb`, ejecuta `Editar > Borrar todas las salidas` y desconecta el entorno al finalizar la sesión.

## 5. Reporte Responsable de Vulnerabilidades

Si detectas una vulnerabilidad de seguridad, un error de configuración riesgoso o un posible problema ético o de exposición de datos en este repositorio:

1. **No publiques** exploits funcionales, credenciales expuestas ni detalles que faciliten el abuso en issues públicos.
2. Utiliza la función **Private Vulnerability Reporting** (Security Advisories) de GitHub si está habilitada en el repositorio, o contacta al mantenedor describiendo el hallazgo de forma técnica y responsable para coordinar su corrección.
3. Incluye: archivo afectado, descripción técnica del riesgo, impacto esperado y propuesta de mitigación.

## 6. Licencia y Descargo de Responsabilidad Legal

Este repositorio se distribuye bajo la licencia **[GNU Affero General Public License v3.0 (AGPL-3.0)](LICENSE)**, que obliga a publicar el código fuente completo de cualquier trabajo derivado tanto en redistribución como cuando se opera una versión modificada a través de una red, e incluye exención expresa de garantías y limitación de responsabilidad (Secciones 15 y 16).

El software, el notebook y la documentación se proporcionan con fines estrictamente formativos y de investigación defensiva, "tal cual" (*as is*), sin garantías de ningún tipo. Cada usuario es el único responsable de cumplir con la legislación aplicable en su jurisdicción y con los Términos de Servicio de los proveedores que utilice. El autor no asume responsabilidad alguna por el uso indebido, ilícito o no autorizado de los contenidos de este repositorio.

Para consultar el marco completo, revisa [docs/06-etica-seguridad-y-cumplimiento/01-marco-etico-y-uso-responsable.md](docs/06-etica-seguridad-y-cumplimiento/01-marco-etico-y-uso-responsable.md).
