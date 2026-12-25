// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 3: HUD, Audio/VFX y Niveles
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(3, "Ciclo de Etapa, HUD, Audio/VFX y Dificultad", estado: "Completado", modulos: ("HUD", "Minimapa Nativo", "Audio/VFX", "Dificultad", "Copas"))

#objetivo[
  Describir una etapa de principio a fin, los tres modos de HUD, el sonido y los efectos, y cómo crece la dificultad por nivel y por copa.
]

== Una Etapa, Paso a Paso

+ *Elegir*: En la portada, «JUGAR» inicia Arcade Mix con la copa activa. En «MODOS DE JUEGO» y «COPAS» puedes elegir otra cosa.
+ *Preparar*: Al empezar cada etapa hay una cuenta atrás de 5 s. Aún puedes cambiar de moto y de piloto.
+ *Salir*: El tiempo empieza al cruzar el arco `SALIDA`, al final de la plataforma.
+ *Correr*: Supera los cuatro checkpoints (`40 + 5 × Nivel` Monedas y `+28%` de Nitro cada uno), encadena trucos (#kbd("Click Der") / #kbd("L2")) y usa el Nitro (#kbd("Q") / #kbd("B / ○")).
+ *Caer*: Una caída suma `+1 FALLO` y unos 3 s de penalización, y te devuelve al último checkpoint sobre la moto, a unos 35 km/h. La mejora de Control reduce la penalización. En el Bosque Alpino también cuenta salirse del camino más de 2,2 s.
+ *Llegar*: Para que cuenten los arcos hay que ir en moto y a la altura de la pista. Al cruzar `META` ves la medalla, el tiempo, las monedas y tu puesto en los récords.
+ *Seguir*: En una copa pasas a la etapa siguiente. Después de la novena sale el *resumen de la copa* y se abre el menú de copas. En un modo suelto subes de nivel sin final.

== Tres Modos de HUD

Se cambian con #kbd("Cruceta ↑") o la tecla de inventario, y también en el menú en carrera. La elección se guarda.

#tabla(
  (0.8fr, 3fr),
  [*Modo*], [*Qué muestra*],
  [Mínimo], [Solo el tiempo y el turbo.],
  [Normal], [Lo anterior más fallos y medalla posible, progreso hasta la meta, posición y avisos cortos del copiloto. Las teclas solo salen antes de la salida.],
  [Completo], [Toda la información: piloto, moto, monedas, puntos de trucos y ayuda de controles.],
)

La esquina superior derecha queda libre para el *minimapa*, con los cuatro checkpoints y la meta.

#figura("hud_radar_codriver.svg", [Esquema del HUD completo: tiempo, fallos y medalla a la izquierda; progreso, copiloto y combo en el centro; Turbo Nitro abajo y minimapa a la derecha.])

== Sonido y Efectos

Los botones de *música* y *SFX*, en la portada y en el menú en carrera, pasan por `OFF`, `MIN`, `MED` y `MAX`. `MED` es el valor inicial y la elección se guarda por jugador.

#tabla(
  (1.3fr, 2.9fr),
  [*Elemento*], [*Cuándo suena o aparece*],
  [Banda sonora], [Ocho canciones originales y *Elec Altitude*. Las cuatro primeras pistas son gratis; el resto se desbloquea con monedas.],
  [Efectos de sonido], [Checkpoint, Nitro, aterrizaje de truco, fallo y victoria.],
  [Meta], [Fuegos artificiales y confeti sobre el arco.],
  [Checkpoints y aterrizajes], [Chispas en el arco y polvo donde aterrizas.],
  [Nieve], [Nevada delante del piloto en las etapas de nieve.],
  [Piloto], [Chispas naranjas con el Nitro, brillo helado sobre nieve y destello dorado al conseguir algo.],
)

#nota-dev(titulo: "Un dispositivo por volumen")[
  Verse no puede cambiar el volumen de un dispositivo de audio, así que cada sonido tiene tres, uno por volumen: 8 canciones, la radio y 5 efectos suman *42 dispositivos de audio*. Los originales hacen de `MED` y las copias terminan en `_MIN` y `_MAX`. `race_manager_component.verse` elige cuál suena para cada jugador. Los 5 `vfx_spawner_device` y las 3 auras siguen en `Gameplay/Phase4`.
]

== Cómo Crece la Dificultad

La dificultad sube con el nivel hasta el 6 (`LevelFactor`, de `0.0` a `1.0`) en la Copa Clásica:

- *Pista*: de `9.0 m` a `6.9 m` de ancho. *Puentes*: de `5.0 m` a `3.2 m`.
- *Curvas*: de `13 m` a `32 m` de desplazamiento lateral, con más peralte.
- *Saltos*: rampas de `2.6 m` a `4.9 m` y huecos más largos.

Las otras copas empiezan 1, 2 y 3 niveles por delante, con pista más estrecha y medallas más exigentes (capítulo 5).

#tabla(
  (0.5fr, 1.5fr, 2.2fr),
  [*Etapa*], [*Modo y superficie*], [*Reto principal*],
  [*1*], [`CRESTA ALPINA` (tierra)], [Pista ancha, gran salto, horquilla, puente y whoops.],
  [*2*], [`SKI JUMPING ALPINO` (nieve)], [Rampas gigantes y torre de 85 m. Puntúan la distancia y el aterrizaje. Terminarla *desbloquea la Sport Bike gratis*.],
  [*3*], [`TRIALS ALPINO 2.5D` (madera y acero)], [Cámara lateral, troncos, looping y obstáculos móviles. Lo importante es no fallar.],
  [*4*], [`GRAND PRIX ALPINO` (asfalto)], [Chicanes, puentes y rampas a máxima velocidad.],
  [*5*], [`DESCENSO GLACIAR` (nieve)], [Bajada rápida, saltos encadenados y bifurcación con atajo.],
  [*6*], [`PUERTO DE MONTAÑA` (asfalto)], [Horquillas peraltadas y subidas técnicas.],
  [*7*], [`PUENTES DEL ABISMO` (grava y cedro)], [Puentes estrechos sobre el valle.],
  [*8*], [`CAÑÓN DE WHOOPS` (nieve o tierra)], [Olas seguidas que piden ritmo con el gas.],
  [*9*], [`BOSQUE ALPINO` (camino de tierra)], [No salirte del camino entre los árboles, los puentes y los saltos.],
)

#consejo[
  Si buscas el Platino, corre primero sin fallos y mejora el tiempo después: un solo fallo ya lo impide.
]
