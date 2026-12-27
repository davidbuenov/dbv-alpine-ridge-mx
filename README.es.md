<p align="center"><a href="https://davidbuenov.github.io/dbv-alpine-ridge-mx/"><img src="docs/images/og.jpg" alt="DBV Alpine Ridge MX" width="820"></a></p>

# DBV Alpine Ridge MX

[English](README.md) · **Español**

Motocross alpino para Fortnite, de uno a cuatro jugadores, hecho con **UEFN y Verse**. Todas las pistas se generan por código: la misma semilla da siempre la misma etapa.

**[Página del juego, con un generador de pistas interactivo](https://davidbuenov.github.io/dbv-alpine-ridge-mx/)** · [Vídeo del juego](https://youtu.be/qfwjL0gmIA8) · [Copa completa a dos jugadores](https://youtu.be/CndPeWqPeRA) · [Manual para jugadores (PDF)](docs/manual/Alpine-Ridge-MX-Guide-ES-Player.pdf) · [Manual para desarrolladores (PDF)](docs/manual/Alpine-Ridge-MX-Guide-ES-Dev.pdf)

> **[Jugar en Fortnite](https://www.fortnite.com/@davidbuenov/2324-6614-2329)** · Código de la isla: `2324-6614-2329` <!-- ISLAND-CODE -->

## El juego

- 9 estilos de etapa, desde Ski Jumping hasta Trials Alpino 2.5D con cámara lateral y el Bosque Alpino, y Arcade Mix, que los encadena todos.
- 4 copas que cambian los trazados de cada estilo y un modo Freestyle sin fin.
- Nitro recargable, cinco trucos aéreos que se encadenan, mejoras para la moto y seis pilotos con ventajas propias.
- En multijugador, cada copa es un campeonato por puntos con clasificación general, y la copa o el modo se eligen por votación.
- Medallas, récords personales y progreso guardado entre sesiones.
- Banda sonora original de ocho temas. Se juega en 18 idiomas, según el de tu Fortnite (traducciones hechas con ayuda de IA, sin revisión de hablantes nativos).

## El código

Los diez archivos Verse del juego están en [`verse/AlpineMX`](verse/AlpineMX):

| Archivo | Qué hace |
| --- | --- |
| [`spline_math.verse`](verse/AlpineMX/spline_math.verse) | Splines Catmull-Rom, azar determinista y construcción de cada sector de pista |
| [`track_generator_component.verse`](verse/AlpineMX/track_generator_component.verse) | Componente de Scene Graph que coloca la pista, los soportes y los obstáculos |
| [`race_manager_component.verse`](verse/AlpineMX/race_manager_component.verse) | La carrera: motos, checkpoints, caídas, nitro, trucos, cámaras y multijugador |
| [`progression_state.verse`](verse/AlpineMX/progression_state.verse) | Monedas, mejoras, pilotos, copas y medallas persistentes |
| [`race_hud.verse`](verse/AlpineMX/race_hud.verse) | HUD en directo, avisos del copiloto y tarjeta de victoria |
| [`garage_ui.verse`](verse/AlpineMX/garage_ui.verse) | Menú en carrera |
| [`front_end_ui.verse`](verse/AlpineMX/front_end_ui.verse) | Portada, pantalla de bienvenida, galerías y créditos |
| [`championship.verse`](verse/AlpineMX/championship.verse) | Campeonato multijugador: puntos por etapa, general y tarjeta de votación |
| [`standings_ui.verse`](verse/AlpineMX/standings_ui.verse) | Tabla general y torre de tiempos en directo |
| [`loc_text.verse`](verse/AlpineMX/loc_text.verse) | Textos traducibles, con el inglés como origen |

También está [`zz_welcome_test.verse`](verse/AlpineMX/zz_welcome_test.verse), un interruptor de pruebas de la pantalla de bienvenida, que está desactivado.

Un buen punto de partida es `GenerateAlpineTrackWithMode`, en `spline_math.verse`.

### Qué no está aquí

Este repositorio contiene el código fuente, no el proyecto completo de UEFN. Faltan el mapa, los modelos, los materiales, las texturas y la configuración de los dispositivos, así que **no compila por sí solo**. Para reutilizar un archivo, cambia las rutas `/davidbuenov@fortnite.com/UEFNBootcampVerseProject/...` de sus líneas `using` por las de tu proyecto y aporta los recursos que usa. Uno de ellos, `T_WinnerTrophy`, viene de la carpeta `Dia4`, que pertenece a los ejercicios del bootcamp.

## Organización

- `verse/AlpineMX`: el código del juego.
- `manual`: fuentes Typst del manual, en español e inglés.
- `docs`: la página web, servida con GitHub Pages.
- `tools/verse_to_js.py`: convierte el generador real de Verse a JavaScript para la web. Hay que ejecutarlo de nuevo si cambia `spline_math.verse`.

## Créditos

Creado por David Bueno Vallejo y David Bueno Carmona durante el bootcamp profesional de UEFN 2026, con la ayuda de [DBV Unreal AI](https://github.com/davidbuenov/dbv-unreal-ai) y [dbv-specs-ops](https://github.com/davidbuenov/dbv-specs-ops). La banda sonora se generó con Gemini y el modelo del gorila con Tripo.

## Licencia

El código se publica con [licencia MIT](LICENSE). Las ilustraciones, la música, el logotipo y las capturas quedan fuera de esa licencia.

Este proyecto no está patrocinado, respaldado ni administrado por Epic Games, Inc. Fortnite, Unreal Engine y UEFN son marcas de Epic Games, Inc.
