param(
    [string]$OutputRoot = (Join-Path $PSScriptRoot '..\..\..\outputs'),
    [string]$SourceRoot = (Join-Path $PSScriptRoot '..\remora')
)

$ErrorActionPreference = 'Stop'
$failures = [System.Collections.Generic.List[string]]::new()
function Check([bool]$condition, [string]$message) { if (-not $condition) { $failures.Add($message) } }

$standalonePath = Join-Path $OutputRoot 'GUIA-REMORA-COMPLETA.html'
$forumPath = Join-Path $OutputRoot 'GUIA-REMORA-PARA-FORO.html'
$codePath = Join-Path $OutputRoot 'GUIA-REMORA-CODIGO-FINAL.txt'
Check (Test-Path -LiteralPath $standalonePath) 'Falta GUIA-REMORA-COMPLETA.html.'
Check (Test-Path -LiteralPath $forumPath) 'Falta GUIA-REMORA-PARA-FORO.html.'
Check (Test-Path -LiteralPath $codePath) 'Falta GUIA-REMORA-CODIGO-FINAL.txt.'

$standalone = if (Test-Path -LiteralPath $standalonePath) { Get-Content -LiteralPath $standalonePath -Raw } else { '' }
$forum = if (Test-Path -LiteralPath $forumPath) { Get-Content -LiteralPath $forumPath -Raw } else { '' }
$code = if (Test-Path -LiteralPath $codePath) { Get-Content -LiteralPath $codePath -Raw } else { '' }

$sourceContent = Get-Content -LiteralPath (Join-Path $SourceRoot 'remora-guia-contenido.html') -Raw
$sourceCss = Get-Content -LiteralPath (Join-Path $SourceRoot 'remora-guia-2026.css') -Raw
$sourceJs = Get-Content -LiteralPath (Join-Path $SourceRoot 'remora-guia-cargador.js') -Raw
$sourceIndex = Get-Content -LiteralPath (Join-Path $SourceRoot 'index.html') -Raw
$sourceVersionMatch = [regex]::Match($sourceIndex, 'remora-guia-2026\.css\?v=(?<version>[A-Za-z0-9._-]+)')
$sourceVersion = if ($sourceVersionMatch.Success) { $sourceVersionMatch.Groups['version'].Value } else { '' }
$sourceCss = $sourceCss.Replace("url('assets/remora-peninsula-hero.png')", "url('https://anamnesisrol.github.io/anamnesis-assets/remora/assets/remora-peninsula-hero.png')")
$expectedStandalone = @"
<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="Guía completa de Rémora: historia, territorio, distritos, directorio y personalidades para ANAMNESIS.">
  <title>Descubre Rémora · ANAMNESIS</title>
  <style>
$sourceCss
  </style>
</head>
<body style="margin:0">
$sourceContent
<script>
$sourceJs
</script>
</body>
</html>
"@
$expectedForum = @"
<link rel="stylesheet" href="https://anamnesisrol.github.io/anamnesis-assets/remora/remora-guia-2026.css?v=$sourceVersion">
<div id="rm-guide-root" aria-live="polite"></div>
<script src="https://anamnesisrol.github.io/anamnesis-assets/remora/remora-guia-cargador.js?v=$sourceVersion"></script>
"@
Check $sourceVersionMatch.Success 'No se pudo obtener la versión de caché desde remora/index.html.'
Check ($standalone -ceq $expectedStandalone) 'GUIA-REMORA-COMPLETA.html está obsoleta respecto de las fuentes actuales.'
Check ($forum -ceq $expectedForum) 'GUIA-REMORA-PARA-FORO.html está obsoleta respecto de las fuentes actuales.'
Check ($code -ceq $expectedForum) 'GUIA-REMORA-CODIGO-FINAL.txt está obsoleto respecto de las fuentes actuales.'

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
