// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 1: Hybrid Spline Tracks
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(1, "Alpine World, 8 Stage Archetypes, Trials 2.5D & Arches", estado: "Done", modulos: ("Spline Math", "8 Archetypes", "Trials 2.5D", "Truss Arches"))

#objetivo[
  Document how *DBV Alpine Ridge MX* combines the static alpine biome and pooled Grand Prix blocks in `MotocrossAlpino` with the 8-archetype Verse stage engine (`spline_math.verse` + `track_generator_component.verse`), including the *AlpineTrials 2.5D* oblique obstacle course, 360° vertical helical loop, Ski Jumping scoring zones, Unified Championship Truss Arches, and anti-loop checkpoint safe zones.
]

== Hybrid Alpine World + Runtime Verse Stage Engine

#atencion[
  *Verified UEFN 44.00 constraint:* The Verse runtime API (`++Fortnite+Release-44.00-CL-61384392`) exposes neither a runtime `spline` component nor runtime Landscape deformation. Keeping static mountain peaks outside the spline corridor (`X = 800..105000 cm`, `|Y| <= 6500 cm`) while threading a guaranteed straight village street at the start allows infinite deterministic stage permutations without static collisions.
]

#tabla(
  (1.35fr, 2.35fr, 1.7fr),
  [*Layer*], [*Implemented Responsibility*], [*UEFN 44 Implementation*],
  [Static Alpine World & Village Corridor], [Valley snow floor (`Z = 0`), Origin pad (`Z = 1500`), 9 snow peaks, 8 cliffs, close-up Alpine Village street (`|Y| ~ 1200–2000`) with `Ice House Hut B` drive-through tunnel (`X = 4363..5054`), Carrera props (tirewalls, streetlights, racing flags), Frozen Waterfall, and Boreal Arch.], [`/UEFNBootcampVerseProject/MotocrossAlpino` external actors],
  [Runtime 8-Archetype Engine & Grand Prix Pool], [Chord-aligned `MyBox` slabs across 8 stage archetypes (incl. `AlpineTrials` 2.5D balance logs, 360° helical loop & steel I-beam), 5 surfaces (`M_Alpine_WoodPlanks`, steel truss, PBR dirt/snow/asphalt/gravel), Ski Jumping flight zones, 26 pooled `Racetrack Gallery E` blocks, Level 3+ forks, Unified Truss Arches, and finish-line `SM_Gorila_Kaiju`.], [`spline_math.verse` + `track_generator_component.verse` + `race_manager_component.verse`],
)

== Chord-Aligned Slabs & Step-Free Suspension

Each stage takes `(Seed: int, DifficultyLevel: int)` (plus optional locked archetype from the Mode Selector) in `/Verse.org/SpatialMath` (LUF coordinates: `Forward = X`, `Left = -Y`, `Up = Z`) and synthesizes Catmull-Rom control points starting flush with `Alpine_Origin_Pad` at `(800, 0, 1500)`:

- *Village Launch Street & Ice Tunnel*: Every stage begins straight along `Y = 0, Z = 1500` past alpine cabins, tirewalls, streetlights, and flags, narrowing cleanly (`560 cm`) through the `Ice House Hut B` tunnel before transitioning onto a warm cedar `M_Alpine_WoodPlanks` exit deck (or directly into modular asphalt blocks at `Forward = 7200` on `GRAND PRIX ALPINO`).
- *Chord alignment*: Consecutive spline samples $A -> B$ connect via `MakeShortestRotationBetween` and `MakeChordSlabTransform` with controlled corner banking $beta(t)$ (clamped to `[-0.35, 0.35] rad`), guaranteeing smooth motorcycle suspension with zero ramp lip steps.
- *Adaptive sampling & overlap*: Standard sections sample at `SegmentStepCm = 240`, ramps, landings, jump gaps, and whoops tighten to `RampStepCm = 140`, and every slab extends `SeamOverlapCm = 14` across chord seams.
- *Unified collision & granite piers*: All spline slabs instance `/UEFNBootcampVerseProject/Meshes/MyBox` (`100 × 100 × 100 cm`, bottom-center pivot `Z = 0`, 8-vertex convex hull, `BlockAll`), supported every `10` slabs past `X >= 6800` by vertical `MI_Alpine_Support` granite piers anchored to `ValleyFloorUp = -400`.

#figura("track_archetypes_flow.svg", [Implemented 8-archetype stage architecture: Alpine Village + Ice Tunnel start, chord-aligned slabs, `TRIALS ALPINO 2.5D` vertical obstacle lane (logs, 360° loop, steel I-beam), ~22 m flat straight checkpoint safe zones, Level 3+ amber-gated forks, unified championship truss arches, and dynamic finish-line `SM_Gorila_Kaiju`.])

== Eight Interleaved Stage Archetypes & Five Track Surfaces

`ResolveStageTheme` cycles deterministically across *8 distinct stage archetypes* (`Mod[SafeLevel - 1, 8]`) in *Arcade Mix*, or locks any player-chosen archetype across progressive `DifficultyLevel` runs in *Archetype Pick*:

#tabla(
  (0.6fr, 1.35fr, 1.2fr, 2.25fr),
  [*Cycle*], [*Stage Archetype*], [*Primary Surface*], [*Signature Gameplay & Track Features*],
  [`Lv 1`], [`CRESTA ALPINA`], [`MI_Alpine_Dirt` (`Gravel` Lv 9+)], [Balanced alpine ridge with big air, banked hairpins, wood-plank S-bridge, whoops/step-ups, and summit jump.],
  [`Lv 2`], [`SKI JUMPING ALPINO`], [`MI_Alpine_SnowTrack`], [Twin high-altitude towers (`Z ~ 3700–3900`), narrow downhill chutes, massive launch ramps (`TRAMPOLÍN DEL GLACIAR` & `GRAN TRAMPOLÍN OLÍMPICO`), and 125 m landing hills with live flight scoring.],
  [`Lv 3`], [`TRIALS ALPINO 2.5D` ★], [`Gravel` + Cedar Logs + Steel], [*78° oblique side-angle camera* over a guided straight (`Left = 0`) vertical obstacle course: 3 longitudinal pine balance logs, full *360° Vertical Helical Stunt Loop* with auto-boost, industrial staircase, and narrow `155 cm` steel I-beam.],
  [`Lv 4`], [`GRAND PRIX ALPINO`], [`Racetrack Gallery E` Asphalt], [Modular asphalt circuit chaining 23 flush-snapped 10.24 m-wide Fortnite props (`Straight4x1`, `Bridge4x1`, `SLeft`, `SRight`, `RampUp`, `RampLanding`, `Finishline1x1`) from the 26-prop `GrandPrixPool`.],
  [`Lv 5`], [`DESCENSO GLACIAR`], [`MI_Alpine_SnowTrack`], [Fast snow-packed mountain plunge featuring sweeping downhill berms, dual step-down kickers, and rhythmic whoops.],
  [`Lv 6`], [`PUERTO DE MONTAÑA`], [`MI_Alpine_Asphalt`], [Technical alpine pass combining high-banked hairpins, steep step-ups, and sweeping mountain switchbacks.],
  [`Lv 7`], [`PUENTES DEL ABISMO`], [`MI_Alpine_Gravel` + `WoodPlanks`], [Exposed narrow cedar `M_Alpine_WoodPlanks` S-bridges with non-collidable orange side trims suspended above the valley.],
  [`Lv 8`], [`CAÑÓN DE WHOOPS`], [`Dirt` / `SnowTrack` (alternating)], [Dense consecutive whoops roller sections (`RampStepCm = 140`) rewarding suspension rhythm and throttle control.],
)

From *Difficulty Level 3* onward, spline stages (`GlacierDescent`, `MountainPass`, `SkyBridges`, `WhoopsCanyon`, `AlpineRidge`) spawn a *Risk/Reward Fork* (`ForkControlPoints`) marked by a metallic *amber fork gate* (`BuildForkArchEntities`) where riders choose between the wider banked main route and a narrower elevated shortcut.

== `TRIALS ALPINO 2.5D` — Side-Angle Camera & Authentic Trials Obstacles

Inspired by classic 2.5D motorcycle trials, Level 3 in *Arcade Mix* (or selectable anytime from the *Mode Selector*) transforms gameplay into a vertical technical showcase:

#tecnico("78° Oblique Trials Camera & Vehicle Reassertion")[
  `Alpine_TrialsCamera` (`Device_CameraModes_Perspective_C` -> `gameplay_camera_fixed_angle_device`) is configured with `Yaw = -78°`, `Pitch = -12°`, `Distance = 1480 cm`, `Offset X = +380 cm` (look-ahead), `Offset Z = -110 cm`, `HorizontalSpeed = 20`, `VerticalSpeed = 16`, and `OcclusionTransparency = 0.15`. `SyncTrialsCameraForPlayer` activates it exclusively on `AlpineTrials` stages and `ReassertTrialsCameraOnVehicleEnter` re-locks it immediately whenever a player mounts a motorcycle.
]

The straight `Left = 0` track (`BuildAlpineTrialsProfile` in `spline_math.verse` + `track_generator_component.verse`) introduces three dedicated zone types (`track_zone_type.BalanceLog`, `VerticalLoop`, `SteelBeam`) and `trials_loop_data`:
1. *Sector 1 — Longitudinal Pine Balance Logs (`BalanceLog`)*: Three narrow `135 cm` cedar-crowned octagonal logs with 45°-rolled barrel undersides suspended over gaps with *zero guardrails*, demanding exact straight-line balance and throttle modulation.
2. *Sector 2 — Full 360° Vertical Helical Stunt Loop (`VerticalLoop`)*: Built from `36` chord-aligned slabs (`Radius = 680 cm`, `Left = -175 -> +175 cm` lateral helix separation, inner containment rails, and granite truss piers) using sign-exact `MakeShortestRotationBetween`. Entering the approach runway fires `UpdateLoopBoostTracking`, automatically applying a `1.78x` speed boost (`3.4 s`), refilling Turbo Nitro to `100%`, and firing Nitro SFX + orange-gold Spark Aura VFX so riders carry clean centripetal momentum over the apex.
3. *Sector 3 — Industrial Staircase & Steel I-Beam (`SteelBeam`)*: Rhythmic Trials step-up stairs culminating in an exposed `155 cm` brushed-steel I-beam (`MI_Arch_TrussMetal`, *zero guardrails*) followed by an abyss leap.
4. *Sector 4 — Technical Rollers & Summit Leap*: High-amplitude Trials rollers climbing into a dramatic finish jump, backed by a snappy dynamic fall floor (`ActiveCpPose.Up - 560 cm`) so falls reset instantly without long valley drops.

=== Ski Jumping Scoring (`UpdateSkiJumpTracking`)
On `SKI JUMPING ALPINO` stages, leaving either mega-ramp activates the live HUD flight meter (distance in meters + airtime in tenths of a second). Touching down cleanly on the landing hill evaluates lateral alignment against `CenterLeftCm`:
- *¡ATERRIZAJE PERFECTO!* (`|LatOffset| <= 240 cm`): `x1.5` multiplier.
- *BUEN ATERRIZAJE* (`<= 480 cm`): `x1.2` multiplier.
- *ATERRIZAJE COMPENSADO*: `x1.0` multiplier.
Points equal `Floor(Meters * 25 * QualityMult * BurnoffMult)` (where rider *Burnoff* adds `+12%`), directly feeding the stage's *Acrobatics Leaderboard*, granting `30–150` Coins (`6%` of points), recharging `+40%` Turbo Nitro, and triggering Phase 4.1 landing dust bursts + gold flash VFX + reward SFX.

=== Modular Grand Prix Pool (Option B)
On `GRAND PRIX ALPINO` stages, `race_manager_component.verse` (`SyncGrandPrixRoad`) unhides and teleports up to 26 official Fortnite `Racetrack Gallery E` (`CRG_Racetrack`) props (`GrandPrixStraights`, `GrandPrixBridges`, `GrandPrixSLeft`, `GrandPrixSRight`, `GrandPrixRamps`, `GrandPrixLandings`, `GrandPrixFinish`) directly along `ModularRoadPieces`. On all other archetypes, `HideAllGrandPrixProps` hides every prop with damage disabled. Per UEFN World Partition rules, every pooled actor sets `bIsSpatiallyLoaded = false` so `AlpineTrackGenerator` references pass Map Check cleanly.

== Unified Championship Truss Arches (Propuesta B) & Anti-Loop Safe Zones

#decision("Unified Metal Truss Gantries & Solid-Cap Banner Masking", id: "D-Arch")[
  All stage gates (`SALIDA`, `CP 01–04`, and `META`) share a unified motorsport metallic truss language built in `track_generator_component.verse` (`BuildTrussGantryEntities` and `BuildCheckpointTrussEntities`):
  - *Exact aspect ratios*: Twin stacked `2:3` sponsor columns (`MI_Arch_Pillar`), `16:9` hero billboards (`MI_Arch_Start`, `MI_Arch_Finish`, `MI_Arch_CP`), and `3:2` cable-hung checkpoint signs (`MI_Arch_CP01`..`CP04`, `245 cm` vertical wheelie clearance).
  - *Solid-cap shader (`M_Alpine_ArchBanner`)*: Uses `Step(0.5, Abs(VertexNormalWS.B))` to cap top/bottom faces cleanly, while clearing a checkpoint switches LED trim rails and twin flush road timing mats from racing blue (`MI_Alpine_Origin`) to emerald (`MI_Alpine_CheckpointCleared`) alongside Phase 4.1 sparkle bursts and chime SFX.
]

Because UEFN's `fort_vehicle` exposes no `SetVelocity` API and preserves momentum across `TeleportTo`, every checkpoint embeds a `~22 m` straight flat safe zone (`BankRad = 0`, `+10 m` entry, `+12 m` runout) paired with a 4-tick stabilization burst (`RespawnHeightOffsetCm = 55.0`) and a `< 3.0 s` anti-loop fallback.

== Living Alpine World & Dynamic Finish-Line `SM_Gorila_Kaiju`

#captura("shot_02_alpine_village.png", [Alpine Village launch street (`AlpineVillage_MainLodge`, `CozyCabin`, `StiltedCabin`, Carrera tirewalls, streetlights, racing flags, and `Ice House Hut B` tunnel) flanking the opening straight.])

#captura("shot_03_frozen_waterfall.png", [Frozen Waterfall landmark (`BP_Hera_EchoFrost_Frozen_Waterfall_A`) framed by boreal snow cliffs and mixed autumn/snow foliage along the alpine valley.])

#captura("shot_04_gorila_kaiju.png", [Retopologized `SM_Gorila_Kaiju` (`29,715 tris`, `44.7 MB` cook memory via Tripo `v2.0`), spawned dynamically beside every stage's final stretch & `META` arch (`Scale = 34.0`, `±2750 cm` alternating lateral offset, `Collidable = false`) atop a granite cliff pedestal.])
