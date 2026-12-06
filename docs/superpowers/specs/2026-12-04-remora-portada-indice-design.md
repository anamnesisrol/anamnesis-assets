# Portada e índice visual de Rémora

## Intención

Hacer que la entrada de la guía sea más visual y fácil de recorrer, sin abandonar el diseño editorial actual ni convertir la navegación en una barra saturada.

## Cambios aprobados

- Sustituir la imagen de Henri Cartwright por `https://i86.servimg.com/u/f86/20/65/24/37/image15.png`.
- Usar `https://i68.servimg.com/u/f68/20/65/25/08/alex-v10.jpg` como nueva imagen de cabecera.
- Mantener «Descubre Rémora» como la entrada e índice de la ciudad.
- Crear una pestaña independiente «Mapas» para el mapa regional y el mapa territorial, con suficiente ancho para sus rótulos y leyendas.
- Mostrar completos ambos mapas, sin recortar la península, sus rótulos ni sus leyendas.
- Al pulsar cualquier mapa, abrirlo en un visor grande sobre la página para poder leer los rótulos y la leyenda; el enlace directo a la imagen queda como respaldo si JavaScript no carga.
- Añadir un índice visual con iconos para las cinco secciones principales.
- Añadir seis accesos para los distritos. Cada acceso abrirá la pestaña «Distritos y territorio» y llevará a la tarjeta del distrito elegido.
- Añadir un botón «Índice del foro» enlazado directamente a `https://anamnesis.foroactivo.com/`, sin parámetros ni referencias añadidas.
- Aumentar la fuente de todos los controles interactivos: pestañas principales, botones de portada, accesos del índice, distritos y filtros del directorio. El tamaño normal no será inferior a 10 px; los controles principales se acercarán a 11–12 px.
- Aumentar también la tipografía de las tarjetas de personalidades: descripciones en torno a 12.5–13 px, notas inferiores en 10.5–11 px y etiquetas en 9–10 px.

## Estructura elegida

La barra superior tendrá cinco pestañas principales —ciudad, mapas, territorio, directorio y personalidades— además del cambio de tema. Debajo de la cabecera aparecerá el índice visual con accesos a esas secciones y a los seis distritos. Los mapas disponen de un panel propio y no compiten por espacio con el texto de la ciudad o las tarjetas de territorio.

## Comportamiento

- Los cinco accesos principales reutilizarán el sistema de pestañas existente.
- Los accesos de distrito reutilizarán la pestaña de territorio y desplazarán la página hasta la tarjeta correspondiente.
- Los enlaces del foro serán enlaces normales y funcionarán aunque JavaScript no cargue.
- En móvil, los accesos se reorganizarán en dos columnas o en una fila horizontal desplazable según el ancho disponible.

## Límites

- No se alteran el canon, las descripciones, los mapas definitivos ni el resto de imágenes.
- No se incorporan bibliotecas de iconos externas: la iconografía será ligera y compatible con Foroactivo.
- No se convierte el mapa en un sistema de puntos interactivos; seguirá siendo una imagen ampliable y legible.
- Los mapas del panel propio usan ajuste `contain` y altura automática; las fotografías de lugares conservan su recorte editorial.
- El visor puede cerrarse con un botón, con la tecla Escape o pulsando el fondo exterior.

## Enfoques considerados

1. **Índice visual bajo la cabecera — elegido:** claro, atractivo y adaptable a móvil.
2. **Todos los accesos en la barra superior:** descartado porque volvería a apelmazar la navegación.
3. **Mapa como índice interactivo:** descartado porque depende demasiado de rótulos pequeños y añade complejidad sin mejorar el uso en Foroactivo.
