param(
    [string]$Root = (Join-Path $PSScriptRoot '..\remora')
)

$ErrorActionPreference = 'Stop'
$script:Failures = [System.Collections.Generic.List[string]]::new()
$script:Checks = 0

function Assert-True {
    param([bool]$Condition, [string]$Message)
    $script:Checks++
    if (-not $Condition) { $script:Failures.Add($Message) }
}

function Assert-Contains {
    param([string]$Text, [string]$Needle, [string]$Message)
    Assert-True -Condition ($Text.IndexOf($Needle, [StringComparison]::OrdinalIgnoreCase) -ge 0) -Message $Message
}

function Assert-NotContains {
    param([string]$Text, [string]$Needle, [string]$Message)
    Assert-True -Condition ($Text.IndexOf($Needle, [StringComparison]::OrdinalIgnoreCase) -lt 0) -Message $Message
}

$contentPath = Join-Path $Root 'remora-guia-contenido.html'
$cssPath = Join-Path $Root 'remora-guia-2026.css'
$jsPath = Join-Path $Root 'remora-guia-cargador.js'
$indexPath = Join-Path $Root 'index.html'

foreach ($path in @($contentPath, $cssPath, $jsPath)) {
    Assert-True -Condition (Test-Path -LiteralPath $path) -Message "Falta el archivo requerido: $path"
}
Assert-True -Condition (Test-Path -LiteralPath $indexPath) -Message 'Falta remora/index.html para publicar la página completa.'

$content = if (Test-Path -LiteralPath $contentPath) { Get-Content -LiteralPath $contentPath -Raw } else { '' }
$css = if (Test-Path -LiteralPath $cssPath) { Get-Content -LiteralPath $cssPath -Raw } else { '' }
$js = if (Test-Path -LiteralPath $jsPath) { Get-Content -LiteralPath $jsPath -Raw } else { '' }
$plainContent = [System.Net.WebUtility]::HtmlDecode($content)
$all = "$content`n$css`n$js"

# Cuatro pestañas principales y mejora progresiva.
foreach ($id in @('descubre', 'territorio', 'directorio', 'personalidades')) {
    Assert-Contains $content "data-guide-tab=`"$id`"" "Falta el botón principal $id."
    Assert-Contains $content "data-guide-panel=`"$id`"" "Falta el panel principal $id."
    Assert-Contains $content "href=`"#$id`"" "Falta el enlace directo #$id."
}
Assert-True -Condition (([regex]::Matches($content, 'data-guide-tab="')).Count -eq 4) -Message 'Debe haber exactamente cuatro pestañas principales.'
Assert-NotContains $content 'data-guide-panel="descubre" hidden' 'Los paneles no deben salir ocultos en el HTML sin JavaScript.'

# Canon territorial, institucional y calendario.
$requiredCanon = @(
    'república parlamentaria', 'primer ministro', 'Unión Europea', 'espacio Schengen',
    'Aeropuerto Internacional de Rémora', 'Instituto Northbridge', 'Instituto Saint Maren',
    'profesor Ward', 'Northfield', 'Valle Alto', 'Las Marismas', 'Saint Orla',
    'Paso del Sur', 'Puerto de Kearney', 'Kearney', 'Fiesta de las Dos Orillas',
    'Procesión de las Luces', 'Noche de los Faroles', 'Festival de la Marea',
    'Feria de Agosto', 'Festival de la Pera de Northfield', 'Distrito Costero',
    'Paseo marítimo', 'playa privada', 'sin puente'
)
foreach ($term in $requiredCanon) { Assert-Contains $content $term "Falta canon obligatorio: $term" }

foreach ($guideUrl in @(
    'https://anamnesis.foroactivo.com/t809-vida-cotidiana-y-cultura-de-remora',
    'https://anamnesis.foroactivo.com/t808-sistema-educativo-y-formacion',
    'https://anamnesis.foroactivo.com/t807-guia-gastronomica-de-remora'
)) {
    Assert-Contains $content $guideUrl "Falta el enlace complementario $guideUrl"
}

$removedCanon = @(
    'Tratado de Saint Orla', 'The Rémora Ledger', 'Daymark PR & Events',
    '>El Cormorán<', 'Harold Pike', 'Celeste Armand', 'Mara Venn',
    'Dr. Ilyas Ward', 'Nell Brier', '>Paul<', '>Tiffany<'
)
foreach ($term in $removedCanon) { Assert-NotContains $content $term "Permanece contenido retirado: $term" }
Assert-NotContains $content 'Alessandro Merisi</b><span>Director' 'Alessandro no puede aparecer como director del hospital.'
Assert-NotContains $content 'Alessandro Merissi</b><span>Director' 'Alessandro no puede aparecer como director del hospital.'

# Negocios y organizaciones confirmados.
$requiredDirectory = @(
    'Chaudhary PR & Events', 'El Astillero', 'Arena de Láser', 'Marea Negra',
    'Encore!', 'Cuarto Cero', 'Rostco', 'Mercados Faro', 'Twenty Four',
    'The Open Door', 'Greylock Technologies', 'Flowers of Hope Foundation',
    'Giddeon & Burke Law Firm', 'The Bluebell', 'Tándem', "Leroy's",
    'Finch & Blooms', 'Roselise House', 'Northline Architecture',
    'Meridian Advisory', 'Scaredy Cat', 'Sweet Nothings', 'Hotel Rêverie'
)
foreach ($term in $requiredDirectory) { Assert-Contains $plainContent $term "Falta entrada de directorio: $term" }

$cards = [regex]::Matches($content, '(?is)<article\b(?=[^>]*class="[^"]*\brm-place\b)[^>]*>.*?</article>')
Assert-True -Condition ($cards.Count -ge 35) -Message "El directorio debe contener al menos 35 tarjetas; encontradas: $($cards.Count)."
foreach ($card in $cards) {
    $markup = $card.Value
    $nameMatch = [regex]::Match($markup, '(?is)<h3[^>]*>(.*?)</h3>')
    $name = if ($nameMatch.Success) { ([regex]::Replace($nameMatch.Groups[1].Value, '<[^>]+>', '')).Trim() } else { 'sin nombre' }
    Assert-True ($markup -match '<img\b') "La tarjeta '$name' no tiene imagen."
    Assert-True ($markup -match 'data-category="[^"]+"') "La tarjeta '$name' no tiene categoría."
    Assert-True ($markup -match 'data-district="[^"]+"') "La tarjeta '$name' no tiene distrito."
    Assert-True ($markup -match 'data-search="[^"]+"') "La tarjeta '$name' no tiene texto de búsqueda."
    Assert-True ($markup -match 'rm-place-description') "La tarjeta '$name' no tiene descripción."
}

# Personalidades comunitarias.
foreach ($npc in @('Malcolm Bellamy', 'Sophie Hart', 'Jerry Beaumont', 'Harold Ashcroft', 'Henri Cartwright', 'Helena March', 'Milo Granger', 'Elias Vane', 'Kevin')) {
    Assert-Contains $content $npc "Falta la personalidad $npc."
}
Assert-True -Condition (([regex]::Matches($content, 'class="[^"]*rm-npc-card\b')).Count -eq 9) -Message 'Debe haber exactamente nueve tarjetas de personalidades.'

# Mapas, archivos, paleta y retratos.
foreach ($asset in @('mapa-remora-regional.png', 'elias-vane.jpg')) {
    Assert-Contains $content $asset "Falta la referencia al recurso $asset."
    Assert-True (Test-Path -LiteralPath (Join-Path $Root "assets\$asset")) "Falta el recurso local assets/$asset."
}
Assert-Contains $content 'https://i96.servimg.com/u/f96/20/26/52/08/mapa-r10.jpg' 'Falta el mapa territorial definitivo proporcionado por la administración.'
Assert-NotContains $content 'mapa-remora-territorial-hires.png' 'La guía todavía referencia el mapa territorial local anterior.'
Assert-NotContains $content 'mapa-remora-territorial-urbano-v3.png' 'La guía todavía referencia el nombre técnico del mapa urbano anterior.'
foreach ($color in @('#EEE4DB', '#EEE8E1', '#651E39', '#A18550', '#71834D', '#1B1B1D', '#874054', '#C8AD7D', '#8B9B63')) {
    Assert-Contains $css $color "Falta el color aprobado $color."
}
foreach ($forbiddenColor in @('#cf9278', '#d8a48c', '--peach', '--rm-peach')) {
    Assert-NotContains $css $forbiddenColor "Permanece un acento durazno retirado: $forbiddenColor"
}
Assert-True -Condition ($css -match 'grayscale\(100%\)') -Message 'Falta el filtro en blanco y negro de los retratos NPC.'
Assert-True -Condition ($css -match '@media\s*\(max-width:\s*980px\)') -Message 'Falta el punto de quiebre de 980 px.'
Assert-True -Condition ($css -match '@media\s*\(max-width:\s*720px\)') -Message 'Falta el punto de quiebre de 720 px.'
Assert-True -Condition ($css -match '@media\s*\(max-width:\s*520px\)') -Message 'Falta el punto de quiebre de 520 px.'

# Contrato JavaScript y seguridad de URL.
foreach ($fn in @('normalizeText', 'activateGuideTab', 'applyDirectoryFilters', 'initRemoraGuide')) {
    Assert-Contains $js "function $fn" "Falta la función JavaScript $fn."
}
foreach ($token in @('ArrowLeft', 'ArrowRight', 'Home', 'End', 'hashchange', 'localStorage')) {
    Assert-Contains $js $token "Falta comportamiento JavaScript: $token"
}
foreach ($forbiddenUrl in @('chatgpt', 'openai', 'utm_source=chatgpt.com')) {
    Assert-NotContains $all $forbiddenUrl "Hay una referencia prohibida en una URL: $forbiddenUrl"
}

if (Test-Path -LiteralPath $indexPath) {
    $index = Get-Content -LiteralPath $indexPath -Raw
    Assert-Contains $index 'id="rm-guide-root"' 'El índice publicado debe contener el punto de montaje de la guía.'
    Assert-Contains $index 'remora-guia-2026.css' 'El índice publicado debe cargar el CSS de la guía.'
    Assert-Contains $index 'remora-guia-cargador.js' 'El índice publicado debe cargar el JavaScript de la guía.'
}

if ($script:Failures.Count -gt 0) {
    Write-Host "FAIL: $($script:Failures.Count) de $script:Checks comprobaciones fallaron." -ForegroundColor Red
    $script:Failures | ForEach-Object { Write-Host " - $_" }
    exit 1
}

Write-Host "PASS: $script:Checks comprobaciones de la guía de Rémora." -ForegroundColor Green
