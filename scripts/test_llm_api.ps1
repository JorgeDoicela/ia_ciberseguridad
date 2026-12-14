<#
.SYNOPSIS
    Prueba de conectividad (smoke test) contra un motor LLM compatible con OpenAI (/v1).

.DESCRIPTION
    Verifica /v1/models y /v1/chat/completions contra Ollama local en Windows
    (por defecto http://127.0.0.1:11434) o contra un servidor GPU dedicado autorizado
    sobre HTTPS (RunPod, Modal, Vast.ai o servidor propio).
    No utilices este script contra tuneles en Google Colab.
    Uso exclusivo: ciberseguridad defensiva, estudio academico y laboratorios autorizados.
    Para hosts remotos, define el token mediante $env:LLM_API_TOKEN para evitar exponer
    credenciales en el historial de comandos de PowerShell.
#>
param(
    [Parameter(Mandatory = $false)]
    [string]$BaseUrl = "http://127.0.0.1:11434",

    [Parameter(Mandatory = $false)]
    [string]$ApiToken = "",

    [Parameter(Mandatory = $false)]
    [string]$Model = "qwen2.5:1.5b",

    [Parameter(Mandatory = $false)]
    [string]$Prompt = "Responde en una sola linea: conexion exitosa con el motor LLM defensivo."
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

Write-Host "Prueba de Conectividad LLM Defensivo (Uso Etico y Autorizado Exclusivo)"
Write-Host "[1/2] Verificando acceso y modelos disponibles en $cleanBaseUrl/v1/models ..."
try {
    $modelsResp = Invoke-RestMethod -Uri "$cleanBaseUrl/v1/models" -Method Get -Headers $headers -TimeoutSec 20
    $modelIds = @($modelsResp.data | ForEach-Object { $_.id })
    Write-Host "OK - Modelos detectados: $($modelIds -join ', ')"
}
catch {
    Write-Error "Fallo al consultar /v1/models. Verifica que Ollama local o tu servidor GPU dedicado este activo. Detalle: $($_.Exception.Message)"
    exit 1
}

Write-Host "[2/2] Enviando solicitud de inferencia a /v1/chat/completions (modelo: $Model) ..."
$payloadJson = @{
    model       = $Model
    temperature = 0.2
    messages    = @(
        @{
            role    = "system"
            content = "Eres un asistente tecnico de ciberseguridad defensiva y educacion etica. Responde en espanol de forma breve y precisa."
        },
        @{
            role    = "user"
            content = $Prompt
        }
    )
} | ConvertTo-Json -Depth 5
$payloadBytes = [System.Text.Encoding]::UTF8.GetBytes($payloadJson)

$sw = [System.Diagnostics.Stopwatch]::StartNew()
try {
    $chatResp = Invoke-RestMethod -Uri "$cleanBaseUrl/v1/chat/completions" -Method Post -Headers $headers -Body $payloadBytes -TimeoutSec 120
    $sw.Stop()

    $content = $chatResp.choices[0].message.content
    Write-Host "OK - Respuesta recibida en $([Math]::Round($sw.Elapsed.TotalSeconds, 2)) s:"
    Write-Host "------------------------------------------------------------"
    Write-Host $content
    Write-Host "------------------------------------------------------------"
}
catch {
    $sw.Stop()
    Write-Error "Fallo en /v1/chat/completions tras $([Math]::Round($sw.Elapsed.TotalSeconds, 2)) s. Detalle: $($_.Exception.Message)"
    exit 1
}
