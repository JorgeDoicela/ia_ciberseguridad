# Laboratorio de Modelos LLM para Ciberseguridad Defensiva

Entorno reproducible de estudio y análisis defensivo con modelos de lenguaje *open-weight* (vía **Ollama** y API compatible con OpenAI `/v1`), estructurado en dos modalidades independientes que respetan estrictamente los Términos de Servicio de cada plataforma:

1. **Modalidad A — Google Colab Interactivo (Sin Túneles):** Notebook interactivo ([colab/01_asistente_defensivo_colab.ipynb](colab/01_asistente_defensivo_colab.ipynb)) que ejecuta Ollama estrictamente en loopback (`127.0.0.1:11434`) dentro de la sesión de Colab con interfaz `ipywidgets` y carga local de archivos desde el navegador, **sin túneles externos (`cloudflared`, `ngrok`), sin proxies remotos y sin puertos expuestos**.
2. **Modalidad B — Clientes PowerShell Locales en Windows:** Scripts sin dependencias ([scripts/test_llm_api.ps1](scripts/test_llm_api.ps1) y [scripts/chat_defensivo.ps1](scripts/chat_defensivo.ps1)) configurados por defecto contra **Ollama local en Windows (`http://127.0.0.1:11434`)** o contra un **servidor GPU dedicado** contratado explícitamente para APIs sobre HTTPS (por ejemplo RunPod, Modal, Vast.ai o infraestructura propia).

---

## Aviso de Uso Ético, Educativo y Cumplimiento de Términos de Servicio

> [!IMPORTANT]
> **Propósito estrictamente ético y defensivo:** Todos los notebooks, scripts, configuraciones y documentos de este repositorio tienen fines **exclusivamente educativos, académicos y de ciberseguridad defensiva** (análisis estático de código, revisión de logs, reglas Sigma/YARA, mapeo defensivo MITRE ATT&CK y remediación OWASP).

- **Prohibición de uso malicioso:** Queda terminantemente prohibido emplear este proyecto para accesos no autorizados, explotación de sistemas de terceros, creación o distribución de malware, campañas de phishing, ataques DoS/DDoS o eliminación de salvaguardas de modelos de IA.
- **Reglas operativas obligatorias para prácticas Blue Team:**
  1. **Aislamiento total en laboratorios:** Ejecuta pruebas de telemetría o simulaciones controladas únicamente en máquinas virtuales propias en red *Host-Only* o *Internal Network* (con *snapshots* limpios), nunca contra equipos, redes o dominios de terceros sin autorización escrita.
  2. **Cero datos confidenciales en la nube o en Git:** No subas a Colab ni al repositorio logs reales de trabajo, datos personales (PII), contraseñas ni claves privadas; usa siempre muestras de laboratorio o texto estrictamente anonimizado.
  3. **Higiene en Colab:** Borra siempre las salidas (`Editar > Borrar todas las salidas`) antes de guardar o subir un notebook y desconecta el entorno de ejecución al terminar.
- **Cumplimiento estricto con Google Colab:** Este repositorio **prohíbe explícitamente** abrir túneles externos (`cloudflared`, `ngrok`, `localtunnel`), levantar proxies remotos, usar scripts *keep-alive* o ejecutar escáneres de red dentro de Google Colab, protegiendo tu cuenta frente a restricciones de los Términos de Servicio.
- **Políticas completas:** Consulta [SECURITY.md](SECURITY.md), el [Marco Ético y Uso Responsable](docs/06-etica-seguridad-y-cumplimiento/01-marco-etico-y-uso-responsable.md), las reglas permanentes del repositorio en [.agents/AGENTS.md](.agents/AGENTS.md) y la skill local [.agents/skills/ciberseguridad-etica/SKILL.md](.agents/skills/ciberseguridad-etica/SKILL.md).

---

## Requisitos Previos y Compatibilidad de Entorno

- **Modalidad A (Google Colab Interactivo):** Cuenta de Google Colab con acceso a GPU (NVIDIA T4 16 GB, L4 24 GB o A100 40/80 GB). No requiere cuenta de Cloudflare ni túneles.
- **Modalidad B (Windows Local o Servidor GPU Dedicado):**
  - Windows con PowerShell 5.1 o PowerShell 7+ (`pwsh`), sin dependencias adicionales para los scripts `.ps1`.
  - **Ollama instalado localmente en Windows** (`http://127.0.0.1:11434`), o bien un endpoint HTTPS en un servidor GPU dedicado autorizado.
- **Opcional (integración Python):** Python >= 3.10 y paquete `openai`.

---

## Inicio Rápido (Quickstart en 3 Pasos)

### Opción A — Usar GPUs de Google Colab de Forma 100% Interactiva (Sin Riesgo de ToS)

1. Sube [colab/01_asistente_defensivo_colab.ipynb](colab/01_asistente_defensivo_colab.ipynb) a Google Colab y selecciona `Entorno de ejecución > Cambiar tipo de entorno de ejecución > GPU T4` (o L4/A100).
2. Ejecuta las **Celdas 1 a 6** en orden (descarga `qwen2.5-coder:7b` y levanta Ollama únicamente en `127.0.0.1:11434`).
3. Interactúa directamente en la interfaz `ipywidgets` de la Celda 6 (chat defensivo, plantillas Sigma/YARA/OWASP y botón para subir logs/código sin salir de Colab).

### Opción B — Usar Scripts PowerShell contra Ollama Local en Windows

1. Instala Ollama en Windows y descarga un modelo alineado:
   ```powershell
   ollama pull qwen2.5-coder:7b
   ```
2. Valida la conectividad local (`http://127.0.0.1:11434` por defecto):
   ```powershell
   .\scripts\test_llm_api.ps1 -Model 'qwen2.5-coder:7b'
   ```
3. Inicia el chat defensivo interactivo en consola:
   ```powershell
   .\scripts\chat_defensivo.ps1 -Model 'qwen2.5-coder:7b'
   ```

> [!NOTE]
> Si conectas los scripts a un **servidor GPU dedicado remoto** (RunPod, Modal, Vast.ai o servidor propio), define `$env:LLM_API_TOKEN` en tu sesión y pasa `-BaseUrl 'https://tu-endpoint-dedicado'` (se exige `https://` obligatorio).

---

## Comandos Principales y Ciclo de Vida

| Acción | Comando / Procedimiento |
| --- | --- |
| Validar Ollama local en Windows (`/v1/models` + `/v1/chat/completions`) | `.\scripts\test_llm_api.ps1 -Model 'qwen2.5-coder:7b'` |
| Iniciar chat defensivo local con soporte de archivos (`/file`) | `.\scripts\chat_defensivo.ps1 -Model 'qwen2.5-coder:7b'` |
| Conectar chat a un servidor GPU dedicado sobre HTTPS | `$env:LLM_API_TOKEN='<TOKEN>'; .\scripts\chat_defensivo.ps1 -BaseUrl 'https://<HOST>' -Model '<MODELO>'` |
| Ejecutar asistente interactivo con GPU en Google Colab (sin túneles) | Subir y ejecutar [colab/01_asistente_defensivo_colab.ipynb](colab/01_asistente_defensivo_colab.ipynb) |
| Limpiar salidas antes de guardar un notebook | En Colab: `Editar > Borrar todas las salidas` |
| Detener consumo de unidades en Colab al terminar | En Colab: `Entorno de ejecución > Desconectar y eliminar entorno de ejecución` |

---

## Estructura Macro del Repositorio

```text
ia_ciberseguridad/
├── README.md                                      # Guía rápida operativa y aviso ético (este archivo)
├── LICENSE                                        # Licencia GNU AGPLv3 (copyleft fuerte con cláusula de red)
├── SECURITY.md                                    # Política de seguridad, uso permitido y reporte responsable
├── .gitignore                                     # Exclusión de secretos, claves, logs, capturas y pesos
├── .agents/                                       # Personalizaciones versionadas para agentes de IA
│   ├── AGENTS.md                                  # Regla permanente de ciberseguridad ética para agentes de IA
│   └── skills/
│       └── ciberseguridad-etica/
│           └── SKILL.md                           # Skill operativa de ciberseguridad ética y auditoría
├── colab/                                         # Notebooks interactivos conformes a ToS de Google Colab
│   └── 01_asistente_defensivo_colab.ipynb         # Ollama loopback (127.0.0.1) + ipywidgets (cero túneles)
├── scripts/                                       # Clientes locales en PowerShell (sin dependencias)
│   ├── test_llm_api.ps1                           # Smoke test para Ollama local o servidor GPU dedicado HTTPS
│   └── chat_defensivo.ps1                         # Chat defensivo con /file protegido, /models, /model, /clear
└── docs/                                          # Documentación técnica modular Docs-as-Code
    ├── 00-indice-general.md                       # Catálogo maestro de documentación
    ├── 01-arquitectura/                           # Topología, modalidades de ejecución, ADRs y seguridad de red
    ├── 02-entorno-colab-y-hardware/               # Matriz de GPUs/VRAM y cumplimiento estricto de ToS de Colab
    ├── 03-notebooks-y-laboratorios/               # Especificación celda por celda del asistente en Colab
    ├── 04-clientes-locales-e-integraciones/       # Referencia PowerShell e integración OpenAI/editores
    ├── 05-bitacora-y-continuacion/                # Estado del proyecto, guía paso a paso y plan Blue Team
    └── 06-etica-seguridad-y-cumplimiento/         # Marco ético, cumplimiento ToS y auditoría del repositorio
```

---

## Documentación Técnica Completa (Docs-as-Code)

Consulta el catálogo maestro en **[Documentación Técnica Completa](docs/00-indice-general.md)**:

- **Arquitectura y Red:** [Visión General](docs/01-arquitectura/01-vision-general-y-fronteras.md) y [Modos de Ejecución y Seguridad de Red](docs/01-arquitectura/02-modos-de-ejecucion-y-seguridad-de-red.md).
- **Hardware y Cumplimiento Colab:** [Matriz de GPUs, VRAM y Disco](docs/02-entorno-colab-y-hardware/01-matriz-gpus-vram-disco-y-unidades.md), [Cumplimiento de ToS de Colab y Sesiones](docs/02-entorno-colab-y-hardware/02-cumplimiento-tos-colab-y-sesiones.md) y [Servidor GPU Dedicado y Hardening](docs/02-entorno-colab-y-hardware/03-servidor-gpu-dedicado-y-hardening.md).
- **Notebooks:** [Asistente Defensivo en Colab](docs/03-notebooks-y-laboratorios/01-asistente-defensivo-colab.md).
- **Clientes e Integraciones:** [Referencia Scripts PowerShell](docs/04-clientes-locales-e-integraciones/01-referencia-scripts-powershell.md) e [Integración OpenAI / Editores](docs/04-clientes-locales-e-integraciones/02-integracion-clientes-openai.md).
- **Bitácora y Plan de Estudio:** [Estado Actual](docs/05-bitacora-y-continuacion/01-estado-actual-y-hallazgos-validados.md), [Guía de Continuación](docs/05-bitacora-y-continuacion/02-guia-de-continuacion-paso-a-paso.md) y [Plan de Laboratorios Defensivos con IA](docs/05-bitacora-y-continuacion/03-plan-laboratorios-defensa-con-ia.md).
- **Ética, Seguridad y Cumplimiento:** [Marco Ético y Uso Responsable](docs/06-etica-seguridad-y-cumplimiento/01-marco-etico-y-uso-responsable.md) y [Auditoría de Seguridad del Repositorio](docs/06-etica-seguridad-y-cumplimiento/02-auditoria-seguridad-repositorio.md).

---

## Seguridad de Secretos, Licencia y Responsabilidad

- Nunca almacenes tokens (`LLM_API_TOKEN`), claves privadas ni archivos `.env` en código o archivos versionados; utilízalos únicamente mediante variables de sesión temporales (`$env:LLM_API_TOKEN`) o gestores de secretos.
- Borra siempre todas las salidas de los notebooks (`Editar > Borrar todas las salidas`) antes de guardar o hacer commit en Git.
- **Licencia ([GNU AGPLv3](LICENSE)):** Este proyecto se distribuye bajo la **GNU Affero General Public License v3.0**. Cualquier persona u organización que modifique y redistribuya este software —o que lo modifique y lo ejecute como servicio accesible a través de una red— está obligada a publicar el código fuente completo de sus modificaciones bajo la misma licencia `AGPL-3.0`, conservando los avisos de autoría y descargo de garantías (*AS IS*, sin responsabilidad para el autor).
- **Política ética del proyecto:** Este repositorio existe exclusivamente para fines educativos y de ciberseguridad defensiva; revisa [SECURITY.md](SECURITY.md) y [.agents/AGENTS.md](.agents/AGENTS.md).
