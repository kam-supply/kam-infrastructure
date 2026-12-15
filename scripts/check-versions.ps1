# Verifie que l'image frappe/erpnext de compose.dev.yml et pwd.yml correspond a versions.lock.json.
# Usage : ./scripts/check-versions.ps1   (code de sortie 1 en cas d'incoherence)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$lock = Get-Content (Join-Path $root 'versions.lock.json') -Raw | ConvertFrom-Json
$errors = @()
foreach ($f in 'compose.dev.yml', 'pwd.yml') {
  $text = Get-Content (Join-Path $root $f) -Raw
  foreach ($m in [regex]::Matches($text, 'image:\s*(frappe/erpnext:\S+)')) {
    if ($m.Groups[1].Value -ne $lock.image) {
      $errors += ($f + ' : ' + $m.Groups[1].Value + ' different de ' + $lock.image)
    }
  }
}
if ($errors.Count -gt 0) { $errors | ForEach-Object { Write-Host ('ERREUR ' + $_) }; exit 1 }
Write-Host 'Versions coherentes.'
