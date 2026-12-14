# 02 — Cumplimiento de Términos de Servicio de Google Colab y Política de Sesiones

[Volver al Índice General](../00-indice-general.md) | [Anterior: Matriz de GPUs](01-matriz-gpus-vram-disco-y-unidades.md)

---

## 1. Por Qué Este Repositorio No Usa Túneles en Google Colab

El FAQ oficial y los Términos de Servicio de Google Colab establecen que los entornos gestionados de Colab están diseñados exclusivamente para **cómputo interactivo dentro de notebooks**, y prohíben expresamente actividades como:

- *"File hosting, media serving, or other web service offerings not related to interactive compute with Colab."*
- *"Connecting to remote proxies."*
- Técnicas automatizadas para evadir límites de inactividad o controles anti-abuso.

> [!CAUTION]
> **Política obligatoria del repositorio (protección de tu cuenta de Google):**
> Aunque cuentes con unidades de pago (Colab Pro / Pay-As-You-Go), ejecutar herramientas de túnel inverso (`cloudflared`, `ngrok`, `localtunnel`) o exponer servidores API desde Colab puede activar los filtros automáticos anti-abuso de Google y provocar cortes de sesión, restricción de GPUs o suspensión del servicio. Por esta razón, **este repositorio prohíbe completamente el uso de túneles o proxies externos dentro de Google Colab**.

---

## 2. Cómo Usar Google Colab de Forma 100% Segura y Conforme a ToS

El notebook [colab/01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb) opera bajo el uso oficial previsto por Google:

| Práctica | Estado en este Repositorio | Motivo |
| --- | --- | --- |
| Ejecutar Ollama en `127.0.0.1:11434` consumido desde Python / `ipywidgets` en el mismo notebook | **Permitido y recomendado** | Cómputo interactivo 100% dentro de Colab, sin puertos ni servicios externos. |
| Subir logs o scripts anonimizados con `google.colab.files.upload()` | **Permitido** | Mecanismo nativo de Colab; además el notebook elimina el archivo temporal tras analizarlo. |
| Abrir túneles `cloudflared`, `ngrok` o `localtunnel` desde Colab | **Prohibido** | Riesgo directo frente a las restricciones de proxies remotos y servidores web en Colab. |
| Scripts *keep-alive* / autoclic para evitar timeout por inactividad | **Prohibido** | Infringe los ToS de Colab y desperdicia unidades de cómputo. |
| Escaneos activos (`nmap`, `masscan`, `sqlmap`, fuzzers) o ejecución de malware en Colab | **Prohibido** | Infringe las políticas de abuso de red de Google Cloud/Colab; todo laboratorio activo va en VMs locales aisladas. |

---

## 3. Política Natural de Sesiones en Colab

- Una sesión interactiva se desconecta tras periodos de inactividad prolongada (~90 minutos) o al alcanzar el límite máximo de sesión (12 a 24 horas según plan).
- Todo archivo almacenado en `/content` o `/tmp` se destruye al finalizar la sesión.
- **Buena práctica al finalizar:**
  1. Si editaste el notebook y vas a guardarlo o subirlo a Git, ejecuta siempre `Editar > Borrar todas las salidas`.
  2. Ejecuta `Entorno de ejecución > Desconectar y eliminar entorno de ejecución` para detener el consumo de unidades.

---

## 4. Alternativas Seguras si Necesitas una API `/v1` Accesible desde Windows

Si deseas conectar `scripts/chat_defensivo.ps1`, extensiones de editor (Cline, Continue, Roo Code) u Open WebUI mediante HTTP/HTTPS sin poner en riesgo tu cuenta de Google:

1. **Ollama Local en Windows (100% privado y gratuito):**
   - Instala Ollama en tu PC (`http://127.0.0.1:11434`). Los scripts PowerShell del repositorio apuntan a esta dirección por defecto.
2. **Proveedores GPU Dedicados para APIs (pago por uso explícito):**
   - Plataformas como **RunPod**, **Modal**, **Vast.ai** o máquinas virtuales GPU propias (por ejemplo **Google Cloud Compute Engine / Vertex AI**) permiten contractualmente exponer endpoints HTTPS autenticados con `Bearer Token` sin infringir términos de servicio.
   - En ese escenario, utiliza `scripts/chat_defensivo.ps1 -BaseUrl 'https://<tu-endpoint>'` definiendo `$env:LLM_API_TOKEN`.
   - Consulta la guía detallada de arquitectura segura, hardening y control de costos en [03 — Servidor GPU Dedicado y Hardening](03-servidor-gpu-dedicado-y-hardening.md).
