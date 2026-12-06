# Rémora Directory Restoration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restaurar todo el directorio canonizado, sustituir las imágenes incoherentes de comunidades y hacer legible el contenido general.

**Architecture:** La guía mantiene su HTML/CSS/JS actual. El inventario se amplía con tarjetas compatibles con los filtros existentes; las fotografías se reemplazan en el bloque de comunidades y el contrato tipográfico se protege desde las pruebas.

**Tech Stack:** HTML, CSS, JavaScript y PowerShell.

**Spec:** `docs/superpowers/specs/2026-12-05-remora-directorio-completo-design.md`

## Global Constraints

- No eliminar ningún negocio o lugar de la guía anterior, el generador o el directorio actual.
- No usar imágenes generadas con IA.
- Mantener cinco pestañas, filtros, mapas y diseño visual aprobados.
- Párrafos principales a 13px; información secundaria y controles a 12px.
- URLs sin referencias a ChatGPT u OpenAI.

## Review Focus

- Nombres duplicados o perdidos al unir tres inventarios.
- El Astillero y El Cormorán deben quedar como lugares distintos.
- Tarjetas nuevas deben responder a búsqueda, categoría y distrito.
- Las siete fotos deben mostrar pueblos y no interiores o transporte urbano.
- El aumento tipográfico no debe crear texto recortado.

---

### Task 1: Contrato del inventario

**Files:**
- Modify: `tests/verify-remora-guide.ps1`
- Modify: `remora/remora-guia-contenido.html`

**Interfaces:**
- Consumes: estructura `.rm-place` y filtros `data-category`/`data-district`.
- Produces: una tarjeta única por nombre canonizado.

- [ ] Añadir assertions fallidas para los 25 lugares recuperados y la separación El Astillero/El Cormorán.
- [ ] Ejecutar `tests/verify-remora-guide.ps1` y confirmar el fallo por ausencias.
- [ ] Añadir las tarjetas con nombre, imagen del generador, descripción, categoría, distrito y etiqueta.
- [ ] Ejecutar la prueba hasta que el inventario pase sin duplicados.
- [ ] Commit.

### Task 2: Comunidades con fotografías de pueblos

**Files:**
- Modify: `tests/verify-remora-guide.ps1`
- Modify: `remora/remora-guia-contenido.html`

**Interfaces:**
- Consumes: siete tarjetas `.rm-community-grid article`.
- Produces: siete URLs Pexels y textos alternativos descriptivos.

- [ ] Añadir assertions fallidas para las siete URLs y la ausencia de las fotos sustituidas.
- [ ] Ejecutar la prueba y confirmar el fallo.
- [ ] Sustituir las siete imágenes y sus textos alternativos.
- [ ] Ejecutar la prueba hasta obtener PASS.
- [ ] Commit.

### Task 3: Escala tipográfica real

**Files:**
- Modify: `tests/verify-remora-guide.ps1`
- Modify: `remora/remora-guia-2026.css`

**Interfaces:**
- Consumes: selectores actuales de párrafos, metadatos y controles.
- Produces: piso global de 12px y cuerpo principal de 13px.

- [ ] Cambiar la prueba global a 12px y añadir assertions de 13px para párrafos principales.
- [ ] Ejecutar la prueba y confirmar el fallo.
- [ ] Ajustar CSS y alturas mínimas de tarjetas sin ocultar contenido.
- [ ] Ejecutar guía y comportamiento JavaScript hasta PASS.
- [ ] Commit.

### Task 4: Entregables y caché

**Files:**
- Modify: `remora/index.html`
- Modify: `remora/remora-guia-cargador.js`
- Regenerate: `outputs/GUIA-REMORA-COMPLETA.html`
- Regenerate: `outputs/GUIA-REMORA-PARA-FORO.html`
- Regenerate: `outputs/GUIA-REMORA-CODIGO-FINAL.txt`

**Interfaces:**
- Consumes: HTML/CSS/JS finalizados.
- Produces: publicación con versión de caché sincronizada.

- [ ] Incrementar la versión de caché en índice y cargador.
- [ ] Ejecutar `work/build-remora-integral.ps1`.
- [ ] Ejecutar las 3 suites y `git diff --check`.
- [ ] Revisar inventario completo y solicitar revisión independiente.
- [ ] Commit final.
