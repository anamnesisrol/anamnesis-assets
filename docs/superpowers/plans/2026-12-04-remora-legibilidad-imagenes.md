# Rémora Legibility and Images Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Improve the Rémora guide's readability and visual rhythm, restore detailed district lore, and add approved real photographs to the calendar and communities.

**Architecture:** Keep the existing five-tab HTML/CSS/JavaScript structure. Extend only the content markup and scoped `#rmGuide` styles, then regenerate the two distributable outputs with the repository's existing scripts and invalidate the public asset cache.

**Tech Stack:** Static HTML, scoped CSS, vanilla JavaScript, PowerShell contract tests, Node.js behavior tests.

**Spec:** `docs/superpowers/specs/2026-12-04-remora-legibilidad-imagenes-design.md`

## Global Constraints

- Informative text in the affected cards, captions, metadata and notices is at least 11 px at every breakpoint.
- Preserve the two approved map images and their current layout; change map typography only.
- Preserve the five tabs, 49 directory cards, nine NPC cards, directory filters and map viewer behavior.
- Use only the approved real-photo URLs recorded in the spec; do not generate images.
- Preserve the no-peach palette and do not add ChatGPT/OpenAI references to URLs.
- Keep the Foroactivo loader fragment under 30 000 characters.

## Review Focus

- Vertical district sources must fill a horizontal frame without stretching or leaving dead space.
- Long district copy must remain balanced beside the image and collapse cleanly to one column below 720 px.
- Remote calendar/community photos must have meaningful `alt` text and lazy loading.
- Metadata at 11 px must not overflow four-column directory cards at desktop widths.
- Cache versions must match across public index, loader and generated Foroactivo output.

---

### Task 1: Pin the new visual and content contract

**Files:**
- Modify: `tests/verify-remora-guide.ps1`

**Interfaces:**
- Consumes: Existing `Assert-Contains`, `Assert-CssFontAtLeast` and `Assert-CssRuleContains` helpers.
- Produces: Contract checks for calendar/community images, detailed district fields, typography floors, crop rules, notice emphasis and justified NPC copy.

- [ ] **Step 1: Add failing assertions for the approved content**

Add checks for six calendar images, seven community images, six district cards containing `Zonas`, `Vivienda`, `Negocios`, `Vida diaria`, `Seguridad` and `Para rolear`, and the exact approved URLs from the spec.

- [ ] **Step 2: Add failing assertions for the approved CSS**

Require at least 11 px for fact values, calendar text, map captions, district terms/descriptions, community copy, notice copy, directory descriptions/metadata and NPC notes; require `object-fit: cover`, the pale-sage notice background and justified NPC paragraphs/notes.

- [ ] **Step 3: Run the guide contract and confirm it fails for the missing work**

Run: `powershell -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1`

Expected: FAIL only on the newly added requirements.

### Task 2: Restore district depth and add the approved imagery

**Files:**
- Modify: `remora/remora-guia-contenido.html`

**Interfaces:**
- Consumes: The approved URL mapping and district canon in the spec.
- Produces: Six image-backed calendar cards, seven image-backed community cards and six expanded district cards using stable class names for CSS/tests.

- [ ] **Step 1: Add the six calendar photographs**

Insert one lazy-loaded `<img>` with descriptive `alt` text into every existing calendar article, preserving all dates and copy.

- [ ] **Step 2: Expand all six district cards**

Rewrite each card's supporting `<dl>` to include the six fixed headings `Zonas`, `Vivienda`, `Negocios`, `Vida diaria`, `Seguridad` and `Para rolear`, using the canon in the spec and the user's conversational voice.

- [ ] **Step 3: Add the seven community photographs**

Insert one lazy-loaded image per community using the approved generator mapping, preserving the existing descriptions and community count.

- [ ] **Step 4: Run the content contract**

Run: `powershell -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1`

Expected: Image/count/canon assertions pass; CSS assertions remain failing.

### Task 3: Apply the typography and layout corrections

**Files:**
- Modify: `remora/remora-guia-2026.css`

**Interfaces:**
- Consumes: The markup and stable classes produced by Task 2.
- Produces: Equal-height visual cards, 11 px informative typography, emphasized notice and justified NPC copy at all breakpoints.

- [ ] **Step 1: Style calendar and community images**

Use fixed horizontal media frames with `object-fit: cover`, three/two/one-column responsive grids where appropriate, and equal card structure.

- [ ] **Step 2: Correct district card proportions**

Keep alternating desktop placement, crop all district images with `object-fit: cover`, balance the expanded six-field details, and use a fixed 240–260 px media height on the single-column mobile layout.

- [ ] **Step 3: Enforce the approved typography floors**

Raise affected fact, calendar, map, district, community, notice, directory and control selectors to at least 11 px without shrinking them again inside media queries.

- [ ] **Step 4: Emphasize the directory notice and refine NPC text**

Apply a pale-sage background to `.rm-directory-notice`; justify NPC paragraphs and notes and set their line heights to approximately 1.58.

- [ ] **Step 5: Run the guide and JavaScript tests**

Run: `powershell -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1`

Run: `node tests/remora-guide-js.test.js`

Expected: Both PASS.

### Task 4: Regenerate, inspect and publish distributable files

**Files:**
- Modify: `remora/index.html`
- Modify: `remora/remora-guia-cargador.js`
- Modify: `outputs/GUIA-REMORA-COMPLETA.html`
- Modify: `outputs/GUIA-REMORA-PARA-FORO.html`
- Modify: `outputs/GUIA-REMORA-CODIGO-FINAL.txt`

**Interfaces:**
- Consumes: Final guide HTML/CSS/JS from Tasks 2–3 and the existing output-generation workflow.
- Produces: Cache-safe public page and copy-ready Foroactivo code.

- [ ] **Step 1: Bump the shared cache version**

Change `20261204-1` to `20261204-2` in the public index and loader references.

- [ ] **Step 2: Regenerate the standalone and Foroactivo outputs**

Use the repository's existing generation commands/scripts; do not hand-maintain divergent copies.

- [ ] **Step 3: Run all automated verification**

Run: `powershell -ExecutionPolicy Bypass -File tests/verify-remora-guide.ps1`

Run: `node tests/remora-guide-js.test.js`

Run: `powershell -ExecutionPolicy Bypass -File tests/verify-generated-output.ps1`

Expected: All PASS and the Foroactivo fragment remains under 30 000 characters.

- [ ] **Step 4: Perform responsive visual QA**

Open the local standalone guide at desktop, tablet and mobile widths. Verify the first tab, map captions, all six district cards, all seven communities, the directory notice/cards and all nine NPC cards; confirm no horizontal overflow or cropped maps.

- [ ] **Step 5: Review the final diff and working tree**

Confirm only the planned guide, tests, plan/spec and generated output files changed, and that no approved image or map was replaced unintentionally.
