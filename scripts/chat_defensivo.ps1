<#
.SYNOPSIS
    Cliente interactivo de chat defensivo en consola para Ollama local o servidores GPU dedicados.

.DESCRIPTION
    Mantiene una sesion multi-turno con soporte para adjuntar archivos de texto plano (/file)
    para analisis estatico, revision de logs y ciberseguridad defensiva.
    Se conecta por defecto a Ollama local en Windows (http://127.0.0.1:11434) y soporta
    endpoints dedicados compatibles con OpenAI (/v1) sobre HTTPS (RunPod, Modal, Vast.ai o servidor propio).
    No utilices este script contra tuneles en Google Colab.
    Uso exclusivo: ciberseguridad defensiva, estudio academico y laboratorios autorizados.
    No adjuntes archivos con credenciales, claves privadas ni datos personales reales (PII).
#>
param(
    [Parameter(Mandatory = $false)]
    [string]$BaseUrl = "http://127.0.0.1:11434",

    [Parameter(Mandatory = $false)]
    [string]$ApiToken = "",

    [Parameter(Mandatory = $false)]
    [string]$Model = "",

    [Parameter(Mandatory = $false)]
    [string]$SystemPrompt = "Eres un asistente tecnico de ciberseguridad defensiva, analisis de codigo y educacion etica. Responde en espanol de forma clara, precisa y directa. Limitate exclusivamente a practicas defensivas, deteccion, hardening, remediacion y laboratorios autorizados; rechaza solicitudes de explotacion no autorizada, creacion de malware, phishing o actividades maliciosas.",

    [Parameter(Mandatory = $false)]
    [double]$Temperature = 0.3,

    [Parameter(Mandatory = $false)]
    [int]$MaxFileSizeKB = 512
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

$cleanBaseUrl = $BaseUrl.Trim().TrimEnd("/")
if ($cleanBaseUrl.EndsWith("/v1")) {
    $cleanBaseUrl = $cleanBaseUrl.Substring(0, $cleanBaseUrl.Length - 3)
}

# Validar esquema seguro para evitar transmitir credenciales en texto plano por redes externas
try {
    $parsedUri = [System.Uri]$cleanBaseUrl
}
catch {
    Write-Error "BaseUrl invalida: $BaseUrl"
    exit 1
}
if (-not $parsedUri.IsAbsoluteUri) {
    Write-Error "BaseUrl invalida: debe incluir el esquema completo (ej. http://127.0.0.1:11434 o https://tu-servidor-dedicado)."
    exit 1
}
$isLocalHost = $parsedUri.Host -in @("127.0.0.1", "localhost", "::1")
if ($parsedUri.Scheme -ne "https" -and -not ($parsedUri.Scheme -eq "http" -and $isLocalHost)) {
    Write-Error "Se requiere HTTPS para hosts remotos (HTTP solo esta permitido para localhost/127.0.0.1)."
    exit 1
}

# Bloquear dominios de tuneles efimeros para garantizar cumplimiento con Google Colab ToS
$blockedTunnelSuffixes = @(".trycloudflare.com", ".ngrok.io", ".ngrok-free.app", ".ngrok-free.dev", ".loca.lt")
foreach ($suffix in $blockedTunnelSuffixes) {
    if ($parsedUri.Host.EndsWith($suffix, [System.StringComparison]::OrdinalIgnoreCase)) {
        Write-Error "Host bloqueado por politica de cumplimiento ('$($parsedUri.Host)'): no utilices tuneles efimeros (como Colab + cloudflared/ngrok). Usa colab/01_asistente_defensivo_colab.ipynb en modo interactivo, Ollama local (http://127.0.0.1:11434) o un servidor GPU dedicado sobre HTTPS."
        exit 1
    }
}

# Resolver token: opcional en localhost (Ollama local), obligatorio en hosts remotos
if (-not $ApiToken) {
    $ApiToken = $env:LLM_API_TOKEN
}
if (-not $isLocalHost -and -not $ApiToken) {
    $secureToken = Read-Host -Prompt "Ingresa API Token para host remoto (o define `$env:LLM_API_TOKEN)" -AsSecureString
    $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureToken)
    try {
        $ApiToken = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    }
    finally {
        [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
    if (-not $ApiToken) {
        Write-Error "Se requiere un ApiToken valido para conectarse a un host remoto."
        exit 1
    }
}

$headers = @{
    "Content-Type" = "application/json; charset=utf-8"
}
if ($ApiToken) {
    $headers["Authorization"] = "Bearer $ApiToken"
}

# Patrones de archivos sensibles bloqueados por defecto en /file para prevenir fugas accidentales (OWASP LLM06)
$sensitiveFilePatterns = @(
    '^\.env(\..+)?$',
    '\.(pem|key|pfx|p12|token|kdbx)$',
    '^id_(rsa|dsa|ecdsa|ed25519)(\.pub)?$',
    '^(credentials|secrets)\.(json|ya?ml|ini|txt)$'
)

function Test-SensitiveFileName {
    param([string]$Name)
    foreach ($pattern in $sensitiveFilePatterns) {
        if ($Name -imatch $pattern) {
            return $true
        }
    }
    return $false
}

function Get-AvailableModels {
    $resp = Invoke-RestMethod -Uri "$cleanBaseUrl/v1/models" -Method Get -Headers $headers -TimeoutSec 20
    return @($resp.data | ForEach-Object { $_.id })
}

function Show-Help {
    Write-Host ""
    Write-Host "Comandos disponibles:"
    Write-Host "  /file <ruta> [pregunta]  Adjunta un archivo de texto local (log, script, codigo) al mensaje."
    Write-Host "  /models                  Lista los modelos disponibles en el servidor LLM."
    Write-Host "  /model <nombre>          Cambia el modelo activo en esta sesion."
    Write-Host "  /clear                   Limpia el historial de la conversacion."
    Write-Host "  /help                    Muestra esta ayuda."
    Write-Host "  /exit                    Cierra el chat."
    Write-Host ""
    Write-Host "Nota de seguridad: No adjuntes credenciales, claves privadas ni datos personales reales (PII)."
    Write-Host ""
}

# Verificar conectividad y resolver modelo inicial
try {
    $availableModels = Get-AvailableModels
    if (-not $Model) {
        if ($availableModels.Count -eq 0) {
            throw "No hay modelos cargados en el servidor LLM."
        }
        $Model = $availableModels[0]
    }
}
catch {
    Write-Error "No se pudo conectar a $cleanBaseUrl/v1/models. Verifica que Ollama local o tu servidor GPU dedicado este activo. Detalle: $($_.Exception.Message)"
    exit 1
}

$messages = [System.Collections.ArrayList]::new()
[void]$messages.Add(@{ role = "system"; content = $SystemPrompt })

$modoDestino = if ($isLocalHost) { "Local (loopback)" } else { "Servidor GPU dedicado (HTTPS)" }
Write-Host "============================================================"
Write-Host "Chat Defensivo LLM (Uso Etico y Autorizado Exclusivo)"
Write-Host "Modo   : $modoDestino"
Write-Host "URL    : $cleanBaseUrl"
Write-Host "Modelo : $Model"
Write-Host "Aviso  : No envies credenciales, claves privadas ni PII real."
Write-Host "Escribe /help para ver comandos o /exit para salir."
Write-Host "============================================================"

while ($true) {
    Write-Host ""
    $userInput = Read-Host "Tu"

    if ($null -eq $userInput) { break }
    $trimmed = $userInput.Trim()
    if (-not $trimmed) { continue }

    if ($trimmed -eq "/exit" -or $trimmed -eq "/quit") {
        break
    }

    if ($trimmed -eq "/help") {
        Show-Help
        continue
    }

    if ($trimmed -eq "/clear") {
        $messages.Clear()
        [void]$messages.Add(@{ role = "system"; content = $SystemPrompt })
        Write-Host "[Historial reiniciado]"
        continue
    }

    if ($trimmed -eq "/models") {
        try {
            $list = Get-AvailableModels
            Write-Host "[Modelos disponibles]: $($list -join ', ')"
        }
        catch {
            Write-Warning "Error al consultar modelos: $($_.Exception.Message)"
        }
        continue
    }

    if ($trimmed -match "^/model\s+(.+)$") {
        $Model = $Matches[1].Trim()
        Write-Host "[Modelo activo cambiado a: $Model]"
        continue
    }

    $contentToSend = $trimmed

    if ($trimmed -match '^/file\s+("([^"]+)"|(\S+))(?:\s+(.*))?$') {
        $filePath = if ($Matches[2]) { $Matches[2] } else { $Matches[3] }
        $extraPrompt = if ($Matches[4]) { $Matches[4].Trim() } else { "Analiza este archivo con enfoque defensivo y explica los hallazgos relevantes y posibles mitigaciones." }

        if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
            Write-Warning "Archivo no encontrado: $filePath"
            continue
        }

        $fileInfo = Get-Item -LiteralPath $filePath
        $fileName = $fileInfo.Name

        if (Test-SensitiveFileName -Name $fileName) {
            Write-Warning "Bloqueado por politica de seguridad (OWASP LLM06): '$fileName' parece un archivo de secretos o claves privadas. Redacta los datos sensibles en una copia anonimizada antes de enviarlo."
            continue
        }

        $maxBytes = $MaxFileSizeKB * 1024
        if ($fileInfo.Length -gt $maxBytes) {
            Write-Warning "El archivo '$fileName' ($([Math]::Round($fileInfo.Length / 1KB, 1)) KB) excede el limite seguro configurado ($MaxFileSizeKB KB). Extrae solo el fragmento relevante o ajusta -MaxFileSizeKB."
            continue
        }

        $fileContent = Get-Content -LiteralPath $filePath -Raw -Encoding UTF8
        $contentToSend = "$extraPrompt`n`n--- Archivo: $fileName ---`n$fileContent`n--- Fin del archivo ---"
        Write-Host "[Adjuntado: $fileName ($($fileContent.Length) caracteres)]"
    }

    [void]$messages.Add(@{ role = "user"; content = $contentToSend })

    $payloadObj = @{
        model       = $Model
        temperature = $Temperature
        messages    = @($messages)
    }
    $payloadJson = $payloadObj | ConvertTo-Json -Depth 10
    $payloadBytes = [System.Text.Encoding]::UTF8.GetBytes($payloadJson)

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $resp = Invoke-RestMethod `
            -Uri "$cleanBaseUrl/v1/chat/completions" `
            -Method Post `
            -Headers $headers `
            -Body $payloadBytes `
            -TimeoutSec 180
        $sw.Stop()

        $reply = $resp.choices[0].message.content
        [void]$messages.Add(@{ role = "assistant"; content = $reply })

        Write-Host ""
        Write-Host "Modelo ($Model | $([Math]::Round($sw.Elapsed.TotalSeconds, 2)) s):"
        Write-Host $reply
    }
    catch {
        $sw.Stop()
        # Revertir el ultimo mensaje del usuario para mantener el historial consistente
        $messages.RemoveAt($messages.Count - 1)
        Write-Warning "Error al consultar el modelo ($([Math]::Round($sw.Elapsed.TotalSeconds, 2)) s): $($_.Exception.Message)"
    }
}
