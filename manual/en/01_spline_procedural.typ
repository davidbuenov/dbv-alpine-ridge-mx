// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 1: Hybrid Spline Tracks
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(1, "Alpine World, 9 Modes, Forest, Trials 2.5D & Arches", estado: "Done", modulos: ("Spline Math", "9 Archetypes", "Alpine Forest", "Trials 2.5D"))

#objetivo[
  Explain how *DBV Alpine Ridge MX* combines the alpine valley of `MotocrossAlpino` with the tracks that Verse generates (`spline_math.verse` + `track_generator_component.verse`): the nine modes, their layouts, *Alpine Forest*, *Trials 2.5D*, Ski Jumping, the arches and the respawn.
]

== Hybrid Alpine World + Runtime Verse Stage Engine

#atencion[
  *Verified UEFN 44.00 constraint:* The Verse runtime API (`++Fortnite+Release-44.00-CL-61384392`) exposes neither a runtime `spline` component nor runtime Landscape deformation. Keeping static mountain peaks outside the spline corridor (`X = 800..105000 cm`, `|Y| <= 6500 cm`) while threading a guaranteed straight village street at the start allows infinite deterministic stage permutations without static collisions.
]

#tabla(
  (1.1fr, 1.9fr, auto),
  [*Layer*], [*Implemented Responsibility*], [*UEFN 44 Implementation*],
  [Static Alpine World & Village Corridor], [Valley snow floor (`Z = 0`), Origin pad (`Z = 1500`), 9 snow peaks, 8 cliffs, close-up Alpine Village street (`|Y| ~ 1200–2000`) with `Ice House Hut B` drive-through tunnel (`X = 4363..5054`), racetrack props (tirewalls, streetlights, racing flags), Frozen Waterfall, and Boreal Arch.], [Actors in `MotocrossAlpino`],
  [Alpine Forest], [About 3900 snowy pines of several sizes placed with PCG. They cover about 60% of the Forest route and thin out towards the village and the finish. Plus 25 log cabins.], [PCG volume and graph in `MotocrossAlpino`],
  [Runtime 9-Archetype Engine & Grand Prix Pool], [Chord-aligned `MyBox` slabs across 9 stage archetypes, 5 surfaces (`M_Alpine_WoodPlanks`, steel truss, PBR dirt/snow/asphalt/gravel), Ski Jumping flight zones, 26 pooled `Racetrack Gallery E` blocks, Level 3+ forks, Unified Truss Arches, and finish-line `SM_Gorila_Kaiju`.], [The track and race Verse modules (chapter 4)],
)

== Chord-Aligned Slabs & Step-Free Suspension

Each stage takes `(Seed: int, DifficultyLevel: int)` (plus optional locked archetype from the Mode Selector) in `/Verse.org/SpatialMath` (LUF coordinates: `Forward = X`, `Left = -Y`, `Up = Z`) and synthesizes Catmull-Rom control points starting flush with `Alpine_Origin_Pad` at `(800, 0, 1500)`:

- *Village Launch Street & Ice Tunnel*: Every stage begins straight along `Y = 0, Z = 1500` past alpine cabins, tirewalls, streetlights, and flags, narrowing cleanly (`560 cm`) through the `Ice House Hut B` tunnel before transitioning onto a warm cedar `M_Alpine_WoodPlanks` exit deck (or directly into modular asphalt blocks at `Forward = 7200` on `GRAND PRIX ALPINO`).
- *Chord alignment*: Consecutive spline samples $A -> B$ connect via `MakeShortestRotationBetween` and `MakeChordSlabTransform` with controlled corner banking $beta(t)$ (clamped to `[-0.35, 0.35] rad`), guaranteeing smooth motorcycle suspension with zero ramp lip steps.
- *Adaptive sampling & overlap*: Standard sections sample at `SegmentStepCm = 240`, ramps, landings, jump gaps, and whoops tighten to `RampStepCm = 140`, and every slab extends `SeamOverlapCm = 14` across chord seams.
- *Unified collision & granite piers*: All spline slabs instance `/UEFNBootcampVerseProject/Meshes/MyBox` (`100 × 100 × 100 cm`, bottom-center pivot `Z = 0`, 8-vertex convex hull, `BlockAll`), supported every `10` slabs past `X >= 6800` by vertical `MI_Alpine_Support` granite piers anchored to `ValleyFloorUp = -400`.

#figura("track_archetypes_flow.svg", [Route of a stage: village and ice tunnel, generated sectors, checkpoints with a flat zone of ~22 m, a fork from level 3 and the finish. Below, the nine archetypes in the order of a cup.])

== Nine Stage Archetypes & Five Track Surfaces

*Arcade Mix* goes through the *9 archetypes* in this order (`ResolveStageTheme`, `Mod[SafeLevel - 1, 9]`) and ends. In a *single mode*, the archetype stays the same and the level goes up:

#tabla(
  (auto, 1.25fr, auto, 2fr),
  [*Cycle*], [*Stage Archetype*], [*Primary Surface*], [*Signature Gameplay & Track Features*],
  [`Lv 1`], [`CRESTA ALPINA`], [`MI_Alpine_Dirt` (`Gravel` Lv 9+)], [Balanced alpine ridge with big air, banked hairpins, wood-plank S-bridge, whoops/step-ups, and summit jump.],
  [`Lv 2`], [`SKI JUMPING ALPINO`], [`MI_Alpine_SnowTrack`], [First jump with a 28 m gap and a final jump from an 85 m tower, with about 90 m of calculated flight. Six stages: The Long Climb, Spiral Tower, Double Ski Jump, Long Flight, Bridges in the Sky, and Slalom and Double Spiral.],
  [`Lv 3`], [`TRIALS ALPINO 2.5D` ★], [Wood, logs and steel], [*Side camera* over a straight lane with 12 layouts: logs, a *360° loop*, a steel beam and moving obstacles.],
  [`Lv 4`], [`GRAND PRIX ALPINO`], [`Racetrack Gallery E` Asphalt], [Modular asphalt circuit chaining 23 flush-snapped 10.24 m-wide Fortnite props (`Straight4x1`, `Bridge4x1`, `SLeft`, `SRight`, `RampUp`, `RampLanding`, `Finishline1x1`) from the 26-prop `GrandPrixPool`.],
  [`Lv 5`], [`DESCENSO GLACIAR`], [`MI_Alpine_SnowTrack`], [Fast snow-packed mountain plunge featuring sweeping downhill berms, dual step-down kickers, and rhythmic whoops.],
  [`Lv 6`], [`PUERTO DE MONTAÑA`], [`MI_Alpine_Asphalt`], [Technical alpine pass combining high-banked hairpins, steep step-ups, and sweeping mountain switchbacks.],
  [`Lv 7`], [`PUENTES DEL ABISMO`], [`MI_Alpine_Gravel` + `WoodPlanks`], [Exposed narrow cedar `M_Alpine_WoodPlanks` S-bridges with non-collidable orange side trims suspended above the valley.],
  [`Lv 8`], [`CAÑÓN DE WHOOPS`], [`Dirt` / `SnowTrack` (alternating)], [Dense consecutive whoops roller sections (`RampStepCm = 140`) rewarding suspension rhythm and throttle control.],
  [`Lv 9`], [`BOSQUE ALPINO`], [`MI_Alpine_Dirt`], [Ground-level path through the valley, among trees, with bridges, jumps and four variants.],
)

=== Six new sections and six layouts per mode
v0.3.0 adds a *banked spiral*, a *two-level jump*, an *ice tunnel*, a *broken bridge*, a *rock slalom* and a *giant seesaw*. Ridge, Glacier, Pass, Bridges and Whoops have six layouts each, never repeat a section twice in a row, and go through all their layouts before coming back to one.

From *Difficulty Level 3* onward, spline stages (`GlacierDescent`, `MountainPass`, `SkyBridges`, `WhoopsCanyon`, `AlpineRidge`) spawn a *Risk/Reward Fork* (`ForkControlPoints`) marked by a metallic *amber fork gate* (`BuildForkArchEntities`) where riders choose between the wider banked main route and a narrower elevated shortcut.

== `ALPINE FOREST` — The Ground-Level Path

The path leaves the village, goes down to the valley floor and crosses the forest. It has four checkpoints and four variants on the same route: *classic*, treetop *walkway*, *hills* and *jump after jump*.

- *Leaving the path*: you get a warning and, if you stay off for more than `2.2 s`, you go back to the last checkpoint with a fault.
- *Falling into a gap or under the road*: you are back after `0.8 s`.
- *Jumps*: the gap starts at the crest of the ramp, so the bike flies instead of diving under the landing.

== `ALPINE TRIALS 2.5D` — Side Camera and Precision

It is stage 3 of every cup and also a mode of its own. The bike rides a straight lane seen from the side, and what counts is making no faults. Its *12 layouts* combine these obstacles:

- *Balance logs*: narrow, over gaps and with no guardrails.
- *360° loop*: you must enter with speed; there is no automatic boost. Clearing it gives points, coins and Nitro.
- *Steel beam*: `155 cm` wide, with no protection.
- *Lifts* and *moving islands*: wait for the moment and get on.
- *Seesaws*: they tip when the bike goes past the middle.
- *Spinning logs*: they turn off-axis and push you to one side.

Holding the trick button (#kbd("Right Click") / #kbd("L2")) on the ground works as a *brake assist*.

#nota-dev(titulo: "Camera and loop")[
  The side camera is driven by the `Alpine_TrialsCamSequence` sequence (`LS_TrialsSideCam`); `ForceStopTrialsSideCamera` turns it off at the finish, on restart, on a mode change and on return to the title screen. The loop uses `MakeShortestRotationBetween`, and the fall floor is fixed at `1150 cm`.
]

=== Ski Jumping Scoring (`UpdateSkiJumpTracking`)
On `SKI JUMPING ALPINO` stages, leaving a giant ramp activates the live HUD flight meter (distance in meters + airtime in tenths of a second). Touching down cleanly on the landing hill evaluates lateral alignment against `CenterLeftCm`:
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

Every checkpoint has a flat, straight zone of `~22 m`. On a respawn, the bike is placed once and leaves at about `35 km/h` (almost still at the start platform) instead of keeping the speed of the fall. If a physics error takes a bike above `252 km/h`, it is swapped for a new one at the last checkpoint, with no fault.

== Living Alpine World & Dynamic Finish-Line `SM_Gorila_Kaiju`

#captura("shot_02_alpine_village.png", [Alpine Village launch street (`AlpineVillage_MainLodge`, `CozyCabin`, `StiltedCabin`, tirewalls, streetlights, racing flags, and `Ice House Hut B` tunnel) flanking the opening straight.])

#captura("shot_03_frozen_waterfall.png", [Frozen Waterfall landmark (`BP_Hera_EchoFrost_Frozen_Waterfall_A`) framed by boreal snow cliffs and mixed autumn/snow foliage along the alpine valley.])

#captura("shot_04_gorila_kaiju.png", [Retopologized `SM_Gorila_Kaiju` (`29,715 tris`, `44.7 MB` cook memory via Tripo `v2.0`), spawned dynamically beside every stage's final stretch & `META` arch (`Scale = 34.0`, `±2750 cm` alternating lateral offset, `Collidable = false`) atop a granite cliff pedestal.])
