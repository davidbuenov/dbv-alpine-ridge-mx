// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 5: Novedades de la v0.4.0
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(5, "Novedades de la versión v0.4.0 del juego", estado: "Completado", modulos: ("v0.4.0", "Campeonato", "18 idiomas", "Bienvenida", "Clasificaciones"))

#objetivo[
  Resumir lo que cambia en la versión *v0.4.0* de *DBV Alpine Ridge MX* respecto a la v0.3.0. El historial detallado por cambio está en `CHANGELOG.md`, en la raíz del proyecto.
]

== Campeonato multijugador

De 2 a 4 pilotos corren cada copa como un campeonato, con salida común y el mismo reloj.

#tabla(
  (1.2fr, 0.6fr, 0.6fr, 0.6fr, 0.6fr, 1.6fr),
  [*Puesto en la etapa*], [*1.º*], [*2.º*], [*3.º*], [*4.º*], [*Mejores acrobacias*],
  [*Puntos*], [10], [7], [5], [3], [+1],
)

- *Clasificación general* después de cada etapa y un *campeón* al terminar la copa. En caso de empate deciden las etapas ganadas, las etapas terminadas, el tiempo total y los puntos de trucos.
- *Entrar y salir*: quien llega a una copa empezada se une a la etapa en curso. Quien se va sigue en la tabla como «(se fue)».
- *Cámara de Trials, turbo y salto de la Sport Bike* funcionan por separado para cada jugador.

== Votar la copa o el modo

Con dos o más jugadores, la copa se elige *por votación*, al entrar y después de cada copa.

- *Mayoría*: tiene que decir que sí más de la mitad de los pilotos.
- *Sin tiempo límite*: la votación espera hasta que haya acuerdo. Quien la propone puede *cancelarla*.
- *Si no puede salir adelante*, o se cancela, vuelve a abrirse el menú de copas para proponer otra.
- *No se vota en plena carrera*, y jugando solo no hay votación.

== Tablas de resultados nuevas

- *Clasificación general*: tabla grande y sin bordes, con puesto, piloto (y si sube o baja), puntos de la etapa, diferencia y total.
- *Podio de etapa*: puesto, piloto, tiempo, medalla, fallos y puntos.
- *Torre de posiciones en directo*: en multijugador, a la izquierda, con la ventaja de cada piloto en metros.

== Primera partida

- *Pantalla de bienvenida* para quien aún no ha superado ninguna etapa: el logo, dos motos y el botón de jugar. La Sport Bike se presta para esa carrera; superar el nivel 2 la desbloquea.
- *Escaparate 3D*: una cámara rodea la moto que estás eligiendo, en un podio entre peñascos y pinos.
- *Pista de estreno*: la primera carrera en solitario es un trazado propio de unos 760 m, con un tiempo objetivo cercano a 60 s. Da monedas, pero no cuenta para ninguna copa ni guarda récord.
- *Presentación de Trials*: antes de la cuenta atrás, una tarjeta explica que ahí importa más el equilibrio que la velocidad.

== 18 idiomas

El juego se ve en el idioma que cada jugador tiene puesto en Fortnite, así que ya no hay que elegirlo en la isla: alemán, árabe, chino (simplificado y tradicional), coreano, español (de España y de Latinoamérica), francés, indonesio, inglés, italiano, japonés, polaco, portugués de Brasil, ruso, tailandés, turco y vietnamita.

Las traducciones se han hecho con ayuda de IA y no las ha revisado ningún hablante nativo.

== Sonido y escenario

- *Volumen de música por jugador*, con pasos más marcados entre `MIN`, `MED` y `MAX`.
- *Montañas y pinos gigantes* siempre cargados: ya no aparecen de golpe en plena carrera.
- *Menús sin minimapa* encima.

== Errores corregidos

- El primer salto de la pista de estreno ya no te deja caer bajo la rampa.
- Ya no hay escalones entre las losas en las curvas con pendiente.
- Al empezar, el piloto mira hacia la pista.
- Si caes junto al camino del bosque, vuelves al checkpoint.
- La cámara de Trials ya no se le quita a todos cuando termina el primero.
- La moto elegida en la bienvenida se mantiene en las etapas siguientes.
- La tabla de récords se ve bien en todos los idiomas.

== Resumen de la versión anterior (v0.3.0)

La v0.3.0 trajo el *Bosque Alpino* como noveno modo, las copas con principio, final y resumen, 12 trazados de Trials con obstáculos móviles, seis tramos de pista nuevos, el Ski Jumping gigante, tres modos de HUD, el volumen de música y efectos, la cuenta atrás de 5 s y una conducción más controlable.

Gracias a los beta testers de la v0.3.0: Eduardo López Pérez, Iván Ayala Giráldez, David Bueno Carmona y Pablo Bueno Carmona.
