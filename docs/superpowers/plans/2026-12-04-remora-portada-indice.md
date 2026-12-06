# Portada e índice visual de Rémora — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Incorporar la nueva cabecera y el retrato de Henri, crear una pestaña amplia para los mapas y convertir la entrada de la ciudad en una navegación visual, legible y con acceso directo al foro y a los seis distritos.

**Architecture:** La guía amplía su navegación a cinco paneles y conserva el cargador actual. El HTML añade una pestaña exclusiva para los dos mapas y accesos declarativos mediante `data-open-guide-tab` y `data-open-district`; el JavaScript abre Territorio y desplaza la tarjeta seleccionada. El CSS mantiene la paleta y el diseño editorial, pero aumenta la tipografía de todos los botones y crea un índice responsive sin dependencias externas.

**Tech Stack:** HTML, CSS, JavaScript ES5 compatible con Foroactivo, PowerShell para comprobaciones de contenido y Node.js `assert` para comportamiento puro.

**Spec:** `docs/superpowers/specs/2026-12-04-remora-portada-indice-design.md`

## Global Constraints

- La cabecera usa exactamente `https://i68.servimg.com/u/f68/20/65/25/08/alex-v10.jpg`.
- Henri usa exactamente `https://i86.servimg.com/u/f86/20/65/24/37/image15.png`.
- El mapa territorial continúa siendo `https://i96.servimg.com/u/f96/20/26/52/08/mapa-r10.jpg` y vive junto al mapa regional en el panel `mapas`.
- El botón «Índice del foro» apunta directamente a `https://anamnesis.foroactivo.com/`, sin parámetros.
- No se añaden bibliotecas de iconos, dependencias ni cambios de canon.
- Las cinco pestañas principales —`descubre`, `mapas`, `territorio`, `directorio` y `personalidades`— son las únicas con `role="tab"` y `data-guide-tab`.
- Los botones y pestañas de texto no usan tamaños inferiores a `10px` en ningún punto de quiebre.
- Las tarjetas NPC usan descripciones de al menos `12.5px`, notas inferiores de al menos `10.5px` y etiquetas de al menos `9px`.
- Los mapas regional y territorial viven en el panel `mapas`, se muestran completos con `object-fit: contain` y no usan una altura fija que recorte la imagen.
- Los dos mapas ampliables usan `[data-map-zoom]` y abren un visor accesible; sin JavaScript conservan su enlace directo a la imagen.

## Review Focus

- JavaScript desactivado: los mapas, el enlace del foro y los destinos del índice siguen siendo visibles y los paneles no salen ocultos en el HTML.
- Distrito desconocido: el resolutor devuelve una cadena vacía y no intenta desplazar un elemento inexistente.
- Anchos de 980, 720 y 520 px: el índice se reorganiza sin desbordar la página y los textos de los controles siguen en `10px` o más.
- URL externa: el enlace al foro no contiene `chatgpt`, `openai`, `utm_*` ni otros parámetros.
- Compatibilidad de navegación: los accesos visuales no aumentan el conteo de cinco pestañas ARIA ni rompen las flechas de teclado de la barra superior.

---

### Task 1: Recursos, mapa e índice visual de portada

**Files:**
- Modify: `tests/verify-remora-guide.ps1`
- Modify: `remora/remora-guia-contenido.html:3-21`
- Modify: `remora/remora-guia-contenido.html:119-127`

**Interfaces:**
- Consumes: `data-open-guide-tab` ya gestionado por `initRemoraGuide()`.
- Produces: el panel `mapas`, `.rm-map-panel-grid`, `.rm-visual-index`, cinco `.rm-index-link`, seis `[data-open-district]`, seis IDs `distrito-*`, dos `[data-map-zoom]`, `#rmMapViewer` y el enlace directo al foro.

- [x] **Step 1: Escribir pruebas de contenido que todavía fallen**

Añadir aserciones para las dos nuevas imágenes, el panel `mapas` con los dos mapas, el enlace exacto del foro, cinco accesos `.rm-index-link`, seis accesos `data-open-district`, seis tarjetas con IDs de distrito, dos enlaces `[data-map-zoom]` y el contenedor `#rmMapViewer`. Confirmar que `data-guide-tab` aparece exactamente cinco veces.

- [x] **Step 2: Ejecutar la prueba y verificar RED**

Run: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Expected: FAIL porque faltan la nueva cabecera, el retrato de Henri, el índice visual y los accesos de distrito.

- [x] **Step 3: Actualizar recursos y añadir el índice declarativo**

Cambiar el `src` de Henri; usar la nueva URL en el fondo de `.rm-hero`; añadir el botón «Índice del foro» a `.rm-actions`; insertar el índice visual al comienzo de `#descubre .rm-panel-body`; añadir iconos SVG decorativos con `aria-hidden="true"`; crear el panel `mapas` con el mapa regional y territorial; dar IDs únicos `distrito-centro`, `distrito-portuario`, `distrito-universitario`, `distrito-bellrose`, `distrito-costero` y `distrito-eastbrooke` a las seis tarjetas; marcar los dos enlaces de mapa con `data-map-zoom` y añadir `#rmMapViewer` oculto con imagen y botón de cierre.

- [x] **Step 4: Ejecutar la prueba y verificar GREEN**

Run: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Expected: PASS con exactamente cinco pestañas principales, cinco accesos visuales y seis accesos de distrito.

- [x] **Step 5: Commit**

```bash
git add tests/verify-remora-guide.ps1 remora/remora-guia-contenido.html
git commit -m "feat: añade portada e indice visual de Remora"
```

### Task 2: Navegación directa a los distritos

**Files:**
- Modify: `tests/remora-guide-js.test.js`
- Modify: `tests/verify-remora-guide.ps1`
- Modify: `remora/remora-guia-cargador.js`

**Interfaces:**
- Consumes: `[data-open-district]` y los IDs `distrito-*` de Task 1.
- Produces: `resolveDistrictTarget(id: string, validIds: string[]) -> string`, `resolveMapZoomSource(href: string, imageSrc: string) -> string`, el manejador de distritos y el visor de mapas.

- [x] **Step 1: Escribir las pruebas puras que todavía fallen**

En `tests/remora-guide-js.test.js`, afirmar que `resolveDistrictTarget('distrito-costero', validIds)` devuelve `distrito-costero` y que un valor desconocido devuelve `''`; afirmar también que `resolveMapZoomSource()` prefiere el `href`, usa el `src` como respaldo y devuelve `''` si faltan ambos. En PowerShell, exigir los manejadores de `[data-open-district]` y `[data-map-zoom]`, `scrollIntoView`, Escape y el cierre del visor.

- [x] **Step 2: Ejecutar ambas pruebas y verificar RED**

Run: `node tests/remora-guide-js.test.js`

Run: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Expected: FAIL porque `resolveDistrictTarget` y el manejador todavía no existen.

- [x] **Step 3: Implementar el resolutor y el manejador**

Definir `resolveDistrictTarget(id, validIds)` y `resolveMapZoomSource(href, imageSrc)` junto a `resolveGuideTabId`, exportarlos en la API y registrar los clics de `[data-open-district]` en `initRemoraGuide()`. El manejador activa `territorio`, actualiza el hash a `#territorio` y desplaza la tarjeta válida con `scrollIntoView({ behavior: 'smooth', block: 'start' })`; un destino inválido no desplaza nada. Registrar `[data-map-zoom]` para abrir `#rmMapViewer`, conservar el `href` como respaldo y cerrar el visor mediante botón, Escape o fondo exterior.

- [x] **Step 4: Ejecutar ambas pruebas y verificar GREEN**

Run: `node tests/remora-guide-js.test.js`

Run: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Expected: PASS para navegación principal, filtros y distritos.

- [x] **Step 5: Commit**

```bash
git add tests/remora-guide-js.test.js tests/verify-remora-guide.ps1 remora/remora-guia-cargador.js
git commit -m "feat: enlaza el indice con los distritos"
```

### Task 3: Diseño responsive y legibilidad de los controles

**Files:**
- Modify: `tests/verify-remora-guide.ps1`
- Modify: `remora/remora-guia-2026.css:79-143`
- Modify: `remora/remora-guia-2026.css:196-320`

**Interfaces:**
- Consumes: clases `.rm-map-panel-grid`, `.rm-visual-index`, `.rm-index-link` y `[data-open-district]` de Task 1.
- Produces: cuadrícula visual responsive, iconografía consistente y tamaños mínimos de `10px` para pestañas y botones.

- [x] **Step 1: Escribir pruebas CSS que todavía fallen**

Exigir reglas para `.rm-map-panel-grid`, `.rm-visual-index`, `.rm-index-link`, `.rm-district-jump` y `.rm-map-viewer`; comprobar que `.rm-guide-tab`, `.rm-button` y `.rm-filter-group button` declaran `font-size` de al menos `10px`, incluida la regla móvil de `.rm-guide-tab`. Comprobar que `.rm-map-card img` usa `object-fit: contain` y altura automática para conservar los mapas completos. Exigir tamaños mínimos de `12.5px` para `.rm-npc-card p`, `10.5px` para `.rm-npc-card small` y `9px` para `.rm-npc-card span`.

- [x] **Step 2: Ejecutar la prueba y verificar RED**

Run: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Expected: FAIL por estilos ausentes y tamaños actuales de `7.5px`, `7px`, `6.5px` y `6.5px` en móvil.

- [x] **Step 3: Implementar los estilos de escritorio y móvil**

Usar la nueva cabecera como `background` de `.rm-hero`; mostrar completos los dos mapas del panel `mapas` con `object-fit: contain` y altura automática; diseñar `.rm-map-viewer` como una capa fija con la imagen limitada al viewport; mostrar los cinco accesos en una cuadrícula y los distritos como pestañas compactas; aumentar `.rm-guide-tab` a `11px`, `.rm-button` a `10px`, filtros a `10px` y la variante móvil de pestañas a `10px`; llevar las descripciones NPC a `13px`, sus notas a `11px` y sus etiquetas a `9px`. Mantener estados `hover`, `focus-visible`, tema oscuro y los puntos de quiebre de 980, 720 y 520 px.

- [x] **Step 4: Ejecutar toda la suite y verificar GREEN**

Run: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Run: `node tests/remora-guide-js.test.js`

Expected: PASS sin pérdida de canon, imágenes, pestañas, filtros ni navegación.

- [x] **Step 5: Commit**

```bash
git add tests/verify-remora-guide.ps1 remora/remora-guia-2026.css
git commit -m "style: mejora indice y botones de Remora"
```

### Task 4: Regeneración, verificación y publicación

**Files:**
- Generate: `../../outputs/GUIA-REMORA-COMPLETA.html`
- Generate: `../../outputs/GUIA-REMORA-PARA-FORO.html`
- Generate: `../../outputs/GUIA-REMORA-CODIGO-FINAL.txt`
- Verify: `tests/verify-generated-output.ps1`

**Interfaces:**
- Consumes: HTML, CSS y JavaScript terminados de Tasks 1–3.
- Produces: archivos finales para copiar en Foroactivo y versión sincronizada en GitHub Pages.

- [x] **Step 1: Regenerar los tres entregables**

Run from workspace root: `powershell -NoProfile -ExecutionPolicy Bypass -File work/build-remora-integral.ps1`

Expected: se imprimen las rutas de la versión completa y la versión para Foroactivo sin errores.

- [x] **Step 2: Ejecutar toda la verificación**

Run from repository: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Run from repository: `node tests/remora-guide-js.test.js`

Run from repository: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-generated-output.ps1 -OutputRoot '..\..\outputs'`

Expected: PASS en los tres comandos.

- [x] **Step 3: Revisar la salida a 980, 720 y 520 px**

Comprobar que los mapas no se deforman en su pestaña propia, el índice no desborda, los seis distritos siguen accesibles, el enlace al foro abre la URL directa y ningún botón vuelve a usar texto inferior a `10px`. Si la infraestructura de vista previa no está disponible, registrar el límite y conservar la verificación automatizada.

- [x] **Step 4: Sincronizar solo los archivos de producción**

Publicar `remora/remora-guia-contenido.html`, `remora/remora-guia-2026.css`, `remora/remora-guia-cargador.js` y `remora/index.html` en `anamnesisrol/anamnesis-assets`, sin añadir archivos de planificación. La portada, el código para Foroactivo y el cargador comparten un parámetro de versión estable para impedir que GitHub Pages conserve una guía anterior en caché.

- [x] **Step 5: Verificar la versión publicada**

Confirmar en `https://anamnesisrol.github.io/anamnesis-assets/remora/` la nueva cabecera, el retrato de Henri, la pestaña de mapas, el botón del foro y el patrón `data-open-district`.

- [x] **Step 6: Commit final**

```bash
git add docs tests remora
git commit -m "feat: publica portada e indice visual de Remora"
```
