$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path

$servers = @(
    @{ Name = "node-app-1"; Path = (Join-Path $root "node-app"); Port = 3001 },
    @{ Name = "node-app-2"; Path = (Join-Path $root "node-app-2"); Port = 3002 },
    @{ Name = "node-app-3"; Path = (Join-Path $root "node-app-3"); Port = 3003 }
)

foreach ($server in $servers) {
    if (-not (Test-Path -LiteralPath $server.Path)) {
        Write-Error "Missing folder: $($server.Path)"
    }

    $command = "Set-Location -LiteralPath '$($server.Path)'; npm start"
    Start-Process -FilePath "powershell.exe" -ArgumentList "-NoExit", "-Command", $command | Out-Null

    Write-Host "Started $($server.Name) on port $($server.Port)"
}

Write-Host "All Node servers launched in separate terminals."
