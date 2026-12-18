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

#figura("phase3_progression_garage.svg", [Arquitectura completa de progresión y Selector de Modo: recompensas de monedas, medallas y Nitro en etapa alimentan el perfil persistente `weak_map`, el modal compacto de 4 pestañas (`[B]`), el cambio real de personaje para 6 pilotos, la Doble Clasificación por nivel y los guardrails Multijugador.])

== Flota de Dos Motocicletas (`Dirt Bike` y `Sport Bike` Desbloqueable)

UEFN 44.10 ofrece dos motocicletas reales de dos ruedas, ambas conectadas en `Alpine_Origin_Pad` bajo `Gameplay/Spawners`:
- *Dirt Bike (`PID_CP_Devices_DirtBike`)* — Moto todoterreno por defecto (`SelectedBikeKind = 0`), equilibrada para saltos en tierra/nieve, troncos y loopings de `AlpineTrials` 2.5D, caballitos y cañones de whoops.
- *Sport Bike (`PID_CP_Devices_Sportbike`)* — Moto rápida de asfalto (`SelectedBikeKind = 1`) con impulso nativo #kbd("SHIFT") acumulable con el Turbo Nitro Alpino (#kbd("Q") / #kbd("B / ○")). Se desbloquea en el Garaje por *240 Monedas* o *gratis automáticamente al completar el Nivel 2* (`SKI JUMPING ALPINO`).

Equipar cualquiera de las dos motos en el Garaje (#kbd("B") -> *MEJORAS*) guarda la preferencia de forma persistente y asigna al piloto a la moto correspondiente (`AssignPreferredBikeIfAtOrigin`) cuando está en `Alpine_Origin_Pad`.

== Fallos Globales y Sistema de Medallas (`Bronce` / `Plata` / `Oro` / `Platino`)

Todas las etapas en los 8 arquetipos calculan un tiempo de referencia determinista `StageParTimeSec`, contabilizan `FALLOS` globales (caídas al vacío o reinicios manuales de checkpoint) y otorgan una *Medalla de Etapa* persistente (`EvaluateStageMedal` en `progression_state.verse`) con bonificaciones crecientes de Monedas:

#tabla(
  (1.15fr, 1.85fr, 1.15fr, 1.25fr),
  [*Medalla*], [*Requisitos de Clasificación*], [*Monedas Extra*], [*Registro Persistido*],
  [*PLATINO* (`4`)], [`0` Fallos Y `TiempoFinal <= Par × 0.92`], [`+120 MON`], [`BestMedalTier = 4`],
  [*ORO* (`3`)], [`<= 1` Fallo Y `TiempoFinal <= Par × 1.12`], [`+80 MON`], [`BestMedalTier = 3`],
  [*PLATA* (`2`)], [`<= 3` Fallos Y `TiempoFinal <= Par × 1.40`], [`+45 MON`], [`BestMedalTier = 2`],
  [*BRONCE* (`1`)], [Cruzar el arco `META` (cualquier tiempo/fallos)], [`+20 MON`], [`BestMedalTier = 1`],
)

El bloque superior izquierdo del HUD muestra permanentemente `FALLOS: X` y el tiempo objetivo de Oro (`ORO <= MM:SS.d`), y las medallas conseguidas se guardan por nivel en `alpine_level_record.BestMedalTier` y se muestran tanto en la *Doble Clasificación* como en la tarjeta de *Victoria en la Cima*.

== Sistema de Turbo / Nitro Recargable

Impulsado por `TurboModulator` (`movement_modulator_device`), `Alpine_VehicleBooster` (`movement_modulator_device` de vehículos), `TurboInput` (`input_trigger_device`) y los dispositivos de Fase 4.1 `Alpine_SFX_Nitro` + `Alpine_VFX_NitroAura`:
- *Activación*: Pulsa #kbd("Q") (PC) o #kbd("B / ○") (mando) cuando el medidor inferior tenga `>= 25%` de carga (dispara SFX `TRANSITION 2` y el Aura de Chispas naranja-dorada de 3 s).
- *Escalado del impulso*: La velocidad punta escala de `1.32x` (`Nv 0`) -> `1.40x` (`Nv 1`) -> `1.48x` (`Nv 2`) -> `1.56x` (`Nv 3`) más `+0.02x` por nivel de Motor (tope `1.65x` Solo, `1.48x` en Multijugador). La duración escala de `2.2 s` (`Nv 0`) a `3.4 s` (`Nv 3`).
- *Impulso Automático de Looping 360°*: Entrar en la recta de un looping vertical en `AlpineTrials` aplica automáticamente `1.78x` durante `3.4 s`, rellena el Nitro al `100%` y activa SFX + Aura de Chispas.
- *Recarga Activa y Pasiva*: Regenera `4.5% + 1.4% × TurboLevel` por segundo (`×1.18` con *Hairpin*, `×1.35` con Rebufo Multijugador), además de `+28%` por Checkpoint, `+16%–44%` al aterrizar combos aéreos y `+40%` en aterrizajes de Ski Jumping.

== Economía Persistente de Mejoras (`weak_map(player, alpine_player_profile)`)

Cada jugador comienza con *180 Monedas* guardadas en la clase `<persistable>` `alpine_player_profile` dentro de `AlpinePlayerProfiles`, sobreviviendo entre rondas y sesiones:
- *Checkpoints 01–04*: `40 + 5 × DifficultyLevel` Monedas por arco.
- *Acrobacias y Gran Vuelo*: `Floor(Puntos × 0.12)` Monedas (`15..140` por aterrizaje).
- *Aterrizajes Ski Jumping*: `Floor(Puntos × 0.06)` Monedas (`30..150` por salto).
- *Recompensa en Meta*: `160 + 30 × DifficultyLevel` Monedas base + Bonus de Medalla (`+20 / +45 / +80 / +120`) + `Floor(TotalStuntScore × 0.05)`.

#tabla(
  (1.25fr, 0.95fr, 2.35fr, 1.15fr),
  [*Eje de Mejora*], [*Costes (Nv 1 / 2 / 3)*], [*Efecto Jugable Implementado*], [*Mecanismo UEFN*],
  [*Motor (Velocidad)*], [`100 / 180 / 280`], [Bonus pasivo de velocidad de crucero: `+5%` (`Nv 1`), `+10%` (`Nv 2`), `+15%` (`Nv 3`), aplicado suavemente al conducir.], [`movement_modulator_device`],
  [*Turbo Nitro*], [`100 / 180 / 280`], [Mayor empuje Nitro (`1.32x -> 1.56x`), mayor duración (`2.2 s -> 3.4 s`) y recarga pasiva más rápida (`+1.4%/s` por nivel).], [`TurboModulator` + `TurboInput`],
  [*Control y Suspensión*], [`90 / 160 / 250`], [Reduce la penalización por fallo `-0.45 s` por nivel (hasta un suelo de `1.0 s` combinando con *Control*) y baja la estabilización de 4 a 3 ticks.], [`ComputeEffectiveFallPenalty`],
  [*Kit Acrobático*], [`110 / 190 / 290`], [Desbloquea 3 trucos aéreos avanzados (`2 -> 5` totales) y multiplica la puntuación de acrobacias: `1.00x -> 1.20x -> 1.42x -> 1.65x`.], [`TrickInput` + `IsInAir[]`],
)

== Cinco Acrobacias Encadenadas y Tutoriales Animados

La telemetría aérea consulta `fort_vehicle.IsInAir[]` / `IsOnGround[]` en cada tick (`UpdateAirborneStuntTracking`). Pulsar #kbd("Click Der") / #kbd("L2") (`TrickInput`) en el aire rota el repertorio desbloqueado y encadena combos:

#tabla(
  (0.55fr, 1.65fr, 0.85fr, 1.15fr, 1.2fr),
  [*\#*], [*Nombre del Truco*], [*Pts Base*], [*Requisito*], [*Fórmula de Combo*],
  [`1`], [`WHIP ALPINO`], [`80`], [Base (`Tricks Nv 0`)], [Golpe 1: `×1.00`],
  [`2`], [`NO-HANDER PRO`], [`105`], [Base (`Tricks Nv 0`)], [Golpe 2: `×1.35`],
  [`3`], [`SUPERMAN SEAT GRAB`], [`155`], [`Tricks Nv 1`], [Golpe 3: `×1.70`],
  [`4`], [`BACKFLIP GLACIAR`], [`225`], [`Tricks Nv 2`], [Golpe 4: `×2.05`],
  [`5`], [`TSUNAMI 360 EXTREMO`], [`320`], [`Tricks Nv 3`], [Golpe $n$: `1 + (n-1)×0.35`],
)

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
  [`4`], [*Overtaker*], [Robbie (Combat)], [`+6%` velocidad pasiva en etapas de *Asfalto / Grand Prix*.],
  [`5`], [*Alpine Ace*], [Emmy (Casual)], [`+6%` velocidad pasiva en etapas de *Nieve / Tierra* (por defecto).],
)

== Selector de Modo Compacto, Garaje (`[B]`) y Guardrails Multijugador

#decision("Paridad Competitiva Automática en Multijugador", id: "D-07 / D-3.1")[
  Cuando `Playspace.GetPlayers().Length > 1`, `progression_state.verse` y `race_manager_component.verse` activan protección antibola de nieve: la velocidad pasiva total se limita a `+8%` (`1.08x`), el Turbo Nitro se limita a `1.48x` (frente a `1.65x` Solo) y los pilotos rezagados (`>= 8%` tras el líder) activan `REBUFO MULTI` (`+4%` velocidad pasiva y `+35%` recarga de Nitro).
]

Para ofrecer una interfaz limpia sin botones sobredimensionados ni solapes, `garage_ui.verse` utiliza controles `button_quiet` con etiquetas cortas de una palabra, filas horizontales `stack_box` (`Texto | Botón`), fondos autoajustables `Fill × Fill`, un velo oscuro de pantalla completa y `player_race_hud.SetHudVisible(false)` mientras está abierto. Se abre automáticamente al entrar (`OpenStartModeSelectorDelayed`) y en cualquier momento con #kbd("B") / #kbd("Cruceta Abajo"):
+ *Pestaña 3 — `MODO` (Selector Inicial)*: Iniciar *Arcade Mix* (progresión oficial de 8 arquetipos `Nv 1..8`) O elegir cualquiera de los 8 arquetipos directamente (incluido `TRIALS ALPINO 2.5D ★`) para rondas progresivas `Nv 1..N`, además de accesos rápidos *RECOLOCAR EN CP (+1 Fallo)* y *Reiniciar (0 Fallos)*.
+ *Pestaña 0 — `MEJORAS`*: Muestra monedas, 4 filas de mejoras (`Nv 0/3 -> 3/3`), selector `Dirt Bike` / `Sport Bike` y estado de guardrails MP.
+ *Pestaña 1 — `PILOTOS`*: Selecciona cualquiera de los 6 pilotos especializados (aplicando en vivo su `disguise_device` + gesto del Paddock 3D) o alterna `MI SKIN`.
+ *Pestaña 2 — `RÉCORDS`*: Navegador por nivel con resumen de mejores marcas y *Doble Clasificación* (Top 6 *Mejores Tiempos* con Medalla + Fallos + Moto, y Top 6 *Mayores Acrobacias* con nombre de Piloto).
