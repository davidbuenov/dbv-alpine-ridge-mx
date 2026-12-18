// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 0: Visión y Pilares
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(0, "Visión del Juego y Pilares de Diseño", estado: "Completado", modulos: ("Diseño", "Arquitectura", "Fases 0–4"))

#objetivo[
  Definir la identidad confirmada de *DBV Alpine Ridge MX*, resumir todos los pilares jugables, de cámara, medallas, progresión y acabado audiovisual implementados para sesiones Solo y Multijugador, y registrar la entrega completa desde la Fase 0 hasta la Fase 4 en UEFN 44.00.
]

== ¿Qué es DBV Alpine Ridge MX?

*DBV Alpine Ridge MX* es una experiencia de *motocross alpino procedural punto a punto* construida en Unreal Editor for Fortnite (UEFN 44.00) con una arquitectura *Scene Graph first* en Verse. En lugar de dar vueltas repetitivas a circuitos estáticos, los pilotos salen desde `Alpine_Origin_Pad` (`Z = 1500 cm`), atraviesan una aldea alpina viva y el túnel de hielo `Ice House Hut B`, y corren hacia un monumental arco metálico de meta sobre una etapa determinista sintetizada a partir de `(Seed, DifficultyLevel)`.

Cada etapa dura aproximadamente *80–95 segundos* e intercala *8 arquetipos distintos* sobre tres ritmos complementarios:
+ *Fluidez alpina a alta velocidad, megasaltos y Grand Prix de asfalto* — saltos step-up/step-down, cañones de whoops, trampolines olímpicos gemelos (`SKI JUMPING ALPINO`) y circuitos modulares de asfalto de Fortnite (`GRAND PRIX ALPINO`) sobre cinco superficies rotatorias (`Dirt`, `SnowTrack`, `Asphalt`, `Gravel` y tablas de cedro `M_Alpine_WoodPlanks`).
+ *Auténtico Trials Alpino 2.5D (`TRIALS ALPINO 2.5D`)* — cámara lateral oblicua a `78°` sobre un carril guiado recto de obstáculos verticales que incluye troncos longitudinales octogonales de pino para equilibrismo, un *Looping Vertical Helicoidal de 360°* con impulso automático de entrada, escalinata industrial y una estrecha viga I de acero de `155 cm` sin quitamiedos.
+ *Medallas Globales, Mejoras, Cambio de Piloto en Vivo y Audio/VFX Arcade* — todos los arquetipos registran `FALLOS` globales y otorgan Medallas (*Bronce / Plata / Oro / Platino*), respaldados por un Selector de Modo compacto al inicio (*Arcade Mix* frente a *Arquetipo Favorito*), mejoras persistentes `weak_map`, *Turbo Nitro* recargable, *combos aéreos de 5 acrobacias*, cambio visible real de modelo de personaje entre 6 pilotos y una suite completa de 14 dispositivos de Audio y VFX (Fase 4.1).

#captura("shot_01_origin_valley.png", [Nivel activo `MotocrossAlpino` visto desde `Alpine_Origin_Pad` (`Z = 1500 cm`) sobre el valle alpino nevado, la calle de la aldea, pinos, cabañas y la cascada congelada.])

#figura("architecture_hybrid.svg", [Arquitectura procedural híbrida de DBV Alpine Ridge MX al finalizar la Fase 4: mundo alpino estático + piscina modular Grand Prix en `MotocrossAlpino`, 6 módulos Verse Scene Graph y dispositivos Creative mínimos incluyendo la cámara lateral Trials 78°, 6 disfraces de pilotos y 14 dispositivos de Audio/VFX de Fase 4.1.])

== Pilares de Diseño Confirmados

#tabla(
  (1.25fr, 2.55fr, 1.15fr),
  [*Pilar*], [*Regla de Diseño Implementada*], [*Estado*],
  [Flujo Punto a Punto y Medallas], [Origen a Destino (~90 s objetivo) con arcos metálicos unificados (`SALIDA`, `CP 01–04`, `META`), `FALLOS` globales + Medallas (`Bronce`/`Plata`/`Oro`/`Platino`), pantalla de victoria `T_WinnerTrophy` (~6 s) y escalado automático `DifficultyLevel + 1` (`Seed + 17`).], [Completado],
  [8 Arquetipos + Trials 2.5D], [Losas Catmull-Rom alineadas por cuerda (`MakeChordSlabTransform`) intercaladas con `SKI JUMPING ALPINO`, *`TRIALS ALPINO 2.5D`* (cámara 78°, troncos, looping 360°, viga I) y `GRAND PRIX ALPINO` (26 bloques `Racetrack Gallery E`).], [Completado],
  [Selector de Modo y UI Compacta], [Modal compacto autoajustable de 4 pestañas (`button_quiet` + marcos `Fill × Fill`, ocultando el HUD en carrera) que abre al entrar y con `[B]` para elegir *Arcade Mix* (`Nv 1..8`) o fijar cualquier arquetipo, con reinicio instantáneo de Checkpoint o Etapa.], [Completado],
  [Bioma Alpino Vivo y Audio/VFX], [Valle nevado, calle de la Aldea Alpina + túnel `Ice House Hut B`, props estilo Carrera, `SM_Gorila_Kaiju` dinámico junto a meta y 14 dispositivos de Audio/VFX (`ELEC ALTITUDE`, 5 SFX por jugador, fuegos artificiales/confeti, nieve y auras).], [Completado],
  [Mejoras, Trucos y 6 Pilotos Reales], [Economía persistente `weak_map`, 4 ejes de mejora (`Velocidad`, `Turbo`, `Control`, `Acrobacias`), `Dirt Bike` + `Sport Bike`, 5 trucos aéreos con tutoriales animados, 6 pilotos con cambio visible `disguise_device` (`MI SKIN`), guardrails MP y Doble Clasificación por nivel.], [Completado],
)

== Seguimiento de Hitos de Desarrollo

#tabla(
  (0.85fr, 2.65fr, 1.0fr),
  [*Fase*], [*Alcance e Hitos Entregados*], [*Estado*],
  [Fase 0], [Visión del juego, título oficial (*DBV Alpine Ridge MX*), memoria del proyecto y sistema editorial del manual en Typst.], [Completado],
  [Fase 1], [Nivel dedicado `MotocrossAlpino`, colisión convexa sólida `MyBox` y motor spline sin escalones alineado por cuerda.], [Completado],
  [Fase 2], [Shader maestro PBR procedural `M_Alpine_Base` + biblioteca `MI_Alpine_*`, valle alpino poblado, flujo de checkpoints, HUD limpio y progresión automática `Nv+1`.], [Completado],
  [Fase 2.5], [Zonas seguras rectas antibucle de ~22 m, superficies `SnowTrack`/`Asphalt`/`Gravel`, arquetipos modulares + bifurcaciones Nv 3+, avisos Co-Driver, Aldea Alpina y `SM_Gorila_Kaiju` retopologizado con Tripo (29.715 tris, 0 errores).], [Completado],
  [Fase 2.6], [Calle de la Aldea Alpina + túnel `Ice House Hut B` + props estilo Carrera, `M_Alpine_WoodPlanks`, Arcos de Campeonato Unificados (Propuesta B) con `M_Alpine_ArchBanner`, `SM_Gorila_Kaiju` dinámico en meta, minimapa nativo (`Alpine_MapController` + 5 `MapIndicators`), `SKI JUMPING ALPINO` y `GRAND PRIX ALPINO` (26 bloques modulares).], [Completado],
  [Fase 3], [Progresión persistente `weak_map` (`progression_state.verse`), Garaje interactivo `[B]` (`garage_ui.verse`), Turbo Nitro recargable (`movement_modulator_device`), 4 mejoras (Nv 0–3), `Sport Bike` desbloqueable, 5 acrobacias + tutoriales animados, Paddock 3D de 6 pilotos, Doble Clasificación por nivel, guardrails antibola de nieve en MP y control de versiones `Lore`.], [Completado],
  [Fase 3.5], [8.º arquetipo *`TRIALS ALPINO 2.5D`* en Nivel 3 (`Alpine_TrialsCamera` a 78° oblicuos, 3 troncos longitudinales octogonales de pino, looping vertical helicoidal de 360° con impulso automático, escalinata industrial y viga I de acero de `155 cm`); `FALLOS` globales y Medallas (`Bronce`/`Plata`/`Oro`/`Platino`); Selector de Modo al inicio (*Arcade Mix* vs. *Arquetipo*) con UI compacta; 6 `disguise_device` dedicados para cambio real de personaje.], [Completado],
  [Fase 4], [Suite completa de 14 dispositivos de Audio y VFX de Fase 4.1 (`Gameplay/Phase4`: radio `ELEC ALTITUDE`, 5 SFX no espacializados, fuegos artificiales y confeti en meta, chispas en checkpoints, polvo en aterrizajes, nieve dinámica y auras de Nitro/Nieve/Truco) + manual bilingüe EN + ES en Typst (`v0.5.0`, Fase 4.2).], [Completado],
)

#decision("Alcance de Producción Completo (v0.5.0)", id: "D-3.5 / D-4.2")[
  Todos los hitos jugables, visuales, competitivos, audiovisuales y de documentación bilingüe desde la Fase 0 hasta la Fase 4 están implementados y verificados (`SolarisEditor.VerseSourceEditorSubsystem.BuildAll` = `[]`, 0 errores): 8 arquetipos intercalados incluyendo `TRIALS ALPINO 2.5D` con cámara lateral 78° y looping vertical 360°, sistema global de Fallos y Medallas, Selector de Modo y Garaje compactos, cambio real de modelo para los 6 pilotos, Doble Clasificación, 14 dispositivos de Audio y VFX y manuales completos en inglés y español.
]

#nota-dev(titulo: "Control de Versiones y Política del Prototipo Heredado")[
  Unreal Revision Control (`Lore`) está activo en el proyecto (`activeProvider: "Lore"`). Los guardados del nivel se agrupan en una única llamada por hito completado mediante `SaveAsset("/UEFNBootcampVerseProject/MotocrossAlpino")` para mantener limpio el historial de copias de seguridad. El prototipo urbano anterior `/UEFNBootcampVerseProject/Carrera` se conserva intacto como referencia; todo el desarrollo activo reside exclusivamente en `/UEFNBootcampVerseProject/MotocrossAlpino`.
]
