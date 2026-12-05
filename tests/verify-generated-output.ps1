param(
    [string]$OutputRoot = (Join-Path $PSScriptRoot '..\..\..\outputs')
)

$ErrorActionPreference = 'Stop'
$failures = [System.Collections.Generic.List[string]]::new()
function Check([bool]$condition, [string]$message) { if (-not $condition) { $failures.Add($message) } }

$standalonePath = Join-Path $OutputRoot 'GUIA-REMORA-COMPLETA.html'
$forumPath = Join-Path $OutputRoot 'GUIA-REMORA-PARA-FORO.html'
Check (Test-Path -LiteralPath $standalonePath) 'Falta GUIA-REMORA-COMPLETA.html.'
Check (Test-Path -LiteralPath $forumPath) 'Falta GUIA-REMORA-PARA-FORO.html.'

$standalone = if (Test-Path -LiteralPath $standalonePath) { Get-Content -LiteralPath $standalonePath -Raw } else { '' }
$forum = if (Test-Path -LiteralPath $forumPath) { Get-Content -LiteralPath $forumPath -Raw } else { '' }

foreach ($marker in @('data-guide-tab="descubre"', 'data-guide-tab="mapas"', 'data-guide-tab="territorio"', 'data-guide-tab="directorio"', 'data-guide-tab="personalidades"', '<style>', 'function initRemoraGuide')) {
    Check ($standalone.Contains($marker)) "La página completa no contiene $marker."
}
Check (-not $standalone.Contains('href="remora-guia-2026.css"')) 'La página completa no debe depender de un CSS local separado.'
Check ($forum.Contains('anamnesisrol.github.io/anamnesis-assets/remora/remora-guia-2026.css')) 'El código para foro no enlaza el CSS publicado.'
Check ($forum.Contains('anamnesisrol.github.io/anamnesis-assets/remora/remora-guia-cargador.js')) 'El código para foro no enlaza el cargador publicado.'
Check ($forum -match 'remora-guia-2026\.css\?v=[A-Za-z0-9._-]+') 'El código para foro debe invalidar la caché del CSS.'
Check ($forum -match 'remora-guia-cargador\.js\?v=[A-Za-z0-9._-]+') 'El código para foro debe invalidar la caché del cargador.'
$forumCssVersion = [regex]::Match($forum, 'remora-guia-2026\.css\?v=(?<version>[A-Za-z0-9._-]+)')
$forumJsVersion = [regex]::Match($forum, 'remora-guia-cargador\.js\?v=(?<version>[A-Za-z0-9._-]+)')
Check ($forumCssVersion.Success -and $forumJsVersion.Success -and $forumCssVersion.Groups['version'].Value -eq $forumJsVersion.Groups['version'].Value) 'El CSS y el cargador del código para foro deben usar la misma versión.'
Check ($forum.Length -lt 30000) 'El código para foro supera los 30 000 caracteres.'

if ($failures.Count) {
    Write-Host "FAIL: $($failures.Count) comprobaciones de salida." -ForegroundColor Red
    $failures | ForEach-Object { Write-Host " - $_" }
    exit 1
}
Write-Host 'PASS: salidas independiente y para Foroactivo.' -ForegroundColor Green
