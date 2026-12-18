// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 1: Pistas Procedurales
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(1, "Mundo Alpino, 8 Arquetipos, Trials 2.5D y Arcos", estado: "Completado", modulos: ("Spline Math", "8 Arquetipos", "Trials 2.5D", "Arcos Truss"))

#objetivo[
  Documentar cómo *DBV Alpine Ridge MX* combina el bioma alpino estático y los bloques modulares de Grand Prix en `MotocrossAlpino` con el motor de 8 arquetipos en Verse (`spline_math.verse` + `track_generator_component.verse`), detallando *Trials Alpino 2.5D*, el looping vertical de 360°, las zonas de salto de esquí, los Arcos de Campeonato Unificados y las zonas seguras antibucle.
]

== Mundo Alpino Híbrido + Motor de Etapas en Tiempo de Ejecución

#atencion[
  *Restricción verificada de UEFN 44.00:* La API de Verse (`++Fortnite+Release-44.00-CL-61384392`) no expone un componente `spline` en runtime ni deformación dinámica del terreno. Mantener los picos estáticos fuera del corredor spline (`X = 800..105000 cm`, `|Y| <= 6500 cm`) mientras se garantiza una calle recta de aldea al inicio permite infinitas permutaciones deterministas sin colisiones estáticas.
]

#tabla(
  (1.35fr, 2.35fr, 1.7fr),
  [*Capa*], [*Responsabilidad Implementada*], [*Implementación en UEFN 44*],
  [Mundo Alpino Estático y Corredor Aldea], [Suelo nevado del valle (`Z = 0`), plataforma de salida (`Z = 1500`), 9 picos nevados, 8 acantilados, calle de la Aldea Alpina (`|Y| ~ 1200–2000`) con túnel `Ice House Hut B` (`X = 4363..5054`), props estilo Carrera (muros de neumáticos, farolas, banderas), Cascada Congelada y Arco Boreal.], [Actores externos de `/UEFNBootcampVerseProject/MotocrossAlpino`],
  [Motor de 8 Arquetipos y Piscina Grand Prix], [Losas `MyBox` alineadas por cuerda en 8 arquetipos (incl. troncos, looping 360° y viga I en `AlpineTrials` 2.5D), 5 superficies, zonas de vuelo Ski Jumping, 26 bloques `Racetrack Gallery E`, bifurcaciones Nv 3+, Arcos Truss Unificados y `SM_Gorila_Kaiju` en meta.], [`spline_math.verse` + `track_generator_component.verse` + `race_manager_component.verse`],
)

== Losas Alineadas por Cuerda y Suspensión Sin Escalones

Cada etapa recibe `(Seed: int, DifficultyLevel: int)` (más el arquetipo fijado opcionalmente desde el Selector de Modo) en `/Verse.org/SpatialMath` (coordenadas LUF: `Forward = X`, `Left = -Y`, `Up = Z`) y sintetiza puntos de control Catmull-Rom enrasados con `Alpine_Origin_Pad` en `(800, 0, 1500)`:

- *Calle de la Aldea y Túnel de Hielo*: Todas las etapas arrancan rectas por `Y = 0, Z = 1500` entre cabañas alpinas, muros de neumáticos, farolas y banderas, estrechándose con limpieza (`560 cm`) al cruzar el túnel `Ice House Hut B` antes de enlazar con tablas de cedro `M_Alpine_WoodPlanks` (o bloques de asfalto modulares en `Forward = 7200` en `GRAND PRIX ALPINO`).
- *Alineación por cuerda*: Los muestreos consecutivos $A -> B$ se unen mediante `MakeShortestRotationBetween` y `MakeChordSlabTransform` con peralte controlado $beta(t)$ (limitado a `[-0.35, 0.35] rad`), garantizando una suspensión suave sin escalones entre rampas.
- *Muestreo adaptativo y solapamiento*: Los tramos normales muestrean a `SegmentStepCm = 240`; rampas, aterrizajes, huecos de salto y whoops se estrechan a `RampStepCm = 140`, con `SeamOverlapCm = 14` de solapamiento en cada junta.
- *Colisión unificada y pilares de granito*: Todas las losas instancian `/UEFNBootcampVerseProject/Meshes/MyBox` (`100 × 100 × 100 cm`, pivote inferior central `Z = 0`, casco convexo de 8 vértices, `BlockAll`), apoyadas cada `10` losas a partir de `X >= 6800` sobre pilares verticales `MI_Alpine_Support` anclados a `ValleyFloorUp = -400`.

#figura("track_archetypes_flow.svg", [Arquitectura implementada de 8 arquetipos: salida por la Aldea Alpina + Túnel de Hielo, losas alineadas por cuerda, carril vertical de `TRIALS ALPINO 2.5D` (troncos, looping 360°, viga I), zonas seguras planas de ~22 m, bifurcaciones ámbar desde Nv 3+, arcos truss unificados y `SM_Gorila_Kaiju` dinámico en meta.])

== Ocho Arquetipos Intercalados y Cinco Superficies

`ResolveStageTheme` rota de forma determinista por *8 arquetipos distintos* (`Mod[SafeLevel - 1, 8]`) en *Arcade Mix*, o mantiene fijo el arquetipo elegido por el jugador a través de niveles progresivos en *Modo Arquetipo*:

#tabla(
  (0.6fr, 1.35fr, 1.2fr, 2.25fr),
  [*Ciclo*], [*Arquetipo de Etapa*], [*Superficie Principal*], [*Rasgos Distintivos de Pista y Jugabilidad*],
  [`Nv 1`], [`CRESTA ALPINA`], [`MI_Alpine_Dirt` (`Gravel` Nv 9+)], [Cresta alpina equilibrada con gran salto, horquillas peraltadas, puente S de madera, whoops/step-ups y salto final.],
  [`Nv 2`], [`SKI JUMPING ALPINO`], [`MI_Alpine_SnowTrack`], [Torres gemelas de gran altitud (`Z ~ 3700–3900`), rampas de lanzamiento (`TRAMPOLÍN DEL GLACIAR` y `GRAN TRAMPOLÍN OLÍMPICO`) y colinas de aterrizaje de 125 m con puntuación en vivo.],
  [`Nv 3`], [`TRIALS ALPINO 2.5D` ★], [`Gravel` + Troncos + Acero], [*Cámara lateral oblicua a 78°* sobre un carril guiado recto (`Left = 0`): 3 troncos longitudinales de equilibrio, *Looping Vertical Helicoidal de 360°* con turbo automático, escalinata industrial y viga I de acero de `155 cm`.],
  [`Nv 4`], [`GRAND PRIX ALPINO`], [`Racetrack Gallery E` Asfalto], [Circuito modular de asfalto enlazando 23 piezas enrasadas de 10,24 m de ancho (`Straight4x1`, `Bridge4x1`, `SLeft`, `SRight`, `RampUp`, `RampLanding`, `Finishline1x1`) de la piscina `GrandPrixPool`.],
  [`Nv 5`], [`DESCENSO GLACIAR`], [`MI_Alpine_SnowTrack`], [Bajada veloz sobre nieve compactada con peraltes amplios, saltos step-down dobles y whoops rítmicos.],
  [`Nv 6`], [`PUERTO DE MONTAÑA`], [`MI_Alpine_Asphalt`], [Puerto técnico de asfalto que combina horquillas de alto peralte, subidas escalonadas y curvas enlazadas.],
  [`Nv 7`], [`PUENTES DEL ABISMO`], [`MI_Alpine_Gravel` + `WoodPlanks`], [Puentes S estrechos de madera de cedro `M_Alpine_WoodPlanks` suspendidos sobre el valle con bordes naranjas visuales.],
  [`Nv 8`], [`CAÑÓN DE WHOOPS`], [`Dirt` / `SnowTrack` (alternado)], [Densas secciones consecutivas de olas rítmicas (`RampStepCm = 140`) que premian el control del gas y la suspensión.],
)

Desde el *Nivel de Dificultad 3*, las etapas spline (`GlacierDescent`, `MountainPass`, `SkyBridges`, `WhoopsCanyon`, `AlpineRidge`) generan una *Bifurcación Riesgo/Recompensa* (`ForkControlPoints`) señalizada por un *arco metálico ámbar* (`BuildForkArchEntities`), eligiendo entre la ruta principal peraltada o un atajo elevado más estrecho.

== `TRIALS ALPINO 2.5D` — Cámara Lateral 78° y Obstáculos Auténticos

Inspirado en los clásicos de motos Trials en 2.5D, el Nivel 3 de *Arcade Mix* (o seleccionable en cualquier momento desde el *Selector de Modo*) transforma la experiencia en un desafío vertical de precisión:

#tecnico("Cámara Oblicua 78° y Reafirmación al Subir a la Moto")[
  `Alpine_TrialsCamera` (`Device_CameraModes_Perspective_C` -> `gameplay_camera_fixed_angle_device`) está ajustada con `Yaw = -78°`, `Pitch = -12°`, `Distance = 1480 cm`, `Offset X = +380 cm` (visión anticipada), `Offset Z = -110 cm`, `HorizontalSpeed = 20`, `VerticalSpeed = 16` y `OcclusionTransparency = 0.15`. `SyncTrialsCameraForPlayer` la activa únicamente en pistas `AlpineTrials` y `ReassertTrialsCameraOnVehicleEnter` la reafirma automáticamente al montar en la moto.
]

El carril guiado recto (`Left = 0`, `BuildAlpineTrialsProfile` en `spline_math.verse` + `track_generator_component.verse`) introduce tres zonas exclusivas (`track_zone_type.BalanceLog`, `VerticalLoop`, `SteelBeam`) y `trials_loop_data`:
1. *Sector 1 — Troncos Longitudinales de Equilibrio (`BalanceLog`)*: Tres troncos octogonales de pino (`135 cm` de corona + base cilíndrica rotada a 45°) suspendidos sobre huecos *sin quitamiedos*, exigiendo gas fino y alineación milimétrica.
2. *Sector 2 — Looping Vertical Helicoidal de 360° (`VerticalLoop`)*: Construido con `36` losas alineadas por cuerda (`Radio = 680 cm`, separación lateral helicoidal `Left = -175 -> +175 cm`, raíles interiores de contención y pilares de granito) mediante `MakeShortestRotationBetween` con signo exacto. Al entrar en la recta de lanzamiento, `UpdateLoopBoostTracking` aplica un impulso automático de `1.78x` (`3.4 s`), recarga el Turbo Nitro al `100%` y dispara SFX de Nitro + Aura de Chispas naranja-dorada para completar la vuelta con momento centrípeto limpio.
3. *Sector 3 — Escalinata Industrial y Viga I de Acero (`SteelBeam`)*: Escalones rítmicos de subida que culminan en una viga I metálica expuesta de `155 cm` (`MI_Arch_TrussMetal`, *sin quitamiedos*) seguida de un salto sobre el abismo.
4. *Sector 4 — Rollers Técnicos y Salto a la Cima*: Ondulaciones pronunciadas de Trials ascendiendo al salto final, con suelo dinámico de caída (`ActiveCpPose.Up - 560 cm`) para reapariciones instantáneas sin esperas largas.

=== Puntuación de Ski Jumping (`UpdateSkiJumpTracking`)
En `SKI JUMPING ALPINO`, despegar de cualquiera de las dos rampas gigantes activa el medidor de vuelo en el HUD (metros y tiempo en aire). Al aterrizar se evalúa el centrado lateral respecto a `CenterLeftCm`:
- *¡ATERRIZAJE PERFECTO!* (`|LatOffset| <= 240 cm`): multiplicador `x1.5`.
- *BUEN ATERRIZAJE* (`<= 480 cm`): multiplicador `x1.2`.
- *ATERRIZAJE COMPENSADO*: multiplicador `x1.0`.
Los puntos equivalen a `Floor(Metros * 25 * MultCalidad * MultBurnoff)` (*Burnoff* suma `+12%`), alimentando la *Clasificación de Acrobacias*, otorgando `30–150` Monedas (`6%`), recargando `+40%` de Turbo Nitro y disparando ráfaga de polvo + destello dorado + SFX de recompensa.

=== Piscina Modular Grand Prix (Opción B)
En `GRAND PRIX ALPINO`, `race_manager_component.verse` (`SyncGrandPrixRoad`) muestra y teletransporta hasta 26 props oficiales de Fortnite `Racetrack Gallery E` (`CRG_Racetrack`) a lo largo de `ModularRoadPieces`. En los demás arquetipos, `HideAllGrandPrixProps` los oculta con daño desactivado. Todos los actores de la piscina tienen `bIsSpatiallyLoaded = false` para cumplir las reglas de World Partition y Scene Graph.

== Arcos de Campeonato Unificados (Propuesta B) y Zonas Seguras Antibucle

#decision("Arcos Metálicos Unificados y Shader Solid-Cap", id: "D-Arch")[
  Todas las puertas (`SALIDA`, `CP 01–04` y `META`) comparten una estética metálica de campeonato construida en `track_generator_component.verse` (`BuildTrussGantryEntities` y `BuildCheckpointTrussEntities`):
  - *Proporciones exactas*: Columnas apiladas `2:3` (`MI_Arch_Pillar`), carteles `16:9` (`MI_Arch_Start`, `MI_Arch_Finish`, `MI_Arch_CP`) y placas colgantes `3:2` (`MI_Arch_CP01`..`CP04`, `245 cm` libres de altura).
  - *Shader `M_Alpine_ArchBanner`*: Usa `Step(0.5, Abs(VertexNormalWS.B))` para tapar las caras superior/inferior en color sólido; al cruzar cada checkpoint los LEDs y tapices del suelo cambian de azul (`MI_Alpine_Origin`) a esmeralda (`MI_Alpine_CheckpointCleared`) acompañados de chispas VFX y timbre SFX.
]

Dado que `fort_vehicle` en UEFN no expone `SetVelocity` y conserva la inercia al teletransportar, cada checkpoint integra una zona plana recta de `~22 m` (`BankRad = 0`, `+10 m` de entrada y `+12 m` de salida) junto con una ráfaga de estabilización de 3–4 ticks (`RespawnHeightOffsetCm = 55.0`) y respaldo antibucle si ocurre una segunda caída en `< 3.0 s`.

== Mundo Alpino Vivo y `SM_Gorila_Kaiju` Dinámico en Meta

#captura("shot_02_alpine_village.png", [Calle de lanzamiento de la Aldea Alpina (`AlpineVillage_MainLodge`, `CozyCabin`, `StiltedCabin`, muros de neumáticos, farolas, banderas de carrera y túnel `Ice House Hut B`) flanqueando la recta inicial.])

#captura("shot_03_frozen_waterfall.png", [Cascada Congelada (`BP_Hera_EchoFrost_Frozen_Waterfall_A`) enmarcada por acantilados nevados y vegetación otoñal/invernal a lo largo del valle alpino.])

#captura("shot_04_gorila_kaiju.png", [`SM_Gorila_Kaiju` retopologizado (`29.715 tris`, `44,7 MB` de memoria estimada con Tripo `v2.0`), generado dinámicamente junto a la recta final y el arco `META` de cada etapa (`Scale = 34.0`, desplazamiento lateral alterno `±2750 cm`, `Collidable = false`) sobre un pedestal de granito.])
