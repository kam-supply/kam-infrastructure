# Verifie que l'image frappe/erpnext de compose.dev.yml et pwd.yml correspond a versions.lock.json.
# Usage : ./scripts/check-versions.ps1   (code de sortie 1 en cas d'incoherence)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$lock = Get-Content (Join-Path $root 'versions.lock.json') -Raw | ConvertFrom-Json
$errors = @()

# 1. Images Docker : chaque motif doit correspondre a la version du fichier de verrouillage
$checks = @(
  @{ Pattern = 'image:\s*(frappe/erpnext:\S+)'; Expected = $lock.image },
  @{ Pattern = 'image:\s*(mariadb:\S+)';        Expected = "mariadb:$($lock.mariadb)" },
  @{ Pattern = 'image:\s*(redis:\S+)';          Expected = "redis:$($lock.redis)" }
)
foreach ($f in 'compose.dev.yml', 'pwd.yml') {
  $text = Get-Content (Join-Path $root $f) -Raw
  foreach ($c in $checks) {
    $found = [regex]::Matches($text, $c.Pattern)
    if ($found.Count -eq 0) {
      $errors += "$f : aucune image trouvee pour $($c.Expected)"
    }
    foreach ($m in $found) {
      if ($m.Groups[1].Value -ne $c.Expected) {
        $errors += "$f : $($m.Groups[1].Value) different de $($c.Expected)"
      }
    }
  }
}

# 2. Commits des apps : seulement si elles sont deja telechargees (absent en CI)
foreach ($app in $lock.apps.PSObject.Properties) {
  $path = Join-Path $root "development/apps/$($app.Name)"
  if (Test-Path (Join-Path $path '.git')) {
    $head = (git -C $path rev-parse HEAD).Trim()
    if ($head -ne $app.Value.commit) {
      $errors += "$($app.Name) : commit $head different du verrou $($app.Value.commit)"
    }
  } else {
    Write-Host "INFO $($app.Name) : non telecharge, commit non verifie"
  }
}

if ($errors.Count -gt 0) { $errors | ForEach-Object { Write-Host ('ERREUR ' + $_) }; exit 1 }
Write-Host 'Versions coherentes.'