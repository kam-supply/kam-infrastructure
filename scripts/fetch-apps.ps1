# Telecharge frappe, erpnext et nexus_theme aux versions verrouillees de versions.lock.json.
# Usage : ./scripts/fetch-apps.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$lock = Get-Content (Join-Path $root 'versions.lock.json') -Raw | ConvertFrom-Json
$dest = Join-Path $root 'development/apps'
New-Item -ItemType Directory -Force -Path $dest | Out-Null
foreach ($app in $lock.apps.PSObject.Properties) {
  $name = $app.Name
  $cfg = $app.Value
  $path = Join-Path $dest $name
  if (Test-Path (Join-Path $path '.git')) {
  $head = (git -C $path rev-parse HEAD).Trim()
  if ($head -ne $cfg.commit) {
    throw "$name : commit $head different du verrou $($cfg.commit). Supprimez development/apps/$name puis relancez."
  }
  Write-Host "$name : deja present et conforme"
  continue
}
  if ($cfg.type -eq 'tag') {
    git -c core.autocrlf=false clone --depth 1 --branch $cfg.ref $cfg.repo $path
  } else {
    git -c core.autocrlf=false clone --branch $cfg.ref --single-branch $cfg.repo $path
    git -C $path checkout --quiet $cfg.commit
  }
  if ($LASTEXITCODE -ne 0) { throw ('Clone echoue : ' + $name) }
  $head = (git -C $path rev-parse HEAD).Trim()
  if ($head -ne $cfg.commit) { throw ($name + ' : commit ' + $head + ' different du verrou ' + $cfg.commit) }
  if ($cfg.type -eq 'tag') { git -C $path switch -c local-development }
  Write-Host ($name + ' : OK ' + $head)
}
