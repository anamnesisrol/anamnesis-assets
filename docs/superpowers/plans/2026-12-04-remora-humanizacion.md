# Humanización integral de la guía de Rémora — Plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Reescribir la guía completa con una voz cercana y útil para rolear, y separar en el directorio la ubicación, la propiedad y el personal sin alterar el canon.

**Architecture:** La guía seguirá siendo HTML estático cargado por `remora-guia-cargador.js`; la estructura nueva se limita al interior de las 49 tarjetas del directorio. El CSS aportará el icono de ubicación y el formato de metadatos sin añadir dependencias ni aumentar innecesariamente el HTML para Foroactivo. Las pruebas automáticas protegerán estructura, canon, filtros y datos confirmados; la calidad de la voz se revisará manualmente contra el documento de diseño y los ejemplos aprobados.

**Tech Stack:** HTML5, CSS3, JavaScript sin dependencias, PowerShell para verificaciones, Node.js para pruebas de comportamiento.

**Spec:** `docs/superpowers/specs/2026-12-04-remora-humanizacion-design.md`

## Global Constraints

- Conservar nombres, fechas, distritos, propietarios, trabajadores, instituciones y hechos ya establecidos.
- No añadir propietarios, empleados, fechas o relaciones que no estén confirmados.
- No cambiar imágenes aprobadas, mapas, categorías confirmadas ni el funcionamiento de filtros y pestañas.
- Las descripciones del directorio tendrán una o dos frases y normalmente entre 25 y 45 palabras.
- Evitar «un espacio que combina», «punto de encuentro», «experiencia única», «para todos los gustos» y fórmulas equivalentes de folleto.
- Mantener el HTML para Foroactivo libre de referencias a ChatGPT, OpenAI y parámetros de atribución relacionados.

## Review Focus

- Una tarjeta sin propietario confirmado debe mostrar ubicación, pero ninguna fila vacía o inventada de propiedad.
- Propietarios, dirección y personal deben conservar funciones distintas; Cora Valcourt es directora de Flowers of Hope, no propietaria.
- Separar los metadatos no debe impedir que el buscador encuentre nombres de propietarios y trabajadores.
- Nombres o funciones largos deben envolver texto sin desbordar las tarjetas en 980, 720 y 520 px.
- La regeneración no debe recuperar mapas obsoletos ni modificar las imágenes restauradas durante esta revisión.

---

### Task 1: Contrato estructural del directorio

**Files:**
- Modify: `tests/verify-remora-guide.ps1:80-145`
- Test: `tests/verify-remora-guide.ps1`

**Interfaces:**
- Consumes: tarjetas `article.rm-place` existentes.
- Produces: contrato HTML con `.rm-place-meta`, `.rm-place-location`, `.rm-place-credit` y `data-credit-role="owner|director|staff"`.

- [x] **Step 1: Añadir las comprobaciones que deben fallar**

Comprobar que las 49 tarjetas tengan exactamente una `.rm-place-location`; que las tarjetas sin personas confirmadas no tengan `.rm-place-credit`; y que los casos confirmados usen funciones exactas. Incluir al menos estos casos literales: Louise H. Marlowe como `owner`, Jerry Beaumont como `staff`, Cora Valcourt como `director`, Laurence Black como `owner`, Gabriel Hughes como `owner`, August T. Finch como `owner`, Graham Whitlock como `owner`, Jonathan Whitlock como `staff`, Alexander Harald como `owner` y Daniel Hale como `owner`.

- [x] **Step 2: Ejecutar la prueba y verificar el fallo esperado**

Run: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Expected: FAIL por ausencia de `.rm-place-meta`, `.rm-place-location` y filas de crédito separadas.

- [x] **Step 3: Añadir una comprobación de búsqueda para metadatos separados**

Extender `tests/remora-guide-js.test.js` con un caso cuyo `data-search` contenga propietario y personal, y comprobar que `applyDirectoryFilters` mantenga visible la tarjeta al buscar cualquiera de esos nombres.

- [x] **Step 4: Ejecutar la prueba JavaScript y verificar el resultado**

Run: `node tests/remora-guide-js.test.js`

Expected: PASS si el contrato actual ya busca en `data-search`; si falla, el mensaje debe identificar el nombre que no se encuentra.

- [x] **Step 5: Commit**

```bash
git add tests/verify-remora-guide.ps1 tests/remora-guide-js.test.js
git commit -m "test: define metadatos del directorio de Remora"
```

### Task 2: Metadatos visuales de las 49 tarjetas

**Files:**
- Modify: `remora/remora-guia-contenido.html:62-112`
- Modify: `remora/remora-guia-2026.css:242-258`
- Test: `tests/verify-remora-guide.ps1`

**Interfaces:**
- Consumes: contrato de clases y roles de Task 1.
- Produces: ubicación con icono CSS y filas independientes de propiedad, dirección o personal.

- [x] **Step 1: Sustituir cada `<small>` combinado por `.rm-place-meta`**

Cada tarjeta tendrá una `.rm-place-location`. Añadir `.rm-place-credit` solamente para datos confirmados. The Bluebell debe mostrar `Centro Histórico`, `Propietaria · Louise H. Marlowe` y `Personal · Jerry Beaumont` en filas distintas.

- [x] **Step 2: Conservar los nombres en `data-search`**

Actualizar los 49 atributos `data-search` para incluir cualquier propietario, director o trabajador que se haya movido fuera de la descripción, sin quitar las palabras de búsqueda existentes.

- [x] **Step 3: Añadir el formato CSS**

Definir `.rm-place-meta`, `.rm-place-location`, `.rm-place-location::before`, `.rm-place-credit` y `.rm-place-credit b`. El icono de ubicación será un único recurso CSS, no un SVG repetido 49 veces. Las filas deben envolver texto y permanecer legibles en los tres puntos de quiebre existentes.

- [x] **Step 4: Ejecutar las comprobaciones estructurales**

Run: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Expected: PASS con 49 ubicaciones y los roles confirmados separados.

- [x] **Step 5: Commit**

```bash
git add remora/remora-guia-contenido.html remora/remora-guia-2026.css
git commit -m "feat: separa ubicacion y responsables del directorio"
```

### Task 3: Humanizar Descubre Rémora y Territorio

**Files:**
- Modify: `remora/remora-guia-contenido.html:16-57`
- Test: `tests/verify-remora-guide.ps1`

**Interfaces:**
- Consumes: canon protegido por `$requiredCanon` y `$removedCanon`.
- Produces: textos reescritos de introducción, historia, gobierno, economía, transporte, educación, calendario, distritos, comunidades y lugares distintivos.

- [x] **Step 1: Ejecutar la prueba canónica antes de editar**

Run: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Expected: PASS; esta salida es la línea base para detectar pérdida de canon.

- [x] **Step 2: Reescribir la pestaña Descubre Rémora**

Conservar todos los hechos y enlaces. Sustituir abstracciones por consecuencias visibles para una escena: horarios, traslados, vivienda, clientela, temporadas, sonidos y costumbres. No convertir economía, gobierno o educación en ensayos más largos.

- [x] **Step 3: Reescribir la pestaña Territorio**

Mantener los seis distritos y siete comunidades. Cada descripción debe distinguir cómo se vive o qué se puede rolear allí; evitar que todas sigan la misma plantilla sintáctica.

- [x] **Step 4: Revisar manualmente contra las restricciones de voz**

Buscar las fórmulas prohibidas del diseño y leer cada bloque preguntando si podría intercambiarse con otra ciudad. Si puede, sustituirlo por un detalle propio de Rémora sin inventar canon nuevo.

- [x] **Step 5: Ejecutar la prueba canónica después de editar**

Run: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Expected: PASS sin pérdida de términos, enlaces, fechas ni mapas.

- [x] **Step 6: Commit**

```bash
git add remora/remora-guia-contenido.html
git commit -m "copy: humaniza ciudad y territorio de Remora"
```

### Task 4: Humanizar Directorio y Personalidades

**Files:**
- Modify: `remora/remora-guia-contenido.html:60-128`
- Test: `tests/verify-remora-guide.ps1`

**Interfaces:**
- Consumes: estructura de metadatos de Task 2 y canon protegido por las pruebas existentes.
- Produces: 49 descripciones de lugares y nueve perfiles NPC revisados con la voz aprobada.

- [ ] **Step 1: Reescribir las 49 descripciones del directorio**

Dar a cada lugar un detalle reconocible y una utilidad para escena. No repetir en la descripción los datos que ya aparecen como ubicación, propietario o personal. The Bluebell seguirá el ejemplo literal del diseño.

- [ ] **Step 2: Revisar las nueve personalidades**

Conservar sus hechos y funciones. Quitar frases de ficha enciclopédica y favorecer detalles que permitan mencionarlos, encontrarlos o hacerlos aparecer en una trama.

- [ ] **Step 3: Comprobar extensión y duplicación manualmente**

Confirmar que cada descripción del directorio tenga una o dos frases, normalmente entre 25 y 45 palabras, y que ninguna pueda trasladarse a otra tarjeta sin perder sentido.

- [ ] **Step 4: Ejecutar las comprobaciones de contenido y comportamiento**

Run: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Expected: PASS con 49 tarjetas y nueve NPC.

Run: `node tests/remora-guide-js.test.js`

Expected: PASS para pestañas, filtros, búsqueda y estado.

- [ ] **Step 5: Commit**

```bash
git add remora/remora-guia-contenido.html
git commit -m "copy: humaniza directorio y personalidades de Remora"
```

### Task 5: Regeneración, revisión visual y publicación

**Files:**
- Generate outside the repository: `../../outputs/GUIA-REMORA-COMPLETA.html`
- Generate outside the repository: `../../outputs/GUIA-REMORA-PARA-FORO.html`
- Generate outside the repository: `../../outputs/GUIA-REMORA-CODIGO-FINAL.txt`
- Test: `tests/verify-generated-output.ps1`

**Interfaces:**
- Consumes: HTML, CSS y JavaScript terminados de Tasks 2–4.
- Produces: vista completa, cargador para Foroactivo y versión publicada en GitHub Pages.

- [ ] **Step 1: Regenerar las salidas**

Run from the workspace root: `powershell -NoProfile -ExecutionPolicy Bypass -File work/build-remora-integral.ps1`

Expected: rutas de `GUIA-REMORA-COMPLETA.html` y `GUIA-REMORA-PARA-FORO.html` sin errores.

- [ ] **Step 2: Ejecutar toda la verificación**

Run from `work/anamnesis-assets`: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1 -Root remora`

Run from `work/anamnesis-assets`: `node tests/remora-guide-js.test.js`

Run from `work/anamnesis-assets`: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/verify-generated-output.ps1 -OutputRoot '..\..\outputs'`

Expected: PASS en los tres comandos.

- [ ] **Step 3: Revisar visualmente escritorio y móvil**

Comprobar las cuatro pestañas, tarjetas largas, iconos de ubicación, metadatos, retrato reencuadrado de Henri, imágenes restauradas y ausencia de desbordes a 980, 720 y 520 px.

- [ ] **Step 4: Publicar solamente los archivos de producción**

Actualizar `remora/remora-guia-contenido.html`, `remora/remora-guia-2026.css`, `remora/remora-guia-cargador.js`, `remora/index.html` y los recursos realmente referenciados. Eliminar del árbol remoto `remora/assets/mapa-remora-regional.png`, ya sustituido por el mapa original de Servimg.

- [ ] **Step 5: Verificar la versión publicada**

Comprobar que `https://anamnesisrol.github.io/anamnesis-assets/remora/` contiene la URL original `ubicac10.png`, el mapa territorial `mapa-r10.jpg` y el nuevo patrón de metadatos.

- [ ] **Step 6: Commit**

```bash
git add docs tests remora
git commit -m "feat: publica guia humanizada de Remora"
```
