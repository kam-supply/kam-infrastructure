param(
    [ValidateSet('start', 'stop', 'status', 'logs', 'shell', 'build', 'migrate', 'restart', 'watch')]
    [string]$Action = 'start'
)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $composeArgs = @('compose', '-p', 'erpnext-dev', '-f', (Join-Path $PSScriptRoot 'compose.dev.yml'))
    switch ($Action) {
        'start' {
            foreach ($app in @('frappe', 'erpnext')) {
                if (-not (Test-Path "development/apps/$app/pyproject.toml")) {
                    throw "Sources manquantes : development/apps/$app"
                }
            }
            & docker @composeArgs up -d
            if ($LASTEXITCODE -eq 0) { Write-Host 'Developpement : http://localhost:8081 (Administrator / admin)' }
        }
        'stop' { & docker @composeArgs --profile watch stop }
        'status' { & docker @composeArgs --profile watch ps -a }
        'logs' { & docker @composeArgs logs --tail 100 -f setup backend websocket worker }
        'shell' { & docker @composeArgs exec backend bash }
        'build' { & docker @composeArgs exec backend bench build --force }
        'migrate' { & docker @composeArgs exec backend bench --site development.localhost migrate }
        'restart' { & docker @composeArgs restart backend websocket worker scheduler }
        'watch' { & docker @composeArgs --profile watch up -d watch }
    }
    if ($LASTEXITCODE -ne 0) { throw "La commande Docker a echoue (code $LASTEXITCODE)." }
}
finally {
    Pop-Location
}
