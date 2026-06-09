$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Url = "http://127.0.0.1:4173"
$Log = Join-Path $Root "server_runtime.log"

function Test-RadarServer {
    try {
        $response = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 2
        return $response.StatusCode -eq 200
    }
    catch {
        return $false
    }
}

if (-not (Test-RadarServer)) {
    $nodeCandidates = @(
        "C:\Program Files\nodejs\node.exe",
        "C:\Users\Daelim\.cache\codex-runtimes\codex-primary-runtime\dependencies\node\bin\node.exe"
    )
    $node = $nodeCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1

    if (-not $node) {
        Add-Type -AssemblyName PresentationFramework
        [System.Windows.MessageBox]::Show("Node.js was not found.", "Gureum Investor Radar") | Out-Null
        exit 1
    }

    $startArgs = @{
        FilePath = $node
        ArgumentList = "server.mjs"
        WorkingDirectory = $Root
        WindowStyle = "Hidden"
        RedirectStandardOutput = $Log
        RedirectStandardError = (Join-Path $Root "server_runtime_error.log")
    }
    Start-Process @startArgs

    $started = $false
    for ($i = 0; $i -lt 20; $i++) {
        Start-Sleep -Milliseconds 250
        if (Test-RadarServer) {
            $started = $true
            break
        }
    }

    if (-not $started) {
        Add-Type -AssemblyName PresentationFramework
        [System.Windows.MessageBox]::Show("The radar server could not be started.", "Gureum Investor Radar") | Out-Null
        exit 1
    }
}

Start-Process $Url
