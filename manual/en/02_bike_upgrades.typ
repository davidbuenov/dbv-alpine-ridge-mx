// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 2: Bike Upgrades, Tricks & Riders
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(2, "Upgrades, Medals, Mode Selector, Tricks & 6 Live Riders", estado: "Done", modulos: ("Phase 3–3.5", "Medals", "Mode UI", "6 Live Riders", "Leaderboards"))

#objetivo[
  Document the complete implemented progression, mode selection, medal grading, and competitive systems across `progression_state.verse`, `garage_ui.verse`, `race_hud.verse`, and `race_manager_component.verse`: global Faults & Medals, Start-of-Game Mode Selector, compact auto-fitting UI, persistent coin economy, 4 upgrade axes, 2 motorcycles, rechargeable Turbo Nitro, 5 chained aerial tricks, 6 specialized riders with live visible `disguise_device` character swaps, MP guardrails, and Dual Leaderboards.
]

#figura("phase3_progression_garage.svg", [Complete progression & Mode Selector architecture: in-stage coin, medal, and Nitro rewards feed the persistent `weak_map` player profile, compact 4-tab Mode & Garage modal (`[B]`), live 6-rider character swaps, Dual per-level Leaderboards, and automatic Multiplayer anti-snowball guardrails.])

== Two-Motorcycle UEFN Fleet (`Dirt Bike` & Unlockable `Sport Bike`)

UEFN 44.10 provides two true two-wheeled motorcycles, both wired onto `Alpine_Origin_Pad` under `Gameplay/Spawners`:
- *Dirt Bike (`PID_CP_Devices_DirtBike`)* — Default off-road motocross fleet (`SelectedBikeKind = 0`) tuned for dirt/snow jumps, `AlpineTrials` 2.5D balance logs/loops, wheelie control, and rough whoops canyons.
- *Sport Bike (`PID_CP_Devices_Sportbike`)* — High-speed asphalt motorcycle (`SelectedBikeKind = 1`) featuring native #kbd("SHIFT") Boost that stacks with Alpine Turbo Nitro (#kbd("Q") / #kbd("B / ○")). Players can unlock it in the Garage for *240 Coins* or earn it *automatically for free upon clearing Level 2* (`SKI JUMPING ALPINO`).

Equipping either bike in the Garage (#kbd("B") -> *MEJORAS*) saves the preference persistently and immediately assigns the matching spawner (`AssignPreferredBikeIfAtOrigin`) when on `Alpine_Origin_Pad`.

== Global Faults & Medal Grading (`Bronze` / `Silver` / `Gold` / `Platinum`)

Every single stage across all 8 archetypes computes a deterministic `StageParTimeSec`, tracks total `FALLOS` (valley drops or manual Checkpoint resets), and awards a persistent *Stage Medal* (`EvaluateStageMedal` in `progression_state.verse`) with escalating Coin bonuses:

#tabla(
  (1.15fr, 1.85fr, 1.15fr, 1.25fr),
  [*Medal Tier*], [*Qualification Criteria*], [*Bonus Coins*], [*Persisted Record*],
  [*PLATINO* (`4`)], [`0` Faults AND `FinalTime <= Par × 0.92`], [`+120 MON`], [`BestMedalTier = 4`],
  [*ORO* (`3`)], [`<= 1` Fault AND `FinalTime <= Par × 1.12`], [`+80 MON`], [`BestMedalTier = 3`],
  [*PLATA* (`2`)], [`<= 3` Faults AND `FinalTime <= Par × 1.40`], [`+45 MON`], [`BestMedalTier = 2`],
  [*BRONCE* (`1`)], [Cross `META` finish arch (any time/faults)], [`+20 MON`], [`BestMedalTier = 1`],
)

The HUD top-left box constantly displays both live `FALLOS: X` and the current stage's Gold par target (`ORO <= MM:SS.d`), and earned medals persist per level in `alpine_level_record.BestMedalTier` and display on the *Dual Leaderboards* and *Summit Victory* card.

== Rechargeable Turbo / Nitro System

Driven by `TurboModulator` (`movement_modulator_device`), `Alpine_VehicleBooster` (vehicle impulse pad), `TurboInput` (`input_trigger_device`), and Phase 4.1 `Alpine_SFX_Nitro` + `Alpine_VFX_NitroAura`:
- *Activation*: Press #kbd("Q") (PC) or #kbd("B / ○") (gamepad) whenever the bottom-center gauge holds `>= 25%` charge (fires punchy `TRANSITION 2` SFX and attaches the 3 s orange-gold `Spark Aura`).
- *Burst scaling*: Base burst speed scales from `1.32x` (`Lv 0`) -> `1.40x` (`Lv 1`) -> `1.48x` (`Lv 2`) -> `1.56x` (`Lv 3`) plus `+0.02x` per Speed tier (clamped to `1.65x` Solo, capped at `1.48x` in Multiplayer). Burst duration scales from `2.2 s` (`Lv 0`) to `3.4 s` (`Lv 3`).
- *360° Vertical Loop Auto-Boost*: Entering an `AlpineTrials` vertical loop approach automatically fires a `1.78x` (`3.4 s`) boost, refills Nitro to `100%`, and triggers Nitro SFX + Spark Aura.
- *Active & Passive Recharge*: Passively regenerates at `4.5% + 1.4% × TurboLevel` per second (`×1.18` with rider *Hairpin*, `×1.35` during MP Slipstream), plus `+28%` per Checkpoint, `+16%–44%` on clean Aerial Combos, and `+40%` on clean Ski Jump landings.

== Persistent Upgrade Economy (`weak_map(player, alpine_player_profile)`)

Every player starts with *180 Coins* stored in `<persistable>` `alpine_player_profile` inside module-scoped `AlpinePlayerProfiles`, surviving rounds and sessions:
- *Checkpoints 01–04*: `40 + 5 × DifficultyLevel` Coins per arch.
- *Aerial Stunts & Big Air*: `Floor(Points × 0.12)` Coins (`15..140` per landing).
- *Ski Jumping Landings*: `Floor(Points × 0.06)` Coins (`30..150` per jump).
- *Summit Finish Payout*: `160 + 30 × DifficultyLevel` base Coins + Medal Bonus (`+20 / +45 / +80 / +120`) + `Floor(TotalStuntScore × 0.05)`.

#tabla(
  (1.25fr, 0.95fr, 2.35fr, 1.15fr),
  [*Upgrade Axis*], [*Costs (Lv 1 / 2 / 3)*], [*Implemented Gameplay Effect*], [*UEFN Mechanism*],
  [*Motor (Speed)*], [`100 / 180 / 280`], [Passive cruising speed bonus: `+5%` (`Lv 1`), `+10%` (`Lv 2`), `+15%` (`Lv 3`), refreshed smoothly while riding.], [`movement_modulator_device`],
  [*Turbo Nitro*], [`100 / 180 / 280`], [Higher Nitro burst (`1.32x -> 1.56x`), longer duration (`2.2 s -> 3.4 s`), and faster passive recharge (`+1.4%/s` per tier).], [`TurboModulator` + `TurboInput`],
  [*Control & Suspension*], [`90 / 160 / 250`], [Reduces fall time penalty by `-0.45 s` per tier (down to `1.0 s` floor when combined with rider *Control*) and cuts respawn stabilization from 4 to 3 ticks.], [`ComputeEffectiveFallPenalty`],
  [*Kit Acrobático (Tricks)*], [`110 / 190 / 290`], [Unlocks 3 advanced aerial tricks (`2 -> 5` total) and boosts stunt score multiplier: `1.00x -> 1.20x -> 1.42x -> 1.65x`.], [`TrickInput` + `IsInAir[]`],
)

== Five Chained Aerial Tricks & Animated Unlock Tutorials

Airborne telemetry reads `fort_vehicle.IsInAir[]` / `IsOnGround[]` every tick (`UpdateAirborneStuntTracking`). Pressing #kbd("Right Click") / #kbd("L2") (`TrickInput`) mid-air cycles through unlocked tricks and chains combos:

#tabla(
  (0.55fr, 1.65fr, 0.85fr, 1.15fr, 1.2fr),
  [*\#*], [*Trick Name*], [*Base Pts*], [*Unlock Requirement*], [*Combo Formula*],
  [`1`], [`WHIP ALPINO`], [`80`], [Base (`Tricks Lv 0`)], [Hit 1: `×1.00`],
  [`2`], [`NO-HANDER PRO`], [`105`], [Base (`Tricks Lv 0`)], [Hit 2: `×1.35`],
  [`3`], [`SUPERMAN SEAT GRAB`], [`155`], [`Tricks Lv 1`], [Hit 3: `×1.70`],
  [`4`], [`BACKFLIP GLACIAR`], [`225`], [`Tricks Lv 2`], [Hit 4: `×2.05`],
  [`5`], [`TSUNAMI 360 EXTREMO`], [`320`], [`Tricks Lv 3`], [Hit $n$: `1 + (n-1)×0.35`],
)

- *Automatic Big Air Bonus*: Staying airborne `>= 0.55 s` and landing cleanly banks `Floor(AirDur × 90 × StuntMult)` points plus Coins, Nitro, landing dust bursts (`Alpine_VFX_LandingBurst`), gold flash VFX, and reward SFX.
- *Animated Unlock Tutorials*: Installing any upgrade or unlocking `Sport Bike` plays the reward chime + gold flash and animates the emerald banner bar (`24 px -> 520 px` over `0.35 s`) tracked in `SeenTutorialMask`.

== Curated 6-Rider Alpine Roster & Live `disguise_device` Character Swaps

Each of the 6 alpine riders appears as an interactive 3D `character_device` showcase on `Alpine_Origin_Pad` (`Gameplay/RiderPaddock`, playing an emote on selection) AND in *Tab 1 (`PILOTOS`)* of the menu. Crucially, *Phase 3.5* wires *6 dedicated `disguise_device` actors* (`RiderDisguises[0..5]` in `Gameplay/Phase3`, `DisguiseBreaksOnAttack = Off`, `DisguiseBreaksOnDamaged = Off`) so selecting any rider immediately transforms the player's actual visible character model (`ApplyDisguise(Player)`), while the `MI SKIN` button restores the player's personal Fortnite skin via `RemoveAnyDisguise(Player)`:

#tabla(
  (0.5fr, 1.2fr, 1.0fr, 2.7fr),
  [*Idx*], [*Curated Rider*], [*Live Disguise*], [*Active Gameplay Specialty (`progression_state.verse`)*],
  [`0`], [*Burnoff*], [Jonesy (Combat)], [`+12%` points on *Ski Jumping* landings (`ComputeSkiJumpBonusMultiplier`).],
  [`1`], [*Control*], [Ramirez (Combat)], [`-0.8 s` fall respawn penalty (`ComputeEffectiveFallPenalty`).],
  [`2`], [*Hairpin*], [Cyrus (Combat)], [`+18%` passive *Turbo Nitro* recharge rate (`ComputeTurboRegenPerSec`).],
  [`3`], [*Jade Racer*], [Lena (Casual)], [`+15%` points on all *Aerial Stunts* (`ComputeStuntScoreMultiplier`).],
  [`4`], [*Overtaker*], [Robbie (Combat)], [`+6%` passive speed on *Asphalt / Grand Prix* stages.],
  [`5`], [*Alpine Ace*], [Emmy (Casual)], [`+6%` passive speed on *SnowTrack / Dirt* alpine stages (default).],
)

== Compact Start-of-Game Mode Selector, Garage (`[B]`) & MP Guardrails

#decision("Automatic Competitive Parity in Multiplayer", id: "D-07 / D-3.1")[
  Whenever `Playspace.GetPlayers().Length > 1`, `progression_state.verse` and `race_manager_component.verse` activate anti-snowball protection automatically: passive speed bonus caps at `+8%` (`1.08x`), Turbo burst speed caps at `1.48x` (vs. `1.65x` Solo), and trailing riders (`>= 8%` behind leader) receive `REBUFO MULTI` (`+4%` passive speed + `+35%` faster Nitro recharge).
]

To ensure crisp legibility with zero oversized button clipping, `garage_ui.verse` uses `button_quiet` controls with compact 1-word action labels, horizontal `stack_box` (`Text | Button`) rows, `Fill × Fill` auto-fitting borders/backdrops, a subtle dark viewport scrim, and `player_race_hud.SetHudVisible(false)` while open. The modal opens automatically on join (`OpenStartModeSelectorDelayed`) and anytime via #kbd("B") / #kbd("D-Pad Down"):
+ *Tab 3 — `MODO` (Start Mode Selector)*: Launch *Arcade Mix* (official 8-archetype progression `Lv 1..8`) OR pick any of the 8 archetypes directly (including `TRIALS ALPINO 2.5D ★`) for progressive `Lv 1..N` runs, plus instant *RESPAWN AT CP (+1 Fault)* and *Restart (0 Faults)* buttons.
+ *Tab 0 — `MEJORAS`*: Displays wallet, 4 upgrade rows (`Lv 0/3 -> 3/3`), `Dirt Bike` / `Sport Bike` fleet toggle, and live MP guardrail status.
+ *Tab 1 — `PILOTOS`*: Selects any of the 6 specialized riders (immediately applying their live `disguise_device` model + 3D Paddock emote) or toggles `MI SKIN`.
+ *Tab 2 — `RÉCORDS`*: Interactive level browser displaying personal-best summary and *Dual Per-Level Leaderboards* (Top 6 *Best Times* with Medal + Faults + Bike, and Top 6 *Highest Acrobatics* with Rider name).
