// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 0: Game Vision & Pillars
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(0, "Game Vision & Design Pillars", estado: "Done", modulos: ("Design", "Architecture", "Phase 0–4"))

#objetivo[
  Define the confirmed identity of *DBV Alpine Ridge MX*, summarize all gameplay, camera, medal, progression, and audiovisual pillars implemented for Solo and Multiplayer sessions, and track complete production delivery from Phase 0 through Phase 4 in UEFN 44.00.
]

== What is DBV Alpine Ridge MX?

*DBV Alpine Ridge MX* is a *procedural point-to-point alpine motocross* experience built in Unreal Editor for Fortnite (UEFN 44.00) using a *Scene Graph first* Verse architecture. Rather than riding repetitive laps on static circuits, players launch from `Alpine_Origin_Pad` (`Z = 1500 cm`), roar through a live Alpine Village street and the `Ice House Hut B` ice tunnel, and race to a towering metallic Finish truss along a deterministic stage synthesized from `(Seed, DifficultyLevel)`.

Every stage targets approximately *80–95 seconds* of riding and interleaves *8 distinct stage archetypes* across three complementary rhythms:
+ *High-speed alpine flow, mega-jumps & asphalt Grand Prix* — step-up/step-down kickers, whoops canyons, twin Olympic ski-jumping ramps (`SKI JUMPING ALPINO`), and modular Fortnite asphalt circuits (`GRAND PRIX ALPINO`) across five rotating surfaces (`Dirt`, `SnowTrack`, `Asphalt`, `Gravel`, and warm cedar `M_Alpine_WoodPlanks`).
+ *Authentic 2.5D Alpine Trials precision (`TRIALS ALPINO 2.5D`)* — an oblique `78°` side-angle camera over a straight guided vertical obstacle gauntlet featuring longitudinal octagonal pine balance logs, a full *360° Vertical Helical Stunt Loop* with automatic entry boost, an industrial staircase, and a narrow `155 cm` guardrail-free steel I-beam.
+ *Global Medals, Upgrades, Live Rider Swaps & Arcade Audio/VFX* — every archetype tracks global `FALLOS` and awards *Bronze / Silver / Gold / Platinum* Medals, backed by a compact Start-of-Game Mode Selector (*Arcade Mix* vs. *Archetype Pick*), persistent `weak_map` upgrades, rechargeable *Turbo Nitro*, chained *5-trick aerial combos*, live character model swaps across 6 riders, and a 14-device Phase 4.1 Audio & Particle VFX suite.

#captura("shot_01_origin_valley.png", [Active level `MotocrossAlpino` viewed from `Alpine_Origin_Pad` (`Z = 1500 cm`) overlooking the snow-covered alpine valley, village launch corridor, pines, cabins, and frozen waterfall landmark.])

#figura("architecture_hybrid.svg", [Hybrid procedural architecture of DBV Alpine Ridge MX at Phase 4 completion: static alpine world + pooled Grand Prix props in `MotocrossAlpino`, 6 Verse Scene Graph modules, and minimal Creative device boundaries including the 78° Trials camera, 6 rider disguises, and 14 Phase 4.1 Audio/VFX devices.])

== Confirmed Design Pillars

#tabla(
  (1.25fr, 2.55fr, 1.15fr),
  [*Pillar*], [*Implemented Design Rule*], [*Status*],
  [Point-to-Point Flow & Medals], [Origin to Destination (~90 s target) with unified metallic championship arches (`SALIDA`, `CP 01–04`, `META`), global `FALLOS` + `Bronze`/`Silver`/`Gold`/`Platinum` Medals, ~6 s `T_WinnerTrophy` summary, and automatic `DifficultyLevel + 1` (`Seed + 17`) escalation.], [Done],
  [8 Stage Archetypes + 2.5D Trials], [Continuous chord-aligned Catmull-Rom slabs (`MakeChordSlabTransform`) interleaved with `SKI JUMPING ALPINO`, **`TRIALS ALPINO 2.5D`** (78° camera, balance logs, 360° vertical loop, steel I-beam), and `GRAND PRIX ALPINO` (26 pooled `Racetrack Gallery E` blocks).], [Done],
  [Start Mode Selector & Compact UI], [Compact auto-fitting 4-tab modal (`button_quiet` + `Fill × Fill` frames, hiding live HUD while open) opening at join and via `[B]` to pick *Arcade Mix* (`Lv 1..8`) or lock any of the 8 archetypes, plus instant Checkpoint / Stage resets.], [Done],
  [Living Alpine Biome & Audio/VFX], [Snow valley, Alpine Village street + `Ice House Hut B` tunnel, Carrera trackside props, dynamic finish-line `SM_Gorila_Kaiju`, and 14 Phase 4.1 Audio/VFX devices (`ELEC ALTITUDE` radio, 5 per-player SFX, fireworks/confetti, snowfall & rider auras).], [Done],
  [Upgrades, Tricks & 6 Live Riders], [Persistent `weak_map` economy, 4 upgrade axes (`Speed`, `Turbo`, `Control`, `Tricks`), `Dirt Bike` + `Sport Bike`, 5 aerial tricks + animated unlock tutorials, 6 specialized riders with live visible `disguise_device` model swaps (`MI SKIN` restore), MP guardrails, and Dual per-level Leaderboards.], [Done],
)

== Development Milestone Tracker

#tabla(
  (0.85fr, 2.65fr, 1.0fr),
  [*Phase*], [*Scope & Delivered Milestones*], [*State*],
  [Phase 0], [Game vision, official title (*DBV Alpine Ridge MX*), project memory, and Typst editorial manual system.], [Done],
  [Phase 1], [Dedicated level `MotocrossAlpino`, solid `MyBox` convex hull physics, and step-free chord-aligned spline engine.], [Done],
  [Phase 2], [Procedural PBR master shader `M_Alpine_Base` + `MI_Alpine_*` library, populated alpine valley, checkpoint flow, live HUD, and automatic `Lv+1` progression.], [Done],
  [Phase 2.5], [Anti-loop ~22 m checkpoint safe zones, `SnowTrack`/`Asphalt`/`Gravel` surfaces, modular archetypes + Lv 3+ forks, Co-Driver callouts, Alpine Village + landmarks, and Tripo-retopologized `SM_Gorila_Kaiju` (29,715 tris, 0 validation errors).], [Done],
  [Phase 2.6], [Close-up Alpine Village street + `Ice House Hut B` tunnel + Carrera trackside props, `M_Alpine_WoodPlanks`, Unified Championship Truss Arches (Propuesta B) with `M_Alpine_ArchBanner`, dynamic finish-line `SM_Gorila_Kaiju`, native minimap (`Alpine_MapController` + 5 dynamic `MapIndicators`), `SKI JUMPING ALPINO`, and `GRAND PRIX ALPINO` (26 pooled modular props).], [Done],
  [Phase 3], [Full `weak_map` progression (`progression_state.verse`), interactive Garage `[B]` (`garage_ui.verse`), rechargeable Turbo Nitro (`movement_modulator_device`), 4 upgrades (Lv 0–3), unlockable `Sport Bike`, 5 aerial tricks + animated tutorials, 6-rider Alpine Paddock, Dual per-level Leaderboards, MP anti-snowball guardrails, and UEFN `Lore` URC.], [Done],
  [Phase 3.5], [8th archetype **`TRIALS ALPINO 2.5D`** at Level 3 (`Alpine_TrialsCamera` at 78° oblique side-angle, 3 longitudinal octagonal pine balance logs, full 360° vertical helical stunt loop with auto-boost, industrial staircase, narrow `155 cm` steel I-beam); global `FALLOS` & Bronze/Silver/Gold/Platinum Medals; Start-of-Game Mode Selector (*Arcade Mix* vs. *Archetype Pick*) with compact auto-fitting UI; 6 per-rider `disguise_device` live character swaps.], [Done],
  [Phase 4], [Complete 14-device Phase 4.1 Audio & VFX suite (`Gameplay/Phase4`: looping `ELEC ALTITUDE` radio, 5 non-spatialized per-player SFX, finish fireworks & confetti, checkpoint sparkles, landing dust bursts, moving snowfall, and Nitro/Snow/Trick rider auras) + Phase 4.2 bilingual EN + ES Typst manual (`v0.5.0`).], [Done],
)

#decision("Complete Production Release Scope (v0.5.0)", id: "D-3.5 / D-4.2")[
  All gameplay, visual, competitive, audiovisual, and bilingual documentation milestones from Phase 0 through Phase 4 are implemented and verified (`SolarisEditor.VerseSourceEditorSubsystem.BuildAll` = `[]`, 0 errors): 8 interleaved stage archetypes including `TRIALS ALPINO 2.5D` with 78° side camera and 360° vertical loop, global Faults & Bronze/Silver/Gold/Platinum Medals, compact Start-of-Game Mode Selector & Garage, live 6-rider character model swaps, Dual per-level Leaderboards, 14 Phase 4.1 Audio & VFX devices, and full EN + ES Typst manuals.
]

#nota-dev(titulo: "Revision Control & Legacy Prototype Policy")[
  UEFN Unreal Revision Control (`Lore`) is active on the project (`activeProvider: "Lore"`). Level saves are batched ONCE per completed milestone via `SaveAsset("/UEFNBootcampVerseProject/MotocrossAlpino")` to keep Lore revision history clean. The legacy urban prototype `/UEFNBootcampVerseProject/Carrera` remains untouched as a reference; all active gameplay runs exclusively in `/UEFNBootcampVerseProject/MotocrossAlpino`.
]
