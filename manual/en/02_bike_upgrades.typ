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

#figura("phase3_progression_garage.svg", [Complete progression & Mode Selector architecture: in-stage coin, medal, and Nitro rewards feed the persistent `weak_map` player profile, 5-tab in-race menu (`[B]` / `[↓]`), live 6-rider character swaps, Dual Leaderboards by cup, mode and level, and automatic Multiplayer anti-snowball guardrails.])

== Two-Motorcycle UEFN Fleet (`Dirt Bike` & Unlockable `Sport Bike`)

UEFN 44.10 provides two true two-wheeled motorcycles, both wired onto `Alpine_Origin_Pad` under `Gameplay/Spawners`:
- *Dirt Bike (`PID_CP_Devices_DirtBike`)* — Default off-road motocross fleet (`SelectedBikeKind = 0`) tuned for dirt/snow jumps, `AlpineTrials` 2.5D balance logs/loops, wheelie control, and rough whoops canyons.
- *Sport Bike (`PID_CP_Devices_Sportbike`)* — High-speed asphalt motorcycle (`SelectedBikeKind = 1`) featuring native #kbd("SHIFT") Boost that stacks with Alpine Turbo Nitro (#kbd("Q") / #kbd("B / ○")). Players can unlock it in the Garage for *240 Coins* or earn it *automatically for free upon clearing Level 2* (`SKI JUMPING ALPINO`).

Equipping either bike in the Garage (#kbd("B") -> *GARAGE*) saves the preference persistently and immediately assigns the matching spawner (`AssignPreferredBikeIfAtOrigin`) when on `Alpine_Origin_Pad`.

== Global Faults & Medal Grading (`Bronze` / `Silver` / `Gold` / `Platinum`)

Every stage has a reference time (*Par*), counts `FAULTS` (falls or manual checkpoint respawns) and awards a *Medal* with extra coins. This table applies to every mode except Trials:

#tabla(
  (1.15fr, 1.85fr, 1.15fr, 1.25fr),
  [*Medal Tier*], [*Qualification Criteria*], [*Bonus Coins*], [*Persisted Record*],
  [*PLATINO* (`4`)], [`0` Faults AND `FinalTime <= Par × 0.92`], [`+120 MON`], [`BestMedalTier = 4`],
  [*ORO* (`3`)], [`<= 1` Fault AND `FinalTime <= Par × 1.12`], [`+80 MON`], [`BestMedalTier = 3`],
  [*PLATA* (`2`)], [`<= 3` Faults AND `FinalTime <= Par × 1.40`], [`+45 MON`], [`BestMedalTier = 2`],
  [*BRONCE* (`1`)], [Cross `META` finish arch (any time/faults)], [`+20 MON`], [`BestMedalTier = 1`],
)

In *Alpine Trials 2.5D* faults decide: *Platinum* with 0 faults within Par, *Gold* with 0 faults, *Silver* with 2 at most, and *Bronze* for finishing.

Par gets shorter with the cup (Vertigo 3%, Glacier 6%, Extreme 10%) and another 0.5% per level up to level 9 (`GetMedalTimeFactor`). The HUD shows the medal still within reach. Medals are saved by cup, mode and level, and appear in *RECORDS* and on the victory card.

== Rechargeable Turbo / Nitro System

Driven by `TurboModulator` (`movement_modulator_device`), `Alpine_VehicleBooster` (vehicle impulse pad), `TurboInput` (`input_trigger_device`), and Phase 4.1 `Alpine_SFX_Nitro` + `Alpine_VFX_NitroAura`:
- *Activation*: Press #kbd("Q") (PC) or #kbd("B / ○") (gamepad) whenever the bottom-center gauge holds `>= 25%` charge (fires punchy `TRANSITION 2` SFX and attaches the 3 s orange-gold `Spark Aura`).
- *Progressive push with a cap*: It pushes little by little from the bike's real speed up to `85 / 90 / 95 / 100 km/h` by Turbo level, plus `2 km/h` per Engine level (`90 km/h` at most in Multiplayer). If you are already at the cap, it spends no charge. It lasts from `2.2 s` (`Lv 0`) to `3.4 s` (`Lv 3`).
- *360° Loop*: There is no free boost: you must arrive with speed, and firing Nitro on entry helps. Clearing it gives `+350` points, `+60` Coins and `+50%` Nitro.
- *Active & Passive Recharge*: Passively regenerates at `4.5% + 1.4% × TurboLevel` per second (`×1.18` with rider *Hairpin*, `×1.35` during MP Slipstream), plus `+28%` per Checkpoint, `+16%–44%` on clean Aerial Combos, and `+40%` on clean Ski Jump landings.

== Persistent Upgrade Economy (`weak_map(player, alpine_player_profile)`)

Every player starts with *180 Coins* stored in `<persistable>` `alpine_player_profile` inside module-scoped `AlpinePlayerProfiles`, surviving rounds and sessions:
- *Checkpoints 01–04*: `40 + 5 × DifficultyLevel` Coins per arch.
- *Aerial Stunts & Big Air*: `Floor(Points × 0.12)` Coins (`15..140` per landing).
- *Ski Jumping Landings*: `Floor(Points × 0.06)` Coins (`30..150` per jump).
- *Summit Finish Payout*: `160 + 30 × DifficultyLevel` base Coins + Medal Bonus (`+20 / +45 / +80 / +120`) + `Floor(TotalStuntScore × 0.05)`.

#tabla(
  (0.9fr, 0.75fr, 1.8fr, auto),
  [*Upgrade Axis*], [*Costs (Lv 1 / 2 / 3)*], [*Implemented Gameplay Effect*], [*UEFN Mechanism*],
  [*Engine (Speed)*], [`100 / 180 / 280`], [Raises the Turbo top speed by `+2 km/h` per level (up to `106 km/h` with full Turbo).], [`ComputeTurboCapKmh`],
  [*Turbo Nitro*], [`100 / 180 / 280`], [Higher Nitro top speed (`85 -> 100 km/h`), longer duration (`2.2 s -> 3.4 s`), and faster passive recharge (`+1.4%/s` per tier).], [`TurboModulator` + `TurboInput`],
  [*Control & Suspension*], [`90 / 160 / 250`], [Reduces fall time penalty by `-0.45 s` per tier (down to `1.0 s` floor when combined with rider *Control*) and cuts respawn stabilization from 4 to 3 ticks.], [`ComputeEffectiveFallPenalty`],
  [*Kit Acrobático (Tricks)*], [`110 / 190 / 290`], [Unlocks 3 advanced aerial tricks (`2 -> 5` total) and boosts stunt score multiplier: `1.00x -> 1.20x -> 1.42x -> 1.65x`.], [`TrickInput` + `IsInAir[]`],
)

== Five Chained Aerial Tricks & Animated Unlock Tutorials

Airborne telemetry reads `fort_vehicle.IsInAir[]` / `IsOnGround[]` every tick (`UpdateAirborneStuntTracking`). Pressing #kbd("Right Click") / #kbd("L2") (`TrickInput`) mid-air does the trick that the air time and the Stunt Kit allow, and chains combos:

#tabla(
  (0.45fr, 1.6fr, 0.7fr, 0.9fr, 0.9fr, 1.2fr),
  [*\#*], [*Trick Name*], [*Base Pts*], [*Stunt Kit*], [*Air time*], [*Combo Formula*],
  [`1`], [`WHIP ALPINO`], [`80`], [`Lv 0`], [`0.35 s`], [Hit 1: `×1.00`],
  [`2`], [`NO-HANDER PRO`], [`105`], [`Lv 0`], [`0.8 s`], [Hit 2: `×1.35`],
  [`3`], [`SUPERMAN SEAT GRAB`], [`155`], [`Lv 1`], [`1.3 s`], [Hit 3: `×1.70`],
  [`4`], [`BACKFLIP GLACIAR`], [`225`], [`Lv 2`], [`1.8 s`], [Hit 4: `×2.05`],
  [`5`], [`TSUNAMI 360 EXTREMO`], [`320`], [`Lv 3`], [`2.4 s`], [Hit $n$: `1 + (n-1)×0.35`],
)

- *What counts as a jump*: It only scores if you land on the track, on the bike and upright. A bump, the drop after a respawn or repeating the same jump give no points.
- *Brake assist*: In Trials, holding the trick button on the ground brakes the bike.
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
  [`4`], [*Overtaker*], [Robbie (Combat)], [`+6%` speed on *Asphalt / Grand Prix* (no effect yet in v0.4.0).],
  [`5`], [*Alpine Ace*], [Emmy (Casual)], [`+6%` speed on *Snow / Dirt* (default rider; no effect yet in v0.4.0).],
)

#nota-dev(titulo: "Known issue in v0.4.0")[
  The speed perks of *Overtaker* and *Alpine Ace* still have no effect on the bike: the game ignores that modifier while riding. The perks of the other four riders do work.
]

== Compact Start-of-Game Mode Selector, Garage (`[B]`) & MP Guardrails

#decision("Automatic Competitive Parity in Multiplayer", id: "D-07 / D-3.1")[
  Whenever `Playspace.GetPlayers().Length > 1`, `progression_state.verse` and `race_manager_component.verse` balance the race automatically: the Turbo Nitro cap drops to `90 km/h` for everyone, and trailing riders (`>= 8%` behind the leader) receive Slipstream (`+35%` faster Nitro recharge).
]

With two or more players, each cup is a points championship and the cup or mode is decided by vote (chapter 5).

The in-race menu (`garage_ui.verse`) opens with #kbd("B") (PC) or #kbd("D-Pad Down") (gamepad) and hides the HUD while open. It has five tabs:
+ *`MODE`*: Play *Arcade Mix* (a cup of 9 stages) or any of the 9 modes on its own; those keep going up in level without end.
+ *`CUPS`*: Pick, unlock or buy one of the four cups, or ask for a new layout in Freestyle.
+ *`GARAGE`*: Coins, the 4 upgrades (`Lv 0/3 -> 3/3`) and the choice between `Dirt Bike` and `Sport Bike`.
+ *`RIDERS`*: Pick one of the 6 riders or go back to your own skin.
+ *`RECORDS`*: Best marks by cup, mode and level, with *Dual Leaderboards* (Top 6 times and Top 6 stunts).

The shortcuts are at the bottom: *RESPAWN AT CP* (+1 fault), *RESTART STAGE*, HUD mode, and music and effects volume (`OFF / MIN / MED / MAX`).
