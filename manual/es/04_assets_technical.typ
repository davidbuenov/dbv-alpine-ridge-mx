// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 4: Referencia Técnica
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(4, "Referencia Técnica, Módulos Verse, Dispositivos y Assets", estado: "Completado", modulos: ("Verse", "Scene Graph", "PBR", "Audio/VFX", "Dispositivos", "Lore"))

#objetivo[
  Mantener la referencia de ingeniería definitiva de la versión *v0.5.0* (Fases 0–4 completas): los 6 módulos Verse Scene Graph de producción, todos los dispositivos Creative cableados en `MotocrossAlpino` (cámara Trials 78°, 6 disfraces de pilotos y 14 dispositivos de Audio/VFX), APIs y lecciones verificadas de UEFN 44.00, biblioteca PBR y registro de assets 3D.
]

== Arquitectura Verse Implementada (`/UEFNBootcampVerseProject/AlpineMX/`)

Los seis módulos de producción compilan limpios con `SolarisEditor.VerseSourceEditorSubsystem.BuildAll` (`[]` errores), llevan la cabecera DBV de 6 líneas y siguen el patrón *Scene Graph first* montados sobre la entidad raíz `AlpineTrackGenerator` en `(0, 0, 0)`:

#tabla(
  (1.6fr, 3.8fr),
  [*Módulo Verse*], [*Responsabilidades Implementadas*],
  [`spline_math.verse`], [Matemática pura `<computes>`/`<reads>` Catmull-Rom en `/Verse.org/SpatialMath` (LUF), *8 arquetipos intercalados* (`ResolveStageTheme`, `ResolveStageThemeWithMode`), `BuildAlpineTrialsProfile` (`BalanceLog`, `VerticalLoop`, `SteelBeam`, `trials_loop_data`), `StageParTimeSec`, corredor Aldea + `Ice House Hut B`, `SkiJumpZones`, 23 piezas `ModularRoadPieces` para `AlpineGrandPrix`, `ForkControlPoints` Nv 3+, zonas seguras rectas de ~22 m y avisos `Callouts`.],
  [`track_generator_component.verse`], [Componente Scene Graph que genera/destruye losas `MyBox` alineadas por cuerda (`SegmentStepCm = 240`, `RampStepCm = 140`, `SeamOverlapCm = 14`), `RebuildTrackWithMode`, troncos octogonales de pino, looping helicoidal de 36 losas (`MakeShortestRotationBetween` con signo exacto), viga I metálica, 5 superficies, Arcos Truss Unificados (`SALIDA`, `CP 01–04`, `META`) + bifurcaciones ámbar, cambio LED azul-esmeralda y `SM_Gorila_Kaiju` dinámico en meta.],
  [`progression_state.verse`], [Perfil `<persistable>` `alpine_player_profile` y `alpine_level_record` (`BestMedalTier`) en `weak_map(player, alpine_player_profile)`: monedero (`180` iniciales), 4 curvas de mejora (`Speed`, `Turbo`, `Control`, `Tricks`), desbloqueo `Sport Bike` (`240` Monedas o Nv 2), `EvaluateStageMedal` global (`Bronce`/`Plata`/`Oro`/`Platino`) y bonificaciones, 6 especialidades de pilotos, catálogo de 5 trucos, `SeenTutorialMask`, límites antibola de nieve MP y ordenación Top 6 de Doble Clasificación.],
  [`garage_ui.verse`], [Modal compacto autoajustable aislado en `/UnrealEngine.com/Temporary/SpatialMath` (`vector2`, `player_garage_modal`, `ui_input_mode.All`, `ZOrder = 50`, `button_quiet`, marcos `Fill × Fill` y velo oscuro) abierto al entrar y con `[B]` mediante `garage_ui_delegate`: Pestaña 3 (*MODO* — Arcade Mix vs. 8 Arquetipos + Reinicio Rápido), Pestaña 0 (*MEJORAS*), Pestaña 1 (*PILOTOS* + `MI SKIN`) y Pestaña 2 (*RÉCORDS* con Medallas y Fallos).],
  [`race_hud.verse`], [HUD no intrusivo con método `SetHudVisible(logic)` que deja despejada la esquina superior derecha para el minimapa nativo: modo/nivel/arquetipo, `FALLOS` y tiempo Oro, banda de piloto/moto/monedas/trucos, barra `RUTA A LA CIMA`, Co-Driver, medidor Ski Jumping, barra Turbo Nitro, píldora de combo aéreo, banner `AnimateUnlockTutorial`, avisos y tarjeta de victoria `T_WinnerTrophy` (~6 s) con Medalla y Rango Doble.],
  [`race_manager_component.verse`], [Componente Scene Graph implementando `garage_ui_delegate`: dirige el bucle Solo/MP, sincroniza `GrandPrixPool`, 5 `MapIndicators`, `TrialsCamera` (78°), 6 `RiderDisguises`, `TurboModulator`, 3 `input_trigger_device`, impulso de looping 360° (`UpdateLoopBoostTracking`), combos aéreos y Ski Jumping, 14 dispositivos Audio/VFX de Fase 4.1 (música, 5 SFX, fuegos/confeti, chispas/polvo, nieve móvil y 3 auras), reaparición antibucle, Medallas, Doble Clasificación y escalado `DifficultyLevel + 1`.],
)

== Dispositivos Creative Activos y Organización en el Outliner (`MotocrossAlpino`)

Solo las capacidades que Scene Graph aún no cubre nativamente se conectan mediante dispositivos `@editable` organizados en carpetas limpias:

#tabla(
  (1.5fr, 1.35fr, 2.55fr),
  [*Carpeta / Dispositivo*], [*Clase de Dispositivo*], [*Configuración Verificada y Rol en Ejecución*],
  [`Gameplay/Phase4` (14 disp.)], [`radio_device`, 5× `audio_player_device`, 5× `vfx_spawner_device`, 3× `visual_effect_powerup_device`], [`Alpine_RadioMusic` (`ELEC ALTITUDE`); `SFX_Checkpoint`, `Nitro`, `TrickLanding`, `Fault`, `Victory` (`Instigator Only`, sin espacialización); `VFX_FinishFireworks`, `FinishConfetti`, `CheckpointBurst`, `LandingBurst`, `AmbientSnow`; auras `VFX_NitroAura`, `SnowAura`, `TrickFlash`.],
  [`Gameplay/Phase3` (12 disp.)], [`gameplay_camera_fixed_angle_device`, `movement_modulator_device`, 3× `input_trigger_device`, 6× `disguise_device` + reserva], [`Alpine_TrialsCamera` (cámara lateral 78°); `TurboModulator` (velocidad pasiva, Nitro y loop 360°); `TurboInput` / `TrickInput` / `GarageInput`; `RiderDisguises[0..5]` (cambio visible de personaje por piloto, sin rotura por daño/ataque) + `TeamUniformDisguise`.],
  [`Gameplay/Spawners`], [`vehicle_spawner_dirtbike_device`, `vehicle_spawner_sportbike_device`], [Flotas de motos en `Alpine_Origin_Pad` (`Dirt Bike` + `Sport Bike` con turbo Shift), enlazadas vía `AgentEntersVehicleEvent` y `AssignDriver`.],
  [`Gameplay/RiderPaddock`], [6× `character_device`], [Escaparates 3D interactivos de *Burnoff*, *Control*, *Hairpin*, *Jade Racer*, *Overtaker* y *Alpine Ace* (`EnableCharacterCollision = False`, dispara `PlayEmote()` + cambio real de personaje).],
  [`Alpine_MapController` y 5× `Device_MapIndicator_V2`], [Minimapa y Balizas], [`MapController` en `(54000, 0, -500)` (`Size = 240`, `Height = 35`, malla oculta en juego); 4 indicadores `CP` + 1 `META` teletransportados en cada etapa.],
  [`Alpine_RaceManager`, `AlpineRaceCP_01..04`, `Alpine_HUDController`], [Aislamiento de Carrera y HUD], [`Device_RaceManager_V2` silenciado (los 7 flags nativos a `False`); 4 checkpoints estacionados; `Alpine_HUDController` + `IslandSettings0` ocultan interfaz BR.],
  [`GrandPrixPool` (26 actores)], [`creative_prop` (`CRG_Racetrack`)], [Bloques modulares de asfalto `Racetrack Gallery E` (`bIsSpatiallyLoaded = false`), mostrados exclusivamente en etapas `GRAND PRIX ALPINO`.],
)

== APIs de UEFN 44.00 y Lecciones de Producción Verificadas

#tabla(
  (1.75fr, 1.25fr, 2.4fr),
  [*API / Restricción*], [*Módulo / Herramienta*], [*Regla de Producción Verificada*],
  [`/Verse.org/SpatialMath` vs. Temporary], [Verse Math / UI], [Usar coordenadas LUF (`Forward`, `Left`, `Up`) en lógica 3D y aislar `/UnrealEngine.com/Temporary/SpatialMath` (`vector2`) exclusivamente en `race_hud.verse` y `garage_ui.verse`.],
  [Rotación Exacta en Looping 360°], [`spline_math.verse`], [Emplear `MakeShortestRotationBetween` (nunca `ArcCos` sin signo) en loopings verticales de 360° para que las losas invertidas mantengan tangentes suaves sin volteos.],
  [`audio_player_device.Play(Agent)`], [`/Fortnite.com/Devices`], [Configurar `Can Be Heard By = Instigator Only`, `Play Location = Instigating Player` y desactivar espacialización/atenuación ofrece SFX arcade nítidos en todo el kilómetro de pista.],
  [`vfx_spawner_device` y `visual_effect_powerup_device`], [`/Fortnite.com/Devices`], [Combinar `TeleportTo[transform]` + `Restart()` en `vfx_spawner_device` reutilizables con `visual_effect_powerup_device.Pickup(Agent)` ocultos logra auras limpias sin objetos flotantes.],
  [UI Compacta con `button_quiet`], [`/Fortnite.com/UI`], [Evitar fondos de tamaño fijo tras botones de UEFN; usar `button_quiet` con textos cortos en contenedores `Fill × Fill` y ocultar el HUD (`SetHudVisible(false)`) con el modal abierto.],
  [Cambio Real con 6× `disguise_device`], [`CreativeDeviceSubsystem`], [Desactivar `DisguiseBreaksOnAttack` y `DisguiseBreaksOnDamaged` en cada `disguise_device` permite aplicar `ApplyDisguise(Player)` al elegir piloto y restaurar con `RemoveAnyDisguise(Player)`.],
  [World Partition y Guardado Único], [`AssetToolset` / `Lore`], [Marcar `bIsSpatiallyLoaded = false` en los `creative_prop` referenciados desde Scene Graph y guardar UNA SOLA VEZ por hito con `SaveAsset("/UEFNBootcampVerseProject/MotocrossAlpino")`.],
)

== Biblioteca de Materiales PBR y Arcos (`/UEFNBootcampVerseProject/AlpineMX/Materials/`)

#tabla(
  (1.9fr, 1.2fr, 2.3fr),
  [*Material / Instancia*], [*Categoría*], [*Rol en `MotocrossAlpino`*],
  [`M_Alpine_Base` -> `MI_Alpine_Dirt`, `SnowTrack`, `Asphalt`, `Gravel`], [Superficies de Pista], [Shader maestro PBR procedural (`NOISEFUNCTION_GradientALU`/`ValueALU`) para las 4 superficies spline.],
  [`M_Alpine_WoodPlanks`], [Madera / Troncos], [Tablas de cedro estilo Carrera aplicadas en `PrecisionBridge`, salidas de aldea y troncos octogonales de `AlpineTrials`.],
  [`MI_Alpine_Support`, `Ramp`, `SnowValley`], [Pista y Bioma], [Pilares verticales de granito, rampas/bordes de alto contraste y nieve del valle (`Z = 0`).],
  [`MI_Alpine_Origin`, `Finish`, `CheckpointCleared`], [LEDs y Tapices], [Estado azul pendiente -> esmeralda superado en raíles y tapices de checkpoint, más plataforma dorada de meta.],
  [`M_Alpine_ArchBanner` -> `MI_Arch_Start`, `Finish`, `CP`, `CP01..04`, `Pillar`], [Carteles Oficiales], [Carteles con proporción exacta (`16:9`, `3:2` colgantes `CP 01–04`, `2:3` pilares) y enmascarado `|VertexNormalWS.Z| >= 0.5`.],
  [`MI_Arch_TrussMetal`, `NavyPanel`, `TealPanel`], [Estructuras y Viga I], [Aluminio cepillado suave (`NormalStrength = 0`) para arcos y viga I de `155 cm` en `AlpineTrials`, azul marino y verde esmeralda.],
)

== Niveles, Control de Versiones y Registro de Assets 3D

#tabla(
  (1.3fr, 1.25fr, 1.65fr, 1.6fr),
  [*Asset / Sistema*], [*Origen*], [*Ruta en UEFN*], [*Notas Técnicas Verificadas*],
  [`MotocrossAlpino`], [Nivel Activo UEFN], [`/UEFNBootcampVerseProject/MotocrossAlpino`], [Isla alpina activa; compila (`BuildAll = []`) y valida limpia. Protegida por `Lore` URC.],
  [`Carrera`], [Referencia Heredada], [`/UEFNBootcampVerseProject/Carrera`], [Prototipo urbano inicial intacto; inspiración para props de circuito y madera.],
  [`MyBox`], [Malla del Proyecto], [`/UEFNBootcampVerseProject/Meshes/MyBox`], [100×100×100 cm, pivote inferior central `Z = 0`, casco convexo de 8 vértices (`BlockAll`) para losas, troncos, looping 360°, pilares y arcos.],
  [`SM_Gorila_Kaiju`], [Tripo `retopology v2.0`], [`.../GorilaKaiju/model/StaticMeshes/SM_Gorila_Kaiju`], [Retopologizado de 1,49M a *29.715 tris* (`44,7 MB` estimados) con mapas PBR horneados. Generado dinámicamente junto a `META` (`Scale = 34`, `Collidable = false`).],
  [Aldea, Túnel y Props], [Prefabs Fortnite / Hera], [`AlpineWorld/Village` y `Landmarks`], [Cabañas alpinas (`MainLodge`, `CozyCabin`, `StiltedCabin`, `Watchtower`), túnel `Ice House Hut B`, `Tirewall_01`/`A`, `StreetLight_Yellow`, `Prop_Racetrack_Flag`, `Frozen_Waterfall`, `Cliff_Boreal_Arch`.],
  [`T_WinnerTrophy`], [Textura del Proyecto], [`/davidbuenov@fortnite.com/UEFNBootcampVerseProject/Dia4`], [Mostrada en la tarjeta de victoria (~6 s) junto a la Medalla y la Doble Clasificación.],
)

== Documentación Bilingüe y Comandos de Compilación PDF (`v0.5.0`)

Este manual mantiene paridad completa en inglés y español (`dbv-unreal-ai/docs/manual/en/` y `dbv-unreal-ai/docs/manual/es/`) desde un único punto de entrada `main.typ` + `styles.typ`:
```powershell
# Compilar ediciones PDF de Desarrollo y Jugador (EN y ES) en dist/
typst compile main.typ dist/alpine-ridge-mx-en-dev.pdf    --input lang=en --input version=dev
typst compile main.typ dist/alpine-ridge-mx-en-player.pdf --input lang=en --input version=player
typst compile main.typ dist/alpine-ridge-mx-es-dev.pdf    --input lang=es --input version=dev
typst compile main.typ dist/alpine-ridge-mx-es-player.pdf --input lang=es --input version=player
```
