// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 0: Visión y Pilares
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(0, "Visión del Juego y Pilares de Diseño", estado: "Completado", modulos: ("Diseño", "Arquitectura", "v0.4.0"))

#objetivo[
  Explicar qué es *DBV Alpine Ridge MX*, qué ofrece la versión *v0.4.0* y cómo ha crecido el proyecto desde la primera fase.
]

== ¿Qué es DBV Alpine Ridge MX?

*DBV Alpine Ridge MX* es un juego de *motocross alpino punto a punto* para Fortnite, de 1 a 4 jugadores. No se dan vueltas a un circuito: sales de la aldea alpina, cruzas el túnel de hielo y corres hasta el arco de meta por una pista que se genera a partir de una semilla y un nivel de dificultad.

Cada etapa dura unos *90 segundos* y hay *nueve modos*:

+ *Velocidad y saltos*: Cresta Alpina, Descenso Glaciar, Puerto de Montaña, Puentes del Abismo, Cañón de Whoops, Ski Jumping y Grand Prix de asfalto.
+ *Precisión*: *Trials Alpino 2.5D*, con cámara lateral, troncos, looping de 360° y obstáculos que se mueven.
+ *Naturaleza*: *Bosque Alpino*, un camino a ras de suelo entre unos 3900 pinos nevados.

*Arcade Mix* encadena los nueve en una copa y termina con un resumen de tiempos, medallas y puntos. También puedes jugar un solo modo y subir de nivel sin límite.

#captura("shot_01_origin_valley.png", [Vista del valle alpino desde la plataforma de salida: la calle de la aldea, pinos, cabañas y la cascada congelada.])

#figura("architecture_hybrid.svg", [Arquitectura del juego en la v0.4.0: mundo alpino y bosque en `MotocrossAlpino`, diez módulos Verse y los dispositivos Creative imprescindibles.])

== Pilares de Diseño

#tabla(
  (1.2fr, 3fr),
  [*Pilar*], [*Cómo se cumple*],
  [De la salida a la meta], [Etapas de unos 90 s con salida, cuatro checkpoints y meta. Los fallos y el tiempo deciden la medalla: Bronce, Plata, Oro o Platino.],
  [Nueve modos y cuatro copas], [Cada copa tiene nueve etapas y es más difícil que la anterior. El Circuito Libre crea trazados nuevos gratis.],
  [Motivos para volver], [Récords por copa y modo, monedas, cuatro mejoras, dos motos, seis pilotos, cinco trucos y canciones por desbloquear.],
  [Interfaz a tu gusto], [Tres modos de HUD, volumen de música y efectos, teclado o mando, y 18 idiomas según el que tengas en Fortnite.],
  [Carreras igualadas], [En multijugador el turbo tiene el mismo tope para todos y quien va detrás recarga antes. Cada copa es un campeonato por puntos.],
)

== Historia del Proyecto

#tabla(
  (0.85fr, 3.2fr),
  [*Hito*], [*Qué aportó*],
  [Fases 0–1], [Idea, título, nivel `MotocrossAlpino` y motor de pistas sin escalones.],
  [Fase 2], [Materiales, valle alpino, checkpoints, HUD, aldea, túnel de hielo, arcos, minimapa, Ski Jumping y Grand Prix.],
  [Fase 3], [Progresión guardada, garaje, turbo, trucos, seis pilotos, clasificaciones, Trials 2.5D y medallas.],
  [Fase 4], [Sonido, efectos visuales y manual bilingüe.],
  [v0.1.0], [Primera versión jugable completa (15 de diciembre de 2026).],
  [v0.2.0], [Copas, galerías ilustradas, banda sonora original, menú rediseñado y juego en dos idiomas.],
  [v0.3.0], [Bosque Alpino, resumen de copa, 12 trazados de Trials, seis tramos nuevos, tres HUD, volumen y conducción más controlable.],
  [v0.4.0], [Campeonato multijugador con votación, 18 idiomas, pantalla de bienvenida, pista de estreno y tablas de resultados nuevas.],
)

#nota-dev(titulo: "Nivel activo y control de versiones")[
  Todo el juego vive en `/UEFNBootcampVerseProject/MotocrossAlpino`. El prototipo urbano `Carrera` se eliminó en la v0.3.0. El proyecto usa `Lore` como control de versiones y el nivel se guarda una sola vez al terminar cada tarea.
]
