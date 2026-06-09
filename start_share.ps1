$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$LocalUrl = "http://127.0.0.1:4173"
$ShareLog = Join-Path $Root "share_tunnel.log"
$ShareErrorLog = Join-Path $Root "share_tunnel_error.log"
$PublicUrlFile = Join-Path $Root "public_url.txt"

function Test-RadarServer {
    try {
        $response = Invoke-WebRequest -Uri $LocalUrl -UseBasicParsing -TimeoutSec 2
        return $response.StatusCode -eq 200
    }
    catch {
        return $false
    }
}

if (-not (Test-RadarServer)) {
    & (Join-Path $Root "start_radar.ps1")
    Start-Sleep -Seconds 2
}

Remove-Item -LiteralPath $ShareLog, $ShareErrorLog -Force -ErrorAction SilentlyContinue
$ssh = "C:\Windows\System32\OpenSSH\ssh.exe"
$arguments = "-o StrictHostKeyChecking=no -o ServerAliveInterval=30 -R 80:localhost:4173 serveo.net"

Start-Process `
    -FilePath $ssh `
    -ArgumentList $arguments `
    -WindowStyle Hidden `
    -RedirectStandardOutput $ShareLog `
    -RedirectStandardError $ShareErrorLog

$publicUrl = $null
for ($i = 0; $i -lt 40; $i++) {
    Start-Sleep -Milliseconds 500
    if (Test-Path -LiteralPath $ShareLog) {
        $content = Get-Content -LiteralPath $ShareLog -Raw -ErrorAction SilentlyContinue
        $match = [regex]::Match($content, "https://[A-Za-z0-9.-]+\.serveousercontent\.com")
        if ($match.Success) {
            $publicUrl = $match.Value
            break
        }
    }
}

if (-not $publicUrl) {
    Add-Type -AssemblyName PresentationFramework
    [System.Windows.MessageBox]::Show("A public URL could not be created.", "Gureum Investor Radar") | Out-Null
    exit 1
}

Set-Content -LiteralPath $PublicUrlFile -Value $publicUrl -Encoding ASCII
try { Set-Clipboard -Value $publicUrl } catch {}
Start-Process $publicUrl

try {
    Add-Type -AssemblyName PresentationFramework
    [System.Windows.MessageBox]::Show("The public URL was copied to the clipboard.`n`n$publicUrl`n`nThe URL works while this PC is on.", "Gureum Investor Radar") | Out-Null
}
catch {}
