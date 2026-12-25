// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 5: Novedades de la v0.3.0
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(5, "Novedades de la versión v0.3.0 del juego", estado: "Completado", modulos: ("v0.3.0", "Bosque Alpino", "Copas", "Trials", "Volumen y HUD"))

#objetivo[
  Resumir lo que cambia en la versión *v0.3.0* de *DBV Alpine Ridge MX* respecto a la v0.2.0. El historial detallado por cambio está en `CHANGELOG.md`, en la raíz del proyecto.
]

== Bosque Alpino: el noveno modo

El camino sale de la aldea, baja hasta el fondo del valle y cruza un bosque a ras de suelo, con unos 3900 pinos nevados de distintos tamaños, cabañas de troncos, puentes y saltos.

- *Cuatro variantes sobre el mismo camino*: clásica, pasarela entre las copas, colinas y salto tras salto.
- *Cuatro checkpoints*, como en el resto de modos.
- *Salirse tiene un límite*: más de 2,2 s fuera del camino devuelven la moto al último checkpoint. Si caes en un hueco o debajo de la pista, vuelves a los 0,8 s.
- *También cierra las copas*: es la etapa 9 de Arcade Mix.

== Copas con principio y final

#tabla(
  (1.2fr, 1.2fr, 1.1fr, 1.3fr),
  [*Copa*], [*Dificultad inicial*], [*Anchura de pista*], [*Tiempos de medalla*],
  [Copa Clásica], [Normal], [Normal], [Normales],
  [Copa Vértigo], [1 nivel por delante], [3 % más estrecha], [3 % más cortos],
  [Copa Glaciar],[2 niveles por delante], [6 % más estrecha], [6 % más cortos],
  [Copa Extrema],[3 niveles por delante], [10 % más estrecha], [10 % más cortos],
)

- *Nueve etapas y resumen*: al terminar la etapa 9, una tarjeta muestra tiempo, medalla, puntos y fallos de cada etapa, con los totales. Después se abre el menú de copas. El Circuito Libre también termina a las nueve etapas; los modos sueltos siguen sin final.
- *Cada nivel aprieta un poco más*: los tiempos de medalla bajan otro 0,5 % por nivel, hasta el 9.
- *La anchura no cambia en Trials ni en Grand Prix*, porque usan piezas de tamaño fijo.
- *Récords por copa y modo*: cada combinación guarda sus tiempos, acrobacias y medallas. Los récords empiezan de cero porque los trazados han cambiado; monedas, mejoras, motos, pilotos y copas se conservan.

== Trials Alpino: 12 trazados y medallas por fallos

- *Obstáculos móviles*: plataformas elevadoras, balancines que vuelcan al pasar el centro, islas que se mueven y troncos giratorios.
- *12 trazados*: cuatro nuevos y ocho anteriores, cuatro de ellos con un obstáculo móvil. Doce niveles seguidos en modo Trials los recorren todos.
- *Medallas por fallos*: Platino con 0 fallos dentro del tiempo, Oro con 0 fallos, Plata con 2 como mucho y Bronce por terminar.
- *Freno de ayuda*: mantén el botón de trucos (#kbd("Click Der") / #kbd("L2")) con la moto en el suelo para pararla rápido.

== Más pista y saltos más grandes

- *Seis tramos nuevos*: espiral peraltada, salto a dos alturas, túnel de hielo, puente roto, eslalon entre rocas y balancín gigante.
- *Más trazados*: Cresta, Descenso, Puerto, Puentes y Whoops tienen seis cada uno, y no se repite ninguno hasta haberlos visto todos.
- *Ski Jumping gigante*: el salto final parte de una torre de 85 m, con seis etapas distintas, entre ellas Torre en Espiral, Doble Trampolín y Vuelo Largo.

== HUD, volumen y menús

#tabla(
  (1.15fr, 2.45fr),
  [*Novedad*], [*Cómo funciona*],
  [Tres modos de HUD], [Mínimo (tiempo y turbo), Normal (por defecto) y Completo. Se cambia con #kbd("Cruceta ↑") o la tecla de inventario, o desde el menú en carrera.],
  [Volumen de música y efectos], [Cada pulsación del botón pasa por `OFF`, `MIN`, `MED` y `MAX`. `MED` es el valor por defecto.],
  [Cuenta atrás de 5 s], [Al empezar cada etapa o modo. «Reiniciar etapa» sigue siendo inmediato.],
  [Menús con mando], [El foco se queda en el botón que acabas de pulsar y los botones se alinean en dos columnas.],
  [Controles separados], [Teclado y mando se muestran en líneas distintas.],
)

La elección de HUD y de volumen se guarda por jugador.

== Conducción más controlable

- *Turbo progresivo*: empuja poco a poco desde la velocidad real hasta un tope de 85, 90, 95 o 100 km/h según el nivel de Turbo. Si ya vas al tope, no gasta carga.
- *Mejora de Motor con efecto real*: suma 2 km/h por nivel al tope del turbo.
- *Reaparición limpia*: una sola recolocación y salida a unos 35 km/h, sin vaivén.
- *Trucos según el vuelo*: un bache ya no da truco, y los difíciles piden más tiempo en el aire. Solo puntúa el salto que aterriza en pista y sobre la moto.
- *Cambio de moto*: la moto que dejas vuelve a su sitio y ya no estorba en la salida.

== Créditos

Gracias a los beta testers de esta versión: Eduardo López Pérez, Iván Ayala Giráldez, David Bueno Carmona y Pablo Bueno Carmona.

== Resumen de la versión anterior (v0.2.0)

La v0.2.0 trajo las cuatro copas y el Circuito Libre, las galerías ilustradas de modos y copas, la banda sonora original de ocho pistas, el menú en carrera rediseñado, el desglose de monedas en la meta y el juego completo en español e inglés.
