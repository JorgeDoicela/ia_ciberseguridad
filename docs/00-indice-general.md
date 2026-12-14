# Índice General de Documentación Técnica

Catálogo maestro de la documentación técnica del proyecto **Laboratorio de Modelos LLM para Ciberseguridad Defensiva**. Todos los documentos siguen la convención Docs-as-Code con taxonomía jerárquica numérica y enlaces relativos portables.

[Volver al README principal](../README.md) | [Política de Seguridad](../SECURITY.md) | [Reglas Éticas del Repositorio](../.agents/AGENTS.md)

> [!IMPORTANT]
> Toda la documentación, código y laboratorios de este repositorio tienen fines estrictamente educativos, defensivos y conformes a los Términos de Servicio de Google Colab y demás plataformas. Consulta el [Marco Ético y Uso Responsable](06-etica-seguridad-y-cumplimiento/01-marco-etico-y-uso-responsable.md) antes de ejecutar cualquier ejercicio.

---

## Mapa de Módulos

### 01 — Arquitectura y Seguridad de Red
| Documento | Contenido |
| --- | --- |
| [01-vision-general-y-fronteras.md](01-arquitectura/01-vision-general-y-fronteras.md) | Topología de las dos modalidades (Google Colab interactivo sin túneles y clientes locales/dedicados en Windows), fronteras de seguridad y ADRs. |
| [02-modos-de-ejecucion-y-seguridad-de-red.md](01-arquitectura/02-modos-de-ejecucion-y-seguridad-de-red.md) | Flujo de red en cada modalidad, contrato HTTP `/v1`, validación HTTPS y controles contra fuga de secretos (OWASP LLM06). |

### 02 — Entorno Google Colab, Hardware y Cumplimiento de ToS
| Documento | Contenido |
| --- | --- |
| [01-matriz-gpus-vram-disco-y-unidades.md](02-entorno-colab-y-hardware/01-matriz-gpus-vram-disco-y-unidades.md) | Matriz de capacidades por GPU (T4, L4, A100 40/80 GB) para inferencia defensiva, reglas de VRAM, disco efímero y optimización de unidades. |
| [02-cumplimiento-tos-colab-y-sesiones.md](02-entorno-colab-y-hardware/02-cumplimiento-tos-colab-y-sesiones.md) | Política oficial de sesiones de Google Colab, prohibición de túneles/proxies remotos (`cloudflared`, `ngrok`) y alternativas seguras para APIs. |
| [03-servidor-gpu-dedicado-y-hardening.md](02-entorno-colab-y-hardware/03-servidor-gpu-dedicado-y-hardening.md) | Guía opcional de escalado a servidores GPU dedicados bajo demanda (RunPod, Modal, Vast.ai, VM cloud), arquitectura segura, checklist de hardening y control de costos. |

### 03 — Notebooks y Laboratorios en Colab
| Documento | Contenido |
| --- | --- |
| [01-asistente-defensivo-colab.md](03-notebooks-y-laboratorios/01-asistente-defensivo-colab.md) | Especificación celda por celda de `01_asistente_defensivo_colab.ipynb`, uso de `ipywidgets`, carga protegida de archivos y resolución de fallos. |

### 04 — Clientes Locales e Integraciones (Windows)
| Documento | Contenido |
| --- | --- |
| [01-referencia-scripts-powershell.md](04-clientes-locales-e-integraciones/01-referencia-scripts-powershell.md) | Referencia completa de parámetros, controles de seguridad y comandos de `test_llm_api.ps1` y `chat_defensivo.ps1`. |
| [02-integracion-clientes-openai.md](04-clientes-locales-e-integraciones/02-integracion-clientes-openai.md) | Configuración para Python SDK (`openai`), extensiones de editor (Cline, Continue, Roo Code) e interfaces locales contra Ollama local o servidores GPU dedicados. |

### 05 — Bitácora Técnica y Plan de Estudio
| Documento | Contenido |
| --- | --- |
| [01-estado-actual-y-hallazgos-validados.md](05-bitacora-y-continuacion/01-estado-actual-y-hallazgos-validados.md) | Estado verificado del repositorio, migración arquitectónica a cero túneles en Colab, matriz de madurez y registro de incidentes resueltos. |
| [02-guia-de-continuacion-paso-a-paso.md](05-bitacora-y-continuacion/02-guia-de-continuacion-paso-a-paso.md) | Checklist ordenado para operar el asistente defensivo en Colab sin riesgo de ToS, configurar Ollama local en Windows y avanzar en laboratorios Blue Team. |
| [03-plan-laboratorios-defensa-con-ia.md](05-bitacora-y-continuacion/03-plan-laboratorios-defensa-con-ia.md) | Hoja de ruta de laboratorios Blue Team con VMs aisladas, Atomic Red Team, defensa contra ataques acelerados por IA y OWASP Top 10 for LLM. |

### 06 — Ética, Seguridad y Cumplimiento
| Documento | Contenido |
| --- | --- |
| [01-marco-etico-y-uso-responsable.md](06-etica-seguridad-y-cumplimiento/01-marco-etico-y-uso-responsable.md) | Declaración de propósito ético, matriz de uso permitido vs. prohibido, higiene de secretos y cumplimiento de Términos de Servicio. |
| [02-auditoria-seguridad-repositorio.md](06-etica-seguridad-y-cumplimiento/02-auditoria-seguridad-repositorio.md) | Registro de auditoría integral del repositorio, controles aplicados, eliminación de riesgos de cuenta Google y checklist pre-commit obligatorio. |

---

## Convenciones de Estado Utilizadas en la Documentación

- **Validado:** Componente verificado sintáctica y funcionalmente conforme a la arquitectura actual.
- **Implementado — pendiente de corrida en Colab:** Notebook reestructurado sin túneles y validado en JSON/nbformat 4.5, pendiente de ejecución interactiva en sesión nueva de Colab T4.
- **Hoja de ruta:** Capacidad o entorno opcional para fases posteriores; no aprovisionado automáticamente en el repositorio.
