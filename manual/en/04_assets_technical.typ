// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 4: Technical & Asset Log
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(4, "Technical Reference, Verse Modules, Devices & Asset Log", estado: "Done", modulos: ("Verse", "Scene Graph", "PBR", "Audio/VFX", "Devices", "Lore"))

#objetivo[
  Maintain the authoritative engineering reference for *v0.5.0* (Phases 0–4 complete): all 6 production Verse Scene Graph modules, every active Creative device wired in `MotocrossAlpino` (including the 78° Trials camera, 6 rider disguises, and 14 Phase 4.1 Audio/VFX devices), verified UEFN 44.00 APIs & gotchas, the PBR material library, and the 3D/level asset log.
]

== Implemented Verse Architecture (`/UEFNBootcampVerseProject/AlpineMX/`)

All six production Verse modules compile cleanly with `SolarisEditor.VerseSourceEditorSubsystem.BuildAll` (`[]` errors), carry the 6-line DBV header, and follow the *Scene Graph first* pattern mounted on root entity `AlpineTrackGenerator` at `(0, 0, 0)`:

#tabla(
  (1.6fr, 3.8fr),
  [*Verse Module*], [*Implemented Responsibilities*],
  [`spline_math.verse`], [Pure `<computes>`/`<reads>` Catmull-Rom math in `/Verse.org/SpatialMath` (LUF), *8 interleaved stage archetypes* (`ResolveStageTheme`, `ResolveStageThemeWithMode`), `BuildAlpineTrialsProfile` (`BalanceLog`, `VerticalLoop`, `SteelBeam`, `trials_loop_data`), `StageParTimeSec`, village + `Ice House Hut B` corridor, `SkiJumpZones`, 23-piece `ModularRoadPieces` for `AlpineGrandPrix`, Lv 3+ `ForkControlPoints`, ~22 m flat checkpoint safe zones, and Co-Driver `Callouts`.],
  [`track_generator_component.verse`], [Scene Graph `component` spawning/despawning chord-aligned `MyBox` slabs (`SegmentStepCm = 240`, `RampStepCm = 140`, `SeamOverlapCm = 14`), `RebuildTrackWithMode`, octagonal longitudinal balance logs, 36-slab helical 360° vertical loops (sign-exact `MakeShortestRotationBetween`), steel I-beams, 5 track surfaces, Unified Championship Truss Arches (`SALIDA`, `CP 01–04`, `META`) + amber fork gates, blue-to-emerald checkpoint LEDs/mats, and dynamic finish-line `SM_Gorila_Kaiju`.],
  [`progression_state.verse`], [`<persistable>` `alpine_player_profile` & `alpine_level_record` (`BestMedalTier`) in `weak_map(player, alpine_player_profile)`: coin wallet (`180` starter), 4 upgrade curves (`Speed`, `Turbo`, `Control`, `Tricks`), `Sport Bike` unlock (`240` Coins or Lv 2 clear), global `EvaluateStageMedal` (`Bronze`/`Silver`/`Gold`/`Platinum`) & coin bonuses, 6-rider specialties, 5-trick catalog, `SeenTutorialMask`, MP anti-snowball caps + catch-up formulas, and Top-6 `UpsertBestTimeEntry` / `UpsertBestStuntEntry`.],
  [`garage_ui.verse`], [Isolated `/UnrealEngine.com/Temporary/SpatialMath` (`vector2`) compact auto-fitting modal (`player_garage_modal`, `ui_input_mode.All`, `ZOrder = 50`, `button_quiet`, `Fill × Fill` frames, full-screen scrim) opened on join and via `[B]` with `garage_ui_delegate`: Tab 3 (*MODO* — Arcade Mix vs. 8 Archetypes + Quick Reset), Tab 0 (*MEJORAS*), Tab 1 (*PILOTOS* + `MI SKIN`), and Tab 2 (*RÉCORDS* Dual Leaderboards with Medals & Faults).],
  [`race_hud.verse`], [Non-blocking motorsport HUD with `SetHudVisible(logic)` toggle leaving top-right clear for Fortnite's native minimap: mode/level/archetype telemetry, live `FALLOS` & Gold par target, rider/bike/coins/stunts strip, `RUTA A LA CIMA` progress bar, Co-Driver strip, Ski Jump meter, Turbo Nitro gauge, aerial combo pill, `AnimateUnlockTutorial` banner, split/stunt toasts, and ~6 s `T_WinnerTrophy` victory card with Medal + Dual Ranks.],
  [`race_manager_component.verse`], [Scene Graph `component` implementing `garage_ui_delegate`: orchestrates Solo/MP race loop, synchronizes `GrandPrixPool`, 5 dynamic `MapIndicators`, `TrialsCamera` (78° oblique), 6 live `RiderDisguises`, `TurboModulator`, 3 `input_trigger_device` actions, 360° loop auto-boost (`UpdateLoopBoostTracking`), airborne stunts & Ski Jump tracking, 14 Phase 4.1 Audio/VFX devices (music, 5 SFX, fireworks/confetti, checkpoint/landing bursts, moving snow & 3 rider auras), anti-loop respawn, Medals, Dual Leaderboards, and `DifficultyLevel + 1` escalation.],
)

== Active Creative Devices & Outliner Wiring (`MotocrossAlpino`)

Only capabilities not yet exposed by Scene Graph are bridged through `@editable` Creative devices organized cleanly in the World Outliner:

#tabla(
  (1.5fr, 1.35fr, 2.55fr),
  [*Device / Folder*], [*Device Class*], [*Verified Configuration & Runtime Role*],
  [`Gameplay/Phase4` (14 devices)], [`radio_device`, 5× `audio_player_device`, 5× `vfx_spawner_device`, 3× `visual_effect_powerup_device`], [`Alpine_RadioMusic` (`ELEC ALTITUDE`); `SFX_Checkpoint`, `Nitro`, `TrickLanding`, `Fault`, `Victory` (`Instigator Only`, non-spatialized); `VFX_FinishFireworks`, `FinishConfetti`, `CheckpointBurst`, `LandingBurst`, `AmbientSnow`; rider auras `VFX_NitroAura`, `SnowAura`, `TrickFlash`.],
  [`Gameplay/Phase3` (12 devices)], [`gameplay_camera_fixed_angle_device`, `movement_modulator_device`, 3× `input_trigger_device`, 6× `disguise_device` + fallback], [`Alpine_TrialsCamera` (78° oblique 2.5D camera); `TurboModulator` (passive speed, Nitro & 360° loop boost); `TurboInput` / `TrickInput` / `GarageInput`; `RiderDisguises[0..5]` (live visible character model swap per rider, breaks disabled) + `TeamUniformDisguise`.],
  [`Gameplay/Spawners`], [`vehicle_spawner_dirtbike_device`, `vehicle_spawner_sportbike_device`], [Origin Pad motorcycle fleets (`Dirt Bike` default + unlockable `Sport Bike` with native Shift boost), wired via `AgentEntersVehicleEvent` & `AssignDriver`.],
  [`Gameplay/RiderPaddock`], [6× `character_device`], [Interactive 3D showcases for *Burnoff*, *Control*, *Hairpin*, *Jade Racer*, *Overtaker*, and *Alpine Ace* on `Alpine_Origin_Pad` (`EnableCharacterCollision = False`, triggers `PlayEmote()` + live disguise swap).],
  [`Alpine_MapController` & 5× `Device_MapIndicator_V2`], [Minimap & Beacons], [`MapController` at `(54000, 0, -500)` (`Size = 240`, `Height = 35`, preview grid hidden in-game); 4 `CP` + 1 `META` indicators teleported dynamically per stage.],
  [`Alpine_RaceManager`, `AlpineRaceCP_01..04`, `Alpine_HUDController`], [Race & HUD Isolation], [Silenced `Device_RaceManager_V2` (all 7 native race/HUD flags `False`); 4 parked checkpoints; `Alpine_HUDController` + `IslandSettings0` hide BR build/inventory/resources/storm/reticle UI.],
  [`GrandPrixPool` (26 actors)], [`creative_prop` (`CRG_Racetrack`)], [Official Fortnite `Racetrack Gallery E` modular asphalt blocks (`bIsSpatiallyLoaded = false`), shown exclusively on `GRAND PRIX ALPINO` stages.],
)

== Verified UEFN 44.00 APIs & Production Lessons

#tabla(
  (1.75fr, 1.25fr, 2.4fr),
  [*API / Constraint*], [*Module / Tool*], [*Verified Production Rule*],
  [`/Verse.org/SpatialMath` vs. Temporary], [Verse Math / UI], [Use LUF (`Forward`, `Left`, `Up`) in 3D logic and isolate `/UnrealEngine.com/Temporary/SpatialMath` (`vector2`) strictly inside `race_hud.verse` and `garage_ui.verse`.],
  [Sign-Exact 360° Loop Rotation], [`spline_math.verse`], [Use `MakeShortestRotationBetween` (never unsigned `ArcCos` pitch) across full 360° vertical loops so overhead inverted slabs keep smooth, flip-free tangents.],
  [`audio_player_device.Play(Agent)`], [`/Fortnite.com/Devices`], [Setting `Can Be Heard By = Instigator Only`, `Play Location = Instigating Player`, and disabling spatialization/attenuation delivers crisp zero-drop arcade SFX across a 1 km mountain course.],
  [`vfx_spawner_device` & `visual_effect_powerup_device`], [`/Fortnite.com/Devices`], [Combine `TeleportTo[transform]` + `Restart()` on pooled `vfx_spawner_device`s (43 continuous + 6 burst presets) with hidden `visual_effect_powerup_device.Pickup(Agent)` for zero-clutter rider auras.],
  [`button_quiet` Auto-Fitting UI], [`/Fortnite.com/UI`], [Avoid fixed pixel backdrops behind UEFN buttons; use `button_quiet` with short labels inside `Fill × Fill` overlays and hide the race HUD (`SetHudVisible(false)`) while modals are open.],
  [6× `disguise_device` Live Swaps], [`CreativeDeviceSubsystem`], [Set `DisguiseBreaksOnAttack = Off` and `DisguiseBreaksOnDamaged = Off` on per-rider `disguise_device`s so `ApplyDisguise(Player)` visibly swaps the rider's character model and `RemoveAnyDisguise(Player)` restores the player's own Fortnite skin.],
  [World Partition & Batched Saves], [`AssetToolset` / `Lore`], [Set `bIsSpatiallyLoaded = false` on all pooled `creative_prop`s referenced from Scene Graph components, and save ONCE per milestone via `SaveAsset("/UEFNBootcampVerseProject/MotocrossAlpino")`.],
)

== PBR & Championship Arch Material Library (`/UEFNBootcampVerseProject/AlpineMX/Materials/`)

#tabla(
  (1.9fr, 1.2fr, 2.3fr),
  [*Material / Instance*], [*Category*], [*Role in `MotocrossAlpino`*],
  [`M_Alpine_Base` -> `MI_Alpine_Dirt`, `SnowTrack`, `Asphalt`, `Gravel`], [Track Surfaces], [Procedural PBR master shader (`NOISEFUNCTION_GradientALU`/`ValueALU`) driving the 4 spline road surfaces.],
  [`M_Alpine_WoodPlanks`], [Wood / Logs], [Warm Carrera-style cedar plank shader applied on `PrecisionBridge`, `WoodDeck`, Alpine Village exits, and `AlpineTrials` octagonal pine balance logs.],
  [`MI_Alpine_Support`, `Ramp`, `SnowValley`], [Track & Biome], [Vertical granite piers, high-contrast jump kickers/side trims, and `Alpine_Valley_Floor` snow (`Z = 0`).],
  [`MI_Alpine_Origin`, `Finish`, `CheckpointCleared`], [Status LEDs & Mats], [Racing blue pending state -> emerald cleared state on overhead truss rails and twin flush timing mats, plus golden finish deck.],
  [`M_Alpine_ArchBanner` -> `MI_Arch_Start`, `Finish`, `CP`, `CP01..04`, `Pillar`], [Branded Banners], [Pixel-exact sponsor & gate banners (`16:9` headers, `3:2` hanging `CP 01–04` signs, `2:3` stacked pillars) with `|VertexNormalWS.Z| >= 0.5` solid-cap masking.],
  [`MI_Arch_TrussMetal`, `NavyPanel`, `TealPanel`], [Truss & Steel Beam], [Smooth `NormalStrength = 0` brushed aluminum trusses, `AlpineTrials` `155 cm` steel I-beam, deep alpine navy (`SALIDA`/`META`), and emerald-teal (`CP 01–04`) fascia panels.],
)

== Project Levels, Version Control & 3D Assets Log

#tabla(
  (1.3fr, 1.25fr, 1.65fr, 1.6fr),
  [*Asset / System*], [*Source*], [*UEFN Content Path*], [*Verified Technical Notes*],
  [`MotocrossAlpino`], [Active UEFN Level], [`/UEFNBootcampVerseProject/MotocrossAlpino`], [Active alpine motocross island; compiles (`BuildAll = []`) and validates cleanly. Protected by UEFN `Lore` URC.],
  [`Carrera`], [Legacy Reference], [`/UEFNBootcampVerseProject/Carrera`], [Earlier urban prototype preserved untouched; source of inspiration for Carrera trackside props & wood planks.],
  [`MyBox`], [Project Mesh], [`/UEFNBootcampVerseProject/Meshes/MyBox`], [100×100×100 cm, bottom-center pivot `Z = 0`, 8-vert convex hull (`BlockAll`) used for slabs, logs, 360° loop segments, piers & trusses.],
  [`SM_Gorila_Kaiju`], [Tripo `retopology v2.0`], [`.../GorilaKaiju/model/StaticMeshes/SM_Gorila_Kaiju`], [Retopologized from 1.49M tris to *29,715 tris* (`44.7 MB` cook estimate) with baked PBR maps. Spawned dynamically beside every stage's Finish arch (`Scale = 34`, `Collidable = false`).],
  [Village, Tunnel & Trackside Props], [Fortnite / Hera Prefabs], [`AlpineWorld/Village` & `Landmarks`], [Alpine cabins (`MainLodge`, `CozyCabin`, `StiltedCabin`, `Watchtower`), `Ice House Hut B` tunnel, `Tirewall_01`/`A`, `StreetLight_Yellow`, `Prop_Racetrack_Flag`, `Frozen_Waterfall`, `Cliff_Boreal_Arch`.],
  [`T_WinnerTrophy`], [Project Texture], [`/davidbuenov@fortnite.com/UEFNBootcampVerseProject/Dia4`], [Displayed on the ~6 s stage completion overlay in `race_hud.verse` alongside Stage Medal & Dual Leaderboard ranks.],
)

== Bilingual Documentation & PDF Build Commands (`v0.5.0`)

This manual is maintained in full bilingual parity (`dbv-unreal-ai/docs/manual/en/` and `dbv-unreal-ai/docs/manual/es/`) from a single unified `main.typ` + `styles.typ` entrypoint:
```powershell
# Compile English & Spanish Developer and Player PDFs into dist/
typst compile main.typ dist/alpine-ridge-mx-en-dev.pdf    --input lang=en --input version=dev
typst compile main.typ dist/alpine-ridge-mx-en-player.pdf --input lang=en --input version=player
typst compile main.typ dist/alpine-ridge-mx-es-dev.pdf    --input lang=es --input version=dev
typst compile main.typ dist/alpine-ridge-mx-es-player.pdf --input lang=es --input version=player
```
