// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 3: Progression, HUD & Audio/VFX
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(3, "Stage Loop, HUD, Audio/VFX Polish & 8-Level Scaling", estado: "Done", modulos: ("HUD", "Native Minimap", "Audio/VFX", "Difficulty", "Medals"))

#objetivo[
  Specify the complete ~90-second point-to-point stage loop, the HUD + native alpine minimap layout, the 14-device Phase 4.1 Audio & Particle VFX suite, and exact procedural difficulty scaling across all 8 stage archetypes.
]

== Implemented Stage Loop (`Mode Pick -> Village -> Checkpoints -> Summit -> Lv+1`)

Orchestrated by `race_manager_component.verse` and `track_generator_component.verse`:
+ *Join & Start Mode Selector*: On join, `Alpine_RadioMusic` launches the island-wide `ELEC ALTITUDE` soundtrack and `OpenStartModeSelectorDelayed` opens the compact Mode Selector (`MODO`) so riders choose *Arcade Mix* (`Lv 1..8`) or lock any of the 8 archetypes (e.g., `TRIALS ALPINO 2.5D ★`).
+ *Deterministic Stage Generation*: Given `(Seed, DifficultyLevel, LockMode, Archetype)`, `GenerateAlpineTrack` builds the active stage, places Unified Championship Truss Arches (`SALIDA`, `CP 01–04`, `META`), relocates the 5 dynamic `Device_MapIndicator_V2` beacons, parks Finish fireworks/confetti above `META`, toggles `Alpine_VFX_AmbientSnow` on snow stages, enables the 78° oblique camera on `AlpineTrials`, and spawns `SM_Gorila_Kaiju` beside the final stretch.
+ *Origin Pad & Launch*: Riders mount `Dirt Bike` or `Sport Bike`, optionally pick one of the 6 riders (applying their live `disguise_device` model), and cross `Forward >= 1080` beneath `SALIDA` (firing the start chime and starting the timer).
+ *Alpine Run (~80–95 seconds)*: Blast through the Alpine Village and `Ice House Hut B` tunnel, conquer archetype hazards (Ski Jumps, 360° vertical loops, balance logs, Grand Prix chicanes, Lv 3+ forks), chain aerial tricks (#kbd("Right Click") / #kbd("L2")), fire Turbo Nitro (#kbd("Q") / #kbd("B / ○")), and clear `CP 01–04` (`+40+5×Lv` Coins, `+28%` Nitro, blue-to-emerald LED rails/mats, sparkle bursts & chime SFX).
+ *Anti-Loop Fall Recovery*: Dropping below `FallThresholdUp = 850 cm` (or dynamic `ActiveCpPose.Up - 560 cm` on elevated `AlpineTrials`) plays `Alpine_SFX_Fault`, clears active auras, cancels unbanked air combos, increments `FALLOS`, and respawns cleanly on the last checkpoint's ~22 m flat straight safe zone (`+55 cm` offset, 3–4 tick stabilization, `< 3 s` anti-loop fallback).
+ *Summit Victory, Medals & Escalation*: Crossing `META` fires `Alpine_SFX_Victory`, `Alpine_VFX_FinishFireworks` (`FireworksLarge`), `Alpine_VFX_FinishConfetti`, and gold flash VFX; evaluates the stage's *Bronze / Silver / Gold / Platinum* Medal; saves persisted coins and *Dual Leaderboards*; auto-unlocks `Sport Bike` on Lv 2; displays the ~6 s `T_WinnerTrophy` victory card; and launches `DifficultyLevel + 1` (`Seed + 17`).

== Clean Motorsport HUD & Native Alpine Minimap

- *Native Alpine Minimap (`Top-Right` Cleared)*: `Alpine_MapController` at `(54000, 0, -500)` (`Size = 240`, `Height = 35`, preview grid hidden in-game) frames the alpine valley with 5 dynamic `Device_MapIndicator_V2` beacons (`CP 01–04` + golden `META`).
- *BR & Legacy Race HUD Isolation*: `IslandSettings0`, `Alpine_HUDController`, and silenced `Alpine_RaceManager` (`Device_RaceManager_V2`) remove all Battle Royale and legacy lap-race clutter; opening the Mode/Garage modal (`[B]`) temporarily hides the live HUD (`SetHudVisible(false)`) so there is zero visual overlap.
- *Live Telemetry (`race_hud.verse`)*:
  + *Top-Left*: Mode badge (`ARCADE MIX` / `MODO ARQUETIPO`), level, seed, archetype & surface, live timer (`MM:SS.d`), `FALLOS: X · ORO <= MM:SS.d`, rank (`POS X/N` or `MODO SOLO`), and personal best.
  + *Mid-Left*: Active rider, motorcycle, coins, stunt points, `[B] MODO / GARAJE` hint, and `REBUFO MULTI +35%` in Multiplayer.
  + *Top-Center*: `RUTA A LA CIMA % · ARCOS X/4` bar, *Co-Driver Anticipation* callouts (`GRAN SALTO`, `SKI JUMP`, `OBSTÁCULO TRIALS`, `LOOP 360°`, `STEP-UP`, `WHOOPS`, `PUENTE ESTRECHO`, `HORQUILLA`, `BIFURCACIÓN`, `SALTO FINAL`), live *Ski Jump Flight Meter*, and transient *Aerial Combo* / *Unlock Tutorial* banners.
  + *Bottom-Center*: Rechargeable *Turbo Nitro* gauge (`LISTO` cyan / `ACTIVO` amber / `RECARGANDO` slate) and compact control hint strip.

#figura("hud_radar_codriver.svg", [Alpine HUD layout implemented in `race_hud.verse`: top-left telemetry + Faults/Gold par + profile strip, top-center progress bar + Co-Driver + stunt combo + animated unlock tutorial, bottom-center Turbo Nitro gauge, cleared top-right native minimap, and automatic hide when the compact Mode/Garage modal opens.])

== Phase 4.1 Audio & Particle VFX Polish Suite (`Gameplay/Phase4`)

All 14 audio and visual feedback devices live neatly in the `Gameplay/Phase4` Outliner folder, wired to `race_manager_component.verse` for crisp, zero-drop feedback across the entire 1 km alpine course:

#tabla(
  (1.55fr, 1.3fr, 2.55fr),
  [*Device Name*], [*Type / Preset*], [*Gameplay Trigger & Configuration*],
  [`Alpine_RadioMusic`], [`radio_device` · `ELEC ALTITUDE`], [Island-wide looping alpine soundtrack (`LimitAudioDistance = False`, `Volume = 0.45`, `FadeInDuration = 1.5 s`), started on simulation begin.],
  [`Alpine_SFX_Checkpoint`], [`audio_player_device` · `SUCCESS 1`], [Per-player non-spatialized chime (`Instigator Only`, zero attenuation) firing on crossing `SALIDA` and Checkpoints `01–04`.],
  [`Alpine_SFX_Nitro`], [`audio_player_device` · `TRANSITION 2`], [Pitch-shifted (`1.15x`) boost sting firing on Turbo Nitro ignition and `AlpineTrials` 360° Vertical Loop auto-boost.],
  [`Alpine_SFX_TrickLanding`], [`audio_player_device` · `REWARD 1`], [Arcade reward chime firing on clean Aerial Trick Combos, Ski Jump landings, and Garage upgrades.],
  [`Alpine_SFX_Fault`], [`audio_player_device` · `FAILURE 1`], [Clear unmistakable fault cue firing on valley drop or Checkpoint reset respawns.],
  [`Alpine_SFX_Victory`], [`audio_player_device` · `REWARD 2`], [Triumphant finish fanfare (`Volume = 1.2`) firing upon crossing the Summit `META` truss.],
  [`Alpine_VFX_FinishFireworks` & `FinishConfetti`], [2× `vfx_spawner_device`], [`FireworksLarge` (+ fireworks SFX) & `Confetti` (`5.0 s`), parked above each stage's `META` arch and fired via `Restart()` on finish.],
  [`Alpine_VFX_CheckpointBurst` & `LandingBurst`], [2× `vfx_spawner_device`], [`Sparkles` (`2.0 s`) teleported to each cleared Checkpoint arch (`+190 cm Up`); `Burst` -> `Dust Poof` (+ `Impact_Soft`) teleported to Ski Jump & Stunt touchdown positions.],
  [`Alpine_VFX_AmbientSnow`], [`vfx_spawner_device` · `Snow`], [Continuous snowfall + `Alpine` wind SFX enabled on snowy stages (`SnowTrack`, `GlacierDescent`, `SkiJumping`) and recentered ahead of the rider every `2.6 s`.],
  [`Alpine_VFX_NitroAura`, `SnowAura`, `TrickFlash`], [3× `visual_effect_powerup_device`], [Hidden rider-attached auras (`WhoCanSeeThisPowerup = None`): Orange-Gold `Spark Aura` (`3.0 s`) on Nitro/Loop; Frost-Cyan `Glow` (`2.5 s`) pulsed every `2.2 s` on `SnowTrack`; Medal-Gold `Level Up` flash (`1.5 s`) on Checkpoints, Landings, Upgrades & Finish.],
)

== Procedural Difficulty Curve (`Level 1 -> 8+`)

`GenerateAlpineTrack` computes `LevelFactor = Clamp((SafeLevel - 1) * 0.22, 0.0, 1.0)` while cycling through all *8 stage archetypes* (`Mod[SafeLevel - 1, 8]`):
- *Deck Width*: `9.0 m` (`Lv 1`) -> `6.9 m` (`Lv 6+`); *Precision Bridges*: `5.0 m -> 3.2 m`; *Trials Obstacles*: `135 cm` logs & `155 cm` steel I-beam.
- *Curve Amplitude & Banking*: `1300 -> 3200 cm` lateral swing; `0.09 -> 0.23 rad` banking; *Jump Rise*: `260 -> 490 cm`.

#tabla(
  (0.65fr, 1.45fr, 1.45fr, 1.85fr),
  [*Level*], [*Archetype & Surface*], [*Key Track Challenge*], [*Progression & Competitive Milestones*],
  [*Lv 1*], [`CRESTA ALPINA` (`Dirt`)], [Wide `9.0 m` intro ridge, big air, banked hairpin, wood S-bridge, whoops.], [Introduces village street, `Ice House Hut B` tunnel, Medals, Turbo Nitro & base tricks.],
  [*Lv 2*], [`SKI JUMPING ALPINO` (`SnowTrack`)], [Twin towers (`Z ~ 3700–3900`), narrow chutes & 125 m landing hills + falling snow.], [Live flight distance + clean landing scoring; *clearing Lv 2 unlocks `Sport Bike` free!*],
  [*Lv 3*], [`TRIALS ALPINO 2.5D ★` (Logs/Steel)], [*78° side camera*, 3 pine balance logs, *360° vertical loop* + auto-boost, stairs, steel I-beam.], [Signature 2.5D Trials test; `0` faults + crisp loop exit chases the *Platinum Medal*.],
  [*Lv 4*], [`GRAND PRIX ALPINO` (Modular Asphalt)], [23 flush-snapped `Racetrack Gallery E` blocks: S-chicanes, steel bridges, mega-ramps.], [Prime showcase for `Sport Bike` + *Overtaker* (`+6%` asphalt); peak top speeds.],
  [*Lv 5*], [`DESCENSO GLACIAR` (`SnowTrack`)], [Fast snow plunge, dual step-downs, whoops, snowfall & *Lv 3+ Risk/Reward Fork*.], [Amber-gated shortcut rewards clean line entry & high-tier *Turbo* / *Control* upgrades.],
  [*Lv 6*], [`PUERTO DE MONTAÑA` (`Asphalt`)], [High-banked mountain pass hairpins, step-ups, wood S-bridge, and fork.], [Tests technical cornering speed and mid-air trick combos (`SUPERMAN` / `BACKFLIP`).],
  [*Lv 7*], [`PUENTES DEL ABISMO` (`Gravel` + Cedar)], [Narrow `3.2 m` elevated cedar `M_Alpine_WoodPlanks` S-bridges over the valley.], [Maximum precision challenge; *Control* upgrade and *Control* rider minimize fault penalties.],
  [*Lv 8+*], [`CAÑÓN DE WHOOPS` -> Full Cycle (`Lv 9+`)], [Dense consecutive whoops canyons + peak `LevelFactor = 1.0` variance across all 8 archetypes.], [Endgame mastery chasing *Platinum Medals* and `#1` Dual Leaderboard records.],
)

#evidencia[
  *Phase 3.5 & Phase 4 verification criteria (completed):*
  + `SolarisEditor.VerseSourceEditorSubsystem.BuildAll` returns `[]` (0 errors) across all 6 Verse modules.
  + All 8 archetypes (including `TRIALS ALPINO 2.5D` with 78° oblique camera, longitudinal balance logs, 360° vertical helical loop + boost, and steel I-beam) play cleanly in both *Arcade Mix* and *Archetype Pick* modes.
  + Global `FALLOS` & Bronze/Silver/Gold/Platinum Medals, compact auto-fitting Mode/Garage UI, live 6-rider `disguise_device` character swaps, Dual Leaderboards, and all 14 Phase 4.1 Audio & VFX devices are configured, wired, and saved cleanly in `MotocrossAlpino`.
]
