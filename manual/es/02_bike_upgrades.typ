// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 2: Mejoras, Medallas y Pilotos
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(2, "Mejoras, Medallas, Selector de Modo, Trucos y 6 Pilotos", estado: "Completado", modulos: ("Fase 3–3.5", "Medallas", "UI Modo", "6 Pilotos Reales", "Récords"))

#objetivo[
  Documentar todos los sistemas de progresión, selección de modo, medallas y competición implementados en `progression_state.verse`, `garage_ui.verse`, `race_hud.verse` y `race_manager_component.verse`: Fallos y Medallas globales, Selector de Modo compacto, economía persistente, 4 ejes de mejora, 2 motocicletas, Turbo Nitro recargable, 5 acrobacias encadenadas, 6 pilotos con cambio real de personaje (`disguise_device`), guardrails Multijugador y Doble Clasificación.
]

#figura("phase3_progression_garage.svg", [Arquitectura completa de progresión y Selector de Modo: recompensas de monedas, medallas y Nitro en etapa alimentan el perfil persistente `weak_map`, el menú de 5 pestañas (`[B]` / `[↓]`), el cambio real de personaje para 6 pilotos, la Doble Clasificación por copa, modo y nivel y los guardrails Multijugador.])

== Flota de Dos Motocicletas (`Dirt Bike` y `Sport Bike` Desbloqueable)

UEFN 44.10 ofrece dos motocicletas reales de dos ruedas, ambas conectadas en `Alpine_Origin_Pad` bajo `Gameplay/Spawners`:
- *Dirt Bike (`PID_CP_Devices_DirtBike`)* — Moto todoterreno por defecto (`SelectedBikeKind = 0`), equilibrada para saltos en tierra/nieve, troncos y loopings de `AlpineTrials` 2.5D, caballitos y cañones de whoops.
- *Sport Bike (`PID_CP_Devices_Sportbike`)* — Moto rápida de asfalto (`SelectedBikeKind = 1`) con impulso nativo #kbd("SHIFT") acumulable con el Turbo Nitro Alpino (#kbd("Q") / #kbd("B / ○")). Se desbloquea en el Garaje por *240 Monedas* o *gratis automáticamente al completar el Nivel 2* (`SKI JUMPING ALPINO`).

Equipar cualquiera de las dos motos en el Garaje (#kbd("B") -> *GARAJE*) guarda la preferencia de forma persistente y asigna al piloto a la moto correspondiente (`AssignPreferredBikeIfAtOrigin`) cuando está en `Alpine_Origin_Pad`.

== Fallos Globales y Sistema de Medallas (`Bronce` / `Plata` / `Oro` / `Platino`)

Cada etapa tiene un tiempo de referencia (*Par*), cuenta los `FALLOS` (caídas o recolocaciones a mano) y da una *Medalla* con monedas extra. Esta tabla vale para todos los modos menos Trials:

#tabla(
  (1.15fr, 1.85fr, 1.15fr, 1.25fr),
  [*Medalla*], [*Requisitos de Clasificación*], [*Monedas Extra*], [*Registro Persistido*],
  [*PLATINO* (`4`)], [`0` Fallos Y `TiempoFinal <= Par × 0.92`], [`+120 MON`], [`BestMedalTier = 4`],
  [*ORO* (`3`)], [`<= 1` Fallo Y `TiempoFinal <= Par × 1.12`], [`+80 MON`], [`BestMedalTier = 3`],
  [*PLATA* (`2`)], [`<= 3` Fallos Y `TiempoFinal <= Par × 1.40`], [`+45 MON`], [`BestMedalTier = 2`],
  [*BRONCE* (`1`)], [Cruzar el arco `META` (cualquier tiempo/fallos)], [`+20 MON`], [`BestMedalTier = 1`],
)

En *Trials Alpino 2.5D* mandan los fallos: *Platino* con 0 fallos dentro del Par, *Oro* con 0 fallos, *Plata* con 2 como mucho y *Bronce* por terminar.

El Par se acorta con la copa (Vértigo 3 %, Glaciar 6 %, Extrema 10 %) y otro 0,5 % por nivel hasta el 9 (`GetMedalTimeFactor`). El HUD muestra la medalla que aún puedes conseguir. Las medallas se guardan por copa, modo y nivel, y salen en *RÉCORDS* y en la tarjeta de victoria.

== Sistema de Turbo / Nitro Recargable

Impulsado por `TurboModulator` (`movement_modulator_device`), `Alpine_VehicleBooster` (`movement_modulator_device` de vehículos), `TurboInput` (`input_trigger_device`) y los dispositivos de Fase 4.1 `Alpine_SFX_Nitro` + `Alpine_VFX_NitroAura`:
- *Activación*: Pulsa #kbd("Q") (PC) o #kbd("B / ○") (mando) cuando el medidor inferior tenga `>= 25%` de carga (dispara SFX `TRANSITION 2` y el Aura de Chispas naranja-dorada de 3 s).
- *Empuje progresivo con tope*: Empuja poco a poco desde la velocidad real de la moto hasta `85 / 90 / 95 / 100 km/h` según el nivel de Turbo, más `2 km/h` por nivel de Motor (`90 km/h` como mucho en Multijugador). Si ya vas al tope, no gasta carga. Dura de `2.2 s` (`Nv 0`) a `3.4 s` (`Nv 3`).
- *Looping 360°*: No hay impulso gratis: hay que llegar con velocidad y conviene activar el Nitro al entrar. Superarlo da `+350` puntos, `+60` Monedas y `+50%` de Nitro.
- *Recarga Activa y Pasiva*: Regenera `4.5% + 1.4% × TurboLevel` por segundo (`×1.18` con *Hairpin*, `×1.35` con Rebufo Multijugador), además de `+28%` por Checkpoint, `+16%–44%` al aterrizar combos aéreos y `+40%` en aterrizajes de Ski Jumping.

== Economía Persistente de Mejoras (`weak_map(player, alpine_player_profile)`)

Cada jugador comienza con *180 Monedas* guardadas en la clase `<persistable>` `alpine_player_profile` dentro de `AlpinePlayerProfiles`, sobreviviendo entre rondas y sesiones:
- *Checkpoints 01–04*: `40 + 5 × DifficultyLevel` Monedas por arco.
- *Acrobacias y Gran Vuelo*: `Floor(Puntos × 0.12)` Monedas (`15..140` por aterrizaje).
- *Aterrizajes Ski Jumping*: `Floor(Puntos × 0.06)` Monedas (`30..150` por salto).
- *Recompensa en Meta*: `160 + 30 × DifficultyLevel` Monedas base + Bonus de Medalla (`+20 / +45 / +80 / +120`) + `Floor(TotalStuntScore × 0.05)`.

#tabla(
  (0.9fr, 0.75fr, 1.8fr, auto),
  [*Eje de Mejora*], [*Costes (Nv 1 / 2 / 3)*], [*Efecto Jugable Implementado*], [*Mecanismo UEFN*],
  [*Motor (Velocidad)*], [`100 / 180 / 280`], [Sube el tope de velocidad del Turbo `+2 km/h` por nivel (hasta `106 km/h` con Turbo al máximo).], [`ComputeTurboCapKmh`],
  [*Turbo Nitro*], [`100 / 180 / 280`], [Más velocidad máxima con Nitro (`85 -> 100 km/h`), mayor duración (`2.2 s -> 3.4 s`) y recarga pasiva más rápida (`+1.4%/s` por nivel).], [`TurboModulator` + `TurboInput`],
  [*Control y Suspensión*], [`90 / 160 / 250`], [Reduce la penalización por fallo `-0.45 s` por nivel (hasta un suelo de `1.0 s` combinando con *Control*) y baja la estabilización de 4 a 3 ticks.], [`ComputeEffectiveFallPenalty`],
  [*Kit Acrobático*], [`110 / 190 / 290`], [Desbloquea 3 trucos aéreos avanzados (`2 -> 5` totales) y multiplica la puntuación de acrobacias: `1.00x -> 1.20x -> 1.42x -> 1.65x`.], [`TrickInput` + `IsInAir[]`],
)

== Cinco Acrobacias Encadenadas y Tutoriales Animados

La telemetría aérea consulta `fort_vehicle.IsInAir[]` / `IsOnGround[]` en cada tick (`UpdateAirborneStuntTracking`). Pulsar #kbd("Click Der") / #kbd("L2") (`TrickInput`) en el aire hace el truco que permiten el tiempo de vuelo y el Kit Acrobático, y encadena combos:

#tabla(
  (0.45fr, 1.6fr, 0.7fr, 1.1fr, 0.9fr, 1.2fr),
  [*\#*], [*Nombre del Truco*], [*Pts Base*], [*Kit Acrobático*], [*En el aire*], [*Fórmula de Combo*],
  [`1`], [`WHIP ALPINO`], [`80`], [`Nv 0`], [`0.35 s`], [Golpe 1: `×1.00`],
  [`2`], [`NO-HANDER PRO`], [`105`], [`Nv 0`], [`0.8 s`], [Golpe 2: `×1.35`],
  [`3`], [`SUPERMAN SEAT GRAB`], [`155`], [`Nv 1`], [`1.3 s`], [Golpe 3: `×1.70`],
  [`4`], [`BACKFLIP GLACIAR`], [`225`], [`Nv 2`], [`1.8 s`], [Golpe 4: `×2.05`],
  [`5`], [`TSUNAMI 360 EXTREMO`], [`320`], [`Nv 3`], [`2.4 s`], [Golpe $n$: `1 + (n-1)×0.35`],
)

- *Qué cuenta como salto*: Solo puntúa si aterrizas en pista, sobre la moto y sin volcar. Un bache, la caída tras reaparecer o repetir el mismo salto no dan puntos.
- *Freno de ayuda*: En Trials, mantener el botón de trucos en el suelo frena la moto.
- *Bonus Automático de Gran Vuelo*: Permanecer en el aire `>= 0.55 s` y aterrizar limpio ingresa `Floor(AirDur × 90 × StuntMult)` puntos más Monedas, Nitro, ráfaga de polvo (`Alpine_VFX_LandingBurst`), destello dorado y SFX de recompensa.
- *Tutoriales Animados de Desbloqueo*: Instalar una mejora o desbloquear la `Sport Bike` reproduce el timbre + destello dorado y anima la barra esmeralda del aviso (`24 px -> 520 px` en `0.35 s`) registrada en `SeenTutorialMask`.

== Plantilla de 6 Pilotos y Cambio Real de Personaje (`6× disguise_device`)

Cada uno de los 6 pilotos alpinos aparece como escaparate 3D interactivo `character_device` en `Alpine_Origin_Pad` (`Gameplay/RiderPaddock`, celebrando con un gesto al elegirlo) Y en la pestaña *`PILOTOS`* del menú. Además, en la *Fase 3.5* se añadieron *6 dispositivos `disguise_device` dedicados* (`RiderDisguises[0..5]` en `Gameplay/Phase3`, con `DisguiseBreaksOnAttack = Off` y `DisguiseBreaksOnDamaged = Off`) para que al elegir cualquier piloto el modelo visible del jugador cambie de inmediato (`ApplyDisguise(Player)`), mientras que el botón `MI SKIN` devuelve el aspecto propio de Fortnite mediante `RemoveAnyDisguise(Player)`:

#tabla(
  (0.5fr, 1.2fr, 1.0fr, 2.7fr),
  [*Idx*], [*Piloto*], [*Disguise Vivo*], [*Especialidad Jugable Activa (`progression_state.verse`)*],
  [`0`], [*Burnoff*], [Jonesy (Combat)], [`+12%` puntos en aterrizajes de *Ski Jumping* (`ComputeSkiJumpBonusMultiplier`).],
  [`1`], [*Control*], [Ramirez (Combat)], [`-0.8 s` de penalización en reaparición por fallo (`ComputeEffectiveFallPenalty`).],
  [`2`], [*Hairpin*], [Cyrus (Combat)], [`+18%` velocidad de recarga pasiva del *Turbo Nitro* (`ComputeTurboRegenPerSec`).],
  [`3`], [*Jade Racer*], [Lena (Casual)], [`+15%` puntos en todas las *Acrobacias Aéreas* (`ComputeStuntScoreMultiplier`).],
  [`4`], [*Overtaker*], [Robbie (Combat)], [`+6%` de velocidad en *Asfalto / Grand Prix* (todavía sin efecto en la v0.4.0).],
  [`5`], [*Alpine Ace*], [Emmy (Casual)], [`+6%` de velocidad en *Nieve / Tierra* (piloto por defecto; todavía sin efecto en la v0.4.0).],
)

#nota-dev(titulo: "Problema conocido en la v0.4.0")[
  Las ventajas de velocidad de *Overtaker* y *Alpine Ace* todavía no se notan sobre la moto: el juego ignora ese modificador mientras se conduce. Las de los otros cuatro pilotos sí funcionan.
]

== Selector de Modo Compacto, Garaje (`[B]`) y Guardrails Multijugador

#decision("Paridad Competitiva Automática en Multijugador", id: "D-07 / D-3.1")[
  Cuando `Playspace.GetPlayers().Length > 1`, `progression_state.verse` y `race_manager_component.verse` equilibran la carrera: el tope del Turbo Nitro baja a `90 km/h` para todos y los pilotos rezagados (`>= 8%` tras el líder) activan `REBUFO MULTI` (`+35%` de recarga de Nitro).
]

Con dos o más jugadores, cada copa es un campeonato por puntos y la copa o el modo se deciden por votación (capítulo 5).

El menú en carrera (`garage_ui.verse`) se abre con #kbd("B") (PC) o #kbd("Cruceta Abajo") (mando) y oculta el HUD mientras está abierto. Tiene cinco pestañas:
+ *`MODO`*: Jugar *Arcade Mix* (una copa de 9 etapas) o cualquiera de los 9 modos por separado, que siguen subiendo de nivel sin final.
+ *`COPAS`*: Elegir, desbloquear o comprar una de las cuatro copas, o pedir un trazado nuevo en el Circuito Libre.
+ *`GARAJE`*: Monedas, las 4 mejoras (`Nv 0/3 -> 3/3`) y la elección entre `Dirt Bike` y `Sport Bike`.
+ *`PILOTOS`*: Elegir uno de los 6 pilotos o volver a tu propia skin.
+ *`RÉCORDS`*: Mejores marcas por copa, modo y nivel, con *Doble Clasificación* (Top 6 de tiempos y Top 6 de acrobacias).

Abajo están los accesos rápidos: *RECOLOCAR EN CP* (+1 fallo), *REINICIAR ETAPA*, modo de HUD y volumen de música y efectos (`OFF / MIN / MED / MAX`).
