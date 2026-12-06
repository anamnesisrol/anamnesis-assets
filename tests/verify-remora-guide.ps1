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

function Assert-CssFontAtLeast {
    param([string]$Css, [string]$Selector, [double]$Minimum, [string]$Message)
    $pattern = [regex]::Escape($Selector) + '\s*\{(?<body>[^}]*)\}'
    $rules = [regex]::Matches($Css, $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    $sizes = [System.Collections.Generic.List[double]]::new()
    foreach ($rule in $rules) {
        $sizeMatch = [regex]::Match($rule.Groups['body'].Value, 'font-size\s*:\s*(?<size>[0-9.]+)px', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($sizeMatch.Success) { $sizes.Add([double]::Parse($sizeMatch.Groups['size'].Value, [Globalization.CultureInfo]::InvariantCulture)) }
    }
    Assert-True -Condition ($sizes.Count -gt 0 -and @($sizes | Where-Object { $_ -lt $Minimum }).Count -eq 0) -Message $Message
}

function Assert-CssRuleContains {
    param([string]$Css, [string]$Selector, [string]$Needle, [string]$Message)
    $pattern = [regex]::Escape($Selector) + '\s*\{(?<body>[^}]*)\}'
    $rules = [regex]::Matches($Css, $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    $matches = @($rules | Where-Object { $_.Groups['body'].Value.IndexOf($Needle, [StringComparison]::OrdinalIgnoreCase) -ge 0 })
    Assert-True -Condition ($matches.Count -gt 0) -Message $Message
}

function Get-DeclaredFontPixelSizes {
    param([string]$Css)
    $declarations = [regex]::Matches($Css, '(?<![-\w])font(?:-size)?\s*:\s*(?<value>[^;}]+)', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    foreach ($declaration in $declarations) {
        foreach ($size in [regex]::Matches($declaration.Groups['value'].Value, '(?<size>[0-9]+(?:\.[0-9]+)?)px', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
            [double]::Parse($size.Groups['size'].Value, [Globalization.CultureInfo]::InvariantCulture)
        }
    }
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
$index = if (Test-Path -LiteralPath $indexPath) { Get-Content -LiteralPath $indexPath -Raw } else { '' }
$plainContent = [System.Net.WebUtility]::HtmlDecode($content)
$all = "$content`n$css`n$js"

# La portada pública y el cargador deben compartir una versión para evitar servir una guía antigua desde caché.
$versionMatch = [regex]::Match($index, 'remora-guia-2026\.css\?v=(?<version>[A-Za-z0-9._-]+)')
Assert-True -Condition $versionMatch.Success -Message 'El CSS de la portada pública necesita una versión de caché.'
$assetVersion = if ($versionMatch.Success) { $versionMatch.Groups['version'].Value } else { '' }
Assert-True -Condition ($assetVersion -match '^\d{8}-\d+$') -Message 'La versión de caché debe seguir el formato AAAAMMDD-revisión.'
Assert-Contains $index "remora-guia-cargador.js?v=$assetVersion" 'El cargador público no usa la misma versión que el CSS.'
Assert-Contains $js "remora-guia-contenido.html?v=$assetVersion" 'El cargador no solicita el contenido con la versión pública actual.'

# Cuatro pestañas principales y mejora progresiva.
foreach ($id in @('descubre', 'mapas', 'territorio', 'directorio', 'personalidades')) {
    Assert-Contains $content "data-guide-tab=`"$id`"" "Falta el botón principal $id."
    Assert-Contains $content "data-guide-panel=`"$id`"" "Falta el panel principal $id."
    Assert-Contains $content "href=`"#$id`"" "Falta el enlace directo #$id."
}
Assert-True -Condition (([regex]::Matches($content, 'data-guide-tab="')).Count -eq 5) -Message 'Debe haber exactamente cinco pestañas principales.'
Assert-NotContains $content 'data-guide-panel="descubre" hidden' 'Los paneles no deben salir ocultos en el HTML sin JavaScript.'

# Portada, índice visual y accesos rápidos.
Assert-Contains $css 'https://i68.servimg.com/u/f68/20/65/25/08/alex-v10.jpg' 'La portada no usa la cabecera aprobada.'
Assert-Contains $content 'https://i86.servimg.com/u/f86/20/65/24/37/image15.png' 'Henri no usa el nuevo retrato aprobado.'
Assert-True -Condition ($content -match '(?is)<section[^>]+data-guide-panel="mapas".*?https://i\.servimg\.com/u/f68/20/65/25/08/ubicac10\.png.*?https://i96\.servimg\.com/u/f96/20/26/52/08/mapa-r10\.jpg.*?</section>') -Message 'La pestaña Mapas debe reunir el mapa regional y el territorial.'
Assert-True -Condition ($content -match 'href="https://anamnesis\.foroactivo\.com/"[^>]*>\s*(?:<[^>]+>)*\s*Índice del foro') -Message 'Falta el botón directo al índice del foro.'
Assert-True -Condition (([regex]::Matches($content, 'class="[^" ]*rm-index-link\b')).Count -eq 5) -Message 'El índice visual debe tener exactamente cinco accesos principales.'
Assert-True -Condition (([regex]::Matches($content, 'data-open-district="')).Count -eq 6) -Message 'El índice visual debe tener exactamente seis accesos de distrito.'
Assert-True -Condition (([regex]::Matches($content, 'data-map-zoom')).Count -eq 2) -Message 'Los dos mapas deben poder ampliarse al pulsarlos.'
Assert-True -Condition ($content -match 'id="rmMapViewer"[^>]+role="dialog"[^>]+aria-modal="true"') -Message 'Falta el visor accesible para ampliar los mapas.'
Assert-Contains $content 'id="rmMapViewerImage"' 'Falta la imagen ampliada del visor de mapas.'
Assert-Contains $content 'data-close-map-viewer' 'Falta el botón para cerrar el visor de mapas.'
foreach ($districtId in @('distrito-centro', 'distrito-portuario', 'distrito-universitario', 'distrito-bellrose', 'distrito-costero', 'distrito-eastbrooke')) {
    Assert-Contains $content "id=`"$districtId`"" "Falta el destino de navegación $districtId."
}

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
Assert-True -Condition ($content -match '(?is)<h3>Eastbrooke</h3>.*?alrededor del lago.*?departamentos modernos y exclusivos.*?más buscadas') -Message 'Eastbrooke debe conservar su crecimiento residencial exclusivo alrededor del lago.'

foreach ($guideUrl in @(
    'https://anamnesis.foroactivo.com/t809-vida-cotidiana-y-cultura-de-remora',
    'https://anamnesis.foroactivo.com/t808-sistema-educativo-y-formacion',
    'https://anamnesis.foroactivo.com/t807-guia-gastronomica-de-remora'
)) {
    Assert-Contains $content $guideUrl "Falta el enlace complementario $guideUrl"
}

# El calendario debe ser visual y conservar las seis fechas canónicas.
$calendarMatch = [regex]::Match($content, '(?is)<div class="rm-calendar">(?<body>.*?)</div></section>')
Assert-True -Condition $calendarMatch.Success -Message 'No se encontró el calendario de Rémora.'
if ($calendarMatch.Success) {
    $calendarMarkup = $calendarMatch.Groups['body'].Value
    Assert-True -Condition (([regex]::Matches($calendarMarkup, '<article\b')).Count -eq 6) -Message 'El calendario debe conservar exactamente seis celebraciones.'
    Assert-True -Condition (([regex]::Matches($calendarMarkup, '<img\b[^>]+loading="lazy"')).Count -eq 6) -Message 'Cada celebración debe llevar una imagen con carga diferida.'
}
foreach ($calendarImage in @(
    'https://i86.servimg.com/u/f86/20/65/24/37/josh-h10.jpg',
    'https://i86.servimg.com/u/f86/20/65/24/37/pexels12.jpg',
    'https://i86.servimg.com/u/f86/20/65/24/37/pexels11.jpg',
    'https://i86.servimg.com/u/f86/20/65/24/37/richar10.jpg',
    'https://images.pexels.com/photos/5555853/pexels-photo-5555853.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400',
    'https://i86.servimg.com/u/f86/20/65/24/37/adrien10.jpg'
)) {
    Assert-Contains $content $calendarImage "Falta la imagen de calendario aprobada: $calendarImage"
}

# Los seis distritos recuperan la explicación extensa de la guía anterior.
foreach ($districtId in @('distrito-centro', 'distrito-portuario', 'distrito-universitario', 'distrito-bellrose', 'distrito-costero', 'distrito-eastbrooke')) {
    $districtCardMatch = [regex]::Match($content, '(?is)<article\s+id="' + [regex]::Escape($districtId) + '"\s+class="rm-district-card">(?<body>.*?)</article>')
    Assert-True -Condition $districtCardMatch.Success -Message "No se encontró la tarjeta extensa $districtId."
    if ($districtCardMatch.Success) {
        foreach ($heading in @('Zonas', 'Vivienda', 'Negocios', 'Vida diaria', 'Seguridad', 'Para rolear')) {
            Assert-True -Condition ($districtCardMatch.Groups['body'].Value -match '<dt>\s*' + [regex]::Escape($heading) + '\s*</dt>') -Message "El distrito $districtId no explica '$heading'."
        }
    }
}

# Todas las comunidades deben tener una imagen horizontal identificable.
$communityMatch = [regex]::Match($content, '(?is)<div class="rm-community-grid">(?<body>.*?)</div></section>')
Assert-True -Condition $communityMatch.Success -Message 'No se encontró el directorio de comunidades.'
if ($communityMatch.Success) {
    $communityMarkup = $communityMatch.Groups['body'].Value
    Assert-True -Condition (([regex]::Matches($communityMarkup, '<article\b')).Count -eq 7) -Message 'Deben permanecer exactamente siete comunidades.'
    Assert-True -Condition (([regex]::Matches($communityMarkup, '<img\b[^>]+loading="lazy"')).Count -eq 7) -Message 'Cada comunidad debe llevar una imagen con carga diferida.'
    Assert-True -Condition (([regex]::Matches($communityMarkup, '(?i)<img\b[^>]+alt="[^"]*(pueblo|aldea|comunidad|puerto)[^"]*"')).Count -eq 7) -Message 'Cada imagen comunitaria debe describir un pueblo, aldea, comunidad o puerto reconocible.'
}
foreach ($communityImage in @(
    'https://images.pexels.com/photos/24536586/pexels-photo-24536586.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400',
    'https://images.pexels.com/photos/26655391/pexels-photo-26655391.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400',
    'https://images.pexels.com/photos/36325239/pexels-photo-36325239.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400',
    'https://images.pexels.com/photos/33468272/pexels-photo-33468272.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400',
    'https://images.pexels.com/photos/14280800/pexels-photo-14280800.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400',
    'https://images.pexels.com/photos/33894429/pexels-photo-33894429.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400',
    'https://images.pexels.com/photos/33157599/pexels-photo-33157599.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400'
)) {
    Assert-Contains $content $communityImage "Falta la imagen comunitaria aprobada: $communityImage"
}

$removedCanon = @(
    'Tratado de Saint Orla', 'Daymark PR & Events',
    'Harold Pike', 'Celeste Armand', 'Mara Venn',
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
    'Meridian Advisory', 'Scaredy Cat', 'Sweet Nothings', 'Hotel Rêverie',
    'Arcilla & Sal', 'Bastión Viejo', 'Botica del Istmo', 'Casa Oliva',
    'Costa Norte', 'Dulce de Barrio', 'El Dedal', 'Foto Estuario',
    'Galería Entre Líneas', 'June & Co.', 'La Bicicletería', 'La Espiga',
    'La Rosa de los Vientos', 'La Última Llave', 'Lavandería El Faro',
    'Mirador de Monte Kearney', 'Needle & Groove', 'Papel de Invierno',
    'Recinto Ferial de Eastbrooke', 'Tinta y Matriz', 'Vivero Bellrose',
    'Mercado de la Lonja', 'Mirador del Istmo', 'The Rémora Ledger',
    'El Cormorán'
)
foreach ($term in $requiredDirectory) { Assert-Contains $plainContent $term "Falta entrada de directorio: $term" }

$cards = [regex]::Matches($content, '(?is)<article\b(?=[^>]*class="[^"]*\brm-place\b)[^>]*>.*?</article>')
Assert-True -Condition ($cards.Count -eq 74) -Message "El directorio debe contener exactamente 74 tarjetas; encontradas: $($cards.Count)."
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

foreach ($name in $requiredDirectory) {
    $escapedName = [regex]::Escape($name.Replace('&', '&amp;'))
    $matches = @($cards | Where-Object { $_.Value -match "(?is)<h3[^>]*>\s*$escapedName\s*</h3>" })
    Assert-True -Condition ($matches.Count -eq 1) -Message "El directorio debe contener una sola tarjeta para '$name'; encontradas: $($matches.Count)."
}
Assert-True -Condition ($content -match '(?is)<h3>El Astillero</h3>.*?pista de hielo') -Message 'El Astillero debe ser la pista de hielo permanente, no el pub.'
Assert-True -Condition ($content -match '(?is)<h3>El Cormorán</h3>.*?pub') -Message 'El Cormorán debe conservarse como pub de Eastbrooke.'
Assert-True -Condition ($content -match '(?is)<article(?=[^>]*data-district="centro")[^>]*>(?:(?!</article>).)*?<h3>Finch &amp; Blooms</h3>(?:(?!</article>).)*?<span class="rm-place-location">Centro Histórico</span>') -Message 'Finch & Blooms debe ubicarse y filtrarse en el Centro Histórico.'

$expectedCredits = @(
    @{ Place = 'The Open Door'; Role = 'owner'; Person = 'Gabriel Hughes' },
    @{ Place = 'The Bluebell'; Role = 'owner'; Person = 'Louise H. Marlowe' },
    @{ Place = 'The Bluebell'; Role = 'staff'; Person = 'Jerry Beaumont' },
    @{ Place = 'Sweet Nothings'; Role = 'owner'; Person = 'Sophie Hart' },
    @{ Place = "Leroy's"; Role = 'owner'; Person = 'Nathaniel Hatch' },
    @{ Place = 'Tándem'; Role = 'owner'; Person = 'Thomas Huxley' },
    @{ Place = 'Twenty Four'; Role = 'staff'; Person = 'Isaac Raine' },
    @{ Place = 'Twenty Four'; Role = 'staff'; Person = 'Kevin' },
    @{ Place = 'Greylock Technologies'; Role = 'owner'; Person = 'Laurence Black' },
    @{ Place = 'Flowers of Hope Foundation'; Role = 'director'; Person = 'Cora Valcourt' },
    @{ Place = 'Giddeon &amp; Burke Law Firm'; Role = 'owner'; Person = 'Elena Burke' },
    @{ Place = 'Giddeon &amp; Burke Law Firm'; Role = 'owner'; Person = 'Arielle Martin' },
    @{ Place = 'Northline Architecture'; Role = 'owner'; Person = 'Desmond y Gwen' },
    @{ Place = 'Northline Architecture'; Role = 'staff'; Person = 'Vincent, Kabir y Laísa' },
    @{ Place = 'Meridian Advisory'; Role = 'staff'; Person = 'Alistair' },
    @{ Place = 'Chaudhary PR &amp; Events'; Role = 'owner'; Person = 'Priya Chaudhary' },
    @{ Place = 'Finch &amp; Blooms'; Role = 'owner'; Person = 'August T. Finch' },
    @{ Place = 'Roselise House'; Role = 'owner'; Person = 'Graham Whitlock' },
    @{ Place = 'Roselise House'; Role = 'staff'; Person = 'Jonathan Whitlock' },
    @{ Place = 'Clínica veterinaria de Alexander Harald'; Role = 'owner'; Person = 'Alexander Harald' },
    @{ Place = 'Taller mecánico de Daniel Hale'; Role = 'owner'; Person = 'Daniel Hale' }
)
$placesWithCredits = @($expectedCredits | ForEach-Object { $_.Place } | Select-Object -Unique)

foreach ($card in $cards) {
    $markup = $card.Value
    $nameMatch = [regex]::Match($markup, '(?is)<h3[^>]*>(.*?)</h3>')
    $name = if ($nameMatch.Success) { ([regex]::Replace($nameMatch.Groups[1].Value, '<[^>]+>', '')).Trim() } else { 'sin nombre' }
    Assert-True -Condition (([regex]::Matches($markup, 'class="rm-place-meta"')).Count -eq 1) -Message "La tarjeta '$name' debe tener un contenedor de metadatos."
    Assert-True -Condition (([regex]::Matches($markup, 'class="rm-place-location"')).Count -eq 1) -Message "La tarjeta '$name' debe tener exactamente una ubicación independiente."
    if ($name -notin $placesWithCredits) {
        Assert-True -Condition ($markup -notmatch 'class="rm-place-credit"') -Message "La tarjeta '$name' muestra responsables no confirmados."
    }
}

foreach ($expectedCredit in $expectedCredits) {
    $matchingCard = $cards | Where-Object { $_.Value -match "(?is)<h3[^>]*>\s*$([regex]::Escape($expectedCredit.Place))\s*</h3>" } | Select-Object -First 1
    Assert-True -Condition ($null -ne $matchingCard) -Message "No se encontró la tarjeta '$($expectedCredit.Place)' para comprobar sus responsables."
    if ($null -ne $matchingCard) {
        $creditPattern = '(?is)<span\s+class="rm-place-credit"\s+data-credit-role="' + [regex]::Escape($expectedCredit.Role) + '"[^>]*>.*?' + [regex]::Escape($expectedCredit.Person) + '.*?</span>'
        Assert-True -Condition ($matchingCard.Value -match $creditPattern) -Message "La tarjeta '$($expectedCredit.Place)' debe mostrar a '$($expectedCredit.Person)' con función '$($expectedCredit.Role)'."
    }
}

foreach ($expected in @(
    @{ Name = 'Flowers of Hope Foundation'; Category = 'empresas' },
    @{ Name = 'Twenty Four'; Category = 'compras' }
)) {
    $matchingCard = $cards | Where-Object { $_.Value -match "(?is)<h3[^>]*>\s*$([regex]::Escape($expected.Name))\s*</h3>" } | Select-Object -First 1
    Assert-True ($null -ne $matchingCard) "No se encontró la tarjeta '$($expected.Name)' para comprobar su categoría."
    if ($null -ne $matchingCard) {
        Assert-True ($matchingCard.Value -match "data-category=`"$($expected.Category)`"") "La tarjeta '$($expected.Name)' debe pertenecer a la categoría '$($expected.Category)'."
    }
}

# Personalidades comunitarias.
foreach ($npc in @('Malcolm Bellamy', 'Sophie Hart', 'Jerry Beaumont', 'Harold Ashcroft', 'Henri Cartwright', 'Helena March', 'Milo Granger', 'Elias Vane', 'Kevin')) {
    Assert-Contains $content $npc "Falta la personalidad $npc."
}
Assert-True -Condition (([regex]::Matches($content, 'class="[^"]*rm-npc-card\b')).Count -eq 9) -Message 'Debe haber exactamente nueve tarjetas de personalidades.'
Assert-CssRuleContains $css '#rmGuide .rm-npc-card > img' 'height: 330px' 'Todos los retratos de personalidades deben compartir una altura de 330px.'
Assert-True -Condition ($content -match '(?is)<img[^>]+class="rm-npc-photo-henri"[^>]+alt="Henri Cartwright"') -Message 'El retrato de Henri debe tener su ajuste de encuadre propio.'
Assert-Contains $css '.rm-npc-photo-henri { transform: scale(1.1); object-position: center 18%; }' 'Falta acercar y subir el retrato de Henri para ocultar el marco blanco.'
foreach ($portrait in @(
    @{ Class = 'rm-npc-photo-jerry'; Alt = 'Jerry Beaumont'; Position = 'center 42%' },
    @{ Class = 'rm-npc-photo-kevin'; Alt = 'Kevin'; Position = 'center 32%' },
    @{ Class = 'rm-npc-photo-milo'; Alt = 'Milo Granger'; Position = 'center 18%' }
)) {
    Assert-True -Condition ($content -match "(?is)<img[^>]+class=`"$($portrait.Class)`"[^>]+alt=`"$([regex]::Escape($portrait.Alt))`"") -Message "El retrato de $($portrait.Alt) debe tener su ajuste de encuadre propio."
    Assert-Contains $css ".$($portrait.Class) { height: 330px; object-fit: cover; object-position: $($portrait.Position); transform: none; }" "Falta estabilizar el encuadre del retrato de $($portrait.Alt)."
}

# Mapas, archivos, paleta y retratos.
foreach ($asset in @('elias-vane.jpg')) {
    Assert-Contains $content $asset "Falta la referencia al recurso $asset."
    Assert-True (Test-Path -LiteralPath (Join-Path $Root "assets\$asset")) "Falta el recurso local assets/$asset."
}
Assert-Contains $content 'https://i.servimg.com/u/f68/20/65/25/08/ubicac10.png' 'Falta el mapa regional original de Rémora en Europa.'
Assert-NotContains $content 'mapa-remora-regional.png' 'La guía todavía referencia el mapa regional generado que sustituyó al original.'
Assert-Contains $content 'https://i96.servimg.com/u/f96/20/26/52/08/mapa-r10.jpg' 'Falta el mapa territorial definitivo proporcionado por la administración.'
Assert-NotContains $content 'mapa-remora-territorial-hires.png' 'La guía todavía referencia el mapa territorial local anterior.'
Assert-NotContains $content 'mapa-remora-territorial-urbano-v3.png' 'La guía todavía referencia el nombre técnico del mapa urbano anterior.'
Assert-Contains $content 'https://images.pexels.com/photos/37519550/pexels-photo-37519550.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1600' 'El Distrito Costero no conserva su imagen original.'
Assert-Contains $content 'https://images.pexels.com/photos/30433829/pexels-photo-30433829.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1600' 'Eastbrooke no conserva su imagen original.'
Assert-Contains $content 'https://images.pexels.com/photos/17792676/pexels-photo-17792676.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400' 'El Instituto Saint Maren no conserva su imagen original.'
Assert-Contains $content 'https://images.pexels.com/photos/7429591/pexels-photo-7429591.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400' 'Bolos del Lago debe mostrar una bolera, no un arcade.'
Assert-Contains $content 'https://images.pexels.com/photos/40749408/pexels-photo-40749408.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400' 'Segunda Vida no conserva su imagen original.'
Assert-Contains $content 'https://images.pexels.com/photos/37435112/pexels-photo-37435112.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400' 'Ferretería del Puerto no conserva su imagen original.'
Assert-Contains $content 'https://images.pexels.com/photos/40727399/pexels-photo-40727399.jpeg?auto=compress&amp;cs=tinysrgb&amp;w=1400' 'Atelier Moreau debe mostrar una joyería y no una oficina.'
Assert-Contains $content 'https://images.unsplash.com/photo-1517751243320-0cc45ec82da7?auto=format&amp;fit=crop&amp;w=1200&amp;q=82' 'El Mirador del Monte Kearney necesita una imagen costera del Atlántico norte.'
Assert-NotContains $css 'min-height: 335px' 'Las tarjetas de distrito todavía fuerzan una altura excesiva.'
Assert-Contains $css '.rm-place-location::before' 'Falta el icono de ubicación en los metadatos del directorio.'
foreach ($selector in @('#rmGuide .rm-map-panel-grid', '#rmGuide .rm-visual-index', '#rmGuide .rm-index-link', '#rmGuide .rm-district-jump', '#rmGuide .rm-map-viewer')) {
    Assert-Contains $css $selector "Falta el estilo visual para $selector."
}
Assert-CssFontAtLeast $css '#rmGuide .rm-guide-tab' 12 'Las pestañas principales deben usar al menos 12px en todos los puntos de quiebre.'
Assert-CssFontAtLeast $css '#rmGuide .rm-button' 12 'Los botones principales deben usar al menos 12px.'
Assert-CssFontAtLeast $css '#rmGuide .rm-filter-group button' 12 'Los filtros del directorio deben usar al menos 12px.'
foreach ($fontRule in @(
    @{ Selector = '#rmGuide .rm-fact-grid span'; Minimum = 12; Message = 'Los datos de idioma, moneda, gobierno y conexiones deben usar al menos 12px.' },
    @{ Selector = '#rmGuide .rm-intro-grid > div:first-child > p:not(.rm-eyebrow)'; Minimum = 13; Message = 'La introducción debe usar al menos 13px.' },
    @{ Selector = '#rmGuide .rm-section-head > p'; Minimum = 13; Message = 'Las introducciones de sección deben usar al menos 13px.' },
    @{ Selector = '#rmGuide .rm-history-grid p, #rmGuide .rm-card p, #rmGuide .rm-sector-grid p, #rmGuide .rm-transit-grid p'; Minimum = 13; Message = 'La historia y los textos informativos de Rémora deben usar al menos 13px.' },
    @{ Selector = '#rmGuide .rm-note p'; Minimum = 13; Message = 'Las notas destacadas deben usar al menos 13px.' },
    @{ Selector = '#rmGuide .rm-calendar time'; Minimum = 12; Message = 'Las fechas del calendario deben usar al menos 12px.' },
    @{ Selector = '#rmGuide .rm-calendar p'; Minimum = 13; Message = 'Las descripciones del calendario deben usar al menos 13px.' },
    @{ Selector = '#rmGuide .rm-map-card figcaption span'; Minimum = 12; Message = 'Las etiquetas de los mapas deben usar al menos 12px.' },
    @{ Selector = '#rmGuide .rm-map-card figcaption p'; Minimum = 13; Message = 'Las descripciones de los mapas deben usar al menos 13px.' },
    @{ Selector = '#rmGuide .rm-district-card > div > span'; Minimum = 12; Message = 'Las etiquetas económicas de los distritos deben usar al menos 12px.' },
    @{ Selector = '#rmGuide .rm-district-card p'; Minimum = 13; Message = 'Las descripciones de distritos deben usar al menos 13px.' },
    @{ Selector = '#rmGuide .rm-district-card dt'; Minimum = 12; Message = 'Los encabezados de detalle distrital deben usar al menos 12px.' },
    @{ Selector = '#rmGuide .rm-district-card dd'; Minimum = 12; Message = 'Los detalles distritales deben usar al menos 12px.' },
    @{ Selector = '#rmGuide .rm-community-grid span'; Minimum = 12; Message = 'Las etiquetas de comunidades deben usar al menos 12px.' },
    @{ Selector = '#rmGuide .rm-community-grid p'; Minimum = 13; Message = 'Las descripciones de comunidades deben usar al menos 13px.' },
    @{ Selector = '#rmGuide .rm-landmark-grid p'; Minimum = 13; Message = 'Las descripciones de lugares distintivos deben usar al menos 13px.' },
    @{ Selector = '#rmGuide .rm-directory-notice b'; Minimum = 12; Message = 'El título del aviso colaborativo debe usar al menos 12px.' },
    @{ Selector = '#rmGuide .rm-directory-notice p'; Minimum = 13; Message = 'El aviso colaborativo debe usar al menos 13px.' },
    @{ Selector = '#rmGuide .rm-tag'; Minimum = 12; Message = 'Las etiquetas del directorio deben usar al menos 12px.' },
    @{ Selector = '#rmGuide .rm-place-description'; Minimum = 13; Message = 'Las descripciones del directorio deben usar al menos 13px.' },
    @{ Selector = '#rmGuide .rm-place-location'; Minimum = 12; Message = 'Las ubicaciones del directorio deben usar al menos 12px.' },
    @{ Selector = '#rmGuide .rm-place-credit'; Minimum = 12; Message = 'Los responsables del directorio deben usar al menos 12px.' },
    @{ Selector = '#rmGuide .rm-place-credit b'; Minimum = 12; Message = 'Las funciones de los responsables deben usar al menos 12px.' }
)) {
    Assert-CssFontAtLeast $css $fontRule.Selector $fontRule.Minimum $fontRule.Message
}
Assert-CssFontAtLeast $css '#rmGuide .rm-npc-card span' 12 'Las etiquetas de personalidades deben usar al menos 12px.'
Assert-CssFontAtLeast $css '#rmGuide .rm-npc-card p' 13 'Las descripciones de personalidades deben usar al menos 13px.'
Assert-CssFontAtLeast $css '#rmGuide .rm-npc-card small' 12 'Las notas de personalidades deben usar al menos 12px.'
$declaredFontSizes = @(Get-DeclaredFontPixelSizes $css)
Assert-True -Condition ($declaredFontSizes.Count -gt 0 -and @($declaredFontSizes | Where-Object { $_ -lt 12 }).Count -eq 0) -Message 'Ningún texto de la guía debe declarar un tamaño menor de 12px.'
$fontParserFixture = @(Get-DeclaredFontPixelSizes '#a { font: 600 11px/1.4 Cinzel, serif; } #b { font-size: clamp(10px, 2vw, 14px); }')
Assert-True -Condition (@($fontParserFixture | Where-Object { $_ -lt 12 }).Count -eq 2) -Message 'La prueba tipográfica debe detectar tamaños menores de 12px tanto en font shorthand como en clamp().'
Assert-CssRuleContains $css '#rmGuide .rm-district-card > img' 'min-height: 0' 'Las imágenes verticales de los distritos deben poder recortarse sin imponer su altura natural.'
Assert-CssRuleContains $css '#rmGuide .rm-district-card > img' 'object-fit: cover' 'Las imágenes de distrito deben llenar su marco sin deformarse.'
Assert-CssRuleContains $css '#rmGuide .rm-calendar img' 'object-fit: cover' 'Las imágenes del calendario deben tener recorte uniforme.'
Assert-CssRuleContains $css '#rmGuide .rm-community-grid img' 'object-fit: cover' 'Las imágenes de comunidades deben tener recorte uniforme.'
Assert-CssRuleContains $css '#rmGuide .rm-directory-notice' '#F1F3EA' 'El aviso colaborativo necesita un fondo salvia claro.'
Assert-CssRuleContains $css '#rmGuide .rm-npc-card p' 'text-align: justify' 'Las descripciones de personalidades deben estar justificadas.'
Assert-CssRuleContains $css '#rmGuide .rm-npc-card p' 'line-height: 1.58' 'Las descripciones de personalidades necesitan un interlineado más compacto.'
Assert-CssRuleContains $css '#rmGuide .rm-npc-card small' 'text-align: justify' 'Las notas de personalidades deben estar justificadas.'
Assert-CssRuleContains $css '#rmGuide .rm-map-card a' 'height: auto' 'Los mapas de Territorio no deben usar una altura fija que los recorte.'
Assert-CssRuleContains $css '#rmGuide .rm-map-card img' 'object-fit: contain' 'Los mapas de Territorio deben mostrarse completos.'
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
foreach ($fn in @('normalizeText', 'resolveDistrictTarget', 'resolveMapZoomSource', 'activateGuideTab', 'openMapViewer', 'closeMapViewer', 'applyDirectoryFilters', 'initRemoraGuide')) {
    Assert-Contains $js "function $fn" "Falta la función JavaScript $fn."
}
foreach ($token in @('ArrowLeft', 'ArrowRight', 'Home', 'End', 'hashchange', 'localStorage')) {
    Assert-Contains $js $token "Falta comportamiento JavaScript: $token"
}
foreach ($token in @('[data-open-district]', '[data-map-zoom]', 'scrollIntoView', 'Escape', 'rmMapViewer', 'data-close-map-viewer')) {
    Assert-Contains $js $token "Falta comportamiento de navegación visual: $token"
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
