// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 1: Pistas Procedurales
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(1, "Mundo Alpino, 9 Modos, Bosque, Trials 2.5D y Arcos", estado: "Completado", modulos: ("Spline Math", "9 Arquetipos", "Bosque Alpino", "Trials 2.5D"))

#objetivo[
  Explicar cómo *DBV Alpine Ridge MX* combina el valle alpino de `MotocrossAlpino` con las pistas que genera Verse (`spline_math.verse` + `track_generator_component.verse`): los nueve modos, sus trazados, el *Bosque Alpino*, *Trials 2.5D*, Ski Jumping, los arcos y la reaparición.
]

== Mundo Alpino Híbrido + Motor de Etapas en Tiempo de Ejecución

#atencion[
  *Restricción verificada de UEFN 44.00:* La API de Verse (`++Fortnite+Release-44.00-CL-61384392`) no expone un componente `spline` en runtime ni deformación dinámica del terreno. Mantener los picos estáticos fuera del corredor spline (`X = 800..105000 cm`, `|Y| <= 6500 cm`) mientras se garantiza una calle recta de aldea al inicio permite infinitas permutaciones deterministas sin colisiones estáticas.
]

#tabla(
  (1.1fr, 1.9fr, auto),
  [*Capa*], [*Responsabilidad Implementada*], [*Implementación en UEFN 44*],
  [Mundo Alpino Estático y Corredor Aldea], [Suelo nevado del valle (`Z = 0`), plataforma de salida (`Z = 1500`), 9 picos nevados, 8 acantilados, calle de la Aldea Alpina (`|Y| ~ 1200–2000`) con túnel `Ice House Hut B` (`X = 4363..5054`), props de circuito (muros de neumáticos, farolas, banderas), Cascada Congelada y Arco Boreal.], [Actores de `MotocrossAlpino`],
  [Bosque Alpino], [Unos 3900 pinos nevados de varios tamaños colocados con PCG, que cubren cerca del 60 % del recorrido del modo Bosque y clarean hacia la aldea y la meta, más 25 cabañas de troncos.], [Volumen y grafo PCG en `MotocrossAlpino`],
  [Motor de 9 Arquetipos y Piscina Grand Prix], [Losas `MyBox` alineadas por cuerda en 9 arquetipos, 5 superficies, zonas de vuelo Ski Jumping, 26 bloques `Racetrack Gallery E`, bifurcaciones Nv 3+, Arcos Truss Unificados y `SM_Gorila_Kaiju` en meta.], [Los módulos Verse de pista y de carrera (capítulo 4)],
)

== Losas Alineadas por Cuerda y Suspensión Sin Escalones

Cada etapa recibe `(Seed: int, DifficultyLevel: int)` (más el arquetipo fijado opcionalmente desde el Selector de Modo) en `/Verse.org/SpatialMath` (coordenadas LUF: `Forward = X`, `Left = -Y`, `Up = Z`) y sintetiza puntos de control Catmull-Rom enrasados con `Alpine_Origin_Pad` en `(800, 0, 1500)`:

- *Calle de la Aldea y Túnel de Hielo*: Todas las etapas arrancan rectas por `Y = 0, Z = 1500` entre cabañas alpinas, muros de neumáticos, farolas y banderas, estrechándose con limpieza (`560 cm`) al cruzar el túnel `Ice House Hut B` antes de enlazar con tablas de cedro `M_Alpine_WoodPlanks` (o bloques de asfalto modulares en `Forward = 7200` en `GRAND PRIX ALPINO`).
- *Alineación por cuerda*: Los muestreos consecutivos $A -> B$ se unen mediante `MakeShortestRotationBetween` y `MakeChordSlabTransform` con peralte controlado $beta(t)$ (limitado a `[-0.35, 0.35] rad`), garantizando una suspensión suave sin escalones entre rampas.
- *Muestreo adaptativo y solapamiento*: Los tramos normales muestrean a `SegmentStepCm = 240`; rampas, aterrizajes, huecos de salto y whoops se estrechan a `RampStepCm = 140`, con `SeamOverlapCm = 14` de solapamiento en cada junta.
- *Colisión unificada y pilares de granito*: Todas las losas instancian `/UEFNBootcampVerseProject/Meshes/MyBox` (`100 × 100 × 100 cm`, pivote inferior central `Z = 0`, casco convexo de 8 vértices, `BlockAll`), apoyadas cada `10` losas a partir de `X >= 6800` sobre pilares verticales `MI_Alpine_Support` anclados a `ValleyFloorUp = -400`.

#figura("track_archetypes_flow.svg", [Recorrido de una etapa: aldea y túnel de hielo, sectores generados, checkpoints con zona plana de ~22 m, bifurcación desde el nivel 3 y meta. Abajo, los nueve arquetipos en el orden de una copa.])

== Nueve Arquetipos y Cinco Superficies

*Arcade Mix* recorre los *9 arquetipos* en este orden (`ResolveStageTheme`, `Mod[SafeLevel - 1, 9]`) y termina. En un *modo suelto*, el arquetipo es siempre el mismo y sube el nivel:

#tabla(
  (auto, 1.25fr, auto, 2fr),
  [*Ciclo*], [*Arquetipo de Etapa*], [*Superficie Principal*], [*Rasgos Distintivos de Pista y Jugabilidad*],
  [`Nv 1`], [`CRESTA ALPINA`], [`MI_Alpine_Dirt` (`Gravel` Nv 9+)], [Cresta alpina equilibrada con gran salto, horquillas peraltadas, puente S de madera, whoops/step-ups y salto final.],
  [`Nv 2`], [`SKI JUMPING ALPINO`], [`MI_Alpine_SnowTrack`], [Primer salto con hueco de 28 m y salto final desde una torre de 85 m, con unos 90 m de vuelo calculados. Seis etapas: La Gran Subida, Torre en Espiral, Doble Trampolín, Vuelo Largo, Puentes en el Cielo, y Eslalon y Doble Espiral.],
  [`Nv 3`], [`TRIALS ALPINO 2.5D` ★], [Madera, troncos y acero], [*Cámara lateral* sobre un carril recto con 12 trazados: troncos, *looping de 360°*, viga de acero y obstáculos móviles.],
  [`Nv 4`], [`GRAND PRIX ALPINO`], [`Racetrack Gallery E` Asfalto], [Circuito modular de asfalto enlazando 23 piezas enrasadas de 10,24 m de ancho (`Straight4x1`, `Bridge4x1`, `SLeft`, `SRight`, `RampUp`, `RampLanding`, `Finishline1x1`) de la piscina `GrandPrixPool`.],
  [`Nv 5`], [`DESCENSO GLACIAR`], [`MI_Alpine_SnowTrack`], [Bajada veloz sobre nieve compactada con peraltes amplios, saltos step-down dobles y whoops rítmicos.],
  [`Nv 6`], [`PUERTO DE MONTAÑA`], [`MI_Alpine_Asphalt`], [Puerto técnico de asfalto que combina horquillas de alto peralte, subidas escalonadas y curvas enlazadas.],
  [`Nv 7`], [`PUENTES DEL ABISMO`], [`MI_Alpine_Gravel` + `WoodPlanks`], [Puentes S estrechos de madera de cedro `M_Alpine_WoodPlanks` suspendidos sobre el valle con bordes naranjas visuales.],
  [`Nv 8`], [`CAÑÓN DE WHOOPS`], [`Dirt` / `SnowTrack` (alternado)], [Densas secciones consecutivas de olas rítmicas (`RampStepCm = 140`) que premian el control del gas y la suspensión.],
  [`Nv 9`], [`BOSQUE ALPINO`], [`MI_Alpine_Dirt`], [Camino a ras de suelo por el valle, entre árboles, con puentes y saltos y cuatro variantes.],
)

=== Seis tramos nuevos y seis trazados por modo
La v0.3.0 añade *espiral peraltada*, *salto a dos alturas*, *túnel de hielo*, *puente roto*, *eslalon entre rocas* y *balancín gigante*. Cresta, Descenso, Puerto, Puentes y Whoops tienen seis trazados cada uno, nunca repiten un tramo dos veces seguidas y recorren todos sus trazados antes de volver a uno.

Desde el *Nivel de Dificultad 3*, las etapas spline (`GlacierDescent`, `MountainPass`, `SkyBridges`, `WhoopsCanyon`, `AlpineRidge`) generan una *Bifurcación Riesgo/Recompensa* (`ForkControlPoints`) señalizada por un *arco metálico ámbar* (`BuildForkArchEntities`), eligiendo entre la ruta principal peraltada o un atajo elevado más estrecho.

== `BOSQUE ALPINO` — El Camino a Ras de Suelo

El camino sale de la aldea, baja al fondo del valle y cruza el bosque. Tiene cuatro checkpoints y cuatro variantes sobre el mismo recorrido: *clásica*, *pasarela* entre las copas, *colinas* y *salto tras salto*.

- *Salirse del camino*: hay un aviso y, si sigues fuera más de `2.2 s`, vuelves al último checkpoint con un fallo.
- *Caer en un hueco o debajo de la pista*: vuelves a los `0.8 s`.
- *Saltos*: el hueco empieza en la cresta de la rampa, para que la moto salga volando y no se meta bajo el aterrizaje.

== `TRIALS ALPINO 2.5D` — Cámara Lateral y Precisión

Es la etapa 3 de cada copa y también un modo propio. La moto avanza por un carril recto que se ve de lado, y lo que cuenta es no fallar. Sus *12 trazados* combinan estos obstáculos:

- *Troncos de equilibrio*: estrechos, sobre huecos y sin quitamiedos.
- *Looping de 360°*: hay que entrar con velocidad; no hay impulso automático. Superarlo da puntos, monedas y Nitro.
- *Viga de acero*: `155 cm` de ancho, sin protección.
- *Plataformas elevadoras* e *islas móviles*: espera el momento y sube.
- *Balancines*: vuelcan cuando la moto pasa del centro.
- *Troncos giratorios*: giran descentrados y empujan hacia un lado.

El botón de trucos (#kbd("Click Der") / #kbd("L2")) mantenido en el suelo sirve de *freno de ayuda*.

#nota-dev(titulo: "Cámara y looping")[
  La cámara lateral la lleva la secuencia `Alpine_TrialsCamSequence` (`LS_TrialsSideCam`); `ForceStopTrialsSideCamera` la apaga al llegar a meta, reiniciar, cambiar de modo o volver a la portada. El looping usa `MakeShortestRotationBetween`, y el suelo de caída está fijo a `1150 cm`.
]

=== Puntuación de Ski Jumping (`UpdateSkiJumpTracking`)
En `SKI JUMPING ALPINO`, despegar de una rampa gigante activa el medidor de vuelo en el HUD (metros y tiempo en aire). Al aterrizar se evalúa el centrado lateral respecto a `CenterLeftCm`:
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

Cada checkpoint tiene una zona plana y recta de `~22 m`. Al reaparecer, la moto se recoloca una sola vez y sale a unos `35 km/h` (casi parada en la salida), en vez de conservar la velocidad de la caída. Si una moto pasa de `252 km/h` por un error de física, se cambia por otra en el último checkpoint, sin sumar fallo.

== Mundo Alpino Vivo y `SM_Gorila_Kaiju` Dinámico en Meta

#captura("shot_02_alpine_village.png", [Calle de lanzamiento de la Aldea Alpina (`AlpineVillage_MainLodge`, `CozyCabin`, `StiltedCabin`, muros de neumáticos, farolas, banderas de carrera y túnel `Ice House Hut B`) flanqueando la recta inicial.])

#captura("shot_03_frozen_waterfall.png", [Cascada Congelada (`BP_Hera_EchoFrost_Frozen_Waterfall_A`) enmarcada por acantilados nevados y vegetación otoñal/invernal a lo largo del valle alpino.])

#captura("shot_04_gorila_kaiju.png", [`SM_Gorila_Kaiju` retopologizado (`29.715 tris`, `44,7 MB` de memoria estimada con Tripo `v2.0`), generado dinámicamente junto a la recta final y el arco `META` de cada etapa (`Scale = 34.0`, desplazamiento lateral alterno `±2750 cm`, `Collidable = false`) sobre un pedestal de granito.])
