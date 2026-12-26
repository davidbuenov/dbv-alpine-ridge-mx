---
name: DBV Alpine Ridge MX
description: Web del juego, con el aire de una carrera nocturna alpina.
colors:
  navy-950: "#070d22"
  navy-900: "#0b1433"
  navy-800: "#122050"
  navy-700: "#1d3070"
  line: "#2b4188"
  ice: "#a9dcff"
  ice-dim: "#a6b9e2"
  snow: "#f2f7fd"
  snow-line: "#c3d3e8"
  ink: "#0b1433"
  ink-dim: "#43527d"
  amber: "#ffb020"
  amber-hi: "#ffc859"
typography:
  display:
    fontFamily: "Kanit, sans-serif"
    fontSize: "clamp(2rem, 4.6vw, 3.4rem)"
    fontWeight: 700
    lineHeight: 1.08
    letterSpacing: "-0.015em"
  title:
    fontFamily: "Kanit, sans-serif"
    fontSize: "1.35rem"
    fontWeight: 700
    lineHeight: 1.08
  body:
    fontFamily: "Barlow, sans-serif"
    fontSize: "1.0625rem"
    fontWeight: 400
    lineHeight: 1.6
  code:
    fontFamily: "ui-monospace, Cascadia Code, Consolas, monospace"
    fontSize: "0.92em"
    lineHeight: 1.5
rounded:
  sm: "6px"
  md: "10px"
  lg: "16px"
spacing:
  grid-gap: "20px"
  block: "40px"
  section: "clamp(72px, 10vw, 128px)"
components:
  button-primary:
    backgroundColor: "{colors.amber}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
    padding: "12px 26px"
    height: "52px"
  button-primary-hover:
    backgroundColor: "{colors.amber-hi}"
  button-line:
    textColor: "#ffffff"
    rounded: "{rounded.md}"
    padding: "12px 26px"
  panel:
    backgroundColor: "{colors.navy-900}"
    rounded: "{rounded.lg}"
---

# Design System: DBV Alpine Ridge MX

## Overview

**Creative North Star: "Carrera nocturna alpina"**

Noche de competición en la montaña: fondo azul marino, hielo para la información y ámbar, como un foco de pista, para la acción. Las capturas e ilustraciones del juego ponen el color; la interfaz las enmarca.

Los controles deben sentirse juguetones, propios de un videojuego de carreras. Es la dirección elegida para los próximos cambios: hoy los botones son sobrios en forma y movimiento (suben 2 px al pasar el ratón).

**Key Characteristics:**
- Fondo marino con secciones alternas de nieve.
- Ámbar reservado para actuar y destacar.
- Titulares grandes en Kanit, texto en Barlow.
- Profundidad por capas de color.
- El perfil de montaña como remate de la portada.

## Colors

Marino, hielo y ámbar, tomados del logotipo.

### Primary
- **Ámbar de foco** (amber, amber-hi): botón principal, foco de teclado, selección de texto y cifras destacadas.

### Secondary
- **Hielo** (ice): enlaces y borde del botón secundario.

### Neutral
- **Marinos** (navy-950, 900, 800, 700 y line): página, paneles, separadores y bordes.
- **Nieve** (snow, snow-line): texto sobre marino y fondo de las secciones claras.
- **Textos atenuados** (ice-dim sobre marino, ink-dim sobre nieve).

Cada modo de juego tiene además un color propio (`--c`) en el punto y el borde de su pestaña.

### Named Rules
**La regla del foco.** El ámbar señala lo que se puede pulsar o lo que gana; no decora fondos.

## Typography

**Display Font:** Kanit (con sans-serif)
**Body Font:** Barlow (con sans-serif)

**Character:** Kanit aporta el empuje deportivo; Barlow mantiene legibles tablas y párrafos. Ambas se alojan en el sitio, en pesos 400 y 700. El código usa la monoespaciada del sistema (Cascadia Code o Consolas), solo en bloques de código.

### Hierarchy
- **Display:** encabezados de sección.
- **Title:** encabezados de bloque.
- **Body:** párrafos, con un máximo cercano a 62 caracteres en las entradillas. Las cifras de tablas son tabulares.

## Layout

Columna de hasta 1180 px con margen `clamp(20px, 5vw, 48px)`. Secciones muy separadas y bloques compactos. Por debajo de 960 px las rejillas pasan a una columna y el menú ocupa una segunda fila desplazable; por debajo de 680 px la imagen de portada queda encima del texto.

## Elevation & Depth

Plano: la profundidad sale de superponer marinos. La sombra difusa se reserva para el vídeo, su botón de reproducción y la carátula del disco. La portada usa un degradado para que el texto se lea sobre la imagen.

## Shapes

Esquinas redondeadas: 6 px en teclas, 10 px en botones y controles, 12 a 16 px en imágenes y paneles. La forma propia es el perfil quebrado de montaña.

## Components

### Buttons
- **Primary:** ámbar con texto marino, Kanit 700, al menos 52 px de alto.
- **Secondary:** borde hielo de 2 px sobre marino translúcido.
- **Hover / Focus:** sube 2 px; contorno ámbar de 3 px con separación.

### Cards / Containers
Paneles `navy-900` sin sombra ni borde (modo elegido, campeonato). Las listas se separan con líneas de 1 px `navy-800`.

### Inputs / Fields
Sobre nieve: fondo blanco, borde de 2 px `snow-line`, radio de 10 px.

### Navigation
Barra fija marina; enlaces `ice-dim` que pasan a blanco.

### Teclas
`kbd` con borde inferior de 3 px, como una tecla física. Es intencionado.

## Do's and Don'ts

### Do:
- **Do** usar ámbar para la acción principal de cada bloque.
- **Do** dar respuesta visible y animada a cada control, respetando `prefers-reduced-motion`.
- **Do** mantener iguales las páginas en español e inglés.

### Don't:
- **Don't** añadir sombras a paneles o botones para separarlos.
- **Don't** cargar fuentes ni librerías de fuera del sitio.
- **Don't** poner texto sobre la parte clara de una imagen sin oscurecerla.
