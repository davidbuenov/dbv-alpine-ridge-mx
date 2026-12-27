# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

Primero, jugadores de Fortnite que deciden si prueban la isla. Después, más abajo en la página, quien quiere saber cómo está hecho: creadores de UEFN y Verse.

## Product Purpose

La web presenta DBV Alpine Ridge MX, una isla de motocross alpino para Fortnite de 1 a 4 jugadores. Tiene éxito si el visitante juega la isla, lee el manual o da a conocer el juego (ver el vídeo, compartirlo). El código abierto es un contenido de la página, no su objetivo principal.

## Positioning

Ninguna pista está dibujada a mano: el juego la construye con código Verse a partir de una semilla. La web lo demuestra con un generador de pistas interactivo que usa ese mismo código convertido a JavaScript.

## Operating Context

- Página estática en `docs/`, publicada con GitHub Pages desde `main`, en español (`docs/index.html`) e inglés (`docs/en/index.html`).
- El proyecto de UEFN es el origen; este repositorio es la copia publicada. Cada versión del juego actualiza versión, novedades, líneas de código, manual en PDF y README.
- `docs/assets/track-generator.js` se genera con `python tools/verse_to_js.py`; no se edita a mano.
- Los botones «Jugar» y el vídeo se configuran en `docs/assets/config.js`.

## Capabilities and Constraints

- Sin paso de compilación ni dependencias externas; fuentes alojadas en el propio sitio. YouTube solo se carga al pulsar el vídeo.
- Parte de la web está escrita a mano y no sale del Verse, como la fórmula del tiempo de medalla (`docs/assets/site.js`).
- Sin decidir: la web anuncia +6 % de velocidad para Overtaker y Alpine Ace, pero el manual dice que todavía no tiene efecto.

## Brand Commitments

- Nombre: DBV Alpine Ridge MX. Autores: David Bueno Vallejo y David Bueno Carmona.
- Identidad actual que se conserva: logotipo, colores marino, hielo y ámbar, fuentes Kanit y Barlow.
- Las páginas en español e inglés van siempre a la par.
- El código es MIT; las ilustraciones, la música, el logotipo y las capturas quedan fuera de esa licencia.

## Evidence on Hand

- Capturas e ilustraciones en `docs/images/`, ocho temas en `docs/music/`, cuatro manuales en `docs/manual/`.
- Tres vídeos en YouTube (entrega del bootcamp, copa completa a dos jugadores y tráiler) y código de isla `2324-6614-2329`.
- No hay testimonios, cifras de jugadores, valoraciones ni prensa; no se deben inventar.

## Product Principles

1. Jugar es la acción principal y está siempre a mano.
2. Solo datos reales: lo no probado o no revisado se dice.
3. Enseñar el juego y su generador antes que describirlo.
4. Lo técnico va después de lo que necesita un jugador.
5. Mantener el aviso de que el proyecto no está patrocinado ni respaldado por Epic Games.

## Accessibility & Inclusion

No se ha fijado un estándar. La página ya cuida el uso con teclado, el foco visible, el enlace para saltar al contenido y la preferencia de movimiento reducido.
