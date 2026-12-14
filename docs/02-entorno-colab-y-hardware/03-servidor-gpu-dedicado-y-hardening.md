# 03 — Servidor GPU Dedicado bajo Demanda y Hardening para Blue Team

[Volver al Índice General](../00-indice-general.md) | [Anterior: Cumplimiento de ToS de Colab](02-cumplimiento-tos-colab-y-sesiones.md)

**Estado:** Guía de arquitectura y referencia (fase opcional de escalado; no aprovisiona infraestructura de pago automáticamente en este repositorio).

> [!IMPORTANT]
> **Marco ético y alcance obligatorio:** Esta guía tiene fines **exclusivamente educativos, académicos y de ciberseguridad defensiva (Blue Team)**. Todo servidor GPU contratado debe utilizarse únicamente para inferencia defensiva sobre código propio/autorizado o logs anonimizados de laboratorios aislados (*Host-Only* / *Internal Network*). Queda prohibido lanzar escaneos activos, tráfico ofensivo o almacenar credenciales reales y datos personales identificables (PII) en servidores externos (OWASP LLM06).

---

## 1. Cuándo Escalar de Google Colab a un Servidor GPU Dedicado

Google Colab interactivo ([01_asistente_defensivo_colab.ipynb](../../colab/01_asistente_defensivo_colab.ipynb)) y **Ollama local en Windows** cubren toda la etapa de aprendizaje inicial sin costo adicional. Contratar un servidor GPU bajo demanda por hora solo resulta conveniente cuando necesitas:

1. Exponer una **API `/v1` compatible con OpenAI** para conectarla desde tu equipo Windows ([scripts/chat_defensivo.ps1](../../scripts/chat_defensivo.ps1), Cline, Continue, Roo Code, Open WebUI o scripts propios de triaje SOC) sin infringir los Términos de Servicio de Google Colab.
2. Ejecutar modelos alineados de **14B a 70B** con ventanas de contexto extensas (32K–128K tokens) usando `Ollama` o `vLLM` sin límites de inactividad de notebook.
3. Practicar despliegue endurecido de infraestructura de IA privada (habilidad directa de **Blue Team / DevSecOps**).

### Comparativa Operativa

| Criterio | Google Colab Interactivo | Ollama Local (Windows) | Servidor GPU Dedicado por Hora |
| --- | --- | --- | --- |
| **Costo** | Incluido en tus unidades de Colab | \$0 (usa tu hardware) | Pago por hora de uso real (se apaga al terminar) |
| **Exponer API `/v1` hacia Windows** | **Prohibido** (política de Colab contra proxies/servicios web) | Sí, en `127.0.0.1:11434` (solo local) | **Permitido por contrato** (RunPod, Modal, Vast.ai, VM GCP/AWS) |
| **Modelos típicos** | 7B–14B en T4/L4 (interactivo) | Según RAM/VRAM de tu PC (1.5B–8B) | 14B–70B (`Ollama` o `vLLM` en L4, A10G, RTX 4090, A100) |
| **Privacidad de red** | Contenedor gestionado de Google | 100% local sin salida a internet | Controlada por ti (VPN privada o HTTPS + firewall) |
| **Cuándo elegirlo** | Estudio interactivo diario | Privacidad total y pruebas locales | Integración con clientes/editores Windows y flujos SOC automatizados |

---

## 2. Arquitectura Segura Recomendada (Dos Patrones)

Nunca expongas `ollama serve` (`0.0.0.0:11434`) ni `vllm serve` directamente a internet sin cifrado TLS ni autenticación. Selecciona uno de estos dos patrones endurecidos:

```mermaid
flowchart LR
    subgraph WIN["Equipo Local (Windows)"]
        PS["scripts/chat_defensivo.ps1\nscripts/test_llm_api.ps1"]
        ED["Editores / Python SDK / Open WebUI"]
    end

    subgraph P1["Patron 1 (Recomendado): Red Privada VPN"]
        TS["Tailscale / WireGuard\n(Cero puertos publicos HTTP)"]
        OL1["Ollama / vLLM\n(127.0.0.1 o interfaz VPN)"]
    end

    subgraph P2["Patron 2: Endpoint HTTPS Endurecido"]
        FW["Firewall Cloud\n(Solo TCP 443 desde tu IP)"]
        RP["Reverse Proxy TLS (Caddy / Nginx)\nValidacion Bearer + Allowlist /v1/* + Rate Limit"]
        OL2["Ollama / vLLM\n(Solo 127.0.0.1:11434 / 8000)"]
    end

    PS -- "HTTPS / Tunel cifrado privado" --> TS
    ED -- "Tunel cifrado privado" --> TS
    TS --> OL1

    PS -- "HTTPS + Authorization: Bearer ($env:LLM_API_TOKEN)" --> FW
    ED -- "HTTPS + Bearer Token" --> FW
    FW --> RP
    RP -- "HTTP Loopback" --> OL2
```

### Patrón 1 — Red Privada (Tailscale / WireGuard) [Más Seguro]
- No se abre ningún puerto HTTP/HTTPS hacia internet público.
- El servidor GPU y tu Windows se comunican mediante una red privada cifrada punto a punto (WireGuard / Tailscale) y las peticiones viajan sobre HTTPS interno (`tailscale serve` o TLS local) o directamente sobre la interfaz privada autenticada.
- Reduce drásticamente la superficie de exposición frente a escáneres automáticos de internet.

### Patrón 2 — Endpoint HTTPS con Reverse Proxy Endurecido
- El motor LLM (`ollama serve` o `vllm serve`) escucha **únicamente en `127.0.0.1`**.
- Un reverse proxy (`Caddy` o `Nginx`) gestiona el certificado TLS (HTTPS en TCP 443), exige cabecera `Authorization: Bearer <LLM_API_TOKEN>` robusta (mínimo 32 bytes aleatorios), aplica **lista blanca estricta de rutas** (`GET /v1/models`, `POST /v1/chat/completions`, `POST /v1/embeddings`) y bloquea rutas administrativas o mutantes (`/api/pull`, `/api/create`, `/api/delete`).
- El firewall del proveedor (Security Group / UFW) restringe el acceso TCP 443 únicamente a tu IP pública cuando sea posible y aplica *rate limiting*.

---

## 3. Checklist Obligatorio de Hardening del Servidor GPU

Antes de enviar cualquier consulta a un servidor GPU contratado, valida los siguientes controles:

| Control | Configuración Obligatoria | Riesgo Mitigado |
| --- | --- | --- |
| **Acceso SSH** | Autenticación únicamente por llave SSH (`PasswordAuthentication no`, `PermitRootLogin prohibit-password`) y puerto SSH restringido a tu IP. | Fuerza bruta y toma de control del servidor. |
| **Binding del motor LLM** | `OLLAMA_HOST=127.0.0.1:11434` o `vllm serve ... --host 127.0.0.1 --port 8000 --api-key "$LLM_API_TOKEN"`. | Exposición pública sin autenticación (abuso de GPU y fuga de historial). |
| **Transporte TLS** | Certificado HTTPS válido obligatorio en cualquier endpoint remoto. | Interceptación del token Bearer y de los logs analizados. |
| **Gestión de secretos** | Generar `LLM_API_TOKEN` con entropía criptográfica (`>= 32` bytes), rotarlo periódicamente y nunca guardarlo en Git ni en el historial CLI. | Compromiso de credenciales (OWASP LLM06). |
| **Firewall de mínimo privilegio** | Política por defecto `DENY` entrante; permitir únicamente los puertos estrictamente necesarios. | Escaneo y acceso lateral a servicios internos. |
| **Higiene de logs y disco** | No persistir prompts con información sensible en disco y destruir el volumen temporal al terminar la sesión si no se necesita caché. | Retención residual de datos en infraestructura de terceros. |

---

## 4. Conexión desde los Scripts del Repositorio (Windows)

Los clientes PowerShell ya incluidos en `scripts/` validan automáticamente `https://` obligatorio, rechazan dominios de túneles efímeros y leen el token desde variable de entorno:

```powershell
# 1. Definir token solo en la sesion actual de PowerShell (no queda en archivos)
$env:LLM_API_TOKEN = '<TU_TOKEN_DEDICADO>'

# 2. Verificar conectividad y latencia
.\scripts\test_llm_api.ps1 `
  -BaseUrl 'https://tu-endpoint-dedicado.ejemplo.com' `
  -Model 'qwen2.5-coder:14b'

# 3. Iniciar chat defensivo con soporte de /file protegido (OWASP LLM06)
.\scripts\chat_defensivo.ps1 `
  -BaseUrl 'https://tu-endpoint-dedicado.ejemplo.com' `
  -Model 'qwen2.5-coder:14b'
```

Para integrar el mismo endpoint con Python SDK, Cline, Continue, Roo Code u Open WebUI, consulta [02 — Integración con Clientes Compatibles con OpenAI](../04-clientes-locales-e-integraciones/02-integracion-clientes-openai.md).

---

## 5. Casos de Uso Blue Team Permitidos vs. Prohibidos

- **Permitido (Blue Team):**
  - Triaje de logs exportados y anonimizados de tus VMs locales aisladas (Sysmon, `auditd`, `osquery`, Nginx/Apache).
  - Generación y refinamiento de reglas **Sigma**, **YARA** y **Wazuh XML** con mapeo defensivo a MITRE ATT&CK.
  - Auditoría defensiva de código propio o autorizado orientada a remediación (OWASP Top 10 y OWASP Top 10 for LLM).
  - Construcción de un flujo **RAG defensivo** local/privado indexando documentación pública (MITRE ATT&CK, guías CIS, OWASP Cheat Sheets).
- **Prohibido:**
  - Usar el servidor GPU como pivote de red, lanzador de escaneos (`nmap`, `masscan`, `sqlmap`) o pruebas contra activos de terceros sin autorización escrita.
  - Subir logs productivos reales de empresas, credenciales o datos personales (PII) sin anonimización previa y autorización expresa.
  - Desplegar modelos sin salvaguardas o generar contenido malicioso.

---

## 6. Control de Costos y Ciclo de Vida Bajo Demanda

Para evitar cobros inesperados al usar servidores GPU contratados por hora:

1. **Encendido bajo demanda:** Enciende la instancia únicamente durante tu bloque de estudio y **detenla o destrúyela** al terminar (recuerda que en muchos proveedores detener una VM sigue cobrando el volumen de disco, mientras destruirla corta el cobro por completo).
2. **Límites y alertas de presupuesto:** Configura saldo prepago sin recarga automática o alertas de gasto desde el primer día.
3. **Automatización de apagado por inactividad:** Configura un temporizador de apagado del sistema operativo o del panel del proveedor para evitar dejar una GPU encendida durante la noche por descuido.

---

## 7. Documentos Relacionados

- [02 — Cumplimiento de ToS de Colab y Sesiones](02-cumplimiento-tos-colab-y-sesiones.md)
- [01 — Referencia de Scripts PowerShell](../04-clientes-locales-e-integraciones/01-referencia-scripts-powershell.md)
- [01 — Marco Ético y Uso Responsable](../06-etica-seguridad-y-cumplimiento/01-marco-etico-y-uso-responsable.md)
